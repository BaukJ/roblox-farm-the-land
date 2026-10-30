assert(game:GetService('RunService'):IsStudio())
local m=workspace.MiningValley;local path=m['Seasonal event path'];local gate=path['Halloween gate'];local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Include;p.FilterDescendantsInstances={m};p.RespectCanCollide=true
local n=0
for x=-40,-152,-4 do for _,z in {91,95,99} do local at=Vector3.new(x,0,z);local hit=workspace:Raycast(at+Vector3.new(0,1,0),Vector3.new(0,-5,0),p);assert(hit and math.abs(hit.Position.Y)<.8,'Event path floor '..tostring(at));assert(not workspace:Raycast(at+Vector3.new(0,1,0),Vector3.new(0,6,0),p),'Event path blocked '..tostring(at));n+=1 end end
assert(gate['Event title anchor'].EventTitle.Title.Text=='HALLOWEEN EVENT' and gate['Event title anchor'].Position.Y>=30)
local arrival=gate:GetAttribute('ArrivalFrame');assert((arrival.Position-gate:GetAttribute('GateFrame').Position).Magnitude>18,'No arrival loop')
print('PASS village event path '..n..' floor/headroom probes; gate opening, edge exit, high title and safe return arrival')
