-- Server-local temporary donations. Synchronous removal/claim prevents double takes.
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Bin=require(game.ReplicatedStorage.Mining.BinItems)
local Items=require(script.Parent.BagItems)
local Mining=require(script.Parent.MiningService)
local Chests=require(script.Parent.DeathChests)
local Service={}
local records={};local serial=0;local folder;local revision=0
function Service.Prune(now)
 local changed=false
 for id,record in records do if record.ExpiresAt<=now then records[id]=nil;changed=true end end
 return changed
end
local function publish()
 if not folder then return end
 for _,row in folder:GetChildren() do if not records[row.Name] then row:Destroy() end end
 for id,record in records do
  local row=folder:FindFirstChild(id) or Instance.new('Folder');row.Name=id
  for key,value in record do if key~='PaidParts' then row:SetAttribute(key,value) end end
  row.Parent=folder
 end
 revision+=1;folder:SetAttribute('Revision',revision)
end
function Service.Near(player)
 local human=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
 if not player:GetAttribute('ProfileReady') or not human or human.Health<=0 or player:GetAttribute('Teleporting') then return false end
 local map=workspace:FindFirstChild(Config.WorldName);local bins=map and map:FindFirstChild('SharedBins')
 if bins then for _,name in Config.BinNames do
  local part=bins:FindFirstChild(name)
  if part and Mining.Near(player,part,Config.ShopRange) then
   local root=player.Character:FindFirstChild('HumanoidRootPart')
   if root then
    local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.FilterDescendantsInstances={player.Character,bins}
    local hit=workspace:Raycast(root.Position,part.Position-root.Position,ray)
    if not hit then return name end
   end
  end
 end end
 return false
