-- Included by RunCore.ps1 after the shared modules, with lightweight Roblox value stubs.
assert(#Config.OreOrder>=20 and #Config.PickaxeOrder>=10)
assert(#Config.HeadOrder>=10 and #Config.EngineOrder>=10 and #Config.BasketOrder>=10)
for index,id in ipairs(Config.OreOrder) do assert(Config.Ores[id].Strength==index*5) end
for index,id in ipairs(Config.PickaxeOrder) do assert(Config.Pickaxes[id].Strength==index*5) end
assert(Rules.Yield(5,"Clay")==1 and Rules.Yield(10,"Clay")==1)
assert(Rules.Yield(15,"Clay")==2 and Rules.Yield(110,"Clay")==14)
assert(Rules.Yield(5,"Copper")==0 and Rules.Yield(10,"Copper")==1)
for _,ore in ipairs(Config.OreOrder) do assert(Rules.Yield(Config.Pickaxes[Config.PickaxeOrder[#Config.PickaxeOrder]].Strength,ore)>=1) end
assert(Rules.Build("H1|E1|B1") and not Rules.Build("H999|E1|B1"))
assert(not Rules.Build("H1|E1|B1|H2"))
local quote=Rules.Quote("H1|E1|B1")
assert(quote.Cash==3000 and quote.Ores.Clay==84 and quote.Ores.Copper==44 and not quote.Ores.Coal and quote.RequiredLevel==10)
for ore in quote.Ores do assert(Config.Ores[ore].RequiredLevel<=10,"Starter miner recipe must be obtainable at level 10") end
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
  for ore,n in pairs(pick.Costs) do assert(n>0 and n%1==0 and Config.Ores[ore].Strength<=previous.Strength and Config.Ores[ore].RequiredLevel<=pick.RequiredLevel,'Uncraftable pickaxe '..id) end
 end
end
local available={};local strength=2
for room,ores in ipairs(Config.RoomOres) do
 for _,ore in ipairs(ores) do available[ore]=true end
 local target=math.min(23,(room+1)*2+1)
 while strength<target do
  local pick=Config.Pickaxes[Config.PickaxeOrder[strength]]
  for ore in pairs(pick.Costs) do assert(available[ore] and Config.Ores[ore].Strength<=(strength-1)*5,'Progression deadlock in room '..room..' needs '..ore) end
  strength+=1
 end
end
print('PASS pickaxe material recipes and resource access before every road blocker')

assert(Rules.Build('H1|E1|B1').Frame=='F1')
assert(Rules.Build('H1|E1|B1|F1').Frame=='F1')
assert(not Rules.Build('H1|E1|B1|F999'))
assert(Rules.Quote('H1|E1|B1|F1').Cash==Rules.Quote('H1|E1|B1').Cash)
print('PASS legacy/basic miner frame compatibility and frame validation')

local max=Config.Heads.H1.Durability
local repair=Rules.Repair('H1',0,{Clay=6});assert(repair.Gain==max and repair.Costs.Clay==6)
repair=Rules.Repair('H1',max-60,{Clay=1});assert(repair.Gain==60 and repair.Costs.Clay==1)
repair=Rules.Repair('H1',0,{Clay=1});assert(repair.Gain==math.floor(max/6) and repair.Costs.Clay==1)
assert(Rules.Repair('H1',0,{}).Gain==0 and Rules.Repair('H1',max,{Clay=100}).Gain==0)
local twin=Rules.Repair('H1',0,{Clay=12},2);assert(twin.Gain==max and twin.Costs.Clay==12)
assert(Rules.Repair('H1',0,{Clay=1},2).Gain==0,'Matched pair repair may not undercharge')
local edit=Rules.EditQuote('H1|E1|B1|F1','H1|E2|B1|F1');assert(edit.Cash==Config.Engines.E2.Price and edit.Ores.Copper==Config.Engines.E2.Costs.Copper)
local double=Rules.Quote('H1|E1|B1|F2');assert(double.DoubleFrames==1 and double.Cash==3375 and double.Ores.Clay==80)
local upgrade=Rules.EditQuote('H1|E1|B1|F1','H1|E1|B1|F2');assert(upgrade.DoubleFrames==1 and upgrade.Cash==1750 and upgrade.Ores.Clay==24)
assert(Config.Ores.Mud.Strength==5 and Config.Ores.Mud.Value==1)
print('PASS miner prices, matched-head/repair doubling, frame credit quote, full-price edits and one-coin mud')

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

do
 local attrs={Torches=3,TorchWear="150,210",TorchBurnUntil=250}
 local p={GetAttribute=function(_,k)return attrs[k]end,SetAttribute=function(_,k,v)attrs[k]=v end}
 local count,wear,left=Rules.TorchRead(p,100);assert(count==3 and left==150 and #wear==2)
 count,wear,left=Rules.TorchRead(p,200);assert(count==3 and left==50 and wear[2]==210)
 Rules.TorchWrite(p,count,wear);assert(not attrs.TorchBurnUntil and Rules.TorchFraction(p)==50/300)
 attrs.TorchBurnUntil=240;count,wear,left=Rules.TorchRead(p,250)
 assert(count==2 and left==210 and #wear==1,"Burnout consumes exactly one worn torch")
 local n,w=Rules.TorchStock(4,"nan,inf,-1,0,400,150,75,90,95,99")
 assert(n==4 and #w==4 and w[1]==75,"Malformed wear must not overfill or corrupt a stack")
 local _,legacy=Rules.TorchStock(5,nil);assert(#legacy==0,"Legacy torches start full")
 assert(Config.Torch.HeldSeconds==300 and Config.Torch.PlacedMultiplier==5 and Config.Torch.FlickerSeconds==150 and Config.Torch.HeldFlickerSeconds==30)
 print("PASS torch exact elapsed burn, partial identity, pause, burnout, legacy/invalid wear and5x placed timing")
end

do
 local p={a={EnergyDrinks=2}}
 function p:GetAttribute(k)return self.a[k]end
 function p:SetAttribute(k,v)self.a[k]=v end
 for i=1,8 do assert(Rules.DrinkCharges(p)==4-(i-1)%4);assert(Rules.SpendDrink(p)) end
 assert(p.a.EnergyDrinks==0 and not Rules.SpendDrink(p))
 p.a={EnergyDrinks=4,DrinkOneUse=1,DrinkTwoUses=1,DrinkThreeUses=1}
 for _,n in {1,2,1,3,2,1,4,3,2,1} do assert(Rules.DrinkCharges(p)==n);Rules.SpendDrink(p) end
 local w=Rules.DrinkWear(2,1,9,-1);assert(w[1]==1 and w[2]==1 and w[3]==0)
 print('PASS four-use drinks, mixed wear priority, legacy fresh cans and invalid wear normalization')
end

-- All 462 progression pairs: exact requested formula, eligibility and head parity.
assert(#Config.OreOrder==21 and #Config.PickaxeOrder==22 and #Config.HeadOrder==22)
for P,id in Config.PickaxeOrder do
 local pick=Config.Pickaxes[id];local head=Config.Heads[Config.HeadOrder[P]]
 assert(pick.Tier==P and head.Tier==P and head.Strength==P*5)
 for O,ore in Config.OreOrder do
  local expected=0
  if P>=O then
   local progress=math.max(0,P-3)/19
   expected=1+math.floor((1.3+1.2*progress)*math.max(0,P-O-(1.2+1.3*progress))^0.58)
  end
  local actual=Rules.Yield(pick.Strength,ore)
  assert(actual==expected and actual%1==0 and Rules.Yield(head.Strength,ore)==actual)
  if O>1 then assert(actual<=Rules.Yield(pick.Strength,Config.OreOrder[O-1])) end
 end
end
assert(Rules.Yield(110,"Diamond")==1 and Rules.Yield(105,"Diamond")==1)
print("PASS all 462 tier pairs, exact diminishing returns, head parity and whole-number yields")
local specialLevels={2,10,40,74,104,134,164}
for group,level in ipairs(specialLevels) do
 local tier=group*3
 local pick=Config.Pickaxes[Config.ShopPickaxeOrder[tier+group]]
 local first=Config.Pickaxes[Config.PickaxeOrder[tier-2]]
 local second=Config.Pickaxes[Config.PickaxeOrder[tier-1]]
 local previous=Config.Pickaxes[Config.PickaxeOrder[tier]]
 local following=Config.Pickaxes[Config.PickaxeOrder[tier+1]]
 assert(pick.RequiredLevel==level and pick.MiningXPMultiplier==2)
 assert(pick.Strength==(previous.Strength+following.Strength)/2)
 assert(pick.Durability==2*previous.Durability and pick.EnergyCost==first.EnergyCost)
 assert(pick.MiningDuration==(first.MiningDuration+second.MiningDuration)/2)
 assert(Rules.Yield(pick.Strength,Config.OreOrder[tier])>0)
 if Config.OreOrder[tier+1] then assert(Rules.Yield(pick.Strength,Config.OreOrder[tier+1])==0) end
end
assert(#Config.ShopPickaxeOrder==29 and Config.ShopPickaxeOrder[29]==Config.PickaxeOrder[22])
print("PASS special pickaxe placement, stats and ore caps")
