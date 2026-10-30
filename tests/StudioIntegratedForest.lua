-- Read-only native forest map/light checks; EDIT or server Play.
local m=workspace.MiningValley['Halloween forest'];assert(m and not m:FindFirstChild('CampSpawn'));local offset=m:GetAttribute('ForestFrame')
local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Include;p.FilterDescendantsInstances={workspace.MiningValley};p.RespectCanCollide=true
local points={Vector3.new(0,0,-16),Vector3.new(0,0,0),Vector3.new(0,0,18),Vector3.new(0,0,42),Vector3.new(-23,0,73),Vector3.new(-16,0,108),Vector3.new(15,0,132),Vector3.new(41,0,170),Vector3.new(24,0,214)};local count=0
for i,p in points do points[i]=offset:PointToWorldSpace(p) end
for n=1,#points-1 do local a,b=points[n],points[n+1];local side=Vector3.new(-(b-a).Z,0,(b-a).X).Unit
 for t=0,1,.1 do for _,x in {-3,0,3} do local at=a:Lerp(b,t)+side*x;local hit=workspace:Raycast(at+Vector3.new(0,1,0),Vector3.new(0,-5,0),p);assert(hit and math.abs(hit.Position.Y)<.5,'Forest floor');assert(not workspace:Raycast(at+Vector3.new(0,1,0),Vector3.new(0,7,0),p),'Forest path headroom');count+=1 end end
end
local gate=workspace.MiningValley['Seasonal event path']['Halloween gate'];assert((gate:GetAttribute('GateFrame').Position-offset.Position).Magnitude<.01 and m:GetAttribute('WalkThrough'));assert(not m:FindFirstChild('Halloween gate'))
print('PASS native forest: '..count..' integrated floor/headroom samples, return gate and no duplicate spawn')
