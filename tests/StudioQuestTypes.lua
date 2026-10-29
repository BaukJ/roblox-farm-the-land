-- SERVER disposable Play: synthetic quest wallet and a cloned walking rig only.
assert(game:GetService('RunService'):IsStudio())
local rules=require(game.ReplicatedStorage.Mining.QuestRules)
local module=Instance.new('ModuleScript');module.Name='QuestTypesAcceptance';module.Parent=game.ServerScriptService
local source=game.ServerScriptService.QuestService.Source
source=source:gsub('local Profiles=require%(script.Parent.ProfileStore%)',''):gsub('local Commerce=require%(script.Parent.CommerceService%)',''):gsub('local Drinks=require%(script.Parent.DrinkTools%)','')
module.Source=[==[
local Profiles={Save=function()return true end,GrantReward=function(_,grant)return grant()end}
local Commerce={RedeemGold=function(p)p.leaderstats.Cash.Value+=p:GetAttribute('GoldCredit') or 0;p:SetAttribute('GoldCredit',0)end}
local Drinks={Deliver=function()end}
]==]..source
local service=require(module)
local attributes=Instance.new('Folder');attributes.Name='QuestTypesData';attributes.Parent=game.ServerStorage
attributes:SetAttribute('ProfileReady',true);attributes:SetAttribute('XP',250000)
local p={UserId=42,Warehouse={},leaderstats={Cash={Value=0}}}
for ore in require(game.ReplicatedStorage.Mining.Config).Ores do p.Warehouse[ore]={Value=0} end
function p:GetAttribute(key)return attributes:GetAttribute(key)end
function p:SetAttribute(key,value)attributes:SetAttribute(key,value)end
function p:GetAttributeChangedSignal(key)return attributes:GetAttributeChangedSignal(key)end
function p:FindFirstChild(key)return self[key]end
local state=rules.Generate(42,math.floor(os.time()/86400),100)
local definitions={{'Pickaxe','Copper',1},{'Temple','-',1},{'Walk','-',12},{'Bread','-',1},{'Torch','-',1},{'Collect','-',4},{'Mine','-',10},{'Send','Clay',5},{'Rest','-',1},{'Deposit','-',10}}
for i,d in definitions do state.Rows[i]={Kind=d[1],Ore=d[2],Target=d[3],Reward=50,Progress=0,Claimed=false} end
p:SetAttribute('DailyQuests',rules.Encode(state));service.Bind(p)
p:SetAttribute('QuestBought_Wooden',1);task.wait(.1)
assert(rules.Decode(p:GetAttribute('DailyQuests')).Rows[1].Progress==0,'Wrong pickaxe')
for key,n in {QuestBought_Copper=1,QuestTemple=1,QuestBread=1,QuestTorch=1,QuestCollected=4,QuestMined_Clay=10,QuestBenchRecovered=1,QuestDeposited=10} do p:SetAttribute(key,n) end
task.wait(.2)
state=rules.Decode(p:GetAttribute('DailyQuests'))
for _,i in {1,2,4,5,6,7,9,10} do assert(state.Rows[i].Progress==state.Rows[i].Target,'Signal '..i) end
-- Exercise the actual server adapter against a separate, server-owned grounded rig.
local original=game.Players:GetPlayers()[1].Character;local archivable=original.Archivable;original.Archivable=true
local rig=original:Clone();original.Archivable=archivable;rig.Name='QuestWalkingFixture'
for _,v in rig:GetDescendants() do if v:IsA('LuaSourceContainer') or v:IsA('Tool') then v:Destroy() end end
rig.Parent=workspace;rig:PivotTo(CFrame.new(15,5,90));rig.HumanoidRootPart:SetNetworkOwner(nil)
p.Character=rig;task.wait(1);service.Walk(p,.25)
local humanoid=rig:FindFirstChildOfClass('Humanoid');humanoid.WalkSpeed=16;humanoid:MoveTo(rig.HumanoidRootPart.Position+Vector3.new(18,0,0))
for _=1,16 do task.wait(.25);service.Walk(p,.25) end
state=rules.Decode(p:GetAttribute('DailyQuests'));assert(state.Rows[3].Progress>0,'Grounded walking did not count')
p:SetAttribute('StudioFlying',true);local walked=state.Rows[3].Progress
humanoid:MoveTo(rig.HumanoidRootPart.Position+Vector3.new(9,0,0))
for _=1,5 do task.wait(.25);service.Walk(p,.25) end
assert(rules.Decode(p:GetAttribute('DailyQuests')).Rows[3].Progress==walked,'Flying counts')
rig:Destroy();p.Character=nil;p:SetAttribute('StudioFlying',false)
service.Record(p,'Walk',nil,100);p.Warehouse.Clay.Value=5
for i=1,10 do service.Claim(p,i) end
assert(rules.Claimed(rules.Decode(p:GetAttribute('DailyQuests')))==10)
local _,reward=service.Claim(p,'Chest');assert(reward and reward.Kind=='SmallChest')
service.Cleanup(p);attributes:Destroy();module:Destroy()
print('PASS native expanded quest signals, exact pickaxe matching, grounded cloned-rig steps, flying exclusion, claims and chest; no real profile grants')
