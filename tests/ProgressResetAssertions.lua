local p=player()
for _,name in {"Inventory","Warehouse"} do
 for id in Config.Ores do local v=Instance.new("IntValue");v.Name=id;v.Value=8;v.Parent=p[name];p[name][id]=v end
end
for _,key in {"XP","QuestSold","QuestMined_Clay","BenchVisits","SpannerUses","SpiderLegs","Torches","EnergyDrinks","Bread","MinecartX"} do p:SetAttribute(key,88) end
for _,tip in {"Energy","Bread","Deposit","Break","Daily","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse","RubbishBin"} do
 p:SetAttribute(tip.."TipTriggered",true);p:SetAttribute(tip.."TipSeen",true)
end
local retained={SecondPouchOwned=true,DoubleShelvesOwned=true,DoubleXPOwned=true,DoubleFrames=7,PendingEnergyDrinks=4,PendingTeleportCrystals=3,GoldCredit=200,OnboardingAnalyticsStep=3}
for k,v in retained do p:SetAttribute(k,v) end
local calls={}
local function called(name) return function() calls[name]=true end end
local modules={QuestService={Cleanup=called("QuestCleanup"),Bind=called("QuestBind")},MinecartService={Cleanup=called("CartCleanup")},MiningController={Stop=called("Stop")},MinerConstruction={Cancel=called("Cancel")},PlayerPosition={Forget=called("Position")},BagItems=Items,MiningService={Cleanup=called("Mining")},SprintService={Reset=called("Energy")},ShopService={Give=called("Tools")},HipBags={Update=called("Bags")},ProfileStore={Save=called("Save")}}
local script={Parent=setmetatable({},{__index=function(_,k)return k end})}
local require=function(id)return assert(modules[id],id)end
local task={spawn=function(f)f()end}
local Reset=resetFactory(script,require,task)
Reset.Execute(p)
assert(p:GetAttribute("ProfileReady") and p:GetAttribute("XP")==0 and p.leaderstats.Cash.Value==5)
assert(p:GetAttribute("GameplayResetVersion")==1 and p:GetAttribute("TutorialStep")==0 and p:GetAttribute("TutorialSeenStep")==-1)
for k,v in p:GetAttributes() do if k:match("TipSeen$") or k:match("TipTriggered$") then assert(v==false,k) end end
for _,key in {"QuestSold","QuestMined_Clay","BenchVisits","SpannerUses","SpiderLegs","Torches","EnergyDrinks","Bread"} do assert(p:GetAttribute(key)==0,key) end
for k,v in retained do assert(p:GetAttribute(k)==v,"Lost paid balance: "..k) end
for _,v in p.Inventory:GetChildren() do assert(v.Value==0) end
for _,v in p.Warehouse:GetChildren() do assert(v.Value==0) end
for _,name in {"QuestCleanup","QuestBind","CartCleanup","Stop","Cancel","Position","Mining","Energy","Tools","Bags","Save"} do assert(calls[name],name) end
Reset.Execute(p);assert(p:GetAttribute("GameplayResetVersion")==2)
print("PASS actual gameplay reset: carried items/drink wear, every tutorial flag, quest counters, cart cleanup, paid balances and repeat reset")
