local Players=game:GetService("Players")
local Stores=game:GetService("DataStoreService")
local Run=game:GetService("RunService")
local Profiles=require(script.Parent.ProfileStore)
local Rules=require(script.Parent.WealthRules)
local Board=require(script.Parent.LeaderboardBoard)
local Format=require(game.ReplicatedStorage.Mining.NumberFormat)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Service={}
local pending={};local names={};local global={};local available=false;local store;local started=false
local profileReader;local levels={}
local function levelForXP(xp)
 if typeof(xp)~="number" or xp~=xp or xp<0 or xp==math.huge then return nil end
 return Progression.PlayerLevel({GetAttribute=function()return xp end})
end
local flushing=false;local lastWrite={}
local status="Loading…"
-- Called only after a successful durable profile save. Cash changes can lower a rank.
function Service.Saved(id,cash,release,xp)
 if Run:IsStudio() or not Rules.Valid(id,cash) then return end
 levels[id]=levelForXP(xp) or levels[id]
 pending[id]={Cash=cash,Final=release==true}
 if release then Service.Flush(true) else task.spawn(Service.Flush) end
end
function Service.Flush(final)
 if not store then return end
 if final then
  local deadline=os.clock()+5
  while flushing and os.clock()<deadline do task.wait(.1) end
 end
 if flushing then return end;flushing=true
 for id,snapshot in pending do
  if snapshot.Final or not lastWrite[id] or os.clock()-lastWrite[id]>=30 then
   local ok=pcall(function() store:SetAsync(tostring(id),snapshot.Cash) end)
   -- Retain a newer snapshot queued while this write was yielding.
   if ok then lastWrite[id]=os.clock();if pending[id]==snapshot then pending[id]=nil end end
  end
 end
 flushing=false
end
function Service.Refresh()
 if not store then return false end
 local ok,result=pcall(function() return store:GetSortedAsync(false,50,0):GetCurrentPage() end)
 if not ok then status="All-time list unavailable";return false end
 local rows={}
 for _,entry in result do
  local id=tonumber(entry.key)
  if Rules.Valid(id,entry.value) then table.insert(rows,{UserId=id,Cash=entry.value}) end
 end
 global=rows;available=true;status="No miners yet"
 -- Resolve just the displayed names; caches also pick up usernames from online players.
 for _,row in Rules.Top(global,Service.ServerRows(),10) do if not names[row.UserId] then
  local found,name=pcall(Players.GetNameFromUserIdAsync,Players,row.UserId)
  if found then names[row.UserId]=name end
 end
  if not row.Level and profileReader then
   local found,record=pcall(profileReader.GetAsync,profileReader,"Player_"..row.UserId)
   if found and record and record.Data then levels[row.UserId]=levelForXP(record.Data.XP) or levels[row.UserId] end
  end
 end
 return true
end
function Service.ServerRows()
 local rows={}
 for _,p in Players:GetPlayers() do
  local stats=p:FindFirstChild("leaderstats");local cash=stats and stats:FindFirstChild("Cash")
  if p.Parent and p:GetAttribute("ProfileReady")==true and cash and Rules.Valid(p.UserId,cash.Value) then
   names[p.UserId]=p.Name;table.insert(rows,{UserId=p.UserId,Name=p.Name,Cash=cash.Value,Level=Progression.PlayerLevel(p)})
  end
 end
 return rows
end
local function draw(gui,rows,message)
 gui.Status.Text=message;gui.Status.Visible=#rows==0
 for i=1,10 do local row=rows[i];local cell=gui["Row"..i]
  cell.PlayerName.Text=row and (row.Name or names[row.UserId] or "Unknown miner") or ""
  cell.Money.Text=row and Format.Compact(row.Cash) or ""
  local level=row and (row.Level or levels[row.UserId])
  cell.Level.Text=row and (level and tostring(level) or "—") or ""
 end
end
function Service.Render()
 local map=workspace:FindFirstChild("MiningValley");local board=map and map:FindFirstChild("Village leaderboard")
 if not board then return end
 local server=Service.ServerRows()
 draw(board.Server.Notice,Rules.Top({},server,10),"Waiting for miners…")
 draw(board.AllTime.Notice,available and Rules.Top(global,server,10) or {},status)
end
function Service.Start()
 if started then return end;started=true
 local map=workspace:WaitForChild("MiningValley")
 if not map:FindFirstChild("Village leaderboard") then Board.Upgrade(map) end
 Profiles.OnSaved(Service.Saved)
 if Run:IsStudio() then status="All-time list unavailable"
 else
  local ok,result=pcall(Stores.GetOrderedDataStore,Stores,"MiningValley_Wealth_v1")
  if ok then store=result else status="All-time list unavailable" end
  local readable,reader=pcall(Stores.GetDataStore,Stores,"MiningValley_v1")
  if readable then profileReader=reader end
 end
 task.spawn(function() while true do Service.Render();task.wait(2) end end)
 task.spawn(function()
  local elapsed=60
  while true do
   Service.Flush()
   if elapsed>=60 then Service.Refresh();elapsed=0 end
   task.wait(15);elapsed+=15
  end
 end)
end
return Service
