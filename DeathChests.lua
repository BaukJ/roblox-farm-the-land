-- Contents remain server-only. All transfers are synchronous, preventing duplicate claims.
local Config=require(game.ReplicatedStorage.Mining.Config)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Items=require(script.Parent.BagItems)
local Mining=require(script.Parent.MiningService)
local Shop=require(script.Parent.ShopService)
local Chests={}
local contents={}
local fullNotices={}
function Chests.Capture(player)
 local bag={SpiderLegs=player:GetAttribute("SpiderLegs") or 0,Torches=player:GetAttribute("Torches") or 0,SpannerUses=player:GetAttribute("SpannerUses") or 0,TeleportCrystals=player:GetAttribute("TeleportCrystals") or 0,Bread=player:GetAttribute("Bread") or 0,Cake=Config.Features.Cake and (player:GetAttribute("Cake") or 0) or 0,CakeOneUse=player:GetAttribute("CakeOneUse") or 0,CakeTwoUses=player:GetAttribute("CakeTwoUses") or 0,Ores={},Pickaxes={},Miners={},EnergyDrinks=player:GetAttribute("EnergyDrinks") or 0}
 bag.DrinkWear=Rules.DrinkRead(player)
 bag.HotChocolates=player:GetAttribute("HotChocolates") or 0
 bag.CocoaOneSip=player:GetAttribute("CocoaOneSip") or 0
 bag.Snowballs=player:GetAttribute("Snowballs") or 0
 bag.EnergyFudge=Config.Features.EnergyFudge and (player:GetAttribute("EnergyFudge") or 0) or 0
 local wear;bag.Torches,wear=Rules.TorchRead(player);local encoded={};for _,n in wear do table.insert(encoded,tostring(n)) end;bag.TorchWear=table.concat(encoded,",")
 bag.TeleportOrbOneCharge,bag.TeleportOrbTwoCharges=Rules.OrbWear(bag.TeleportCrystals,player:GetAttribute("TeleportOrbOneCharge"),player:GetAttribute("TeleportOrbTwoCharges"))
 for _,ore in ipairs(Config.InventoryOreOrder) do local n=player.Inventory[ore].Value;if n>0 then bag.Ores[ore]=n end end
 for _,item in ipairs(player.Pickaxes:GetChildren()) do table.insert(bag.Pickaxes,{Kind=item:GetAttribute("Kind"),Durability=item:GetAttribute("Durability"),Id=item.Name}) end
 for _,item in ipairs(player.Miners:GetChildren()) do table.insert(bag.Miners,{Build=item:GetAttribute("Build"),PaidParts=Rules.Payments(item,true),HeadDurability=item:GetAttribute("HeadDurability"),Id=item.Name}) end
 return bag
end
function Chests.Empty(bag) return next(bag.Ores)==nil and #bag.Pickaxes==0 and #bag.Miners==0 and (bag.SpiderLegs or 0)==0 and (bag.Torches or 0)==0 and (bag.SpannerUses or 0)==0 and (bag.EnergyDrinks or 0)==0 and (bag.Bread or 0)==0 and (bag.Cake or 0)==0 and (bag.TeleportCrystals or 0)==0 and (bag.Snowballs or 0)==0 and (bag.HotChocolates or 0)==0 and (bag.EnergyFudge or 0)==0 end
-- Public loot descriptions contain quantities and appearance, never persistent item IDs.
function Chests.Describe(bag)
 local rows={}
 if (bag.SpiderLegs or 0)>0 then table.insert(rows,{Name="Spider legs",Icon="SpiderLeg",Count=bag.SpiderLegs}) end
 for _,kind in Config.CarriedPickaxeOrder do
  local total=0;local d=Config.Pickaxes[kind]
  for _,record in bag.Pickaxes do if record.Kind==kind then total+=record.Durability end end
  if total>0 then table.insert(rows,{Name=d.Name.." pickaxe",Icon="Pickaxe",Type=kind,Count=math.ceil(total/d.Durability)}) end
 end
 for _,record in bag.Miners do local build=Rules.Build(record.Build)
  if build then table.insert(rows,{Name="Mining machine • "..Config.Heads[build.Head].Name,Icon="Miner",Build=record.Build,Count=1}) end
 end
 if (bag.SpannerUses or 0)>0 then table.insert(rows,{Name="Wrench • "..bag.SpannerUses.." repair uses",Icon="Spanner",Count=math.ceil(bag.SpannerUses/Config.Spanner.Uses)}) end
 for _,entry in {{"Torches","Torch","Torch"},{"TeleportCrystals","Village teleport orb","TeleportCrystal"},{"Bread","Bread","Bread"},{"EnergyDrinks","Energy drink","EnergyDrink"},{"Snowballs","Snowball","Snowball"},{"HotChocolates","Hot chocolate","HotChocolate"},{"EnergyFudge","Energy Fudge","EnergyFudge"}} do
  if (bag[entry[1]] or 0)>0 then table.insert(rows,{Name=entry[2],Icon=entry[3],Count=bag[entry[1]]}) end
 end
 if (bag.Cake or 0)>0 then
  local one,two=Rules.CakeWear(bag.Cake,bag.CakeOneUse,bag.CakeTwoUses)
  table.insert(rows,{Name="Cake",Icon="Cake",Count=bag.Cake,CakeOneUse=one,CakeTwoUses=two})
 end
 for _,ore in Config.InventoryOreOrder do if (bag.Ores[ore] or 0)>0 then table.insert(rows,{Name=ore,Icon="Ore",Type=ore,Count=bag.Ores[ore]}) end end
 return rows
