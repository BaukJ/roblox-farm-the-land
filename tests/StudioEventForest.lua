-- Read-only native forest map/light checks; EDIT or server Play.
local m=workspace.MiningValley;assert(m:GetAttribute('EventWorld'));local light=game:GetService('Lighting');assert(light.ClockTime<2 and light.Ambient.R>.2 and light.OutdoorAmbient.B>.35)
local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Include;p.FilterDescendantsInstances={m};p.RespectCanCollide=true
local points={Vector3.new(0,0,18),Vector3.new(0,0,42),Vector3.new(-23,0,73),Vector3.new(-16,0,108),Vector3.new(15,0,132),Vector3.new(41,0,170),Vector3.new(24,0,214)};local count=0
for n=1,#points-1 do local a,b=points[n],points[n+1];local side=Vector3.new(-(b-a).Z,0,(b-a).X).Unit
 for t=0,1,.1 do for _,x in {-3,0,3} do local at=a:Lerp(b,t)+side*x;local hit=workspace:Raycast(at+Vector3.new(0,1,0),Vector3.new(0,-5,0),p);assert(hit and math.abs(hit.Position.Y)<.5,'Forest floor');assert(not workspace:Raycast(at+Vector3.new(0,1,0),Vector3.new(0,7,0),p),'Forest path headroom');count+=1 end end
end
local gate=m['Halloween gate'];assert(gate['Event title anchor'].EventTitle.Title.Text=='MINING VALLEY');assert((m.CampSpawn.Position-gate:GetAttribute('GateFrame').Position).Magnitude>18)
print('PASS native forest: '..count..' floor/headroom samples, readable night ambient, return gate and arrival spacing')
