local Config=require(game.ReplicatedStorage.Mining.Config)
local DataStoreService=game:GetService("DataStoreService")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local Codec=require(script.Parent.ProfileCodec)
local Profiles={}
local sessions={}
local savedListeners={}
local closing=false
function Profiles.OnSaved(callback) table.insert(savedListeners,callback) end
local store
local storeOk,storeResult=pcall(function() return DataStoreService:GetDataStore(RunService:IsStudio() and Config.StudioProfileDataStore or Config.ProfileDataStore) end)
if storeOk then store=storeResult end
local function update(key,callback)
 local last
 for attempt=1,3 do
  local ok,result=pcall(function() return store:UpdateAsync(key,callback) end)
  if ok then return true,result end
  last=result
  if attempt<3 then task.wait(attempt) end
 end
 return false,last
end
function Profiles.Load(player,handoff)
 if closing then return false end
 local token=HttpService:GenerateGUID(false)
 local state={Token=token,Key="Player_"..player.UserId,Preview=false,Busy=true,Purchases={}}
 sessions[player]=state
 local function ready(data)
  local total=data and data.TotalPlayTime
  state.SavedPlayTime=typeof(total)=="number" and total>=0 and total<math.huge and total or 0
  state.StartedAt=os.clock()
  state.LastSave=state.StartedAt
  state.Busy=false
  if closing then Profiles.Save(player,true);return false end
  return true,data==nil
 end
 if not store or (RunService:IsStudio() and game.GameId==0) then
  if not RunService:IsStudio() then sessions[player]=nil; return false end
  state.Preview=true; player:SetAttribute("SaveStatus","Studio preview: saving unavailable")
  return ready()
 end
 local locked=false
 local function attempt() return update(state.Key,function(current)
  if current and typeof(current)~="table" then locked=true; return nil end
  if current and current.Session and current.Session.Id~=token and (current.Session.Expires or 0)>os.time() then locked=true; return nil end
  locked=false
  return {Data=current and current.Data or nil,Session={Id=token,Expires=os.time()+180}}
 end) end
 local ok,result=attempt()
 -- A same-experience gate may arrive before the old server finishes PlayerRemoving.
 if handoff and locked then for _=1,15 do
  task.wait(1);if not player.Parent then sessions[player]=nil;return false end
  ok,result=attempt();if not locked or not ok then break end
 end end
 if not ok then
  if RunService:IsStudio() then
   state.Preview=true; player:SetAttribute("SaveStatus","Studio preview: saving unavailable")
   warn("Mining Valley: Studio saving unavailable; no cloud profile will be overwritten.")
   return ready()
  end
  sessions[player]=nil; return false
 end
 if locked or not result or not Codec.Apply(player,result.Data) then sessions[player]=nil; return false end
 local purchases=result.Data and result.Data.Purchases
 if typeof(purchases)=="table" then
  for id,granted in pairs(purchases) do if typeof(id)=="string" and #id<=128 and granted==true then state.Purchases[id]=true end end
 end
 player:SetAttribute("SaveStatus","Progress saving enabled")
 return ready(result.Data)
end
function Profiles.GetTotalPlayTime(player)
 local state=sessions[player]
 if not state or not state.StartedAt then return nil end
 -- All snapshots use the same loaded baseline, including retried writes.
 return state.SavedPlayTime+math.max(0,(state.EndedAt or os.clock())-state.StartedAt)
