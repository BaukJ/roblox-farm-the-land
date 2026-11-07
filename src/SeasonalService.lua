-- Keep authored models intact off-season so the same server can reopen next year.
local Schedule=require(game.ReplicatedStorage.Mining.EventSchedule)
local Service={};local records={};local availability={};local started=false
function Service.Open(id)
 local now=workspace:GetServerTimeNow();local cached=availability[id]
 if not cached or now<cached.CheckedAt or now>=cached.NextChange then
  cached=Schedule.State(id,now);cached.CheckedAt=now;availability[id]=cached
 end
 return cached.Open
end
function Service.Forest()
 if Service.Open('Christmas') then return nil end
 local record=records.Halloween;return record and record.Forest
end
function Service.Guard(player)
 local record=records.Christmas;if not record or Service.Open('Christmas') or Service.Open('Halloween') or player:GetAttribute('ProfileReady')~=true then return end
 local c=player.Character;local root=c and c:FindFirstChild('HumanoidRootPart');local h=c and c:FindFirstChildOfClass('Humanoid')
 if not root or not h or h.Health<=0 then return end
 local frame=record.Forest:GetAttribute('SeasonFrame');local at=frame:PointToObjectSpace(root.Position)
 if math.abs(at.X)>180 or at.Z< -3 or at.Z>380 then return end
 h.Sit=false;require(script.Parent.MiningController).Stop(player)
 local home=frame*Vector3.new(0,3.25,-8)
 c:PivotTo(CFrame.new(home));root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
 require(script.Parent.PlayerPosition).Capture(player)
end
function Service.Refresh()
 local map=workspace:FindFirstChild('MiningValley');if not map then return end
 for id,record in records do
  local state=Schedule.State(id,workspace:GetServerTimeNow())
  if not state.Open and record.Forest.Parent==map and id=='Halloween' then
   for _,player in game.Players:GetPlayers() do require(script.Parent.EventTravel).ForestAccess(player,os.clock(),record.Forest) end
  end
  if id=='Christmas' and not state.Open then for _,player in game.Players:GetPlayers() do Service.Guard(player) end end
  record.Forest.Parent=state.Visible and map or game.ServerStorage
  if record.Gate then record.Gate.Parent=state.Visible and record.Path or game.ServerStorage end
  map:SetAttribute(id..'Visible',state.Visible);map:SetAttribute(id..'Open',state.Open)
 end
end
function Service.Start()
 if started then return end;started=true
 local map=workspace.MiningValley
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
  for _,player in game.Players:GetPlayers() do Service.Guard(player) end
 end)
 task.spawn(function()
  while true do
   local now=workspace:GetServerTimeNow();local delay=3600
   for id in records do local nextChange=Schedule.State(id,now).NextChange;if nextChange then delay=math.min(delay,math.max(.05,nextChange-now)) end end
   task.wait(delay);Service.Refresh()
  end
 end)
end
return Service