end
-- The whitelist reads carried possessions only; ore names and pending grants cannot match.
function Service.RemoveOne(player,key)
 if type(key)~='string' then return end
 if Config.Features.Crops then
  local cropKind,cropId=key:match('^FarmCrop:(%a+):(%w+)$')
  if cropKind=='Seed' or cropKind=='Produce' then
   local crop=Bin.Describe({Kind='FarmCrop',CropKind=cropKind,CropId=cropId},player)
   local farmBag=player:FindFirstChild('FarmBag')
   local stock=farmBag and farmBag:FindFirstChild(cropKind..':'..cropId)
   if crop and stock and stock.Value>0 then stock.Value-=1;return {Kind='FarmCrop',CropKind=cropKind,CropId=cropId,Type=cropKind..':'..cropId} end
  end
  local canKey=key:match('^FarmCan:(.+)$')
  local can=canKey and Config.FarmWateringCans[canKey]
  if can then
   local uses=player:GetAttribute(canKey) or 0
   if uses<1 then return end
   local partial=uses%can.Uses
	local moved=partial>0 and partial or math.min(can.Uses,uses)
   player:SetAttribute(canKey,uses-moved)
   local tool=player.Character and player.Character:FindFirstChildOfClass('Tool')
   if tool and tool:GetAttribute('WateringCanTool')==canKey then tool:Destroy() end
   return {Kind='FarmCan',Type=canKey,Uses=moved}
  end
  local clearing=Config.Features.Crops and Config.FarmClearingTools[key]
  if clearing then
   local uses=player:GetAttribute(key) or 0
   if uses<1 then return end
   local moved=math.min(clearing.Uses,uses)
   player:SetAttribute(key,uses-moved)
   for _,container in {player.Character,player:FindFirstChildOfClass('Backpack')} do
    local equipped=container and container:FindFirstChildOfClass('Tool')
    if equipped and equipped:GetAttribute('FarmClearingTool')==key then equipped:Destroy() end
   end
   return {Kind='FarmClearingTool',Type=key,Uses=moved}
  end
 end
 if key=='SuperBoosts' and Config.Features.Crops then
  local count=player:GetAttribute(key) or 0
  if count<1 then return end
  player:SetAttribute(key,count-1)
  local tool=player.Character and player.Character:FindFirstChildOfClass('Tool')
  if tool and tool:GetAttribute('SuperBoostTool') then tool:Destroy() end
  return {Kind=key}
 end
 local kind=key:match('^Pickaxe:(.+)$')
 if kind and Config.Pickaxes[kind] then
  local stack=Rules.PickaxeStack(player,kind);if stack.Count<1 then return end
  local wear=stack.Total-(stack.Count-1)*stack.Max
  Items.NormalizePickaxes(player,kind,stack.Total-wear)
  return {Kind='Pickaxe',Type=kind,Durability=wear}
 end
 local id=key:match('^Miner:(.+)$')
 if id then
  local item=player.Miners:FindFirstChild(id)
  if not item or item:GetAttribute('Building') or not Rules.Build(item:GetAttribute('Build')) then return end
  local record={Kind='Miner',Build=item:GetAttribute('Build'),HeadDurability=item:GetAttribute('HeadDurability'),PaidParts=Rules.Payments(item,true)}
  item:Destroy();return record
 end
 if key=='Torches' then
  local count,wear,seconds=Rules.TorchRead(player);if count<1 then return end
  if #wear>0 then table.remove(wear,1) end
  Rules.TorchWrite(player,count-1,wear)
  return {Kind=key,Seconds=seconds}
 elseif key=='TeleportCrystals' then
  local count=player:GetAttribute(key) or 0;if count<1 then return end
  local one,two=Rules.OrbWear(count,player:GetAttribute('TeleportOrbOneCharge'),player:GetAttribute('TeleportOrbTwoCharges'))
  local charges=one>0 and 1 or two>0 and 2 or 3
  player:SetAttribute(key,count-1);player:SetAttribute('TeleportOrbOneCharge',one-(charges==1 and 1 or 0));player:SetAttribute('TeleportOrbTwoCharges',two-(charges==2 and 1 or 0))
  return {Kind=key,Charges=charges}
 elseif key=='SpannerUses' then
  local uses=player:GetAttribute(key) or 0;if uses<1 then return end
  local moved=(uses-1)%Config.Spanner.Uses+1;player:SetAttribute(key,uses-moved)
  return {Kind=key,Uses=moved}
 elseif key=='HotChocolates' then
  local sips=Rules.CocoaSips(player);if sips==0 then return end
  player:SetAttribute(key,player:GetAttribute(key)-1)
  if sips==1 then player:SetAttribute('CocoaOneSip',player:GetAttribute('CocoaOneSip')-1) end
  return {Kind=key,Charges=sips}
	elseif key:match('^Cake:[123]$') then
		local charges=tonumber(key:match(':(%d+)$'));local total=player:GetAttribute('Cake') or 0
		local one,two=Rules.CakeWear(total,player:GetAttribute('CakeOneUse'),player:GetAttribute('CakeTwoUses'))
		local full=total-one-two
		if charges==1 and one<1 or charges==2 and two<1 or charges==3 and full<1 then return end
		if charges==1 then one-=1 elseif charges==2 then two-=1 end
		player:SetAttribute('Cake',total-1);player:SetAttribute('CakeOneUse',one);player:SetAttribute('CakeTwoUses',two)
		return {Kind='Cake',Charges=charges}
 elseif key=='EnergyDrinks' then
  local charges=Rules.DrinkCharges(player);if charges==0 then return end
  local wear=Rules.DrinkRead(player);if charges<4 then wear[charges]-=1 end
  Rules.DrinkWrite(player,wear);player:SetAttribute(key,player:GetAttribute(key)-1)
  return {Kind=key,Charges=charges}
 elseif key=='Bread' or key=='SpiderLegs' or key=='Snowballs' or key=='EnergyFudge' and Config.Features.EnergyFudge then
  local count=player:GetAttribute(key) or 0;if count<1 then return end
  player:SetAttribute(key,count-1);return {Kind=key}
 end
