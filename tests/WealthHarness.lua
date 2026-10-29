local profileFail=false;local rows={};local studio=false;local writeFail=false;local readFail=false;local writes={};local stored={};local queueDuringWrite
local store={}
function store:SetAsync(key,value)
 if writeFail then error('write unavailable') end
 table.insert(writes,{key,value});stored[key]=value
 if queueDuringWrite then local fn=queueDuringWrite;queueDuringWrite=nil;fn() end
end
function store:GetSortedAsync(ascending,size,min)
 assert(ascending==false and size==50 and min==0)
 if readFail then error('read unavailable') end
 return {GetCurrentPage=function()return rows end}
end
local list={};local Players={GetPlayers=function()return list end,GetNameFromUserIdAsync=function(_,id)return 'Miner'..id end}
local Profiles={OnSaved=function(fn)ProfilesCallback=fn end}
local function sheet()
 local s={Status={}}
 for i=1,10 do s['Row'..i]={PlayerName={},Money={},Level={}} end
 return {Notice=s}
end
local board={Server=sheet(),AllTime=sheet()}
local map={FindFirstChild=function(_,name) if name=='Village leaderboard' then return board end end}
local workspace={FindFirstChild=function()return map end,WaitForChild=function()return map end}
local Board={Upgrade=function()error('Existing board must be retained')end}
local Run={IsStudio=function()return studio end}
local game={GetService=function(_,name)
 if name=='Players' then return Players elseif name=='RunService' then return Run
 elseif name=='DataStoreService' then return {GetDataStore=function()return {GetAsync=function()if profileFail then error("profile unavailable") end;return {Data={XP=100000}}end}end,GetOrderedDataStore=function(_,name)assert(name=='MiningValley_Wealth_v1');return store end} end
end}
local task={spawn=function()end,wait=function()end}
local function player(id,cash,ready)
 local p={UserId=id,Name='Miner'..id,Parent=true,Ready=ready~=false,Cash={Value=cash}}
 function p:GetAttribute(key)return key=="XP" and (self.XP or 0) or key=="ProfileReady" and self.Ready end
 function p:FindFirstChild()return {FindFirstChild=function()return self.Cash end}end
 return p
end
local function run(Service)
 local a,b=player(1,123456),player(2,900000);local loading=player(3,1e9,false);list={a,b,loading}
 a.XP=100000;Service.Start();Service.Render()
 assert(board.Server.Notice.Row1.PlayerName.Text=='Miner2' and board.Server.Notice.Row1.Money.Text=='900k')
 assert(board.AllTime.Notice.Status.Visible,'Global must not pretend an unqueried list succeeded')
 rows={{key='9',value=1000000},{key='1',value=1e9},{key='bad',value=5000}};assert(Service.Refresh());Service.Render()
 assert(board.AllTime.Notice.Row1.PlayerName.Text=='Miner9','Current local wallet overrides stale global score')
 assert(board.AllTime.Notice.Row2.PlayerName.Text=='Miner2')
 assert(board.Server.Notice.Row2.Level.Text==tostring(Progression.PlayerLevel(a)))
 assert(board.AllTime.Notice.Row1.Level.Text==board.Server.Notice.Row2.Level.Text,'Offline XP level')
 profileFail=true;assert(Service.Refresh());Service.Render();assert(board.AllTime.Notice.Row1.Level.Text==tostring(Progression.PlayerLevel(a)),"Level read failure retains last value");profileFail=false
 b.Cash.Value=10;Service.Render();assert(board.Server.Notice.Row1.PlayerName.Text=='Miner1','Spending lowers a rank')
 list={a};Service.Render();assert(board.Server.Notice.Row2.PlayerName.Text=='','Departed players disappear')
 readFail=true;assert(not Service.Refresh());Service.Render();assert(board.AllTime.Notice.Row1.PlayerName.Text=='Miner9','Failed fetch retains last good list')
 ProfilesCallback(7,500,true);assert(stored['7']==500)
 ProfilesCallback(7,20,true);assert(stored['7']==20,'Global is current money, never maximum/lifetime earnings')
 writeFail=true;ProfilesCallback(8,60,true);assert(stored['8']==nil)
 writeFail=false;Service.Flush();assert(stored['8']==60,'Failed writes retry')
 queueDuringWrite=function()ProfilesCallback(10,50,false)end
 ProfilesCallback(10,900,true);ProfilesCallback(10,50,true);assert(stored['10']==50,'New snapshot during an in-flight write is retained')
 studio=true;ProfilesCallback(11,999,true);assert(stored['11']==nil,'Studio never writes live global scores')
 for _,bad in {{0,5},{1,-1},{1,0/0},{1,1.5}} do assert(not Rules.Valid(bad[1],bad[2])) end
 local ties=Rules.Top({{UserId=5,Cash=100},{UserId=4,Cash=100}},{{UserId=5,Cash=0}},10)
 assert(ties[1].UserId==4 and ties[2].Cash==0,'Stable ties and authoritative decreases')
 local many={};for i=1,20 do table.insert(many,{UserId=i,Cash=i,Level=100-i}) end;local ten=Rules.Top(many,{},10);assert(#ten==10 and ten[1].UserId==20 and ten[10].UserId==11 and ten[1].Level==80,'Only ten, ranked by balance rather than level')
 print('PASS wealth lists: current-wallet ranking, local overrides, joins/leaves/loading, cached failures, decreasing durable scores, retry, in-flight snapshots and Studio isolation')
end
