local map=workspace.MiningValley;local room=map.ExplorationRooms['Limestone Arch Garden'];local model=room['Limestone quarry'];local c=room:GetAttribute('Center')
local filter=RaycastParams.new();filter.FilterType=Enum.RaycastFilterType.Include;local opaque={};for _,p in map:GetDescendants() do if p:IsA('BasePart') and p.CanCollide and p.Transparency<.95 then table.insert(opaque,p) end end;filter.FilterDescendantsInstances=opaque;filter.RespectCanCollide=true
local gaps={};local samples=0
local function routeOpening(pos)
 for _,lane in map.LaneRoutes:GetChildren() do if lane.Name=='Road2' or lane.Name=='Road3' or lane.Name=='QuarryLink' then
  local a,b=lane:GetAttribute('From'),lane:GetAttribute('To');local d=Vector3.new(b.X-a.X,0,b.Z-a.Z);local p=Vector3.new(pos.X-a.X,0,pos.Z-a.Z);local t=p:Dot(d)/d:Dot(d)
  if t>=0 and t<=1 and (p-d*t).Magnitude<14 then return true end
 end end
end
for n=1,13 do local a=model:GetAttribute('Outline'..n);local b=model:GetAttribute('Outline'..(n%13+1));local tangent=(b-a).Unit;local normal=Vector3.new(-tangent.Z,0,tangent.X)
 local count=math.ceil((b-a).Magnitude/2)
 for k=1,count do local p=a:Lerp(b,(k-.5)/count)
  if not routeOpening(p) then for _,y in {2,8,16,26} do
   local hit=workspace:Raycast(p-normal*12+Vector3.new(0,y,0),normal*24,filter);samples+=1
   if not hit or hit.Instance.Transparency>=1 then table.insert(gaps,{Edge=n,Point=p-c,Y=y}) end
  end end
 end
end
print('QUARRY WALL AUDIT',samples,'samples;',#gaps,'holes')
for n=1,math.min(#gaps,25) do local g=gaps[n];print('WALL GAP',g.Edge,g.Point,g.Y) end
assert(#gaps==0,'Visible quarry perimeter has '..#gaps..' uncovered samples')
-- Check the real road axes across the wall joins, including the sloped outside.
local joins=0
for _,lane in map.LaneRoutes:GetChildren() do if lane.Name=='Road2' or lane.Name=='Road3' or lane.Name=='QuarryLink' then
 local a,b=lane:GetAttribute('From'),lane:GetAttribute('To')
 local near,far=a,b;if (b-c).Magnitude<(a-c).Magnitude then near,far=b,a end
 local delta=Vector3.new(far.X-near.X,0,far.Z-near.Z);local out=delta.Unit;local side=Vector3.new(-out.Z,0,out.X)
 for distance=-12,30,3 do for _,x in {-9,0,9} do
  local p=near+out*distance+side*x+Vector3.new(0,math.max(0,distance)*(far.Y-near.Y)/delta.Magnitude,0)
  local hit=workspace:Raycast(p+Vector3.new(0,2,0),Vector3.new(0,-5,0),filter)
  assert(hit and math.abs(hit.Position.Y-p.Y)<2,'Missing road join floor '..lane.Name..' '..tostring(p))
  assert(not workspace:Raycast(p+Vector3.new(0,2.1,0),Vector3.new(0,6,0),filter),'Wall blocks entrance '..lane.Name..' '..tostring(p))
  joins+=1
 end end
end end
print('PASS quarry walls: '..samples..' opaque perimeter probes and '..joins..' full-width road join floor/headroom probes')
