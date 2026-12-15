local farmMode=Config.FarmMode
Config.FarmMode=false
-- Run the mining rules against the real core modules, then put the game's own features back.
local gameFeatures=table.clone(Config.Features)
for key,value in {Energy=true,Consumables=true,Crops=false,SavedToolbelt=true,RebirthRanks=false,CoinRewards=false,FractionalCoins=false,LegacyGems=true,PaidCoinTracking=false,CoinPacks=false} do Config.Features[key]=value end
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
for key,value in gameFeatures do Config.Features[key]=value end
if farmMode then
 local farmPlayer=player()
 local stock=Instance.new("IntValue");stock.Value=10
 farmPlayer.FarmBag={GetChildren=function() return {stock} end}
 local active={}
 -- Fixed rebirth numbers; everything else, such as the bonus tables, comes from the real catalog.
 local catalog=setmetatable({StartingCoins=10,RebirthTokens=function(coins) return coins>=10000000 and 5 or 0 end,FormatCoins=tostring},{__index=FarmCatalog})
 local function newData()
	return {Tutorial=Tutorial.Complete,Bonuses={},YieldBonuses={},HarvestBonuses={},GrowTimeBonuses={},HarvestTimeBonuses={},Owned=5,ExtraPlots={},Crops={},Drops={},Cleared={},FarmerPreference="HighestValue",Farmers={},FarmerPlots={},FarmerSales={},Tokens=0,Rebirths=0}
 end
 local free=0
 local grants=0
 modules.ProfileStore.GrantReward=function(target,grant)
  assert(target==farmPlayer and grant())
  grants+=1
  return false -- A save can fail after the item and claim flag were applied.
 end
 local farm=farmFactory({},active,catalog,{Start=5},called("PlotAppearance"),called("FarmClear"),
  newData,called("FarmFrontier"),called("FarmState"),{Reset=called("FarmEnergy")},function() return free end,require,script)
 modules.FarmService=farm
 modules.DrinkTools={Sync=called("DrinkTools")}
 modules.SecondBagService={Sync=called("SecondBag")}
 modules.CommerceService={Sync=called("Commerce")}
 farmPlayer.LoadCharacterAsync=p.LoadCharacterAsync
 local cleared={Gems=120,EnergyDrinks=3,DrinkOneUse=1,SecondPouchRank=2,PendingEnergyDrinks=2,
  TeleportCrystals=2,TeleportOrbOneCharge=1,PendingTeleportCrystals=3,DoubleFrames=2,PendingPickaxe_Emberfang=1}
 for key in Config.FarmWateringCans do cleared[key]=12 end
 local unlocks={"GemPouchOwned","GemShelvesOwned","SecondPouchOwned","DoubleShelvesOwned"}
 for key,value in cleared do farmPlayer:SetAttribute(key,value) end
 for _,key in unlocks do farmPlayer:SetAttribute(key,true) end
 farmPlayer:SetAttribute("FarmPaidCoins",250)
 farmPlayer:SetAttribute("FarmPaidGoldCredit",10)
 farmPlayer:SetAttribute("GoldCredit",10)
 farmPlayer:SetAttribute("DoubleXPOwned",true)
 farmPlayer:SetAttribute("AdventClaims",31)
 assert(Reset.Execute(farmPlayer)==nil and farmPlayer.Character==nil and farmPlayer:GetAttribute("Gems")==120)
 local data=newData()
 data.Owned=8;data.Bonuses.Wheat=2;data.Tokens=5;data.Rebirths=1;data.RebirthEarned=10000000;data.StartingCoinsRank=0
 local runtime={Data=data,Map={FindFirstChild=function() return nil end}}
 active[farmPlayer]=runtime
 assert(farm.ClaimTutorial(farmPlayer):find("Free one Bag space") and grants==0)
 free=1
 assert(farm.ClaimTutorial(farmPlayer):find("Watering Can added") and grants==1)
 assert(data.TutorialRewardClaimed and farmPlayer:GetAttribute("WateringCanUses")==12+Config.FarmWateringCans.WateringCanUses.Uses)
 assert(not farm.ClaimTutorial(farmPlayer) and grants==1)
 cleared.WateringCanUses=farmPlayer:GetAttribute("WateringCanUses")
 farmPlayer.leaderstats.Cash.Value=10000250
 assert(farm.Rebirth(farmPlayer):find("Rebirth complete"))
 assert(runtime.Data==data and data.Tokens==6 and data.Rebirths==2 and data.Bonuses.Wheat==2)
 assert(farmPlayer.leaderstats.Cash.Value==10 and farmPlayer:GetAttribute("GoldCredit")==0)
 for _,key in {"FarmPaidCoins","FarmPaidGoldCredit"} do assert(farmPlayer:GetAttribute(key)==0,key) end
	data.RebirthEarned=10000000
	farmPlayer.leaderstats.Cash.Value=1000
	farmPlayer:SetAttribute("FarmPaidCoins",1000)
	farmPlayer:SetAttribute("FarmPaidGoldCredit",25)
	farmPlayer:SetAttribute("GoldCredit",25)
	farmPlayer:SetAttribute("Gems",Config.RebirthRules.DoubleGemCost)
	assert(farm.Rebirth(farmPlayer,true):find("Rebirth complete"))
	assert(data.Tokens==8 and farmPlayer.leaderstats.Cash.Value==10 and farmPlayer:GetAttribute("Gems")==0)
	assert(farmPlayer:GetAttribute("FarmPaidCoins")==0 and farmPlayer:GetAttribute("FarmPaidGoldCredit")==0 and farmPlayer:GetAttribute("GoldCredit")==0)
	cleared.Gems=0
 for key,value in cleared do assert(farmPlayer:GetAttribute(key)==value,"Rebirth changed "..key) end
 for _,key in unlocks do assert(farmPlayer:GetAttribute(key)==true,key) end
 assert(Reset.Execute(farmPlayer) and farmPlayer.leaderstats.Cash.Value==10 and stock.Value==0)
 assert(runtime.Data~=data and runtime.Data.Tokens==0 and runtime.Data.Rebirths==0 and next(runtime.Data.Bonuses)==nil)
 for key in cleared do assert(farmPlayer:GetAttribute(key)==0,"Reset retained "..key) end
 for _,key in unlocks do assert(farmPlayer:GetAttribute(key)==false,key) end
 for _,key in {"FarmPaidCoins","FarmPaidGoldCredit","GoldCredit"} do assert(farmPlayer:GetAttribute(key)==0,key) end
 assert(farmPlayer:GetAttribute("DoubleXPOwned") and farmPlayer:GetAttribute("AdventClaims")==31 and farmPlayer:GetAttribute("ProfileReady"))
 assert(calls.DrinkTools and calls.SecondBag and calls.Commerce)
 assert(Reset.Execute(farmPlayer) and farmPlayer.leaderstats.Cash.Value==10)
 print("PASS Farm rebirth clears carried coins and credits; admin reset clears Gem purchases and farm progress")
end
