-- Actual server miner/economy methods against isolated instance stubs.
local function minerPlayer()
 local p=node("Player");p.leaderstats={Cash={Value=1000000}}
 for _,name in {"Inventory","Warehouse","Pickaxes","Miners","Placements"} do p[name]=node("Folder");p[name].Name=name;p[name].Parent=p end
 for ore in Config.Ores do
  for _,f in {p.Inventory,p.Warehouse} do local v=node("IntValue");v.Name=ore;v.Value=f==p.Warehouse and 100000 or 0;v.Parent=f;f[ore]=v end
 end
 p:SetAttribute("XP",Progression.XPForLevel(Config.MaxPlayerLevel));p:SetAttribute("ProfileReady",true);return p
end
local pads=node("Folder");local map=node("Folder");map.Name="MiningValley";pads.Name="MinerSpots";pads.Parent=map
for _,id in {"Clay_1","Clay_2"} do local pad=node("Part");pad.Name=id;pad:SetAttribute("OreType","Clay");pad.Parent=pads end
workspace={FindFirstChild=function(_,name)return name=="MiningValley" and map end}
local nearby=true;local collecting=false
Mining.Near=function(_,_,range) return range==5 and collecting or range~=5 and nearby end
local p=minerPlayer();local key="H1|E1|B1|F1";local double="H1|E1|B1|F2"
local cash=p.leaderstats.Cash.Value
assert(not select(2,Economy.PurchaseMiner(p,double)) and p.leaderstats.Cash.Value==cash,"Unpaid double frame")
p:SetAttribute("DoubleFrames",1);p.Warehouse.Clay.Value=0
assert(not select(2,Economy.PurchaseMiner(p,double)) and p:GetAttribute("DoubleFrames")==1,"Failed build consumed paid frame")
p.Warehouse.Clay.Value=100000
local _,single=Economy.PurchaseMiner(p,key);local _,twin=Economy.PurchaseMiner(p,double)
assert(single and twin and p:GetAttribute("DoubleFrames")==0)
assert(Rules.Resale(single)==300 and Rules.Resale(twin)==337,"Resale counts only paid cash")
assert(Miners.Swap(p,"Clay_1",single.Name)=="Miner installed.")
assert(Miners.Swap(p,"Clay_2",twin.Name)=="Miner installed.")
local xp=p:GetAttribute("XP");Miners.Tick(p,4)
local a=p.Placements:FindFirstChild("Clay_1");local b=p.Placements:FindFirstChild("Clay_2")
assert(a:GetAttribute("Stored")==1 and b:GetAttribute("Stored")==2 and p:GetAttribute("XP")==xp,"Double frame production/no machine XP")
assert(a:GetAttribute("HeadDurability")==b:GetAttribute("HeadDurability"),"Matched heads wear together")
assert(not p:GetAttribute('QuestCollected'),'Production without collection must not count')
collecting=true;Miners.Tick(p,0);assert(p:GetAttribute('QuestCollected')==3,'Only ores collected from miners count');collecting=false
a:SetAttribute("HeadDurability",0);b:SetAttribute("HeadDurability",0)
assert(Miners.Repair(p,"Clay_1"):find("wrench") and a:GetAttribute("HeadDurability")==0)
local denied=minerPlayer();denied.leaderstats.Cash.Value=0;Economy.BuySpanner(denied);assert(not denied:GetAttribute("SpannerTipTriggered"),"Failed wrench purchase must not trigger tutorial")
Economy.BuySpanner(p);assert(p:GetAttribute("SpannerUses")==10 and p:GetAttribute("SpannerTipTriggered")==true,"Buying first wrench triggers repair tutorial")
nearby=false;Miners.Repair(p,"Clay_1");assert(p:GetAttribute("SpannerUses")==10,"Remote repair spent charge")
nearby=true;p.Warehouse.Clay.Value=0;assert(Miners.Repair(p,"Clay_1"):find("Clay ×1",1,true),"Missing repair ore feedback");assert(p:GetAttribute("SpannerUses")==10,"No-ore repair spent charge")
p.Warehouse.Clay.Value=1000;Miners.Repair(p,"Clay_1");local after=p.Warehouse.Clay.Value
assert(p:GetAttribute("SpannerUses")==9 and after==994)
Miners.Repair(p,"Clay_1");assert(p:GetAttribute("SpannerUses")==9,"Full repair spent charge")
Miners.Repair(p,"Clay_2");assert(p:GetAttribute("SpannerUses")==8 and p.Warehouse.Clay.Value==after-12,"Twin repair uses double ores but one charge")
for _=1,8 do b:SetAttribute("HeadDurability",0);Miners.Repair(p,"Clay_2") end
assert(p:GetAttribute("SpannerUses")==0,"Spanner must last exactly ten repairs")
a:SetAttribute("HeadDurability",0);Miners.Repair(p,"Clay_1");assert(a:GetAttribute("HeadDurability")==0,"Broken spanner repaired")
Miners.Swap(p,"Clay_2","");local returned=p.Miners:GetChildren()[1];assert(Rules.Resale(returned)==337,"Placement/retrieval lost price")
returned:SetAttribute("HeadDurability",0)
-- Above 2^53 a full wallet cannot register a small sale, so the guard is only checkable below it.
if Config.CashMax<2^53 then p.leaderstats.Cash.Value=Config.CashMax;Economy.SellMiner(p,returned.Name);assert(p.Miners:FindFirstChild(returned.Name),"Wallet-full sale destroyed miner") end
p.leaderstats.Cash.Value=100000
local expected=Rules.Resale(returned);local before=p.leaderstats.Cash.Value
Economy.SellMiner(p,returned.Name);assert(p.leaderstats.Cash.Value==before+expected)
Economy.SellMiner(p,returned.Name);assert(p.leaderstats.Cash.Value==before+expected,"Duplicate resale")
local _,editable=Economy.PurchaseMiner(p,key);editable:SetAttribute("HeadDurability",19)
Economy.EditMiner(p,editable.Name,"H1|E2|B1|F1")
assert(editable:GetAttribute("HeadDurability")==19 and editable:GetAttribute("PaidEngine")==Config.Engines.E2.Price)
assert(Rules.Resale(editable)==math.floor((875+Config.Engines.E2.Price+625+500)/10),"Fitted-part payment history")
-- Every ore recipe is manually obtainable at the component's unlock level.
for _,defs in {Config.Heads,Config.Engines,Config.Baskets,Config.Frames} do for _,d in defs do
 assert((d.RequiredLevel or 10)<=Config.MaxPlayerLevel)
 local count=0
 for ore,n in d.Costs do
  count+=1;assert(n>0 and n%1==0)
  local available=false
  for _,pick in Config.Pickaxes do if pick.RequiredLevel<=(d.RequiredLevel or 10) and Rules.Yield(pick.Strength,ore)>0 then available=true end end
  assert(available and Config.Ores[ore].RequiredLevel<=(d.RequiredLevel or 10),"Unobtainable recipe: "..d.Name.." / "..ore)
 end
 if d.Interval or d.Capacity then assert(count>=2,"Engine/basket must need multiple ores") end
end end
print("PASS miner transactions: paid-frame guards, 2x production/repair, ten-charge spanners, historical resale, swapping and all recipe access")

local top=Rules.Quote("H22|E10|B10|F2");local total=0;for _,n in top.Ores do total+=n end
local maxBaseStorage=Config.WarehouseCapacity+2000+Config.Capacity+150
assert(total+1<=maxBaseStorage,"Top build must fit ordinary maximum bag/warehouse without a second storage purchase")

local upgradeLevels={}
for i=2,10 do
 local e,b=Config.Engines["E"..i].RequiredLevel,Config.Baskets["B"..i].RequiredLevel
 assert(e~=b and not upgradeLevels[e] and not upgradeLevels[b],"Stagger all later engine/basket tiers")
 upgradeLevels[e]=true;upgradeLevels[b]=true
 assert(e>Config.Engines["E"..(i-1)].RequiredLevel and b>Config.Baskets["B"..(i-1)].RequiredLevel)
end
assert(Config.Engines.E1.RequiredLevel==10 and Config.Baskets.B1.RequiredLevel==10)
