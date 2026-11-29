local Config = {
 FarmMode=true, FarmCoinScale=10,
 FarmWateringOrder={"WateringCanUses","LargeWateringCanUses"},
 -- Every can a player can carry, including ones sold outside the Items stall.
 FarmWateringBagOrder={"WateringCanUses","LargeWateringCanUses","ChristmasWateringCanUses"},
 FarmWateringCans={
  WateringCanUses={Name="Watering Can",Gems=100,Uses=20,Multiplier=2,Duration=60,Scale=.67,PreviewScale=.96,Body="3A9A8D",Trim="53BAA2",Water="8CD8F0",Aura="8CD8F0",GroundEffect="Damp",Form="Classic"},
  LargeWateringCanUses={Name="Large Watering Can",Gems=250,Uses=30,Multiplier=2.5,Duration=180,Scale=.99,PreviewScale=1.18,Body="376E98",Trim="59A8C5",Water="75CAF5",GroundEffect="Droplets",Aura="75CAF2",Form="Reservoir"},
  ChristmasWateringCanUses={Name="Christmas Watering Can",CandyCanes=5000,Uses=30,Multiplier=3,Duration=300,Scale=.9,PreviewScale=1.1,Body="F2F5F8",Trim="C9283A",Water={"FFFFFF","EEF6FF","DCEAF7"},GroundEffect="Snow",Snow=true},
 },
 -- Jingles the Elf's seasonal shop, paid in candy canes.
 SuperBoost={CandyCanes=200,Duration=120,SpeedMultiplier=2},
 JinglesRange=14,
 JinglesOffers={
  {Id="Seed:CandyCane",Price=1},{Id="Seed:CandyBush",Price=100},{Id="Seed:CandyForest",Price=10000},{Id="Seed:ChristmasGemTree",Price=100000},
  {Id="SuperBoosts",Price=200},{Id="ChristmasWateringCanUses",Price=5000},
 },
 FarmCandyGemOffers={
  {Id="CandyCanes1K",Amount=1000,GemPrice=10,Name="Candy cane bundle"},
  {Id="CandyCanes10K",Amount=10000,GemPrice=100,Name="Candy cane crate"},
  {Id="CandyCanes100K",Amount=100000,GemPrice=1000,Name="Candy cane chest"},
 },
 WorldName="MiningValley",
 CoinFloor="Village square", CoinScatter={X=35,Z=32},
 OrbFloor="Meadow", OrbHome="CampSpawn",
 BinNames={"BinLeft","BinRight"},
 ProfileDataStore="FarmTheLand_v1", StudioProfileDataStore="FarmTheLand_Studio_v1", WealthDataStore="FarmTheLand_WealthCents_v1",
 AdminUserIds={[5868545923]=true,[11881557245]=true}, -- BaukMaster, BaukMasterTest; authorize by permanent ID, never display name.
 MapBounds={MinX=-470,MaxX=550,MinZ=-720,MaxZ=310,MinY=-230},
 PassageIds={"Pass1","Pass2","Pass3","Pass4","Road1","Road2","Road3","Road4","Road5","Road6","Road7","Road8","Road9","Road10","Link1","Link2","Link3","Link4","Link1Exit","Link2Exit","Link3Exit","Link4Exit","QuarryLink","QuarryLinkExit","WarehouseLink","WarehouseLinkExit"},
 Energy={Max=100,Drain=1.25,Regen=0.1,BenchRegenMultiplier=10,RegenDelay=1,WalkSpeed=16,RunSpeed=24},
 MaxPlayerLevel=200, MinersLevel=10, PassageHits=5,
 Bread={Price=20,RequiredLevel=3,Duration=60,RecoveryMultiplier=2},
 MinerSlots={Clay=2,Copper=1,Coal=1},
 Capacity=30, WarehouseCapacity=100, MinMiningDuration=0.2, MiningRange=13, ShopRange=7, SpotRange=8,
 -- Legacy stage pass IDs remain verifiable; new sales use CommerceConfig.Passes.SecondPouch.
 SecondBagPassIds={0,0,0,0,0,0,0,0,0,0,0},
 OreOrder={}, Ores={}, PickaxeOrder={}, Pickaxes={},
 PersonalUpgrades={ContinuousMining=true,MiningSpeed=true,AutoMine=true,AutoRun=true,Run=true,Endurance=true,Recovery=true},
 UpgradeOrder={"ContinuousMining","MiningSpeed","AutoMine","AutoRun","Run","Endurance","Recovery","BagCapacity","WarehouseCapacity"},
 Upgrades={
  ContinuousMining={Name="Continuous mining",Description="Keep mining by holding the Mine button.",MaxLevel=1,Price=60,RequiredLevel=2},
  AutoMine={Name="Auto-mine",Description="Mine nearby deposits automatically. Enable in settings.",MaxLevel=1,Price=2500,RequiredLevel=14},
  AutoRun={Name="Auto-run",Description="Always run without holding a button. Enable in settings.",MaxLevel=1,Price=500,RequiredLevel=30,Requires="Run"},
  MiningSpeed={Name="Mining speed",MaxLevel=70,BonusBands={5,10,20,40,80,160,320},
   Price=150,RequiredLevel=5,PriceGrowth=(252000000/150)^(1/69),ProgressionCosts=true,
   UnlockLevels={5,8,10,12,15,18,20,22,25,28,30,31,35,38,40,41,44,48,50,51,55,58,60,61,
    65,68,71,74,78,80,81,84,88,91,94,98,100,101,105,107,111,114,117,120,121,124,129,131,
    134,137,140,141,144,147,150,154,157,160,164,167,170,174,177,180,183,187,190,193,197,200}},
  Run={Name="Run",Description="Increase running speed.",MaxLevel=30,Price=100,RequiredLevel=3,PriceGrowth=1.6,ProgressionCosts=true,
   UnlockLevels={3,7,16,22,29,35,42,48,55,61,68,74,81,87,94,100,107,113,120,126,133,139,145,152,159,165,172,178,185,198}},
  Endurance={Name="Endurance",Description="Mine and run for longer before resting.",MaxLevel=45,EnergyPerRank=20,Price=500,RequiredLevel=6,PriceGrowth=2^(19/44),ProgressionCosts=true,
   UnlockLevels={6,9,11,19,23,28,32,37,41,45,50,54,59,64,69,72,77,82,85,89,95,99,104,108,112,117,121,125,130,134,138,142,147,151,155,160,164,168,172,177,181,186,190,193,199}},
  Recovery={Name="Recovery",Description="Recover energy faster.",MaxLevel=20,Price=1000,RequiredLevel=20,PriceGrowth=1.75,ProgressionCosts=true,
   UnlockLevels={20,30,40,49,58,67,75,84,92,101,110,118,127,135,144,154,162,171,182,200}},
  BagCapacity={Name="Bigger bag",Description="Carry more in your bag.",MaxLevel=10,Price=150,RequiredLevel=5,PriceGrowth=3.25,ProgressionCosts=true,UnlockLevels={5,26,47,70,91,111,131,149,170,196}},
  WarehouseCapacity={Name="Warehouse space",Description="Add a storage box and 100 ore spaces.",MaxLevel=20,Price=300,RequiredLevel=6,PriceGrowth=1.75,ProgressionCosts=true,UnlockLevels={6,13,21,31,39,51,57,62,71,78,90,97,106,119,128,137,148,158,169,195}},
 },
 Heads={}, HeadOrder={}, Engines={}, EngineOrder={}, Baskets={}, BasketOrder={},
 Spanner={Price=1500,Costs={Clay=16,Copper=12},Uses=10,RequiredLevel=10},
 Frames={F1={Name="Crawler frame",Price=500,Costs={Clay=16,Copper=12},RequiredLevel=10,Heads=1,Description="A sturdy frame with one drill."},
 F2={Name="Double frame",Price=0,Costs={},RequiredLevel=10,Heads=2,Description="Two matching drills mine twice as fast. Requires twice the head ores to build and repair."}}, FrameOrder={"F1","F2"},
 WorkshopSpots={WorkshopRepair_1={RepairOnly=true},WorkshopRepair_2={RepairOnly=true},MudTest_1={OreType="Mud"}},
 RoomOres={{"Clay","Copper","Coal"},{"Limestone","Bauxite"},{"Sphalerite","Galena"},{"Malachite","Chalcopyrite"},{"Hematite","Magnetite"},{"Pyrite","Chromite"},{"Cassiterite","Quartz"},{"Wolframite","Scheelite"},{"Beryl","Topaz"},{"Corundum","Diamond"},{"Corundum","Diamond"}},
}
-- Regular cans are available at Items and travel with Pip. Seasonal stock stays separate.
local canStyles={
 {"CopperBloom","Copper Bloom",420,24,2.6,180,"B3613A","F5CC72","FFAF65","Bloom",.93},
 {"Frostglass","Frostglass",600,28,2.7,195,"4584A4","C5F5F4","8DE9FF","Crystal",.91},
 {"JadeLotus","Jade Lotus",800,32,2.8,210,"29836A","C2E183","6CF5AA","Lotus",.96},
 {"Emberforge","Emberforge",1050,28,3,210,"663644","EF8150","FF7949","Forge",.98},
 {"LavenderMist","Lavender Mist",1350,36,3,240,"765BAA","E9B6F2","CF97FF","Mist",.95},
 {"Sunspire","Sunspire",1700,32,3.2,240,"D28C39","FFED8D","FFDD6E","Sun",1},
 {"Stormcoil","Stormcoil",2100,38,3.4,255,"38455E","8BEDFE","6E98FF","Coil",1},
 {"Aurora","Aurora",2600,42,3.6,270,"443672","68E8D3","EF8BFF","Aurora",1.02},
}
for _,style in canStyles do
 local id,name,gems,uses,multiplier,duration,body,trim,aura,form,scale=table.unpack(style)
 local key=id.."WateringCanUses"
 local water={aura,trim}
 if form=="Aurora" then water={"FF4B4B","FF9A3C","FFE14D","5FE06F","3FC4FF","6B6DFF","C46BFF"} end
 Config.FarmWateringCans[key]={Name=name.." Can",Gems=gems,Uses=uses,Multiplier=multiplier,Duration=duration,
  Body=body,Trim=trim,Water=water,Aura=aura,GroundEffect=form,Form=form,Scale=scale,PreviewScale=scale*1.12}
 table.insert(Config.FarmWateringOrder,key)
 if Config.FarmWateringBagOrder then
  table.insert(Config.FarmWateringBagOrder,#Config.FarmWateringOrder,key)
 end
end
-- Farm offers use the existing upgrade and consumable contracts.
Config.UpgradeOrder={"BagCapacity","Run"}
for _,id in Config.UpgradeOrder do
 local d=Config.Upgrades[id]
 d.RequiredLevel=1;d.UnlockLevels=nil;d.LevelGated=false;d.ProgressionCosts=false
end
Config.Upgrades.BagCapacity.Price=120
Config.Upgrades.BagCapacity.GemRankBasePrice=12
Config.Upgrades.Run.Price=150
Config.Upgrades.Endurance.Price=250
Config.Upgrades.Recovery.Price=250
Config.Upgrades.Endurance.Description="Farm and run for longer."
Config.Bread.Price=80;Config.Bread.RequiredLevel=1
-- Strength is game extraction difficulty (including deposit/host rock), not Mohs hardness.
local resources={
 {"Clay",2,178,104,72,"Soft sediment"}, {"Copper",6,204,133,65,"Native copper deposit"},
 {"Coal",12,48,52,60,"Coal seam"}, {"Limestone",18,190,185,153,"Carbonate rock"},
 {"Bauxite",26,158,78,49,"Aluminium ore"}, {"Sphalerite",38,129,104,53,"Zinc ore"},
 {"Galena",52,112,119,139,"Lead ore"}, {"Malachite",72,43,151,99,"Copper carbonate"},
 {"Chalcopyrite",98,187,161,61,"Copper sulphide"}, {"Hematite",135,142,71,62,"Iron oxide ore"},
 {"Magnetite",180,56,67,77,"Dense iron oxide ore"}, {"Pyrite",240,190,168,69,"Iron sulphide mineral"},
 {"Chromite",320,73,77,58,"Chromium ore"}, {"Cassiterite",425,118,86,65,"Tin oxide ore"},
 {"Quartz",560,222,219,230,"Silica vein"}, {"Wolframite",740,81,74,89,"Tungsten ore"},
 {"Scheelite",970,205,190,142,"Tungsten-bearing mineral"}, {"Beryl",1270,115,187,167,"Beryllium-bearing mineral"},
 {"Topaz",1660,222,175,93,"Hard silicate mineral"}, {"Corundum",2160,146,90,158,"Aluminium oxide mineral"},
 {"Diamond",2800,130,218,235,"Diamond-bearing kimberlite"},
}
for index,row in ipairs(resources) do
 local id=row[1]; table.insert(Config.OreOrder,id)
 Config.Ores[id]={Tier=index,Strength=index*5,WearCost=index+1,XP=index+1,Value=row[2],Color=Color3.fromRGB(row[3],row[4],row[5]),Description=row[6]}
end
Config.Ores.Mud={Tier=1,Strength=5,WearCost=2,XP=2,Value=1,Color=Color3.fromRGB(113,91,62),Description="Soft mud"}
Config.InventoryOreOrder=table.clone(Config.OreOrder);table.insert(Config.InventoryOreOrder,"Mud")
-- Name, unlock level, unboosted seconds per swing and pre-200 unlock level.
local tools={
 {"Wooden",1,1,1}, {"Copper",4,1.1,4}, {"Iron",8,1.2,8}, {"Bronze",15,1.4,12},
 {"Steel",24,1.7,16}, {"Hardened steel",33,2.1,21}, {"Nickel alloy",43,2.7,26}, {"Cobalt alloy",53,3.5,31},
 {"Titanium",63,4.5,36}, {"Manganese steel",73,5.8,41}, {"Chromium steel",83,7.4,46}, {"Vanadium steel",93,9.4,51},
 {"Tungsten steel",103,12,56}, {"Tungsten carbide",113,15,61}, {"Ceramic tip",123,18.5,66}, {"Silicon carbide",133,22.5,71},
 {"Boron carbide",143,27,76}, {"Diamond tip",153,32,81}, {"Polycrystalline diamond",163,38,86},
 {"Synthetic diamond",173,45,91}, {"Nanodiamond",183,52,96}, {"Industrial diamond",194,60,100},
}
local oreLevels={1,5,12,18,27,36,46,56,66,76,86,96,106,116,126,136,146,156,166,176,187}
local headLevels={10,17,34,38,52,60,79,80,98,102,114,115,124,132,140,141,157,161,167,175,184,192}
for index,entry in ipairs(tools) do
 local name,level,seconds,legacyLevel=table.unpack(entry)
 local id=name:gsub(" ","")
 table.insert(Config.PickaxeOrder,id)
 Config.Pickaxes[id]={Name=name,Tier=index,Strength=index*5,EnergyCost=index+1,Durability=200*(index+1),RequiredLevel=level,LegacyRequiredLevel=legacyLevel,MiningDuration=seconds,Price=index==1 and 5 or index==2 and 500 or math.floor(2000*1.7^(index-3)),Color=Color3.fromHSV((index*0.083)%1,0.4,0.8)}
 local costs={}
 -- The smith supplies the copper: the first upgrade has no ore toll.
 -- Later tools accept one recently reachable ore as trade-in, not a crafting recipe.
 if index>2 then costs[Config.OreOrder[index-1]]=8+2*(index-3) end
 Config.Pickaxes[id].Costs=costs
 -- Guarantee four times the full purchase value on the intended deposit, including ore trade-ins.
 local deposit=Config.Ores[Config.OreOrder[math.min(index,#Config.OreOrder)]]
 local investment=Config.Pickaxes[id].Price
 for ore,n in pairs(costs) do investment+=Config.Ores[ore].Value*n end
 Config.Pickaxes[id].Durability=math.max(Config.Pickaxes[id].Durability,math.ceil(4*investment/deposit.Value)*deposit.WearCost)
 -- Preserve existing maximum wear budgets so saved tools retain their exact wear.
 -- This historical allowance is not the extraction yield; mining uses Rules.Yield.
 for _,ore in ipairs(Config.OreOrder) do
  local d=Config.Ores[ore];local yield=math.floor((index+1)/d.WearCost)
  if yield>0 then Config.Pickaxes[id].Durability=math.max(Config.Pickaxes[id].Durability,math.ceil(investment/(yield*d.Value))*d.WearCost) end
 end
 local head="H"..index
 table.insert(Config.HeadOrder,head)
 Config.Heads[head]={Name=name.." head",RequiredLevel=headLevels[index],Tier=index,Strength=index*5,Durability=200*(index+1),Price=math.floor(875*1.7^(index-1)),Costs={[Config.OreOrder[math.max(1,index-1)]]=12+6*(index-1)}}
 local repairOres=math.ceil((12+6*(index-1))/2)
 Config.Heads[head].Durability=math.max(Config.Heads[head].Durability,20*repairOres*deposit.WearCost)
end
-- Ore access is a separate milestone after its first capable pickaxe.
for index,id in ipairs(Config.OreOrder) do
 Config.Ores[id].RequiredLevel=oreLevels[index]
 Config.Ores[id].LegacyRequiredLevel=Config.Pickaxes[Config.PickaxeOrder[index]].LegacyRequiredLevel
end
Config.Ores.Mud.RequiredLevel=Config.Pickaxes.Wooden.RequiredLevel
Config.Pickaxes.Snow={
 Name="Snow", Tier=3, Strength=Config.Pickaxes.Iron.Strength, Durability=Config.Pickaxes.Iron.Durability,
 MiningDuration=Config.Pickaxes.Iron.MiningDuration,
 RequiredLevel=1, EnergyCost=Config.Pickaxes.Iron.EnergyCost/2, Color=Color3.fromRGB(132,225,255),
}
-- The shop inserts these between normal tiers. The progression order stays
-- indexed by tier for ore, drill head and passage lookups.
local specials={
 {"Emberfang",2,255,131,52},
 {"Stormreaver",10,94,196,255},
 {"Venomspire",40,160,249,77},
 {"Voidcleaver",74,200,118,255},
 {"Sunshard",104,255,218,92},
 {"Bloodmoon",134,255,81,133},
 {"AuroraCrown",164,98,255,207},
}
Config.ShopPickaxeOrder={}
for tier,id in ipairs(Config.PickaxeOrder) do
 table.insert(Config.ShopPickaxeOrder,id)
 local special=tier%3==0 and specials[tier/3]
 local nextId=Config.PickaxeOrder[tier+1]
 if special and nextId then
  local key,level,r,g,b=table.unpack(special)
  local first=Config.Pickaxes[Config.PickaxeOrder[tier-2]]
  local second=Config.Pickaxes[Config.PickaxeOrder[tier-1]]
  local previous=Config.Pickaxes[id]
  Config.Pickaxes[key]={
   Name=key=="AuroraCrown" and "Aurora Crown" or key,
   Tier=tier,Strength=(previous.Strength+Config.Pickaxes[nextId].Strength)/2,
   Durability=2*previous.Durability,RequiredLevel=level,EnergyCost=first.EnergyCost,
   MiningDuration=(first.MiningDuration+second.MiningDuration)/2,
   Color=Color3.fromRGB(r,g,b),MiningXPMultiplier=2,
  }
  table.insert(Config.ShopPickaxeOrder,key)
 end
end
Config.CarriedPickaxeOrder=table.clone(Config.ShopPickaxeOrder)
table.insert(Config.CarriedPickaxeOrder,"Snow")
Config.Pickaxes.Novice={
 Name="Novice", Tier=Config.Ores.Coal.Tier, Strength=Config.Ores.Coal.Strength,
 Durability=Config.Pickaxes.Iron.Durability, MiningDuration=0.9,
 RequiredLevel=1, EnergyCost=2, Color=Color3.fromRGB(102,195,160),
}
table.insert(Config.CarriedPickaxeOrder,"Novice")
local engineNames={"Hand-crank","Steam piston","Single-cylinder","Twin-cylinder","Diesel","Turbo diesel","Electric","High-torque","Precision drive","Industrial drive"}
local basketNames={"Wicker","Wooden crate","Tin bin","Copper bin","Iron hopper","Steel hopper","Reinforced hopper","Alloy hopper","Bulk hopper","Industrial silo"}
local capacities={10,20,35,55,80,120,180,260,380,550}
for i=1,10 do
 local e,b="E"..i,"B"..i
 table.insert(Config.EngineOrder,e); table.insert(Config.BasketOrder,b)
 Config.Engines[e]={Name=engineNames[i],Interval=4/1.2^(i-1),RequiredLevel=({10,32,61,77,101,122,137,157,179,189})[i],Price=math.floor(1000*2.2^(i-1)),Costs=({{Clay=24,Copper=20},{Copper=30,Coal=24,Bauxite=16},{Bauxite=45,Sphalerite=32,Galena=24},{Galena=64,Malachite=48,Chalcopyrite=32},{Chalcopyrite=90,Hematite=64,Magnetite=48},{Magnetite=120,Pyrite=96,Chromite=64},{Chromite=160,Cassiterite=128,Quartz=96},{Quartz=220,Wolframite=176,Scheelite=128},{Scheelite=300,Beryl=240,Topaz=160},{Topaz=400,Corundum=320,Diamond=240}})[i]}
 Config.Baskets[b]={Name=basketNames[i],Capacity=capacities[i],RequiredLevel=({10,28,48,69,109,127,147,180,188,191})[i],Price=math.floor(625*2.1^(i-1)),Costs=({{Clay=32,Copper=12},{Clay=48,Copper=32,Bauxite=16},{Bauxite=56,Sphalerite=36,Galena=20},{Galena=80,Malachite=56,Chalcopyrite=32},{Malachite=112,Hematite=80,Magnetite=48},{Hematite=160,Pyrite=112,Chromite=64},{Magnetite=224,Cassiterite=160,Quartz=96},{Chromite=300,Wolframite=224,Scheelite=144},{Quartz=400,Beryl=300,Topaz=192},{Scheelite=420,Corundum=340,Diamond=260}})[i]}
end
-- Keep placement IDs stable; half of new ores reveal automation one room later.
Config.OrePadRooms={}
do
 local first={}
 for room,ores in ipairs(Config.RoomOres) do for _,ore in ipairs(ores) do first[ore]=first[ore] or room end end
 for index,ore in ipairs(Config.OreOrder) do Config.OrePadRooms[ore]=math.min(#Config.RoomOres,first[ore]+(index%2==0 and 1 or 0)) end
end
Config.Torch={Price=1000,Coal=10,HeldSeconds=300,PlacedMultiplier=5,Lifetime=1500,FlickerSeconds=150,HeldFlickerSeconds=30}
return Config
