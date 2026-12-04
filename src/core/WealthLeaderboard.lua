local Config=require(game.ReplicatedStorage.Mining.Config)
local Players=game:GetService("Players")
local Stores=game:GetService("DataStoreService")
local Run=game:GetService("RunService")
local Profiles=require(script.Parent.ProfileStore)
local Rules=require(game.ReplicatedStorage.Mining.WealthRules)
local Board=require(script.Parent.LeaderboardBoard)
local Http=game:GetService("HttpService")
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
local function rankCoins(cash)
 -- The ordered store holds whole numbers up to 1e15 in the ranking unit.
 return Config.Features.FractionalCoins and math.min(1e15,math.round(cash*100)) or cash
end
function Service.Saved(id,cash,release,xp,rebirths)
 cash=rankCoins(cash)
 if Run:IsStudio() or not Rules.Valid(id,cash) then return end
 levels[id]=(Config.Features.RebirthRanks and rebirths or levelForXP(xp)) or levels[id]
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
 global=rows;available=true;status="No "..Config.Terms.Worker.."s yet"
 -- Resolve names for the full popup snapshot. Keep profile reads bounded.
 for rank,row in Rules.Top(global,Service.ServerRows(),50+#Players:GetPlayers()) do if not names[row.UserId] then
  local found,name=pcall(Players.GetNameFromUserIdAsync,Players,row.UserId)
  if found then names[row.UserId]=name end
 end
  if rank<=10 and not row.Level and profileReader then
   local found,record=pcall(profileReader.GetAsync,profileReader,"Player_"..row.UserId)
   if found and record and record.Data then levels[row.UserId]=(Config.Features.RebirthRanks and record.Data.Rebirths or levelForXP(record.Data.XP)) or levels[row.UserId] end
  end
 end
 return true
end
function Service.ServerRows()
 local rows={}
 for _,p in Players:GetPlayers() do
  local stats=p:FindFirstChild("leaderstats");local cash=stats and stats:FindFirstChild("Cash")
  if p.Parent and p:GetAttribute("ProfileReady")==true and cash and Rules.Valid(p.UserId,rankCoins(cash.Value)) then
   names[p.UserId]=p.Name;table.insert(rows,{UserId=p.UserId,Name=p.Name,Cash=rankCoins(cash.Value),Level=Config.Features.RebirthRanks and (p:GetAttribute("Rebirths") or 0) or Progression.PlayerLevel(p)})
  end
 end
 return rows
end
function Service.Opened(player)
 if player:GetAttribute("ProfileReady")~=true or player:GetAttribute("LeaderboardTipTriggered")==true then return false end
 player:SetAttribute("LeaderboardTipTriggered",true)
 task.spawn(Profiles.Save,player,false)
 return true
end
function Service.AssignCrowns(rows,board)
 local ranks={};for i=1,math.min(3,#rows) do ranks[rows[i].UserId]=i end
 for _,p in Players:GetPlayers() do
  local ready=p:GetAttribute("ProfileReady")==true
  local oldRank=p:GetAttribute("WealthCrown") or 0
  local rank=ready and (ranks[p.UserId] or 0) or 0
  -- An admin can try a crown for the session; the server sets AdminCrown, never the client.
  local trial=p:GetAttribute("AdminCrown")
  if ready and typeof(trial)=="number" then rank=trial end
  p:SetAttribute("WealthCrown",rank)
  if ready then
   if rank~=oldRank then
    local feedback=game:GetService("ReplicatedStorage").Mining.Feedback
    local perks={[1]=50,[2]=30,[3]=10}
    local ordinals={[1]="first",[2]="second",[3]="third"}
    if rank>0 then
     local direction=(oldRank==0 or rank<oldRank) and "moved up to " or "dropped to "
     local bonus=(direction=="dropped to " and ", only +" or "! +")..perks[rank].."% speed and energy!"
     feedback:FireClient(p,"You "..direction..ordinals[rank].." place"..bonus)
    elseif oldRank>0 then
     feedback:FireClient(p,"You dropped out of the top three. Crown perks lost.")
    end
   end
  end
 end
end
function Service.Render()
 local map=workspace:FindFirstChild(Config.WorldName);local board=map and map:FindFirstChild("Village leaderboard")
 if not board then return end
 local server=Rules.Top({},Service.ServerRows(),1000)
 local all=available and Rules.Top(global,server,50+#server) or {}
 board.Server.Notice.Status.Text="Waiting for "..Config.Terms.Worker.."s…";board.Server.Notice.Status.Visible=#server==0
 board.AllTime.Notice.Status.Text=status;board.AllTime.Notice.Status.Visible=#all==0
 local function payload(rows,globalList)
  local out={}
  for i,row in rows do table.insert(out,{RankKnown=not globalList or #global<50 or row.Cash>global[#global].Cash,UserId=row.UserId,Name=row.Name or names[row.UserId] or ("Unknown "..Config.Terms.Worker),Cash=Config.Features.FractionalCoins and row.Cash/100 or row.Cash,Level=row.Level or levels[row.UserId]}) end
  return Http:JSONEncode(out)
 end
 board:SetAttribute("ServerRows",payload(server));board:SetAttribute("AllTimeRows",payload(all,true));board:SetAttribute("AllTimeAvailable",available)
 Service.AssignCrowns(server,board)
end
function Service.Start()
 if started then return end;started=true
 local map=workspace:WaitForChild(Config.WorldName)
 local board=map:FindFirstChild("Village leaderboard")
 if Config.Features.Crops then
  local frame,scale=require(script.Parent.FarmMarket).LeaderboardPlacement({CFrame=CFrame,Vector3=Vector3})
  if not board or board:GetAttribute("BoardFrame")~=frame then
   Board.Upgrade(map,{Frame=frame,Scale=scale,Farm=true})
  end
 elseif not board then
  Board.Upgrade(map)
 end
 Profiles.OnSaved(Service.Saved)
 if Run:IsStudio() then status="All-time list unavailable"
 else
  local ok,result=pcall(Stores.GetOrderedDataStore,Stores,Config.WealthDataStore)
  if ok then store=result else status="All-time list unavailable" end
  local readable,reader=pcall(Stores.GetDataStore,Stores,Config.ProfileDataStore)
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
