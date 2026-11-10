local Config = {
 AdminUserIds={[5868545923]=true,[11881557245]=true}, -- BaukMaster, BaukMasterTest; authorize by permanent ID, never display name.
 MapBounds={MinX=-470,MaxX=550,MinZ=-720,MaxZ=310,MinY=-230},
 PassageIds={"Pass1","Pass2","Pass3","Pass4","Road1","Road2","Road3","Road4","Road5","Road6","Road7","Road8","Road9","Road10","Link1","Link2","Link3","Link4","Link1Exit","Link2Exit","Link3Exit","Link4Exit","QuarryLink","QuarryLinkExit","WarehouseLink","WarehouseLinkExit"},
 Energy={Max=100,Drain=1.25,Regen=0.1,BenchRegenMultiplier=10,RegenDelay=1,WalkSpeed=16,RunSpeed=24},
 MaxPlayerLevel=100, MinersLevel=10, PassageHits=5,
 Bread={Price=20,RequiredLevel=3,Duration=60,RecoveryMultiplier=2},
 MinerSlots={Clay=2,Copper=1,Coal=1},
 Capacity=30, WarehouseCapacity=100, MinMiningDuration=0.5, MiningRange=13, ShopRange=7, SpotRange=8,
 -- Legacy stage pass IDs remain verifiable; new sales use CommerceConfig.Passes.SecondPouch.
 SecondBagPassIds={0,0,0,0,0,0,0,0,0,0,0},
 OreOrder={}, Ores={}, PickaxeOrder={}, Pickaxes={},
 PersonalUpgrades={ContinuousMining=true,MiningSpeed=true,AutoMine=true,AutoRun=true,Run=true,Endurance=true,Recovery=true},
 UpgradeOrder={"ContinuousMining","MiningSpeed","AutoMine","AutoRun","Run","Endurance","Recovery","BagCapacity","WarehouseCapacity"},
 Upgrades={
  ContinuousMining={Name="Continuous mining",Description="Keep mining by holding the Mine button.",MaxLevel=1,Price=60,RequiredLevel=2},
  AutoMine={Name="Auto-mine",Description="Mine nearby deposits automatically. Enable in settings.",MaxLevel=1,Price=2500,RequiredLevel=14},
  AutoRun={Name="Auto-run",Description="Always run without holding a button. Enable in settings.",MaxLevel=1,Price=500,RequiredLevel=30,Requires="Run"},
  MiningSpeed={Name="Mining speed",Description="Mine faster.",MaxLevel=10,Price=150,RequiredLevel=5,PriceGrowth=3.5,ProgressionCosts=true,
   UnlockLevels={5,13,23,34,45,55,65,75,87,100}},
  Run={Name="Run",Description="Increase running speed.",MaxLevel=30,Price=100,RequiredLevel=3,PriceGrowth=1.6,ProgressionCosts=true,
   UnlockLevels={3,7,9,13,17,19,23,25,29,32,35,39,42,44,49,53,55,59,63,65,70,73,77,80,83,88,90,93,97,98}},
  Endurance={Name="Endurance",Description="Mine and run for longer before resting.",MaxLevel=45,EnergyPerRank=20,Price=500,RequiredLevel=6,PriceGrowth=2^(19/44),ProgressionCosts=true,
   UnlockLevels={6,11,13,15,17,19,21,22,24,26,27,29,31,32,34,36,38,40,41,43,45,46,48,50,52,54,57,60,62,64,67,69,72,74,76,78,80,82,85,88,91,93,95,97,99}},
  Recovery={Name="Recovery",Description="Recover energy faster.",MaxLevel=20,Price=1000,RequiredLevel=20,PriceGrowth=1.75,ProgressionCosts=true,
   UnlockLevels={20,24,28,33,37,41,45,49,54,58,62,66,71,75,78,84,87,92,94,100}},
  BagCapacity={Name="Bigger bag",Description="Carry more in your bag.",MaxLevel=10,Price=150,RequiredLevel=5,PriceGrowth=3.25,ProgressionCosts=true},
  WarehouseCapacity={Name="Warehouse space",Description="Add a storage box and 100 ore spaces.",MaxLevel=20,Price=300,RequiredLevel=6,PriceGrowth=1.75,ProgressionCosts=true,UnlockLevels={6,11,16,22,27,33,37,43,48,54,58,64,69,74,79,85,90,94,97,100}},
 },
 Heads={}, HeadOrder={}, Engines={}, EngineOrder={}, Baskets={}, BasketOrder={},
 Spanner={Price=1500,Costs={Clay=16,Copper=8,Coal=4},Uses=10,RequiredLevel=10},
 Frames={F1={Name="Crawler frame",Price=500,Costs={Clay=16,Copper=8,Coal=4},RequiredLevel=10,Heads=1,Description="A sturdy frame with one drill."},
 F2={Name="Double frame",Price=0,Costs={},RequiredLevel=10,Heads=2,Robux=100,Description="Two matching drills mine twice as fast. Requires twice the head ores to build and repair."}}, FrameOrder={"F1","F2"},
 WorkshopSpots={WorkshopRepair_1={RepairOnly=true},WorkshopRepair_2={RepairOnly=true},MudTest_1={OreType="Mud"}},
 RoomOres={{"Clay","Copper","Coal"},{"Limestone","Bauxite"},{"Sphalerite","Galena"},{"Malachite","Chalcopyrite"},{"Hematite","Magnetite"},{"Pyrite","Chromite"},{"Cassiterite","Quartz"},{"Wolframite","Scheelite"},{"Beryl","Topaz"},{"Corundum","Diamond"},{"Corundum","Diamond"}},
}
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
 Config.Ores[id]={Strength=index+1,Value=row[2],Color=Color3.fromRGB(row[3],row[4],row[5]),Description=row[6]}
