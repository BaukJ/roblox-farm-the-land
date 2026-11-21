-- Shared descriptions and level requirements. No client authority over transfers.
local Config=require(script.Parent.Config)
local Rules=require(script.Parent.Rules)
local Progression=require(script.Parent.Progression)
local Bin={Lifetime=1800,MaxEntries=1000}
local supplies={
 Bread={Name='Bread',Icon='Bread',Level=Config.Bread.RequiredLevel},
 HotChocolates={Name="Hot chocolate",Icon="HotChocolate",Level=1},
 Snowballs={Name='Snowball',Icon='Snowball',Level=1},
 EnergyDrinks={Name='Energy drink',Icon='EnergyDrink',Level=1},
 Torches={Name='Torch',Icon='Torch',Level=1},
 TeleportCrystals={Name='Village teleport orb',Icon='TeleportCrystal',Level=1},
 SpiderLegs={Name='Spider leg',Icon='SpiderLeg',Level=1},
 SpannerUses={Name='Wrench',Icon='Spanner',Level=Config.Spanner.RequiredLevel},
}
function Bin.Describe(record)
 local d=supplies[record.Kind]
 if d then return {Name=d.Name,Icon=d.Icon,Level=d.Level} end
 if record.Kind=='Pickaxe' then
  d=Config.Pickaxes[record.Type]
  if d then return {Name=d.Name..' pickaxe',Icon='Pickaxe',Level=d.RequiredLevel,Spec=record.Type,Color=d.Color} end
 elseif record.Kind=='Miner' then
  local build=Rules.Build(record.Build)
  if build then return {Name='Miner • '..Config.Heads[build.Head].Name,Icon='Miner',Level=Progression.BuildRequiredLevel(record.Build),Spec=build} end
 end
end
function Bin.StackKey(record)
 return table.concat({
  record.Bin, string.format('%.17g',record.ExpiresAt), record.Kind,
  record.Type or record.Build or '',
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
 for _,key in {'Bread','EnergyDrinks','Torches','TeleportCrystals','SpiderLegs','SpannerUses','Snowballs','HotChocolates'} do
  local count=player:GetAttribute(key) or 0
  if key=='Torches' then count=Rules.TorchRead(player) elseif key=='SpannerUses' then count=math.ceil(count/Config.Spanner.Uses) end
  if count>0 then table.insert(rows,{Key=key,Kind=key,Count=count}) end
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
 return rows
end
function Bin.Condition(record)
 if record.Kind=='HotChocolates' then return (record.Charges or 2)..'/2 sips' end
 if record.Kind=='EnergyDrinks' then return (record.Charges or 4)..'/4 uses' end
 if record.Kind=='Pickaxe' then return math.floor(record.Durability/Config.Pickaxes[record.Type].Durability*100)..'% condition'
 elseif record.Kind=='Miner' then local b=Rules.Build(record.Build);return math.floor(record.HeadDurability/Config.Heads[b.Head].Durability*100)..'% drill condition'
 elseif record.Kind=='SpannerUses' then return record.Uses..' repair uses'
 elseif record.Kind=='Torches' then return math.ceil(record.Seconds)..'s remaining'
 elseif record.Kind=='TeleportCrystals' then return record.Charges..'/3 charges' end
 return ''
end
return Bin
