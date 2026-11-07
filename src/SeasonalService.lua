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
function Service.Forest()local record=records.Halloween;return record and record.Forest end
function Service.Refresh()
 local map=workspace:FindFirstChild('MiningValley');if not map then return end
 for id,record in records do
  local state=Schedule.State(id,workspace:GetServerTimeNow())
  if not state.Open and record.Forest.Parent==map and id=='Halloween' then
   for _,player in game.Players:GetPlayers() do require(script.Parent.EventTravel).ForestAccess(player,os.clock(),record.Forest) end
  end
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
 task.spawn(function()
  while true do
   local now=workspace:GetServerTimeNow();local delay=3600
   for id in records do local nextChange=Schedule.State(id,now).NextChange;if nextChange then delay=math.min(delay,math.max(.05,nextChange-now)) end end
   task.wait(delay);Service.Refresh()
  end
 end)
end
return Service
