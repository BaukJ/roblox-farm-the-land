-- EDIT Studio: preserve all existing village paths and a clear reading apron.
assert(game:GetService('RunService'):IsStudio() and not game:GetService('RunService'):IsRunning())
local map=workspace.MiningValley;local board=map['Village leaderboard']
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={board};params.RespectCanCollide=true
local lanes=0
for _,path in map:GetDescendants() do if path.Name=='Worn valley trail' then
 for _,x in {-path.Size.X/2+1,0,path.Size.X/2-1} do for _,y in {3,6} do
  local start=path.CFrame:PointToWorldSpace(Vector3.new(x,y,path.Size.Z/2))
  assert(not workspace:Raycast(start,path.CFrame.LookVector*path.Size.Z,params),'Board blocks an existing village path');lanes+=1
 end end
end end
params.FilterDescendantsInstances={map};local floors=0
local f=board:GetAttribute('BoardFrame')
for _,x in {-10,-5,0,5,10} do for _,z in {-10,-15,-20} do
 local at=f:PointToWorldSpace(Vector3.new(x,0,z))
 local hit=workspace:Raycast(at+Vector3.new(0,4,0),Vector3.new(0,-8,0),params)
 assert(hit and hit.Normal.Y>.95 and hit.Position.Y<1,'Clear floor in front of board');floors+=1
end end
print('PASS leaderboard placement: '..lanes..' existing path lanes and '..floors..' reading-apron floor probes')
