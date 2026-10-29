-- SERVER disposable Studio Play. Fake rankings on a separate board; no live stores/profiles.
assert(game:GetService('RunService'):IsStudio())
local real=workspace.MiningValley['Village leaderboard']
local fixture=Instance.new('Folder');fixture.Name='WealthBoardFixture';fixture.Parent=workspace
local board=real:Clone();board:PivotTo(board:GetPivot()+Vector3.new(0,80,0));board.Parent=fixture
board:SetAttribute('PreviewFrame',real:GetAttribute('BoardFrame')+Vector3.new(0,80,0))
for _,v in board:GetDescendants() do if v:IsA('BasePart') then v.CanCollide=false end end
local module=Instance.new('ModuleScript');module.Name='WealthAcceptance';module.Parent=game.ServerScriptService
local source=game.ServerScriptService.WealthLeaderboard.Source
source=source:gsub('local Players=game:GetService%("Players"%)',''):gsub('local Stores=game:GetService%("DataStoreService"%)',''):gsub('local Run=game:GetService%("RunService"%)',''):gsub('local Profiles=require%(script.Parent.ProfileStore%)','')
module.Source=[==[
local board=workspace.WealthBoardFixture['Village leaderboard']
local list={}
for i=1,12 do
 local p={UserId=i,Name=i==1 and string.rep('W',20) or 'VillageMiner'..i,Parent=true}
 local cash={Value=i==1 and 1234567 or 999999-(i-2)*56789}
 function p:GetAttribute(key)return key=="XP" and 100000 or key=="ProfileReady" end
 function p:FindFirstChild()return {FindFirstChild=function()return cash end}end
 table.insert(list,p)
end
local Players={GetPlayers=function()return list end,GetNameFromUserIdAsync=function(_,id)return id==101 and 'OldProspector' or 'WanderingMiner'..id end}
local entries={{key='101',value=1234567890123},{key='102',value=7654321},{key='1',value=999999999}}
local store={GetSortedAsync=function()return {GetCurrentPage=function()return entries end}end,SetAsync=function()error('Fixture must not write')end}
local Stores={GetDataStore=function()return {GetAsync=function()return {Data={XP=200000}}end}end,GetOrderedDataStore=function()return store end}
local Profiles={OnSaved=function()end};local Run={IsStudio=function()return false end}
local task={spawn=function()end,wait=function()end}
local map={FindFirstChild=function()return board end}
local workspace={FindFirstChild=function()return map end,WaitForChild=function()return map end}
]==]..source
local service=require(module);service.Start();assert(service.Refresh());service.Render()
assert(board.Server.Notice.Row1.PlayerName.Text==string.rep('W',20))
assert(board.Server.Notice.Row1.Money.Text=='1.23m')
assert(board.Server.Notice.Row2.Money.Text=='1m','Suffix rollover')
assert(board.AllTime.Notice.Row1.PlayerName.Text=='OldProspector' and board.AllTime.Notice.Row1.Money.Text=='1.23t')
assert(board.Server.Notice.Row10.PlayerName.Text~='' and not board.AllTime.Notice.Status.Visible)
assert(board.Server.Notice.Row1.Level.Text~='' and board.AllTime.Notice.Row1.Level.Text~='—')
module:Destroy()
print('PASS native board rows: ten per list, offline names, local-current override, long names, three significant figures and suffix rollover; no live writes')
