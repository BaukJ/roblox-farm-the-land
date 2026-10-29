-- EDIT command bar: read-only floor, deposit sight-line and static dressing acceptance.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local map=workspace.MiningValley;local art=map.RoomFinish;local floors=0;local faces=0
for _,p in art:GetDescendants() do
 if p:IsA("BasePart") then assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery,p.Name) end
end
for _,room in map.ExplorationRooms:GetChildren() do
 local center=room:GetAttribute("Center")
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={room};params.RespectCanCollide=true
 for x=-20,20,10 do for z=-20,20,10 do
  local hit=workspace:Raycast(center+Vector3.new(x,6,z),Vector3.new(0,-12,0),params)
  assert(hit and hit.Normal.Y>.95 and math.abs(hit.Position.Y-center.Y)<.15,"Room floor clearance: "..room.Name);floors+=1
 end end
end
for _,p in map:GetChildren() do if p:IsA("BasePart") and p:GetAttribute("OreType") then
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={p,art}
 local hit=workspace:Raycast(p.Position+p.CFrame.LookVector*15,-p.CFrame.LookVector*20,params)
 assert(hit and hit.Instance==p,"Blocked ore face "..p.Name);faces+=1
end end
print("PASS ROOM FINISH: static non-colliding art; "..floors.." floor rays across11 rooms; "..faces.." unobstructed ore faces")
