-- Keep authored models intact off-season so the same server can reopen next year.
local Schedule=require(game.ReplicatedStorage.Mining.EventSchedule)
local Clock=require(game.ReplicatedStorage.Mining.EventClock)
local Entrance=require(script.Parent.EventEntranceStatus)
local entrance
local Service={};local records={};local availability={};local started=false;local nextCheck=0;local notices=setmetatable({},{__mode='k'})
function Service.Open(id)
 local now=Clock.Now();local cached=availability[id]
 if not cached or now<cached.CheckedAt or now>=cached.NextChange then
  cached=Schedule.State(id,now);cached.CheckedAt=now;availability[id]=cached
 end
 return cached.Open
end
function Service.Message(id)
 local now=Clock.Now();local active=Schedule.Current(now)
 return active and Schedule.EntryMessage(id or active,now) or Schedule.NoEventMessage
end
function Service.Forest()
 if Service.Open('Christmas') then return nil end
 local record=records.Halloween;return record and record.Forest
end
function Service.Guard(player,force)
 local record=records.Christmas
 if not record or player:GetAttribute('ProfileReady')~=true then return end
 if not force and (Service.Open('Christmas') or Service.Open('Halloween') or Schedule.Current(Clock.Now())=='Halloween') then return end
 local c=player.Character;local root=c and c:FindFirstChild('HumanoidRootPart');local h=c and c:FindFirstChildOfClass('Humanoid')
 if not root or not h or h.Health<=0 then return end
 local frame=record.Forest:GetAttribute('SeasonFrame');local at=frame:PointToObjectSpace(root.Position)
 if at.X<(record.Forest:GetAttribute('SeasonMinX') or -180) or at.X>(record.Forest:GetAttribute('SeasonMaxX') or 180) or at.Z< -9 or at.Z>380 then return end
 local now=os.clock()
 if not notices[player] or now-notices[player]>=3 then
  notices[player]=now;game.ReplicatedStorage.Mining.Feedback:FireClient(player,Service.Message('Christmas'))
 end
 if not force and at.Z< -3 then return end
 h.Sit=false;require(script.Parent.MiningController).Stop(player)
 local home=frame*Vector3.new(0,3.25,-15)
 c:PivotTo(CFrame.new(home));root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
 require(script.Parent.PlayerPosition).Capture(player)
end
function Service.Refresh()
 availability={}
 local now=Clock.Now();nextCheck=now+3600
 local map=workspace:FindFirstChild('MiningValley');if not map then return end
 for id,record in records do
  local state=Schedule.State(id,now)
  if state.NextChange then nextCheck=math.min(nextCheck,state.NextChange) end
  if not state.Open and record.Forest.Parent==map and id=='Halloween' then
   for _,player in game.Players:GetPlayers() do require(script.Parent.EventTravel).ForestAccess(player,os.clock(),record.Forest) end
  end
  if id=='Christmas' and not state.Open then for _,player in game.Players:GetPlayers() do Service.Guard(player,record.Forest.Parent==map) end end
  record.Forest.Parent=state.Visible and map or game.ServerStorage
  if record.Gate then record.Gate.Parent=state.Visible and record.Path or game.ServerStorage end
  map:SetAttribute(id..'Visible',state.Visible);map:SetAttribute(id..'Open',state.Open)
 end
 if entrance then
  local id,state=Schedule.Current(now)
  local mode=id and (state.Open and 'Open' or id) or 'Works'
  Entrance.Apply(entrance,mode,records.Halloween and records.Halloween.Gate)
 end
end
function Service.SetDays(days)
 if not Clock.ValidDays(days) then return false end
 game.ReplicatedStorage.Mining:SetAttribute(Clock.Attribute,days)
 Service.Refresh()
 return true
end
function Service.Start()
 if started then return end;started=true
 if game.ReplicatedStorage.Mining:GetAttribute(Clock.Attribute)==nil then game.ReplicatedStorage.Mining:SetAttribute(Clock.Attribute,0) end
 local map=workspace.MiningValley
 entrance=Entrance.Upgrade(map)
 for id,event in Schedule.Events do
  local path=event.Path and map:FindFirstChild(event.Path);local forest=event.World and map:FindFirstChild(event.World)
  if forest then
   local gate=path and path:FindFirstChild(event.Gate)
   forest:SetAttribute('EventId',id);if gate then gate:SetAttribute('EventId',id) end
   records[id]={Forest=forest,Path=path,Gate=gate}
  end
 end
 Service.Refresh()
 local elapsed=0;game:GetService('RunService').Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.2 then return end;elapsed=0
  if Clock.Now()>=nextCheck then Service.Refresh() end
  for _,player in game.Players:GetPlayers() do Service.Guard(player) end
 end)
end
return Service
