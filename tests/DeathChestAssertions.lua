local function ore(p,id,n)
 local v=node("IntValue");v.Name=id;v.Value=n;v.Parent=p.Inventory
end
local function testPlayer(level)
 local p=node("Player")
 for _,id in {"Inventory","Pickaxes","Miners"} do p[id]=node("Folder");p[id].Name=id;p[id].Parent=p end
 for _,id in Config.InventoryOreOrder do ore(p,id,0) end
 p:SetAttribute("XP",Progression.XPForLevel(level));return p
end
local p=testPlayer(1);p.Inventory:FindFirstChild("Clay").Value=28
-- IntValues are also available by their Roblox child-name lookup.
for _,v in p.Inventory:GetChildren() do p.Inventory[v.Name]=v end
Items.Pickaxe(p,"Wooden",101,"kept")
local bag={Ores={Clay=4,Copper=6},Pickaxes={{Kind="Copper",Durability=512,Id="copper"},{Kind="Wooden",Durability=123,Id="wood"}},Miners={{Build="H1|E1|B1|F1",HeadDurability=73,Id="miner"}}}
assert(Chests.Transfer(p,bag)==2 and Rules.BagUsed(p)==30)
assert(Rules.PickaxeStack(p,"Wooden").Total==224 and #p.Pickaxes:GetChildren()==1)
assert(#bag.Pickaxes==1 and bag.Ores.Clay==3 and bag.Ores.Copper==6 and #bag.Miners==1)
assert(Chests.Transfer(p,bag)==0,"Full bag duplicated loot")
local other=testPlayer(Config.Ores.Copper.RequiredLevel);for _,v in other.Inventory:GetChildren() do other.Inventory[v.Name]=v end
assert(Chests.Transfer(other,bag)==10 and #bag.Pickaxes==0 and #bag.Miners==1)
assert(other.Pickaxes:FindFirstChild("copper"):GetAttribute("Durability")==512 and other.Inventory.Copper.Value==6)
local veteran=testPlayer(Config.MinersLevel);for _,v in veteran.Inventory:GetChildren() do veteran.Inventory[v.Name]=v end
assert(Chests.Transfer(veteran,bag)==1 and Chests.Empty(bag))
assert(veteran.Miners:FindFirstChild("miner"):GetAttribute("HeadDurability")==73)
assert(Chests.Transfer(veteran,bag)==0 and Chests.Transfer(other,bag)==0,"Shared loot awarded twice")
print("PASS shared chest partial loot, capacity, item/ore level gates, preserved wear and first-come transfers")
local drinkOwner=testPlayer(1);for _,v in drinkOwner.Inventory:GetChildren() do drinkOwner.Inventory[v.Name]=v end
if Config.Features.Consumables then
drinkOwner:SetAttribute('EnergyDrinks',3);Rules.DrinkWrite(drinkOwner,{1,1,1})
assert(Rules.BagUsed(drinkOwner)==3,'Each drink uses one bag space')
local drinkChest=Chests.Capture(drinkOwner);assert(not Chests.Empty(drinkChest) and drinkChest.EnergyDrinks==3)
Items.LoseCarried(drinkOwner);assert(drinkOwner:GetAttribute('EnergyDrinks')==0,'Death removes carried drinks')
local drinkFinder=testPlayer(1);for _,v in drinkFinder.Inventory:GetChildren() do drinkFinder.Inventory[v.Name]=v end
drinkFinder.Inventory.Clay.Value=29
assert(Chests.Transfer(drinkFinder,drinkChest)==1 and drinkFinder:GetAttribute('EnergyDrinks')==1 and drinkChest.EnergyDrinks==2,'Shared drink pickup respects free bag space')
assert(Chests.Transfer(drinkFinder,drinkChest)==0,'Full bag cannot duplicate drinks')
assert(Chests.Transfer(drinkOwner,drinkChest)==2 and Chests.Empty(drinkChest),'Remaining drinks transfer once')
assert(Rules.DrinkCharges(drinkFinder)==1 and Rules.DrinkCharges(drinkOwner)==2 and drinkOwner:GetAttribute('DrinkThreeUses')==1,'Partial death loot preserves all drink uses')
print('PASS drinks consume bag capacity and survive shared death-chest transfer without duplication')

local breadOwner=testPlayer(3);for _,v in breadOwner.Inventory:GetChildren() do breadOwner.Inventory[v.Name]=v end
breadOwner:SetAttribute("Bread",3);assert(Rules.BagUsed(breadOwner)==3)
local breadChest=Chests.Capture(breadOwner);Items.LoseCarried(breadOwner);assert(breadOwner:GetAttribute("Bread")==0)
local breadFinder=testPlayer(3);for _,v in breadFinder.Inventory:GetChildren() do breadFinder.Inventory[v.Name]=v end
breadFinder.Inventory.Clay.Value=29;assert(Chests.Transfer(breadFinder,breadChest)==1 and breadFinder:GetAttribute("Bread")==1 and breadChest.Bread==2)
assert(Chests.Transfer(breadFinder,breadChest)==0);assert(Chests.Transfer(breadOwner,breadChest)==2 and Chests.Empty(breadChest))
print("PASS bread capacity, death loss and shared chest partial transfer")
else print("SKIP drink and bread bag space and death-chest transfers (Consumables is off)") end

local crystalOwner=testPlayer(1);for _,v in crystalOwner.Inventory:GetChildren() do crystalOwner.Inventory[v.Name]=v end
crystalOwner:SetAttribute("TeleportCrystals",3);crystalOwner:SetAttribute("TeleportOrbOneCharge",1);crystalOwner:SetAttribute("TeleportOrbTwoCharges",1);assert(Rules.BagUsed(crystalOwner)==3)
local crystalChest=Chests.Capture(crystalOwner);Items.LoseCarried(crystalOwner);assert(crystalOwner:GetAttribute("TeleportCrystals")==0)
local crystalFinder=testPlayer(1);for _,v in crystalFinder.Inventory:GetChildren() do crystalFinder.Inventory[v.Name]=v end
crystalFinder.Inventory.Clay.Value=29;assert(Chests.Transfer(crystalFinder,crystalChest)==1 and crystalFinder:GetAttribute("TeleportCrystals")==1)
assert(crystalFinder:GetAttribute("TeleportOrbOneCharge")==1 and crystalChest.TeleportOrbTwoCharges==1,"Partial loot preserves worn orb")
assert(crystalOwner:GetAttribute("TeleportOrbOneCharge")==0 and crystalOwner:GetAttribute("TeleportOrbTwoCharges")==0,"Death clears carried wear")
assert(Chests.Transfer(crystalFinder,crystalChest)==0);assert(Chests.Transfer(crystalOwner,crystalChest)==2 and Chests.Empty(crystalChest))
assert(crystalOwner:GetAttribute("TeleportOrbTwoCharges")==1 and Rules.OrbCharges(crystalOwner)==2,"Remaining loot preserves second orb wear")
print("PASS teleport crystal bag capacity, death loss and shared partial chest recovery")

local finder=testPlayer(1);for _,v in finder.Inventory:GetChildren() do finder.Inventory[v.Name]=v end
finder:SetAttribute("ProfileReady",true);finder.Inventory.Clay.Value=30
local chest=node("Part");chest.Parent=node("Folder");chest:SetAttribute("OwnerDisplayName","Oak")
chestContents[chest]={Ores={Clay=5},Pickaxes={},Miners={}}
local notices=#chestFeedback
assert(Chests.Collect(finder,chest)==0 and #chestFeedback==notices+1 and chestFeedback[#chestFeedback].Message:find("bag is full"),"Full chest contact must explain capacity")
Chests.Collect(finder,chest);assert(#chestFeedback==notices+1,"Standing on chest must not spam full-bag notices")
finder.Inventory.Clay.Value=28
assert(Chests.Collect(finder,chest)==2)
local receipt=chestFeedback[#chestFeedback].Payload
assert(receipt.Owner=="Oak" and receipt.RemainingCount==3 and receipt.SpaceLimited and receipt.Remaining==nil,"Partial pickup exposes only the remaining count and reason")
assert(receipt.Collected[1].Name=="Clay" and receipt.Collected[1].Count==2,"Collected item pictures retain the exact quantities")
print("PASS chest contact full-bag feedback, throttling and count-only partial loot receipt")

do
 local p=testPlayer(10);for _,v in p.Inventory:GetChildren() do p.Inventory[v.Name]=v end
 p:SetAttribute("SpannerUses",7);p.Inventory.Clay.Value=29
 local bag={Ores={},Pickaxes={},Miners={},SpannerUses=9}
 assert(Rules.BagUsed(p)==30)
 Chests.Transfer(p,bag);assert(p:GetAttribute("SpannerUses")==10 and bag.SpannerUses==6,"Partly used spanners merge without exceeding capacity")
 p.Inventory.Clay.Value=28;Chests.Transfer(p,bag)
 assert(p:GetAttribute("SpannerUses")==16 and bag.SpannerUses==0 and Rules.BagUsed(p)==30)
 local prices={Head=1200,Engine=800,Basket=500,Frame=0}
 p.Inventory.Clay.Value=27
 local paid={Ores={},Pickaxes={},Miners={{Build="H1|E1|B1|F2",HeadDurability=12,Id="paid-loot",PaidParts=prices}}}
 Chests.Transfer(p,paid);local m=p.Miners:FindFirstChild("paid-loot");assert(m and Rules.Resale(m)==250 and m:GetAttribute("HeadDurability")==12)
 print("PASS death-chest spanner charge pooling/capacity and paid miner resale provenance")
end

do
 local owner=testPlayer(1);for _,v in owner.Inventory:GetChildren() do owner.Inventory[v.Name]=v end;Rules.TorchWrite(owner,3,{60,120,240})
 local bag=Chests.Capture(owner);Items.LoseCarried(owner)
 local receiver=testPlayer(1);receiver.Inventory:FindFirstChild("Clay").Value=29
 assert(Chests.Transfer(receiver,bag)==1 and bag.Torches==2)
 assert(Rules.TorchFraction(receiver)==.2 and bag.TorchWear=="120,240","Partial loot must preserve each torch")
 receiver.Inventory:FindFirstChild("Clay").Value=0
 assert(Chests.Transfer(receiver,bag)==2 and Chests.Empty(bag))
 local n,w=Rules.TorchRead(receiver);assert(n==3 and #w==3 and w[1]==60 and w[2]==120 and w[3]==240,"Partial torches must not merge or refill")
 print("PASS partially filled death-chest pickups retain individual torch wear and occupancy")
end

local legOwner=testPlayer(1);for _,v in legOwner.Inventory:GetChildren() do legOwner.Inventory[v.Name]=v end;legOwner:SetAttribute("SpiderLegs",5);assert(Rules.BagUsed(legOwner)==5)
local legsChest=Chests.Capture(legOwner);Items.LoseCarried(legOwner);assert(legOwner:GetAttribute("SpiderLegs")==0 and not Chests.Empty(legsChest))
local legFinder=testPlayer(1);for _,v in legFinder.Inventory:GetChildren() do legFinder.Inventory[v.Name]=v end;legFinder.Inventory.Clay.Value=29
assert(Chests.Transfer(legFinder,legsChest)==1 and legFinder:GetAttribute("SpiderLegs")==1 and legsChest.SpiderLegs==4)
legFinder.Inventory.Clay.Value=0;assert(Chests.Transfer(legFinder,legsChest)==4 and Chests.Empty(legsChest))
print('PASS spider leg capacity, death loss and shared chest overflow preservation')
