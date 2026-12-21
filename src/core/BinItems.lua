-- Shared descriptions and level requirements. No client authority over transfers.
local Config=require(script.Parent.Config)
local Rules=require(script.Parent.Rules)
local Progression=require(script.Parent.Progression)
local FarmCatalog=Config.Features.Crops and require(script.Parent.FarmCatalog)
local Bin={Lifetime=1800}
local supplies={
 Bread={Name='Bread',Icon='Bread',Level=Config.Bread.RequiredLevel},
 Cake={Name='Cake',Icon='Cake',Level=1},
 HotChocolates={Name="Hot chocolate",Icon="HotChocolate",Level=1},
 Snowballs={Name='Snowball',Icon='Snowball',Level=1},
 EnergyDrinks={Name='Energy drink',Icon='EnergyDrink',Level=1},
 Torches={Name='Torch',Icon='Torch',Level=1},
 TeleportCrystals={Name='Village teleport orb',Icon='TeleportCrystal',Level=1},
 SpiderLegs={Name='Spider leg',Icon='SpiderLeg',Level=1},
 SpannerUses={Name='Wrench',Icon='Spanner',Level=Config.Spanner.RequiredLevel},
 SuperBoosts={Name='Super-boost',Icon='SuperBoost',Level=1},
}
if Config.Features.EnergyFudge then supplies.EnergyFudge={Name="Energy Fudge",Icon="EnergyFudge",Level=1} end
function Bin.Describe(record,player)
 local d=supplies[record.Kind]
 if d then return {Name=d.Name,Icon=d.Icon,Level=Config.Features.Crops and 0 or d.Level} end
 if Config.Features.Crops and record.Kind=='FarmCrop' then
  local crop=FarmCatalog.Crops[record.CropId]
  local kind=record.CropKind
  if crop and (kind=='Seed' or kind=='Produce') then
   local price=crop.Price>0 and FarmCatalog.BuyPrice(crop,player and player:GetAttribute(FarmCatalog.BuyStallAttribute) or 0) or nil
   return {Name=kind=='Seed' and crop.Name or crop.Produce,Icon=kind=='Seed' and 'FarmSeed' or 'FarmProduce',Color=Color3.fromHex(crop.Color),Level=0,Spec=crop.Category=='Grains' and not crop.Candy and crop.Category or crop.Id,RebirthPrice=price}
  end
 elseif Config.Features.Crops and record.Kind=='FarmCan' then
  d=Config.FarmWateringCans[record.Type]
  if d then return {Name=d.Name,Icon='WateringCan',Level=0} end
 elseif Config.Features.Crops and record.Kind=='FarmClearingTool' then
  d=Config.FarmClearingTools[record.Type]
  if d then return {Name=d.Name,Icon=d.Icon,Level=0,Spec=d.Kind} end
 end
 if record.Kind=='Pickaxe' then
  d=Config.Pickaxes[record.Type]
  if d then return {Name=d.Name..' pickaxe',Icon='Pickaxe',Level=Config.Features.Crops and 0 or d.RequiredLevel,Spec=record.Type,Color=d.Color} end
 elseif record.Kind=='Miner' then
  local build=Rules.Build(record.Build)
  if build then return {Name='Miner • '..Config.Heads[build.Head].Name,Icon='Miner',Level=Config.Features.Crops and 0 or Progression.BuildRequiredLevel(record.Build),Spec=build} end
 end
end
function Bin.StackKey(record)
 return table.concat({
  record.Bin, string.format('%.17g',record.ExpiresAt), record.Kind,
  record.Type or record.Build or record.CropId or '',
  record.CropKind or '',
  string.format('%.17g',record.Durability or record.HeadDurability or record.Seconds or record.Charges or record.Uses or 0),
 },'|')
end
function Bin.Stacks(rows)
 table.sort(rows,function(a,b)
  return a.ExpiresAt<b.ExpiresAt or a.ExpiresAt==b.ExpiresAt and tonumber(a.Key)<tonumber(b.Key)
 end)
 local stacks,byKey={},{}
 for _,row in rows do
  local key=Bin.StackKey(row)
  local stack=byKey[key]
  if stack then
   stack.Count+=1
  else
   stack=table.clone(row);stack.Count=1
   byKey[key]=stack;table.insert(stacks,stack)
  end
 end
 return stacks
