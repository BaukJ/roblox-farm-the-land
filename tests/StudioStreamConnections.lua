-- Studio EDIT or Client. Read-only water placement, floor and walking-lane checks.
assert(game:GetService("RunService"):IsStudio())
local map=workspace.MiningValley
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local mouths=0
for _,room in map.ExplorationRooms:GetChildren() do
 local faces={};for _,p in room:GetChildren() do if p.Name=="Quarry rock face" or p.Name=="Cavern rock face" then table.insert(faces,p) end end
 local faceParams=RaycastParams.new();faceParams.FilterType=Enum.RaycastFilterType.Include;faceParams.FilterDescendantsInstances=faces;faceParams.RespectCanCollide=true
 for _,feature in room:GetChildren() do if feature:GetAttribute("HasStream") then
  for _,p in feature:GetChildren() do if p:GetAttribute("StreamRockMouth") then
   mouths+=1;local endpoint=p:GetAttribute("StreamEndpoint");local center=room:GetAttribute("Center")
   local radial=Vector3.new(endpoint.X-center.X,0,endpoint.Z-center.Z).Unit
   local hit=workspace:Raycast(endpoint-radial*7+Vector3.new(0,1,0),radial*14,faceParams)
   assert(hit and (hit.Instance.Name=="Quarry rock face" or hit.Instance.Name=="Cavern rock face"),"Stream mouth missing rock face: "..room.Name)
  end end
 end end
end
assert(mouths==10)
local channel=map.PassageStream;local sections,samples=0,0
local lane=map.LaneRoutes.Road5;local frame=CFrame.lookAt(lane:GetAttribute("From"),lane:GetAttribute("To"))
for _,p in channel:GetChildren() do
 assert(not p.CanCollide and not p.CanTouch and not p.CanQuery,"River changes traversal")
 if p:GetAttribute("SceneryWater") then
  if p:GetAttribute("PassageSection") then sections+=1;assert(math.abs(frame:PointToObjectSpace(p.Position).X+11)<.01,"Passage walking lane obstructed") end
  for n=0,5 do
   local at=p:GetAttribute("From"):Lerp(p:GetAttribute("To"),n/5)
   local hit=workspace:Raycast(at+Vector3.new(0,1,0),Vector3.new(0,-4,0),params)
   assert(hit and at.Y-hit.Position.Y>-.1 and at.Y-hit.Position.Y<(p:GetAttribute("SmallCascade") and 2 or .9),"River floating above or below floor")
   samples+=1
  end
 end
end
assert(sections>=6)
print("PASS STREAM CONNECTIONS:10 rock-face mouths; continuous Road5 side channel; clear walking lane and supported water samples "..samples)
