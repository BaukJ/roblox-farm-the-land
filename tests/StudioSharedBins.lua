-- EDIT read-only native floor/headroom checks. No player/profile changes.
assert(game:GetService('RunService'):IsStudio())
local map=workspace.MiningValley;local bins=map.SharedBins
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local samples=0
for _,name in {'BinLeft','BinRight'} do
 local base=bins[name];assert(base:GetAttribute('SharedBin') and base.Anchored)
 for _,x in {-5,0,5} do for _,z in {-10,-7,-5} do
  local p=base.Position+Vector3.new(x,0,z)
  local hit=workspace:Raycast(p+Vector3.new(0,4,0),Vector3.new(0,-10,0),params)
  assert(hit and math.abs(hit.Position.Y)<.5,'Missing bin approach floor '..name..' '..tostring(p))
  assert(not workspace:Raycast(hit.Position+Vector3.new(0,1,0),Vector3.new(0,6,0),params),'Blocked bin headroom '..name..' '..tostring(p));samples+=1
 end end
end
print('PASS native shared bins: '..samples..' floor/headroom approach probes, symmetric temple-side bins')
