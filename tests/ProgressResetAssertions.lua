local farmMode=Config.FarmMode
Config.FarmMode=false
local p=player()
for _,name in {"Inventory","Warehouse"} do
 for id in Config.Ores do local v=Instance.new("IntValue");v.Name=id;v.Value=8;v.Parent=p[name];p[name][id]=v end
end
for _,key in {"XP","QuestSold","QuestMined_Clay","BenchVisits","SpannerUses","SpiderLegs","Torches","EnergyDrinks","Bread","MinecartX"} do p:SetAttribute(key,88) end
for _,tip in {"Energy","Bread","Deposit","Break","Daily","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse","RubbishBin"} do
 p:SetAttribute(tip.."TipTriggered",true);p:SetAttribute(tip.."TipSeen",true)
end
local retained={AdventYear=2026,AdventClaims=31,SecondPouchOwned=true,DoubleShelvesOwned=true,DoubleXPOwned=true,DoubleFrames=7,PendingEnergyDrinks=4,PendingTeleportCrystals=3,GoldCredit=200,OnboardingAnalyticsStep=3}
for k,v in retained do p:SetAttribute(k,v) end
local calls={}
local reloads=0
function p:LoadCharacterAsync()
 reloads+=1
 local character=Instance.new("Model")
 function character:WaitForChild(k)return self:FindFirstChild(k)end
 local root=Instance.new("Part");root.Name="HumanoidRootPart";root.Anchored=true;root.Parent=character
 local h=Instance.new("Humanoid");h.Name="Humanoid";h.Health=20;h.MaxHealth=100;h.Sit=true;h.PlatformStand=true;h.Parent=character
 self.Character=character
end
p:SetAttribute("FutureFeatureTipTriggered",true);p:SetAttribute("FutureFeatureTipSeen",true)
local function called(name) return function() calls[name]=true end end
local modules={QuestService={Cleanup=called("QuestCleanup"),Bind=called("QuestBind")},MinecartService={Cleanup=called("CartCleanup")},MiningController={Stop=called("Stop")},MinerConstruction={Cancel=called("Cancel")},PlayerPosition={Forget=called("Position")},BagItems=Items,MiningService={Cleanup=called("Mining")},SprintService={Reset=called("Energy")},ShopService={Give=called("Tools")},HipBags={Update=called("Bags")},ProfileStore={Save=called("Save")}}
local script={Parent=setmetatable({},{__index=function(_,k)return k end})}
local require=function(id)return assert(modules[id],id)end
local task={spawn=function(f)f()end,wait=function()calls.Waited=true end}
local Reset=resetFactory(script,require,task)
assert(Reset.Execute(p))
assert(reloads==1)
local character=p.Character;local root=character:FindFirstChild("HumanoidRootPart");local h=character:FindFirstChild("Humanoid")
assert(root.CFrame.X==0 and root.CFrame.Y==4 and root.CFrame.Z==110 and not root.Anchored)
assert(root.AssemblyLinearVelocity==Vector3.zero and root.AssemblyAngularVelocity==Vector3.zero)
assert(h.Health==100 and not h.Sit and not h.PlatformStand)
assert(p:GetAttribute("ProfileReady") and p:GetAttribute("XP")==0 and p.leaderstats.Cash.Value==5)
assert(p:GetAttribute("GameplayResetVersion")==1 and p:GetAttribute("TutorialStep")==0 and p:GetAttribute("TutorialSeenStep")==-1)
for k,v in p:GetAttributes() do if k:match("TipSeen$") or k:match("TipTriggered$") then assert(v==false,k) end end
for _,key in {"QuestSold","QuestMined_Clay","BenchVisits","SpannerUses","SpiderLegs","Torches","EnergyDrinks","Bread"} do assert(p:GetAttribute(key)==0,key) end
for k,v in retained do assert(p:GetAttribute(k)==v,"Lost paid balance: "..k) end
for _,v in p.Inventory:GetChildren() do assert(v.Value==0) end
for _,v in p.Warehouse:GetChildren() do assert(v.Value==0) end
for _,name in {"QuestCleanup","QuestBind","CartCleanup","Stop","Cancel","Position","Mining","Energy","Tools","Bags","Save"} do assert(calls[name],name) end
assert(Reset.Execute(p));assert(p:GetAttribute("GameplayResetVersion")==2 and p.Character~=character and reloads==2)
local load=p.LoadCharacterAsync
p.LoadCharacterAsync=function()error("Synthetic avatar service outage")end
assert(Reset.Respawn(p) and calls.Waited,"Live-rig fallback must unseat/return to spawn on avatar service failure")
p.Character:FindFirstChild("Humanoid").Health=0;assert(not Reset.Respawn(p),"Dead-rig failure must not report successful respawn")
p.LoadCharacterAsync=load
print("PASS actual gameplay reset: carried items/drink wear, every tutorial flag, quest counters, cart cleanup, paid balances and repeat reset")

Config.FarmMode=farmMode
if farmMode then
 local farmPlayer=player()
 local resetFarm=false
 modules.FarmService={Reset=function(target)
  assert(target==farmPlayer)
  if not resetFarm then return false end
  target.leaderstats.Cash.Value=10
  return true
 end}
 farmPlayer.LoadCharacterAsync=p.LoadCharacterAsync
 farmPlayer:SetAttribute("Gems",120)
 farmPlayer:SetAttribute("EnergyDrinks",3)
 farmPlayer:SetAttribute("SecondPouchRank",2)
 assert(Reset.Execute(farmPlayer)==nil and farmPlayer.Character==nil)
 resetFarm=true
 assert(Reset.Execute(farmPlayer) and farmPlayer.leaderstats.Cash.Value==10)
 assert(farmPlayer:GetAttribute("Gems")==120 and farmPlayer:GetAttribute("EnergyDrinks")==3)
 assert(farmPlayer:GetAttribute("SecondPouchRank")==2 and farmPlayer:GetAttribute("ProfileReady"))
 print("PASS farm reset dispatch and retained gem purchases")
end
