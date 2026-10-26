-- Included by RunCore.ps1 after the shared modules, with lightweight Roblox value stubs.
assert(#Config.OreOrder>=20 and #Config.PickaxeOrder>=10)
assert(#Config.HeadOrder>=10 and #Config.EngineOrder>=10 and #Config.BasketOrder>=10)
for index,id in ipairs(Config.OreOrder) do assert(Config.Ores[id].Strength==index+1) end
for index,id in ipairs(Config.PickaxeOrder) do assert(Config.Pickaxes[id].Strength==index+1) end
assert(Rules.Yield(2,"Clay")==1 and Rules.Yield(3,"Clay")==1)
assert(Rules.Yield(4,"Clay")==2 and Rules.Yield(6,"Clay")==3)
assert(Rules.Yield(2,"Copper")==0 and Rules.Yield(3,"Copper")==1)
for _,ore in ipairs(Config.OreOrder) do assert(Rules.Yield(Config.Pickaxes[Config.PickaxeOrder[#Config.PickaxeOrder]].Strength,ore)>=1) end
assert(Rules.Build("H1|E1|B1") and not Rules.Build("H999|E1|B1"))
assert(not Rules.Build("H1|E1|B1|H2"))
local quote=Rules.Quote("H1|E1|B1")
assert(quote.Cash==2500 and quote.Ores.Clay==8 and quote.Ores.Copper==2)
assert(not Rules.Integer(0/0) and not Rules.Integer(math.huge) and not Rules.Integer(-1) and not Rules.Integer(.5))
print("PASS catalog, strength/ore yield, complete progression, miner keys/quotes, integer validation")

for _,id in ipairs(Config.PickaxeOrder) do assert(id:match('^[%w_]+$'),'Pickaxe IDs must be valid attribute names') end
-- Every tool must be craftable with the previous tool, and every main-road gate
-- must be reachable using only the resources found on its starting side.
for i,id in ipairs(Config.PickaxeOrder) do
 local pick=Config.Pickaxes[id]
 if i>2 then
  assert(next(pick.Costs),'Paid pickaxe needs ore costs')
  local previous=Config.Pickaxes[Config.PickaxeOrder[i-1]]
  for ore,n in pairs(pick.Costs) do assert(n>0 and n%1==0 and Config.Ores[ore].Strength<=previous.Strength,'Uncraftable pickaxe '..id) end
 end
end
local available={};local strength=2
for room,ores in ipairs(Config.RoomOres) do
 for _,ore in ipairs(ores) do available[ore]=true end
 local target=math.min(23,(room+1)*2+1)
 while strength<target do
  local pick=Config.Pickaxes[Config.PickaxeOrder[strength]]
  for ore in pairs(pick.Costs) do assert(available[ore] and Config.Ores[ore].Strength<=strength,'Progression deadlock in room '..room..' needs '..ore) end
  strength+=1
 end
end
print('PASS pickaxe material recipes and resource access before every road blocker')

assert(Rules.Build('H1|E1|B1').Frame=='F1')
assert(Rules.Build('H1|E1|B1|F1').Frame=='F1')
assert(not Rules.Build('H1|E1|B1|F999'))
assert(Rules.Quote('H1|E1|B1|F1').Cash==Rules.Quote('H1|E1|B1').Cash)
print('PASS legacy/basic miner frame compatibility and frame validation')

local repair=Rules.Repair('H1',0,{Clay=2});assert(repair.Gain==400 and repair.Costs.Clay==2)
repair=Rules.Repair('H1',320,{Clay=1});assert(repair.Gain==80 and repair.Costs.Clay==1)
repair=Rules.Repair('H1',0,{Clay=1});assert(repair.Gain==200 and repair.Costs.Clay==1)
assert(Rules.Repair('H1',0,{}).Gain==0 and Rules.Repair('H1',400,{Clay=100}).Gain==0)
local edit=Rules.EditQuote('H1|E1|B1|F1','H1|E2|B1|F1');assert(edit.Cash==Config.Engines.E2.Price and edit.Ores.Copper==Config.Engines.E2.Costs.Copper)
assert(Config.Ores.Mud.Strength==2 and Config.Ores.Mud.Value==0)
print('PASS full/partial/rounded/capped repairs, full-price component edits and test mud')

local firstRoom={};local delayed=0
for room,ores in ipairs(Config.RoomOres) do for _,ore in ipairs(ores) do firstRoom[ore]=firstRoom[ore] or room end end
for index,ore in ipairs(Config.OreOrder) do
 local target=Config.OrePadRooms[ore]
 assert(target==firstRoom[ore]+(index%2==0 and 1 or 0),"Automation discovery is delayed for every second ore: "..ore)
 if target>firstRoom[ore] then delayed+=1 end
end
assert(delayed==math.floor(#Config.OreOrder/2) and Config.OrePadRooms.Copper==2 and Config.MinerSlots.Copper==1)
print("PASS half of first ore discoveries postpone miner spots, including Copper in room two")
do
 local p={a={TeleportCrystals=3}}
 function p:GetAttribute(k)return self.a[k]end
 function p:SetAttribute(k,v)self.a[k]=v end
 for i=1,9 do
  assert(Rules.OrbCharges(p)==3-(i-1)%3)
  assert(Rules.SpendOrb(p))
  assert(p.a.TeleportCrystals==3-math.floor(i/3))
 end
 assert(Rules.OrbCharges(p)==0 and not Rules.SpendOrb(p))
 local one,two=Rules.OrbWear(3,2,9);assert(one==2 and two==1)
 one,two=Rules.OrbWear(3,nil,nil);assert(one==0 and two==0,'Legacy orbs start full')
 one,two=Rules.OrbWear(3,-1,0/0);assert(one==0 and two==0)
 p.a={TeleportCrystals=4,TeleportOrbOneCharge=1,TeleportOrbTwoCharges=2}
 for _,charges in {1,2,1,2,1,3,2,1} do assert(Rules.OrbCharges(p)==charges);Rules.SpendOrb(p) end
 assert(p.a.TeleportCrystals==0)
 print('PASS orb three-charge exhaustion, mixed wear priority and legacy/invalid wear normalization')
end