end
local function persist(player,state,release)
 local snapshot=Codec.Capture(player)
 snapshot.TotalPlayTime=Profiles.GetTotalPlayTime(player)
 snapshot.Purchases=table.clone(state.Purchases)
 local lost=false
 local ok,result=update(state.Key,function(current)
  if not current or not current.Session or current.Session.Id~=state.Token then lost=true; return nil end
  local session=not release and {Id=state.Token,Expires=os.time()+180} or nil
  return {Data=snapshot,Session=session}
 end)
 state.Busy=false
 if lost then player:SetAttribute("ProfileReady",false); player:Kick("Your journey is already open elsewhere. Please rejoin."); return false end
 if ok and result then
  state.LastSave=os.clock()
  player:SetAttribute("SaveStatus","Saved")
  if release then sessions[player]=nil end
  for _,callback in savedListeners do
   local notified,message=pcall(callback,player.UserId,snapshot.Cash,release==true,snapshot.XP,snapshot.Rebirths)
   if not notified then warn("Saved-profile listener failed: "..tostring(message)) end
  end
  return true
 end
 player:SetAttribute("SaveStatus","Save delayed; retrying")
 if os.clock()-state.LastSave>120 then player:SetAttribute("ProfileReady",false); player:Kick("Saving is unavailable. Please rejoin shortly; your last save is safe.") end
 return false
end
local function acquire(player)
 local state=sessions[player];if not state then return end
 local deadline=os.clock()+22
 while state.Busy and os.clock()<deadline do task.wait(.1) end
 if state.Busy or sessions[player]~=state then return end
 state.Busy=true
 return state
end
function Profiles.Save(player,release)
 local active=sessions[player]
 if release and active then active.EndedAt=active.EndedAt or os.clock() end
 local state=acquire(player);if not state then return false end
 if state.Preview then state.Busy=false;if release then sessions[player]=nil end;return true end
 return persist(player,state,release)
end
function Profiles.IsDurable(player)
 local state=sessions[player]
 return state~=nil and state.LastSave~=nil and not state.Preview and os.clock()-state.LastSave<120 and player:GetAttribute("ProfileReady")==true
end
function Profiles.CanPurchase(player)
 local state=sessions[player]
 return Profiles.IsDurable(player) or RunService:IsStudio() and state~=nil and state.Preview and player:GetAttribute("ProfileReady")==true
end
-- Daily claim marker and rewards share one locked snapshot. Failed saves retain
-- the marker in memory, so retrying cannot award the same day twice.
function Profiles.GrantReward(player,grant)
 local state=acquire(player);if not state then return false end
 if player:GetAttribute("ProfileReady")~=true then state.Busy=false;return false end
 local ok,accepted=pcall(grant)
 if not ok or accepted~=true then state.Busy=false;return false end
 if state.Preview then state.Busy=false;return true end
 return persist(player,state,false)
end
-- Receipt ID and reward are saved in the SAME session-locked profile update.
-- A failed save keeps the in-memory receipt marked, so retrying never grants twice.
function Profiles.GrantPurchase(player,purchaseId,grant)
 if typeof(purchaseId)~="string" or #purchaseId==0 or #purchaseId>128 or not Profiles.CanPurchase(player) then return false end
 local state=acquire(player);if not state then return false end
 if not Profiles.CanPurchase(player) then state.Busy=false;return false end
 if not state.Purchases[purchaseId] then
  local ok,accepted=pcall(grant)
  if not ok or accepted~=true then state.Busy=false;return false end
  state.Purchases[purchaseId]=true
 end
 if state.Preview then state.Busy=false;return true end
 return persist(player,state,false)
end
function Profiles.Start()
 task.spawn(function()
  while task.wait(60) do
   for player in pairs(sessions) do if player.Parent and player:GetAttribute("ProfileReady") then task.spawn(Profiles.Save,player,false) end end
  end
 end)
 game:BindToClose(function()
  closing=true
  local pending=0
  local endedAt=os.clock()
  for player in pairs(sessions) do
   local state=sessions[player]
   state.EndedAt=state.EndedAt or endedAt
   player:SetAttribute("ProfileReady",false); pending+=1
   task.spawn(function() Profiles.Save(player,true); pending-=1 end)
  end
  local deadline=os.clock()+25
  while pending>0 and os.clock()<deadline do task.wait(.1) end
 end)
end
return Profiles
