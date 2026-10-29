-- SERVER disposable Play: actual coin purchase logic, isolated player data and save stub.
assert(game:GetService('RunService'):IsStudio())
local rules=require(game.ReplicatedStorage.Mining.QuestRules)
local config=require(game.ReplicatedStorage.Mining.Config)
local module=Instance.new('ModuleScript');module.Name='PedlarQuestAcceptance';module.Parent=game.ServerScriptService
local source=game.ServerScriptService.CommerceService.Source
source=source:gsub('local Profiles=require%(script.Parent.ProfileStore%)','local Profiles={Save=function()return true end}')
source=source:gsub('local Shop=require%(script.Parent.ShopService%)','local Shop={Near=function()return true end}')
module.Source=source;local commerce=require(module)
local data=Instance.new('Folder');data.Name='PedlarQuestFixture';data.Parent=game.ServerStorage
local p={UserId=42,leaderstats={Cash={Value=10000}}}
for _,name in {'Inventory','Warehouse','Pickaxes','Miners'} do local f=Instance.new('Folder');f.Name=name;f.Parent=data;p[name]=f end
for ore in config.Ores do for _,f in {p.Inventory,p.Warehouse} do local n=Instance.new('IntValue');n.Name=ore;n.Parent=f end end
function p:GetAttribute(key)return data:GetAttribute(key)end
function p:SetAttribute(key,value)data:SetAttribute(key,value)end
function p:FindFirstChild(key)return self[key]end
function p:FindFirstChildOfClass()return nil end
p:SetAttribute('ProfileReady',true);p:SetAttribute('XP',1000)
local function journal()
 local state=rules.Generate(42,math.floor(os.time()/86400),8)
 state.Rows[1]={Kind='Pedlar',Ore='-',Target=1,Reward=100,Progress=0,Claimed=false}
 p:SetAttribute('DailyQuests',rules.Encode(state))
end
local function progress()return rules.Decode(p:GetAttribute('DailyQuests')).Rows[1].Progress end
journal();commerce.RequestBread(p,false);assert(progress()==0,'Item shop does not count')
commerce.RequestBread(p,true);assert(progress()==1,'Pedlar bread counts')
journal();p.leaderstats.Cash.Value=0;commerce.RequestBread(p,true);assert(progress()==0,'Failed bread purchase counts')
p.leaderstats.Cash.Value=10000;p.Warehouse.Coal.Value=10
require(game.ServerScriptService.TorchesService).Buy(p,true);assert(progress()==1 and p:GetAttribute('Torches')==1 and p.Warehouse.Coal.Value==5,'Pedlar torch counts')
journal();p.leaderstats.Cash.Value=0;require(game.ServerScriptService.TorchesService).Buy(p,true);assert(progress()==0,'Failed torch purchase counts')
data:Destroy();module:Destroy()
print('PASS native pedlar bread/torch quest progress and failed/item-shop exclusions; synthetic data only, no paid prompts')