end
Config.Ores.Mud={Strength=2,Value=1,Color=Color3.fromRGB(113,91,62),Description="Soft mud"}
Config.InventoryOreOrder=table.clone(Config.OreOrder);table.insert(Config.InventoryOreOrder,"Mud")
-- Name, unlock level and unboosted seconds per swing.
local tools={
 {"Wooden",1,1}, {"Copper",4,1.1}, {"Iron",8,1.2}, {"Bronze",12,1.4},
 {"Steel",16,1.7}, {"Hardened steel",21,2.1}, {"Nickel alloy",26,2.7}, {"Cobalt alloy",31,3.5},
 {"Titanium",36,4.5}, {"Manganese steel",41,5.8}, {"Chromium steel",46,7.4}, {"Vanadium steel",51,9.4},
 {"Tungsten steel",56,12}, {"Tungsten carbide",61,15}, {"Ceramic tip",66,18.5}, {"Silicon carbide",71,22.5},
 {"Boron carbide",76,27}, {"Diamond tip",81,32}, {"Polycrystalline diamond",86,38},
 {"Synthetic diamond",91,45}, {"Nanodiamond",96,52}, {"Industrial diamond",100,60},
}
for index,entry in ipairs(tools) do
 local name,level,seconds=table.unpack(entry)
 local id=name:gsub(" ","")
 table.insert(Config.PickaxeOrder,id)
 Config.Pickaxes[id]={Name=name,Strength=index+1,Durability=200*(index+1),RequiredLevel=level,MiningDuration=seconds,Price=index==1 and 5 or index==2 and 500 or math.floor(2000*1.7^(index-3)),Color=Color3.fromHSV((index*0.083)%1,0.4,0.8)}
 local costs={}
 -- The smith supplies the copper: the first upgrade has no ore toll.
 -- Later tools accept one recently reachable ore as trade-in, not a crafting recipe.
 if index>2 then costs[Config.OreOrder[index-1]]=8+2*(index-3) end
 Config.Pickaxes[id].Costs=costs
 -- Guarantee four times the full purchase value on the intended deposit, including ore trade-ins.
 local deposit=Config.Ores[Config.OreOrder[math.min(index,#Config.OreOrder)]]
 local investment=Config.Pickaxes[id].Price
 for ore,n in pairs(costs) do investment+=Config.Ores[ore].Value*n end
 Config.Pickaxes[id].Durability=math.max(Config.Pickaxes[id].Durability,math.ceil(4*investment/deposit.Value)*deposit.Strength)
 -- Even choosing a cheaper ore must recover the complete purchase investment.
 for _,ore in ipairs(Config.OreOrder) do
  local d=Config.Ores[ore];local yield=math.floor((index+1)/d.Strength)
  if yield>0 then Config.Pickaxes[id].Durability=math.max(Config.Pickaxes[id].Durability,math.ceil(investment/(yield*d.Value))*d.Strength) end
 end
 local head="H"..index
 table.insert(Config.HeadOrder,head)
 Config.Heads[head]={Name=name.." head",RequiredLevel=index==3 and 18 or math.floor(10+90*(level-1)/99+.5),Strength=index+1,Durability=200*(index+1),Price=math.floor(875*1.7^(index-1)),Costs={[Config.OreOrder[math.max(1,index-1)]]=12+6*(index-1)}}
 local repairOres=math.ceil((12+6*(index-1))/2)
 Config.Heads[head].Durability=math.max(Config.Heads[head].Durability,20*repairOres*deposit.Strength)
end
-- The shop progression also sets the level needed to work each deposit.
for index,id in ipairs(Config.OreOrder) do
 Config.Ores[id].RequiredLevel=Config.Pickaxes[Config.PickaxeOrder[index]].RequiredLevel
end
Config.Ores.Mud.RequiredLevel=Config.Pickaxes.Wooden.RequiredLevel
Config.Pickaxes.Snow={
 Name="Snow", Strength=Config.Pickaxes.Iron.Strength, Durability=Config.Pickaxes.Iron.Durability,
 MiningDuration=Config.Pickaxes.Iron.MiningDuration,
 RequiredLevel=1, EnergyCost=Config.Pickaxes.Iron.Strength/2, Color=Color3.fromRGB(132,225,255),
}
Config.CarriedPickaxeOrder=table.clone(Config.PickaxeOrder)
table.insert(Config.CarriedPickaxeOrder,"Snow")
local engineNames={"Hand-crank","Steam piston","Single-cylinder","Twin-cylinder","Diesel","Turbo diesel","Electric","High-torque","Precision drive","Industrial drive"}
local basketNames={"Wicker","Wooden crate","Tin bin","Copper bin","Iron hopper","Steel hopper","Reinforced hopper","Alloy hopper","Bulk hopper","Industrial silo"}
local capacities={10,20,35,55,80,120,180,260,380,550}
for i=1,10 do
 local e,b="E"..i,"B"..i
 table.insert(Config.EngineOrder,e); table.insert(Config.BasketOrder,b)
 Config.Engines[e]={Name=engineNames[i],Interval=4/1.2^(i-1),RequiredLevel=({10,22,30,40,50,62,70,80,90,99})[i],Price=math.floor(1000*2.2^(i-1)),Costs=({{Clay=24,Copper=12,Coal=8},{Copper=30,Coal=24,Bauxite=16},{Bauxite=45,Sphalerite=32,Galena=24},{Galena=64,Malachite=48,Chalcopyrite=32},{Chalcopyrite=90,Hematite=64,Magnetite=48},{Magnetite=120,Pyrite=96,Chromite=64},{Chromite=160,Cassiterite=128,Quartz=96},{Quartz=220,Wolframite=176,Scheelite=128},{Scheelite=300,Beryl=240,Topaz=160},{Topaz=400,Corundum=320,Diamond=240}})[i]}
 Config.Baskets[b]={Name=basketNames[i],Capacity=capacities[i],RequiredLevel=({10,17,27,38,48,58,68,77,88,97})[i],Price=math.floor(625*2.1^(i-1)),Costs=({{Clay=32,Copper=8,Coal=4},{Clay=48,Copper=32,Bauxite=16},{Bauxite=56,Sphalerite=36,Galena=20},{Galena=80,Malachite=56,Chalcopyrite=32},{Malachite=112,Hematite=80,Magnetite=48},{Hematite=160,Pyrite=112,Chromite=64},{Magnetite=224,Cassiterite=160,Quartz=96},{Chromite=300,Wolframite=224,Scheelite=144},{Quartz=400,Beryl=300,Topaz=192},{Scheelite=420,Corundum=340,Diamond=260}})[i]}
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
