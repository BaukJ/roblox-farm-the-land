for _,id in {"Run","Endurance","Recovery","MiningSpeed","BagCapacity","WarehouseCapacity"} do
 local maximum=({Run=30,Endurance=45,Recovery=20,MiningSpeed=70,BagCapacity=10,WarehouseCapacity=20})[id]
 assert(Config.Upgrades[id].MaxLevel==maximum)
 local last=0
 for level=0,maximum-1 do
  attrs[id]=level
  local quote=Progression.UpgradeQuote(p,id)
  local growthFloor=({MiningSpeed=1.2,Endurance=1.3})[id] or 1.5
  assert(quote.Cash>last and (level==0 or quote.Cash>last*growthFloor),"Prices must grow exponentially")
  if level==maximum-1 then assert(quote.Ores.Diamond and quote.Cash>Config.Upgrades[id].Price*10000,"Final rank must require endgame ore and cash")
  elseif id~="WarehouseCapacity" then assert(not next(quote.Ores),"Personal upgrades require Diamond only at their final rank") end
  if level>0 then assert(Progression.UpgradeLevel(id,level+1)>Progression.UpgradeLevel(id,level),"Upgrade unlock ranks must increase") end
  for ore in quote.Ores do assert(Config.Ores[ore].RequiredLevel<=quote.RequiredLevel,"Upgrade ore locked: "..id) end
  last=quote.Cash
 end
end
assert(not Config.Upgrades.MiningSpeed.Hidden and Config.PersonalUpgrades.MiningSpeed and table.find(Config.UpgradeOrder,"MiningSpeed"))
attrs.MiningSpeed=0
assert(Progression.Duration(p)==1 and Progression.Duration(p,"Copper")==1.1 and Progression.Duration(p,"Iron")==1.2)
local previous=0
for _,id in Config.PickaxeOrder do
 local seconds=Config.Pickaxes[id].MiningDuration
 assert(seconds>previous and Progression.Duration(p,id)==seconds,"Base swing times increase with each pickaxe")
 previous=seconds
end
assert(previous==60 and Progression.Duration(p,"Snow")==Progression.Duration(p,"Iron"))
attrs.EquippedPickaxe="Iron"
assert(Progression.Duration(p)==Progression.Duration(p,"Iron"),"Default duration follows the equipped pickaxe")
attrs.EquippedPickaxe=nil
for rank=1,Config.Upgrades.MiningSpeed.MaxLevel do
 attrs.MiningSpeed=rank
 local ends={50,150,350,750,1550,3150,6350}
 local band=math.ceil(rank/10)
 local bonus=(ends[band-1] or 0)+(rank-(band-1)*10)*({5,10,20,40,80,160,320})[band]
 assert(Progression.MiningSpeedBonus(rank)==bonus,"Each rank uses its band increment")
 for _,id in Config.CarriedPickaxeOrder do
  local expected=math.max(.2,Config.Pickaxes[id].MiningDuration/(1+bonus/100))
  assert(math.abs(Progression.Duration(p,id)-expected)<1e-9,"Temple rank adjusts each pickaxe with a 0.2-second floor")
 end
 assert(table.find(Progression.Unlocks(Progression.UpgradeLevel("MiningSpeed",rank)),"Mining speed rank "..rank))
end
attrs.MiningSpeed=100
assert(Progression.MiningSpeedBonus(100)==6350 and Progression.Duration(p,"Wooden")==.2)
assert(math.abs(Progression.Duration(p,"Industrialdiamond")-60/64.5)<1e-9)
attrs.MiningSpeed=0
assert(Config.Pickaxes.Wooden.Price==5)
assert(Progression.UpgradeLevel("Run",30)==198 and Progression.UpgradeLevel("Endurance",45)==199 and Progression.UpgradeLevel("Recovery",20)==200)
for rank=0,45 do
 attrs.Endurance=rank
 assert(Progression.BaseEnergy(p)==100+20*rank,"Each Endurance rank must add 20 energy")
