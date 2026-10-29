-- EDIT Studio. Query-enabled disposable copy checks visual clearance as well as collision.
assert(game:GetService('RunService'):IsStudio() and not game:GetService('RunService'):IsRunning())
local map=workspace.MiningValley;local art=map['Valley rock faces']
for _,p in art:GetChildren() do assert(p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch) end
local copy=art:Clone();copy.Name='Valley visual clearance fixture'
for _,p in copy:GetChildren() do p.CanQuery=true end
copy.Parent=workspace
local ok,err=xpcall(function()
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include
 local oreRays,laneRays=0,0
 for _,ore in map:GetChildren() do if ore:IsA('BasePart') and ore:GetAttribute('OreType') then
  params.FilterDescendantsInstances={ore,copy}
  for _,x in {-6,0,6} do for _,y in {-3,0,3} do
   local target=ore.CFrame:PointToWorldSpace(Vector3.new(x,y,-ore.Size.Z/2))
   local hit=workspace:Raycast(target+ore.CFrame.LookVector*12,-ore.CFrame.LookVector*14,params)
   assert(hit and hit.Instance==ore,'Rock art covers '..ore.Name..' at '..x..','..y);oreRays+=1
  end end
 end end
 params.FilterDescendantsInstances={copy}
 for _,lane in map.LaneRoutes:GetChildren() do
  local a,b=lane:GetAttribute('From'),lane:GetAttribute('To');local f=CFrame.lookAt(a,b)
  for _,side in {-10,0,10} do for _,height in {3,7} do
   local start=a+f.RightVector*side+Vector3.new(0,height,0)
   local hit=workspace:Raycast(start,b-a,params)
   assert(not hit,'Rock art intrudes into '..lane.Name..' lane at '..side..','..height);laneRays+=1
  end end
 end
 print('PASS VALLEY WALLS: static flags, '..oreRays..' visible ore samples, '..laneRays..' clear walking/headroom lanes')
end,debug.traceback)
copy:Destroy();assert(ok,err)
