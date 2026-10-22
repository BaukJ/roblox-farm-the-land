local DataStoreService=game:GetService("DataStoreService")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local Codec=require(script.Parent.ProfileCodec)
local Profiles={}
local sessions={}
local store
local storeOk,storeResult=pcall(function() return DataStoreService:GetDataStore(RunService:IsStudio() and "MiningValley_Studio_v1" or "MiningValley_v1") end)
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
function Profiles.Load(player)
 local token=HttpService:GenerateGUID(false)
 local state={Token=token,Key="Player_"..player.UserId,LastSave=os.clock(),Preview=false,Busy=false}
 sessions[player]=state
 if not store or (RunService:IsStudio() and game.GameId==0) then
  if not RunService:IsStudio() then sessions[player]=nil; return false end
  state.Preview=true; player:SetAttribute("SaveStatus","Studio preview: saving unavailable")
  return true
 end
 local locked=false
 local ok,result=update(state.Key,function(current)
  if current and typeof(current)~="table" then locked=true; return nil end
  if current and current.Session and current.Session.Id~=token and (current.Session.Expires or 0)>os.time() then locked=true; return nil end
  locked=false
  return {Data=current and current.Data or nil,Session={Id=token,Expires=os.time()+180}}
 end)
 if not ok then
  if RunService:IsStudio() then
   state.Preview=true; player:SetAttribute("SaveStatus","Studio preview: saving unavailable")
   warn("Mining Valley: Studio saving unavailable; no cloud profile will be overwritten.")
   return true
  end
  sessions[player]=nil; return false
 end
 if locked or not result or not Codec.Apply(player,result.Data) then sessions[player]=nil; return false end
 player:SetAttribute("SaveStatus","Progress saving enabled")
 return true
end
function Profiles.Save(player,release)
 local state=sessions[player]
 if not state then return false end
 if state.Preview then if release then sessions[player]=nil end; return true end
 local deadline=os.clock()+22
 while state.Busy and os.clock()<deadline do task.wait(.1) end
 if state.Busy then return false end
 state.Busy=true
 local snapshot=Codec.Capture(player)
 local lost=false
 local ok,result=update(state.Key,function(current)
  if not current or not current.Session or current.Session.Id~=state.Token then lost=true; return nil end
  local session=not release and {Id=state.Token,Expires=os.time()+180} or nil
  return {Data=snapshot,Session=session}
 end)
 state.Busy=false
 if lost then player:SetAttribute("ProfileReady",false); player:Kick("Your save session moved to another server. Please rejoin."); return false end
 if ok and result then
  state.LastSave=os.clock()
  player:SetAttribute("SaveStatus","Saved")
  if release then sessions[player]=nil end
  return true
 end
 player:SetAttribute("SaveStatus","Save delayed; retrying")
 if os.clock()-state.LastSave>120 then player:SetAttribute("ProfileReady",false); player:Kick("Saving is unavailable. Please rejoin shortly; your last save is safe.") end
 return false
end
function Profiles.Start()
 task.spawn(function()
  while task.wait(60) do
   for player in pairs(sessions) do if player.Parent and player:GetAttribute("ProfileReady") then task.spawn(Profiles.Save,player,false) end end
  end
 end)
 game:BindToClose(function()
  local pending=0
  for player in pairs(sessions) do
   player:SetAttribute("ProfileReady",false); pending+=1
   task.spawn(function() Profiles.Save(player,true); pending-=1 end)
  end
  local deadline=os.clock()+25
  while pending>0 and os.clock()<deadline do task.wait(.1) end
 end)
end
return Profiles