end
function Bin.Bag(player)
 local rows={}
 if Config.Features.EnergyFudge then
  local count=player:GetAttribute("EnergyFudge") or 0
  if count>0 then table.insert(rows,{Key="EnergyFudge",Kind="EnergyFudge",Count=count}) end
 end
 for _,key in {'Bread','EnergyDrinks','Torches','TeleportCrystals','SpiderLegs','SpannerUses','Snowballs','HotChocolates'} do
  local count=player:GetAttribute(key) or 0
  if key=='Torches' then count=Rules.TorchRead(player) elseif key=='SpannerUses' then count=math.ceil(count/Config.Spanner.Uses) end
  if count>0 then table.insert(rows,{Key=key,Kind=key,Count=count}) end
 end
 if Config.Features.Cake then
  local total=player:GetAttribute('Cake') or 0
  local one,two=Rules.CakeWear(total,player:GetAttribute('CakeOneUse'),player:GetAttribute('CakeTwoUses'))
  local full=total-one-two
  for _,stack in {{1,one},{2,two},{3,full}} do
   local charges,count=stack[1],stack[2]
   if count>0 then table.insert(rows,{Key='Cake:'..charges,Kind='Cake',Charges=charges,Count=count}) end
  end
 end
 for _,kind in Config.CarriedPickaxeOrder do
  local stack=Rules.PickaxeStack(player,kind)
  if stack.Count>0 then table.insert(rows,{Key='Pickaxe:'..kind,Kind='Pickaxe',Type=kind,Count=stack.Count}) end
 end
 for _,item in player.Miners:GetChildren() do
  if not item:GetAttribute('Building') and Rules.Build(item:GetAttribute('Build')) then
   table.insert(rows,{Key='Miner:'..item.Name,Kind='Miner',Build=item:GetAttribute('Build'),Count=1})
  end
 end
 if Config.Features.Crops then
  local farmBag=player:FindFirstChild('FarmBag')
  if farmBag then
   for _,category in FarmCatalog.Categories do
    for _,crop in FarmCatalog.Order[category] do
     for _,kind in {'Seed','Produce'} do
      local stock=farmBag:FindFirstChild(kind..':'..crop.Id)
      if stock and stock.Value>0 then
       table.insert(rows,{Key='FarmCrop:'..kind..':'..crop.Id,Kind='FarmCrop',CropKind=kind,CropId=crop.Id,Type=kind..':'..crop.Id,Count=stock.Value})
      end
     end
    end
   end
  end
  for _,key in Config.FarmWateringBagOrder do
   local can=Config.FarmWateringCans[key]
   local uses=player:GetAttribute(key) or 0
   if can and uses>0 then table.insert(rows,{Key='FarmCan:'..key,Kind='FarmCan',Type=key,Uses=math.min(can.Uses,uses),Count=math.ceil(uses/can.Uses)}) end
  end
  local boosts=player:GetAttribute('SuperBoosts') or 0
  if boosts>0 then table.insert(rows,{Key='SuperBoosts',Kind='SuperBoosts',Count=boosts}) end
 end
  for _,key in Config.FarmClearingToolOrder do
   local tool=Config.FarmClearingTools[key]
   local uses=player:GetAttribute(key) or 0
   if tool and uses>0 then table.insert(rows,{Key=key,Kind='FarmClearingTool',Type=key,Uses=math.min(tool.Uses,uses),Count=math.ceil(uses/tool.Uses)}) end
  end
 return rows
end
function Bin.Condition(record)
 if record.Kind=='HotChocolates' then return (record.Charges or 2)..'/2 sips' end
 if record.Kind=='EnergyDrinks' then return (record.Charges or 4)..'/4 uses' end
 if record.Kind=='Cake' then return (record.Charges or 3)..'/3 uses' end
 if record.Kind=='Pickaxe' then return math.floor(record.Durability/Config.Pickaxes[record.Type].Durability*100)..'% condition'
 elseif record.Kind=='Miner' then local b=Rules.Build(record.Build);return math.floor(record.HeadDurability/Config.Heads[b.Head].Durability*100)..'% drill condition'
 elseif record.Kind=='SpannerUses' then return record.Uses..' repair uses'
 elseif record.Kind=='Torches' then return math.ceil(record.Seconds)..'s remaining'
 elseif record.Kind=='TeleportCrystals' then return record.Charges..'/3 charges' end
 if record.Kind=='FarmCan' then local can=Config.FarmWateringCans[record.Type];return can and (record.Uses..'/'..can.Uses..' uses') or '' end
 if record.Kind=='FarmClearingTool' then local tool=Config.FarmClearingTools[record.Type];return tool and (record.Uses..'/'..tool.Uses..' uses') or '' end
 return ''
end
return Bin
