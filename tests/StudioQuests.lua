-- SERVER, disposable Studio Play. Synthetic player proxy only; no real grants/stores.
assert(game:GetService('RunService'):IsStudio())
local root=Instance.new('Folder');root.Name='QuestAcceptance';root.Parent=game.ServerStorage
local module=Instance.new('ModuleScript');module.Name='QuestAcceptance';module.Parent=game.ServerScriptService
local source=game.ServerScriptService.QuestService.Source
source=source:gsub('local Profiles=require%(script.Parent.ProfileStore%)',''):gsub('local Commerce=require%(script.Parent.CommerceService%)',''):gsub('local Drinks=require%(script.Parent.DrinkTools%)','')
module.Source=[==[
local Profiles={Save=function()return true end,GrantReward=function(_,grant)return grant()end}
local Commerce={RedeemGold=function(p)p.leaderstats.Cash.Value+=p:GetAttribute('GoldCredit') or 0;p:SetAttribute('GoldCredit',0)end}
local Drinks={Deliver=function()end}
]==]..source
local service=require(module)
local attributes=Instance.new('Folder');attributes.Parent=root;attributes:SetAttribute('ProfileReady',true);attributes:SetAttribute('XP',1000)
local p={UserId=42,Warehouse={},leaderstats={Cash={Value=0}}}
for ore in require(game.ReplicatedStorage.Mining.Config).Ores do p.Warehouse[ore]={Value=0} end
function p:GetAttribute(key)return attributes:GetAttribute(key)end
function p:SetAttribute(key,value)attributes:SetAttribute(key,value)end
function p:GetAttributeChangedSignal(key)return attributes:GetAttributeChangedSignal(key)end
function p:FindFirstChild(key)return self[key]end
service.Bind(p)
p:SetAttribute('QuestMined_Clay',7);p:SetAttribute('QuestSold',8);p:SetAttribute('QuestDeposited',10);p:SetAttribute('QuestBenchRecovered',1)
task.wait(.2)
local rules=require(game.ReplicatedStorage.Mining.QuestRules)
local state=assert(rules.Decode(p:GetAttribute('DailyQuests')))
local sendIndex
local hasSend=false;for _,q in state.Rows do if q.Kind=="Send" then hasSend=true end end
if not hasSend then state.Rows[10]={Kind="Send",Ore="Clay",Target=5,Reward=30,Progress=0,Claimed=false};p:SetAttribute("DailyQuests",rules.Encode(state)) end
for i,q in state.Rows do
 if q.Kind=='Mine' then assert(q.Progress==7) end
 if q.Kind=='Sell' then assert(q.Progress==8) end
 if q.Kind=='Deposit' then assert(q.Progress==10) end
 if q.Kind=='Rest' then assert(q.Progress==1) end
 if q.Kind=='Send' then sendIndex=i end
end
local send=state.Rows[sendIndex];p.Warehouse[send.Ore].Value=send.Target
service.Claim(p,sendIndex);assert(p.Warehouse[send.Ore].Value==0 and p:GetAttribute("Gems")==rules.RewardGems(send) and p.leaderstats.Cash.Value==0)
service.Claim(p,sendIndex);assert(p:GetAttribute("Gems")==rules.RewardGems(send) and p.leaderstats.Cash.Value==0)
local _,early=service.Claim(p,'Chest');assert(not early)
state=rules.Decode(p:GetAttribute('DailyQuests'))
for _,q in state.Rows do q.Progress=q.Target;if q.Kind=='Send' then p.Warehouse[q.Ore].Value=q.Target end end
p:SetAttribute('DailyQuests',rules.Encode(state))
for i=1,10 do service.Claim(p,i) end
local _,reward=service.Claim(p,'Chest');assert(reward and reward.Gems==100 and reward.Kind=='SmallChest' and reward.Orbs==1)
local _,twice=service.Claim(p,'Chest');assert(not twice)
service.Cleanup(p);root:Destroy();module:Destroy()
print('PASS native quest progress signals, ten claims, exact warehouse spend, replay guards and small chest; synthetic data only')
