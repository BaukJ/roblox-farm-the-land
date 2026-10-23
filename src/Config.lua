local Config = {
 MapBounds={MinX=-470,MaxX=550,MinZ=-720,MaxZ=310,MinY=-230},
 PassageIds={"Pass1","Pass2","Pass3","Pass4","Road1","Road2","Road3","Road4","Road5","Road6","Road7","Road8","Road9","Road10","Link1","Link2","Link3","Link4","Link1Exit","Link2Exit","Link3Exit","Link4Exit"},
 Energy={Max=100,Drain=5,Regen=0.1,BenchRegenMultiplier=10,RegenDelay=1,WalkSpeed=16,RunSpeed=24},
 MaxPlayerLevel=30, MinersLevel=5,
 MinerSlots={Clay=2,Copper=0,Coal=1},
 Capacity=30, WarehouseCapacity=100, MiningDuration=0.7, MiningRange=13, ShopRange=7, SpotRange=8,
 -- One permanent Roblox pass per left-bag stage: stage 0 buys it, 1..10 upgrade it.
 SecondBagPassIds={0,0,0,0,0,0,0,0,0,0,0},
 OreOrder={}, Ores={}, PickaxeOrder={}, Pickaxes={},
 PersonalUpgrades={ContinuousMining=true,Run=true,Endurance=true,Recovery=true},
 UpgradeOrder={"ContinuousMining","Run","Endurance","Recovery","BagCapacity","WarehouseCapacity"},
 Upgrades={
  ContinuousMining={Name="Continuous mining",Description="Keep holding E to repeat mining.",MaxLevel=1,Price=35,RequiredLevel=2},
  MiningSpeed={Name="Mining speed",Description="20% faster each level.",MaxLevel=5,Price=60,Hidden=true},
  Run={Name="Run",Description="Unlock running, then +1 speed per level (18–27).",MaxLevel=10,Price=60,RequiredLevel=3,PriceGrowth=3.25,ProgressionCosts=true},
  Endurance={Name="Endurance",Description="+25 maximum energy per level (up to 350).",MaxLevel=10,Price=40,RequiredLevel=2,PriceGrowth=3.25,ProgressionCosts=true},
  Recovery={Name="Recovery",Description="Stronger energy recovery each level; benches multiply it by 10.",MaxLevel=10,Price=50,RequiredLevel=3,PriceGrowth=3.25,ProgressionCosts=true},
  BagCapacity={Name="Bigger bag",Description="+15 units per level.",MaxLevel=10,Price=35,RequiredLevel=2,PriceGrowth=3.25,ProgressionCosts=true},
  WarehouseCapacity={Name="Warehouse space",Description="+100 ore storage per level.",MaxLevel=10,Price=80,RequiredLevel=4,PriceGrowth=3.25,ProgressionCosts=true},
 },
 Heads={}, HeadOrder={}, Engines={}, EngineOrder={}, Baskets={}, BasketOrder={},
 Frames={F1={Name="Basic frame",Price=0,Costs={},Description="Standard steel chassis. Supports the drill, engine and basket."}}, FrameOrder={"F1"},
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
Config.Ores.Mud={Strength=2,Value=0,Color=Color3.fromRGB(113,91,62),Description="Workshop test mud"}
Config.InventoryOreOrder=table.clone(Config.OreOrder);table.insert(Config.InventoryOreOrder,"Mud")
local tools={"Wooden","Copper","Iron","Bronze","Steel","Hardened steel","Nickel alloy","Cobalt alloy","Titanium","Manganese steel","Chromium steel","Vanadium steel","Tungsten steel","Tungsten carbide","Ceramic tip","Silicon carbide","Boron carbide","Diamond tip","Polycrystalline diamond","Synthetic diamond","Nanodiamond","Industrial diamond"}
for index,name in ipairs(tools) do
 local id=name:gsub(" ","")
 table.insert(Config.PickaxeOrder,id)
 Config.Pickaxes[id]={Name=name,Strength=index+1,Durability=200*(index+1),RequiredLevel=index,Price=index==1 and 5 or index==2 and 30 or math.floor(90*1.55^(index-3)),Color=Color3.fromHSV((index*0.083)%1,0.4,0.8)}
 local costs={}
 -- The smith supplies the copper: the first upgrade has no ore toll.
 -- Later tools accept one recently reachable ore as trade-in, not a crafting recipe.
 if index>2 then costs[Config.OreOrder[index-1]]=8+2*(index-3) end
 Config.Pickaxes[id].Costs=costs
 local head="H"..index
 table.insert(Config.HeadOrder,head)
 Config.Heads[head]={Name=name.." head",RequiredLevel=math.max(5,index),Strength=index+1,Durability=200*(index+1),Price=math.floor(35*1.45^(index-1)),Costs={[Config.OreOrder[math.max(1,index-1)]]=3+index}}
end
local engineNames={"Hand-crank","Steam piston","Single-cylinder","Twin-cylinder","Diesel","Turbo diesel","Electric","High-torque","Precision drive","Industrial drive"}
local basketNames={"Wicker","Wooden crate","Tin bin","Copper bin","Iron hopper","Steel hopper","Reinforced hopper","Alloy hopper","Bulk hopper","Industrial silo"}
local capacities={10,20,35,55,80,120,180,260,380,550}
for i=1,10 do
 local e,b="E"..i,"B"..i
 table.insert(Config.EngineOrder,e); table.insert(Config.BasketOrder,b)
 Config.Engines[e]={Name=engineNames[i],Interval=4/1.2^(i-1),RequiredLevel=({5,6,8,10,13,16,19,22,25,28})[i],Price=math.floor(40*2.2^(i-1)),Costs=i==1 and {Copper=2} or {[Config.OreOrder[({2,3,5,7,9,11,13,15,18,21})[i]]]=4+i*2}}
 Config.Baskets[b]={Name=basketNames[i],Capacity=capacities[i],RequiredLevel=({5,6,8,10,13,16,19,22,25,28})[i],Price=math.floor(25*2.1^(i-1)),Costs=i==1 and {Clay=4} or {[Config.OreOrder[({1,3,5,7,9,11,13,15,18,21})[i]]]=3+i*2}}
end
return Config
