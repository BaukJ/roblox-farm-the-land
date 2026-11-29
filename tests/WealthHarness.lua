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
local list={};local notices={};local Players={GetPlayers=function()return list end,GetNameFromUserIdAsync=function(_,id)return 'Miner'..id end}
local Profiles={OnSaved=function(fn)ProfilesCallback=fn end}
local function sheet()
 local s={Status={}}
 for i=1,10 do s['Row'..i]={PlayerName={},Money={},Level={}} end
 return {Notice=s}
end
local board={Server=sheet(),AllTime=sheet(),Attributes={}}
function board:SetAttribute(k,v)self.Attributes[k]=v end
function board:GetAttribute(k)return self.Attributes[k] end
local map={FindFirstChild=function(_,name) if name=='Village leaderboard' then return board end end}
local workspace={FindFirstChild=function()return map end,WaitForChild=function()return map end}
local Board={Upgrade=function()error('Existing board must be retained')end}
local Run={IsStudio=function()return studio end}
local Http={JSONEncode=function(_,rows)return rows end}
local game={GetService=function(_,name)
 if name=='HttpService' then return Http elseif name=='Players' then return Players elseif name=='RunService' then return Run
 elseif name=='ReplicatedStorage' then return {Mining={Feedback={FireClient=function(_,p,message)table.insert(notices,{p.UserId,message})end}}}
 elseif name=='DataStoreService' then return {GetDataStore=function()return {GetAsync=function()if profileFail then error("profile unavailable") end;return {Data={XP=100000}}end}end,GetOrderedDataStore=function(_,name)assert(name=='MiningValley_Wealth_v1');return store end} end
end}
local task={spawn=function()end,wait=function()end}
local function player(id,cash,ready)
 local p={UserId=id,Name='Miner'..id,Parent=true,Ready=ready~=false,Cash={Value=cash}}
 function p:GetAttribute(key)if key=="XP" then return self.XP or 0 elseif key=="ProfileReady" then return self.Ready else return self[key] end end
 function p:SetAttribute(k,v)self[k]=v end
 function p:FindFirstChild()return {FindFirstChild=function()return self.Cash end}end
 return p
end
local function run(Service)
 local a,b=player(1,123456),player(2,900000);local loading=player(3,1e9,false);list={a,b,loading}
 a.XP=100000;Service.Start();Service.Render()
 local firstNotice=false;for _,notice in notices do if notice[1]==b.UserId and notice[2]=="You moved up to first place! +50% speed and energy!" then firstNotice=true end end
 assert(firstNotice,"Initial crown placement should use the normal notification")
 assert(board.Attributes.ServerRows[1].Name=='Miner2' and board.Attributes.ServerRows[1].Cash==900000)
 assert(board.AllTime.Notice.Status.Visible,'Global must not pretend an unqueried list succeeded')
 rows={{key='9',value=1000000},{key='1',value=1e9},{key='bad',value=5000}};assert(Service.Refresh());Service.Render()
 assert(board.Attributes.AllTimeRows[1].Name=='Miner9','Current local wallet overrides stale global score')
 assert(board.Attributes.AllTimeRows[2].Name=='Miner2')
 assert(tostring(board.Attributes.ServerRows[2].Level)==tostring(Progression.PlayerLevel(a)))
 assert(tostring(board.Attributes.AllTimeRows[1].Level)==tostring(board.Attributes.ServerRows[2].Level),'Offline XP level')
 profileFail=true;assert(Service.Refresh());Service.Render();assert(tostring(board.Attributes.AllTimeRows[1].Level)==tostring(Progression.PlayerLevel(a)),"Level read failure retains last value");profileFail=false
 b.Cash.Value=10;Service.Render();assert(board.Attributes.ServerRows[1].Name=='Miner1','Spending lowers a rank')
 list={a};Service.Render();assert(board.Attributes.ServerRows[2]==nil,'Departed players disappear')
 readFail=true;assert(not Service.Refresh());Service.Render();assert(board.Attributes.AllTimeRows[1].Name=='Miner9','Failed fetch retains last good list')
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
 assert(a.WealthCrown==1 and loading.WealthCrown==0 and not a.CrownTipTriggered,"Only loaded server ranks earn crowns")
 local many={};for i=1,10 do many[i]={UserId=i,Cash=100-i} end
 local own={UserId=99,Cash=0}
 local visible=Rules.Visible(many,99,own);assert(#visible==6 and visible[1].UserId==1 and visible[5].UserId==5 and visible[6].UserId==own.UserId and visible[6].Rank==nil)
 assert(#Rules.Visible(many,2,many[2])==5,"Top-five viewer appears only once")
 for _,rank in {6,7,10} do
  local view=Rules.Visible(many,rank,many[rank]);assert(#view==6 and view[6].Rank==rank and view[6].UserId==rank,"Personal row retains actual rank")
 end
 many[7].RankKnown=false;assert(Rules.Visible(many,7,many[7])[6].Rank==nil,"Truncated global data must not invent a rank");many[7].RankKnown=nil
 assert(many[7].Rank==nil,"Presentation must not mutate the snapshot")
 assert(#Rules.Visible({},99,nil)==0 and #Rules.Visible({},99,own)==1)
 Service.AssignCrowns({{UserId=2},{UserId=1}},board);assert(a.WealthCrown==2 and notices[#notices][2]=="You dropped to second place, only +30% speed and energy!")
 Service.AssignCrowns({},board);assert(a.WealthCrown==0 and notices[#notices][2]=="You dropped out of the top three. Crown perks lost.","Lost rank removes crown and sends a toast")
 local vector=setmetatable({},{__sub=function()return {Magnitude=29}end})
 board.Attributes.BoardFrame={Position=vector};a.Character={FindFirstChild=function()return {Position=vector}end}
 Service.AssignCrowns({},board);assert(not a.LeaderboardTipTriggered,"Walking close to board does not trigger first-use tutorial")
 assert(Service.Opened(a) and a.LeaderboardTipTriggered,"Opening leaderboard triggers the introduction")
 assert(not Service.Opened(a),"Opening leaderboard later does not retrigger the introduction")
 a.LeaderboardTipSeen=true;assert(a.LeaderboardTipSeen,"Acknowledgement remains saved")
 print('PASS wealth lists: current-wallet ranking, local overrides, joins/leaves/loading, cached failures, decreasing durable scores, retry, in-flight snapshots and Studio isolation')
end