end
attrs.Endurance=44;assert(Progression.Price(p,"Endurance")==262144000,"Final endurance rank must be expensive")
for level=2,Config.MaxPlayerLevel do
 assert(#Progression.Unlocks(level)>0,"Empty level-up: "..level)
 assert(Progression.XPForLevel(level)>Progression.XPForLevel(level-1))
 assert(Progression.XPForLevel(level)<math.floor(100*(level-1)^1.7)-50,"Level should be easier than before")
end
for index,ore in Config.OreOrder do
 local level=Config.Ores[ore].RequiredLevel
 assert(table.find(Progression.Unlocks(level),ore.." ore"),"Missing ore unlock: "..ore)
 if index>1 then assert(level>Config.Pickaxes[Config.PickaxeOrder[index]].RequiredLevel,"Ore opens after the pickaxe") end
end
local ironUnlocks=Progression.Unlocks(8)
assert(ironUnlocks[1]=="Iron pickaxe" and not table.find(ironUnlocks,"Coal ore"))
assert(table.find(Progression.Unlocks(12),"Coal ore"))
print("PASS expanded temple ranks, exponential prices, final-rank Diamond gates, and an unlock at every player level")

assert(Config.MaxPlayerLevel==200 and Progression.XPForLevel(2)==32 and Progression.XPForLevel(3)==224)
assert(Progression.UpgradeLevel("Run",1)==3 and Progression.UpgradeLevel("Endurance",1)==6 and Progression.UpgradeLevel("Recovery",1)==20)
for toolIndex,id in Config.PickaxeOrder do
 local d=Config.Pickaxes[id];local investment=d.Price
 for ore,n in d.Costs do investment+=Config.Ores[ore].Value*n end
 local best=0
 for _,ore in Config.OreOrder do
  local o=Config.Ores[ore]
  if o.Strength<=d.Strength then local revenue=math.floor(d.Durability/o.WearCost)*Rules.Yield(d.Strength,ore)*o.Value;assert(revenue>=investment,"Weaker ore loses investment: "..id.." / "..ore);best=math.max(best,revenue) end
 end
 assert(best>=investment*4,"Unprofitable pickaxe "..id)
 local intended=Config.Ores[Config.OreOrder[math.min(toolIndex,#Config.OreOrder)]]
 local value=math.floor(d.Durability/intended.WearCost)*Rules.Yield(d.Strength,Config.OreOrder[math.min(toolIndex,#Config.OreOrder)])*intended.Value
 assert(value>=investment*4,"Intended ore return below 4x: "..id)
end
assert(table.find(Progression.Unlocks(10),"Miners workshop and placement"))
print("PASS 200-level pacing, milestone unlocks, and every pickaxe earns at least four times its full cost")

local starterRunXP=10+(Config.Capacity-1)*Config.Ores.Clay.XP
assert(Progression.XPForLevel(2)<=starterRunXP,"First level-up fits in the first starter run")
assert(Config.Upgrades.ContinuousMining.RequiredLevel==2)
local tripValue=(Config.Capacity-1)*Config.Ores.Clay.Value
assert(Config.Upgrades.ContinuousMining.Price>tripValue and Config.Upgrades.ContinuousMining.Price<=tripValue*1.1)
assert(Config.MinersLevel==10)
for index,id in Config.HeadOrder do
 assert(Config.Heads[id].RequiredLevel>=10 and Config.Heads[id].RequiredLevel<=Config.MaxPlayerLevel,"All heads must unlock within the level range")
end
for _,id in Config.HeadOrder do
 local h=Config.Heads[id];local repairCount=0
 for _,n in h.Costs do repairCount+=math.ceil(n/2) end
 local ore=Config.OreOrder[math.min(h.Tier,#Config.OreOrder)]
 local output=math.floor(h.Durability/Config.Ores[ore].WearCost)*Rules.Yield(h.Strength,ore)
 assert(output>=20*repairCount,"Head repair-output ratio below 20: "..id)
end
print("PASS first level, one-trip continuous mining, level-10 workshop and 20x repair-ore head output")

for _,category in {Config.HeadOrder,Config.EngineOrder,Config.BasketOrder} do for _,id in category do local d=Config.Heads[id] or Config.Engines[id] or Config.Baskets[id];assert(table.find(Progression.Unlocks(d.RequiredLevel),"Mining machine - "..d.Name),"Machine unlock prefix") end end

for rank=1,20 do
 attrs.WarehouseCapacity=rank-1
 local quote=Progression.UpgradeQuote(p,"WarehouseCapacity")
 if rank==20 then assert(quote.Ores.Diamond==128) else assert(quote.Ores[Config.OreOrder[rank]]==2*math.ceil(6*1.15^(rank-1))) end
 assert(quote.Cash==math.floor(300*1.75^(rank-1)+.5),"Warehouse coin prices unchanged")
end
assert(Config.Upgrades.AutoMine.RequiredLevel==14 and Config.Upgrades.AutoMine.MaxLevel==1)
assert(Config.Upgrades.AutoRun.RequiredLevel==30 and Config.PersonalUpgrades.AutoMine and Config.PersonalUpgrades.AutoRun)
print("PASS doubled warehouse materials at every rank and early temple automation unlocks")