end
function Service.GiveOne(player,record)
 local d=Bin.Describe(record,player)
 if not d or Progression.PlayerLevel(player)<d.Level then return false,'Your level is too low for this item.' end
 if d.RebirthPrice and (player:GetAttribute('RebirthEarned') or 0)<d.RebirthPrice then return false,'Earn more coins this rebirth to take that crop.' end
 if record.Kind=='FarmCrop' and Config.Features.Crops then
  local farmBag=player:FindFirstChild('FarmBag')
  local stock=farmBag and farmBag:FindFirstChild(record.CropKind..':'..record.CropId)
  if not stock or Rules.BagUsed(player)>=Progression.Capacity(player) then return false,'Your Bag is full.' end
  stock.Value+=1
  return true,nil,true
 elseif record.Kind=='FarmCan' and Config.Features.Crops then
  local can=Config.FarmWateringCans[record.Type]
  if not can then return false,'That watering can is no longer available.' end
  local current=player:GetAttribute(record.Type) or 0
  local extraSlots=math.ceil((current+record.Uses)/can.Uses)-math.ceil(current/can.Uses)
  if extraSlots>math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)) then return false,'Your Bag is full.' end
  player:SetAttribute(record.Type,current+record.Uses)
  return true,nil,true
 elseif record.Kind=='FarmClearingTool' and Config.Features.Crops then
  local tool=Config.FarmClearingTools[record.Type]
  if not tool then return false,'That clearing tool is no longer available.' end
  local current=player:GetAttribute(record.Type) or 0
  local extraSlots=math.ceil((current+record.Uses)/tool.Uses)-math.ceil(current/tool.Uses)
  if extraSlots>math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)) then return false,'Your Bag is full.' end
  player:SetAttribute(record.Type,current+record.Uses)
  return true,nil,true
 elseif record.Kind=='SuperBoosts' and Config.Features.Crops then
  if Rules.BagUsed(player)>=Progression.Capacity(player) then return false,'Your Bag is full.' end
  player:SetAttribute('SuperBoosts',(player:GetAttribute('SuperBoosts') or 0)+1)
  return true,nil,true
 end
 local bag={Ores={},Pickaxes={},Miners={}}
 local id=game:GetService('HttpService'):GenerateGUID(false)
 if record.Kind=='Pickaxe' then bag.Pickaxes={{Kind=record.Type,Durability=record.Durability,Id=id}}
 elseif record.Kind=='Miner' then bag.Miners={{Build=record.Build,HeadDurability=record.HeadDurability,PaidParts=record.PaidParts,Id=id}}
 elseif record.Kind=='Torches' then bag.Torches=1;bag.TorchWear=tostring(record.Seconds)
 elseif record.Kind=='HotChocolates' then
  bag.HotChocolates=1;bag.CocoaOneSip=record.Charges==1 and 1 or 0
 elseif record.Kind=='EnergyDrinks' then
  bag.EnergyDrinks=1;bag.DrinkWear={0,0,0};local charges=record.Charges or 4
  if charges<4 then bag.DrinkWear[charges]=1 end
	elseif record.Kind=='Cake' then
		bag.Cake=1;bag.CakeOneUse=record.Charges==1 and 1 or 0;bag.CakeTwoUses=record.Charges==2 and 1 or 0
 elseif record.Kind=='TeleportCrystals' then bag.TeleportCrystals=1;bag.TeleportOrbOneCharge=record.Charges==1 and 1 or 0;bag.TeleportOrbTwoCharges=record.Charges==2 and 1 or 0
 elseif record.Kind=='SpannerUses' then bag.SpannerUses=record.Uses
 else bag[record.Kind]=1 end
 -- Wrenches may partially merge into a full bag; keep any remaining uses in the bin.
 local count=Chests.Transfer(player,bag)
 if count<1 then return false,'Your bag has no room for this item.' end
 if record.Kind=='SpannerUses' and bag.SpannerUses>0 then record.Uses=bag.SpannerUses;return false,'Some repair uses collected; the rest remain in the bin.',true end
 return true,nil,true
end
function Service.Transfer(player,direction,key,amount,now)
 now=now or workspace:GetServerTimeNow();if Service.Prune(now) then publish() end
 if direction~='Deposit' and direction~='Take' or type(key)~='string' or #key>160 or not Rules.Integer(amount,1e9) or amount<1 then return 'Choose a valid item and amount.' end
 local bin=Service.Near(player)
 if not table.find(Config.BinNames,bin) then return 'Visit a rubbish bin beside the temple.' end
 local message;local changed=false;local deposited=0
 if direction=='Deposit' then
  for _=1,amount do
   local record=Service.RemoveOne(player,key);if not record then break end
   serial+=1;record.Bin=bin;record.ExpiresAt=now+Bin.Lifetime;records[tostring(serial)]=record;deposited+=1
  end
  message=deposited>0 and ('Moved '..deposited..' items into the rubbish bin.') or 'That item is not available in your bag.'
  changed=deposited>0
 else
  local record=records[key]
  if not record or record.Bin~=bin then
   message='That item is not in this bin, or has expired.'
  else
   local keys={key}
   if amount>1 then
    local stack=Bin.StackKey(record)
    local matches={}
    for id,other in records do
     if id~=key and Bin.StackKey(other)==stack then table.insert(matches,id) end
    end
    table.sort(matches,function(a,b)return tonumber(a)<tonumber(b) end)
    for _,id in matches do table.insert(keys,id) end
   end
   local count=0
   for i=1,math.min(amount,#keys) do
    local id=keys[i]
    local taken,why,moved=Service.GiveOne(player,records[id])
    if moved then changed=true end
    if not taken then message=why;break end
    records[id]=nil;count+=1
   end
   if count>0 then
    local receipt=count==1 and 'Item moved into your bag.' or count..' items moved into your bag.'
    message=message and receipt..' '..message or receipt
   end
  end
 end
 publish();return message,changed,deposited
end
function Service.Start()
 if folder then return end
 folder=Instance.new('Folder');folder.Name='SharedBinContents';folder.Parent=game.ReplicatedStorage.Mining;publish()
 task.spawn(function() while folder.Parent do task.wait(1);if Service.Prune(workspace:GetServerTimeNow()) then publish() end end end)
end
return Service