end
function Chests.Transfer(player,bag)
 local received={Ores={},Pickaxes={},Miners={}}
 local free=math.max(0,Progression.Capacity(player)-Rules.BagUsed(player));local level=Progression.PlayerLevel(player);local count=0
 -- Tools first, then machines, then ore stacks; never overfill the bag.
 for i=#bag.Pickaxes,1,-1 do
  local record=bag.Pickaxes[i];local d=Config.Pickaxes[record.Kind]
  if d and level>=d.RequiredLevel and Rules.PickaxeSpace(player,record.Kind,record.Durability)<=free then
   Items.Pickaxe(player,record.Kind,record.Durability,not player.Pickaxes:FindFirstChild(record.Id) and record.Id or nil)
   table.insert(received.Pickaxes,record);table.remove(bag.Pickaxes,i);free=math.max(0,Progression.Capacity(player)-Rules.BagUsed(player));count+=1
  end
 end
 for i=#bag.Miners,1,-1 do
  local record=bag.Miners[i]
  if free>0 and Rules.Build(record.Build) and level>=Progression.BuildRequiredLevel(record.Build) then
   Items.Miner(player,record.Build,not player.Miners:FindFirstChild(record.Id) and record.Id or nil,record.HeadDurability,record.PaidParts)
   table.insert(received.Miners,record);table.remove(bag.Miners,i);free-=1;count+=1
  end
 end
 local ownUses=player:GetAttribute("SpannerUses") or 0
 local room=free*Config.Spanner.Uses+(math.ceil(ownUses/Config.Spanner.Uses)*Config.Spanner.Uses-ownUses)
 local moved=math.min(bag.SpannerUses or 0,room)
 if moved>0 and level>=Config.Spanner.RequiredLevel then
  player:SetAttribute("SpannerUses",ownUses+moved);bag.SpannerUses-=moved;received.SpannerUses=moved;count+=math.ceil(moved/Config.Spanner.Uses)
  free=math.max(0,Progression.Capacity(player)-Rules.BagUsed(player))
 end
 local crystals=math.min(bag.TeleportCrystals or 0,free);received.TeleportCrystals=crystals
 if crystals>0 then
  local one,two=Rules.OrbWear(bag.TeleportCrystals,bag.TeleportOrbOneCharge,bag.TeleportOrbTwoCharges)
  local movedOne=math.min(one,crystals);local movedTwo=math.min(two,crystals-movedOne)
  local own=player:GetAttribute("TeleportCrystals") or 0
  local ownOne,ownTwo=Rules.OrbWear(own,player:GetAttribute("TeleportOrbOneCharge"),player:GetAttribute("TeleportOrbTwoCharges"))
  player:SetAttribute("TeleportCrystals",own+crystals)
  player:SetAttribute("TeleportOrbOneCharge",ownOne+movedOne);player:SetAttribute("TeleportOrbTwoCharges",ownTwo+movedTwo)
  bag.TeleportCrystals-=crystals;bag.TeleportOrbOneCharge=one-movedOne;bag.TeleportOrbTwoCharges=two-movedTwo
  free-=crystals;count+=crystals
 end
 local torches=math.min(bag.Torches or 0,free);received.Torches=torches
 if torches>0 then
  local _,wear=Rules.TorchStock(bag.Torches,bag.TorchWear)
  local own,ownWear=Rules.TorchRead(player)
  for _=1,math.min(torches,#wear) do table.insert(ownWear,table.remove(wear,1)) end
  Rules.TorchWrite(player,own+torches,ownWear)
  local encoded={};for _,n in wear do table.insert(encoded,tostring(n)) end
  bag.TorchWear=table.concat(encoded,",");bag.Torches-=torches;free-=torches;count+=torches
 end
 local bread=math.min(bag.Bread or 0,free);received.Bread=bread
 if bread>0 then player:SetAttribute("Bread",(player:GetAttribute("Bread") or 0)+bread);bag.Bread-=bread;free-=bread;count+=bread end
 if Config.Features.EnergyFudge then
  local fudge=math.min(bag.EnergyFudge or 0,free);received.EnergyFudge=fudge
  if fudge>0 then
   player:SetAttribute("EnergyFudge",(player:GetAttribute("EnergyFudge") or 0)+fudge)
   bag.EnergyFudge-=fudge;free-=fudge;count+=fudge
  end
 end
 local snowballs=math.min(bag.Snowballs or 0,free);received.Snowballs=snowballs
 if snowballs>0 then player:SetAttribute("Snowballs",(player:GetAttribute("Snowballs") or 0)+snowballs);bag.Snowballs-=snowballs;free-=snowballs;count+=snowballs end
 local cocoa=math.min(bag.HotChocolates or 0,free);received.HotChocolates=cocoa
 if cocoa>0 then
  local partial=math.min(cocoa,bag.CocoaOneSip or 0)
  player:SetAttribute("HotChocolates",(player:GetAttribute("HotChocolates") or 0)+cocoa)
  player:SetAttribute("CocoaOneSip",(player:GetAttribute("CocoaOneSip") or 0)+partial)
  bag.HotChocolates-=cocoa;bag.CocoaOneSip=(bag.CocoaOneSip or 0)-partial
  free-=cocoa;count+=cocoa
 end
 local drinks=math.min(bag.EnergyDrinks or 0,free);received.EnergyDrinks=drinks
 if drinks>0 then
  local dw=bag.DrinkWear or {};local wear=Rules.DrinkWear(bag.EnergyDrinks,dw[1],dw[2],dw[3]);local own=Rules.DrinkRead(player);local left=drinks
  for i,n in wear do local moved=math.min(n,left);wear[i]-=moved;own[i]+=moved;left-=moved end
  bag.DrinkWear=wear;Rules.DrinkWrite(player,own)
  player:SetAttribute("EnergyDrinks",(player:GetAttribute("EnergyDrinks") or 0)+drinks)
  bag.EnergyDrinks-=drinks;free-=drinks;count+=drinks
 end
 local cakes=Config.Features.Cake and math.min(bag.Cake or 0,free) or 0;received.Cake=cakes
 if cakes>0 then
  local one,two=Rules.CakeWear(bag.Cake,bag.CakeOneUse,bag.CakeTwoUses)
  local movedOne=math.min(one,cakes);local movedTwo=math.min(two,cakes-movedOne)
  player:SetAttribute("Cake",(player:GetAttribute("Cake") or 0)+cakes)
  player:SetAttribute("CakeOneUse",(player:GetAttribute("CakeOneUse") or 0)+movedOne)
  player:SetAttribute("CakeTwoUses",(player:GetAttribute("CakeTwoUses") or 0)+movedTwo)
  bag.Cake-=cakes;bag.CakeOneUse=one-movedOne;bag.CakeTwoUses=two-movedTwo
  received.CakeOneUse=movedOne;received.CakeTwoUses=movedTwo
  free-=cakes;count+=cakes
 end
 local legs=math.min(bag.SpiderLegs or 0,free);received.SpiderLegs=legs
 if legs>0 then player:SetAttribute("SpiderLegs",(player:GetAttribute("SpiderLegs") or 0)+legs);bag.SpiderLegs-=legs;free-=legs;count+=legs end
 for _,ore in ipairs(Config.InventoryOreOrder) do
  local n=bag.Ores[ore] or 0
  if n>0 and free>0 and level>=Config.Ores[ore].RequiredLevel then
   local moved=math.min(n,free);received.Ores[ore]=moved;player.Inventory[ore].Value+=moved;n-=moved;free-=moved;count+=moved
   bag.Ores[ore]=n>0 and n or nil
  end
 end
 return count,received
end
function Chests.Collect(player,chest)
 local bag=contents[chest]
 if not bag or not chest.Parent or not player:GetAttribute("ProfileReady") or not Mining.Near(player,chest,4) then return 0 end
 -- Transfer has no yields: two overlapping players cannot receive the same item.
 local owner=chest:GetAttribute("OwnerDisplayName") or chest:GetAttribute("OwnerName") or "A miner"
 local count,received=Chests.Transfer(player,bag)
 if Chests.Empty(bag) then contents[chest]=nil;chest:Destroy() end
 if count>0 then
  Shop.Give(player)
  local remaining=0
  for _,entry in Chests.Describe(bag) do remaining+=entry.Count end
  game.ReplicatedStorage.Mining.Feedback:FireClient(player,"Collected "..count.." items from a lost bag.","ChestPickup",{Kind="LostBag",Owner=owner,Collected=Chests.Describe(received),RemainingCount=remaining,SpaceLimited=Rules.BagUsed(player)>=Progression.Capacity(player)})
 elseif Rules.BagUsed(player)>=Progression.Capacity(player) then
  local notices=fullNotices[chest]
  if not notices then notices=setmetatable({},{__mode="k"});fullNotices[chest]=notices end
  if os.clock()-(notices[player] or -math.huge)>=3 then
   notices[player]=os.clock()
   game.ReplicatedStorage.Mining.Feedback:FireClient(player,"Your bag is full. Make room to collect this chest.")
  end
 end
 return count
end
function Chests.Drop(player,position)
 local bag=Chests.Capture(player)
 if Chests.Empty(bag) then return end
 local chest=Instance.new("Part");chest.Name="LostBagChest";chest.Size=Vector3.new(2.8,1.7,2);chest.Anchored=true;chest.CanCollide=false;chest.Material=Enum.Material.WoodPlanks;chest.Color=Color3.fromRGB(119,77,39)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances=player.Character and {player.Character} or {};params.RespectCanCollide=true
 local ground=workspace:Raycast(position+Vector3.new(0,2,0),Vector3.new(0,-18,0),params)
 chest.Position=(ground and ground.Position or position)+Vector3.new(0,1,0)
 chest:SetAttribute("OwnerUserId",player.UserId);chest:SetAttribute("OwnerName",player.Name);chest:SetAttribute("OwnerDisplayName",player.DisplayName)
 for _,x in {-1,1} do
  local band=Instance.new("Part");band.Size=Vector3.new(.2,1.8,2.1);band.CFrame=chest.CFrame*CFrame.new(x,0,0);band.Color=Color3.fromRGB(191,151,66);band.Material=Enum.Material.Metal;band.Anchored=true;band.CanCollide=false;band.CanTouch=false;band.Parent=chest
 end
 local lid=Instance.new("Part");lid.Size=Vector3.new(2.9,.3,2.1);lid.CFrame=chest.CFrame*CFrame.new(0,.85,0);lid.Color=Color3.fromRGB(145,94,46);lid.Material=Enum.Material.WoodPlanks;lid.Anchored=true;lid.CanCollide=false;lid.CanTouch=false;lid.Parent=chest
 local board=Instance.new("BillboardGui");board.Size=UDim2.fromOffset(220,60);board.StudsOffset=Vector3.new(0,2,0);board.MaxDistance=45;board.Parent=chest
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.TextColor3=Color3.fromRGB(255,225,155);label.TextStrokeTransparency=.25;label.Font=Enum.Font.GothamBold;label.TextSize=17;label.TextWrapped=true;label.Text=player.DisplayName.."'s lost bag\nWalk over to collect";label.Parent=board
 contents[chest]=bag
 -- Publish only after removing the old bag; there is no duplication window.
 Items.LoseCarried(player)
 local drops=workspace:FindFirstChild("DroppedItems")
 if not drops then drops=Instance.new("Folder");drops.Name="DroppedItems";drops.Parent=workspace end
 chest.Parent=drops;game:GetService("CollectionService"):AddTag(chest,"DroppedItem")
 chest.Destroying:Connect(function() contents[chest]=nil;fullNotices[chest]=nil end)
 return chest
end
function Chests.Start()
 local elapsed=0
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.15 then return end;elapsed=0
  for chest in pairs(contents) do
   if chest.Parent then
    for _,player in ipairs(game.Players:GetPlayers()) do
     local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
     if root then local p=chest.CFrame:PointToObjectSpace(root.Position)
      if math.abs(p.X)<=2.1 and math.abs(p.Z)<=1.7 and math.abs(p.Y)<=4 then Chests.Collect(player,chest);if not contents[chest] then break end end
     end
    end
   end
  end
 end)
end
return Chests
