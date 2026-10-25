for _,id in {"Run","Endurance","Recovery","BagCapacity","WarehouseCapacity"} do
 assert(Config.Upgrades[id].MaxLevel==10)
 local last=0
 for level=0,9 do
  attrs[id]=level
  local quote=Progression.UpgradeQuote(p,id)
  assert(quote.Cash>last and (level==0 or quote.Cash>last*3),"Prices must grow exponentially")
  if level==9 then assert(quote.Ores.Diamond and quote.Cash>Config.Upgrades[id].Price*10000,"Final level must require endgame ore and cash") end
  last=quote.Cash
 end
end
assert(Config.Upgrades.MiningSpeed.Hidden)
for _,id in Config.UpgradeOrder do assert(id~="MiningSpeed") end
assert(Config.Pickaxes.Wooden.Price==5)
print("PASS exponential upgrade prices, Diamond-gated level ten, hidden mining speed and paid wooden pickaxe")

assert(Config.MaxPlayerLevel==100 and Progression.XPForLevel(2)==50)
assert(Progression.UpgradeLevel("Run",1)==2 and Progression.UpgradeLevel("Endurance",1)==10 and Progression.UpgradeLevel("Recovery",1)==20)
for toolIndex,id in Config.PickaxeOrder do
 local d=Config.Pickaxes[id];local investment=d.Price
 for ore,n in d.Costs do investment+=Config.Ores[ore].Value*n end
 local best=0
 for _,ore in Config.OreOrder do
  local o=Config.Ores[ore]
  if o.Strength<=d.Strength then local revenue=math.floor(d.Durability/o.Strength)*math.floor(d.Strength/o.Strength)*o.Value;assert(revenue>=investment,"Weaker ore loses investment: "..id.." / "..ore);best=math.max(best,revenue) end
 end
 assert(best>=investment*4,"Unprofitable pickaxe "..id)
 local intended=Config.Ores[Config.OreOrder[math.min(toolIndex,#Config.OreOrder)]]
 local value=math.floor(d.Durability/intended.Strength)*math.floor(d.Strength/intended.Strength)*intended.Value
 assert(value>=investment*4,"Intended ore return below 4x: "..id)
end
for level=2,100 do assert(Progression.XPForLevel(level)>Progression.XPForLevel(level-1)) end
assert(table.find(Progression.Unlocks(10),"Miners workshop and placement"))
print("PASS 100-level pacing, milestone unlocks, and every pickaxe earns at least four times its full cost")

local starterRunXP=(Config.Capacity-1)*Config.Ores.Clay.Strength
assert(Progression.XPForLevel(2)<=starterRunXP,"First level-up fits in the first starter run")
assert(Config.Upgrades.ContinuousMining.RequiredLevel==2)
local tripValue=(Config.Capacity-1)*Config.Ores.Clay.Value
assert(Config.Upgrades.ContinuousMining.Price>tripValue and Config.Upgrades.ContinuousMining.Price<=tripValue*1.1)
assert(Config.MinersLevel==10)
for index,id in Config.HeadOrder do
 assert(Config.Heads[id].RequiredLevel==(index==1 and 10 or Config.Pickaxes[Config.PickaxeOrder[index]].RequiredLevel+10),"Automation must trail manual tools by ten levels")
end
for _,id in Config.HeadOrder do
 local h=Config.Heads[id];local repairCount=0
 for _,n in h.Costs do repairCount+=math.ceil(n/2) end
 local ore=Config.OreOrder[math.min(h.Strength-1,#Config.OreOrder)]
 local output=math.floor(h.Durability/Config.Ores[ore].Strength)*math.floor(h.Strength/Config.Ores[ore].Strength)
 assert(output>=20*repairCount,"Head repair-output ratio below 20: "..id)
end
print("PASS documented progression invariants: 50-XP first level, one-trip continuous mining, delayed automation and 20x repair-ore head output")

for _,category in {Config.HeadOrder,Config.EngineOrder,Config.BasketOrder} do for _,id in category do local d=Config.Heads[id] or Config.Engines[id] or Config.Baskets[id];assert(table.find(Progression.Unlocks(d.RequiredLevel),"Mining machine - "..d.Name),"Machine unlock prefix") end end
