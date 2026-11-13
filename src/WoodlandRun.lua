-- A closed route through the eastern village trees, in world coordinates.
local Run={}
Run.Children={
 {Name="Rowan",Scale=1,Delay=0,Lane=-1.45,Skin={181,123,87},Hair={54,35,27},Coat={50,125,112},Trim={239,182,74}},
 {Name="Pip",Scale=.88,Delay=.92,Lane=1.45,Skin={237,185,144},Hair={129,65,38},Coat={100,89,158},Trim={240,123,91}},
}
local waypoints={
 {103,190},{117,189},{117,201},{106,212},{108,232},{107,246},
 {100,245},{94,232},{96,215},{94,202},
}
local segments={}
local length=0
local function spline(a,b,c,d,t)
 return .5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t*t*t)
end
local previousX,previousZ=table.unpack(waypoints[1])
for i,b in waypoints do
 local a=waypoints[(i-2)%#waypoints+1]
 local c=waypoints[i%#waypoints+1]
 local d=waypoints[(i+1)%#waypoints+1]
 for step=1,16 do
  local t=step/16
  local x=spline(a[1],b[1],c[1],d[1],t)
  local z=spline(a[2],b[2],c[2],d[2],t)
  local dx,dz=x-previousX,z-previousZ
  local span=math.sqrt(dx*dx+dz*dz)
  table.insert(segments,{Start=length,Span=span,X=previousX,Z=previousZ,DX=dx,DZ=dz})
  length+=span
  previousX,previousZ=x,z
 end
end

local speed=10.5
local ramp=.85
local travel=length/speed+ramp
local rest=3.8
Run.Period=travel+rest
local function heading(index)
 local before=segments[(index-3)%#segments+1]
 local after=segments[(index+1)%#segments+1]
 local dx,dz=after.X+after.DX-before.X,after.Z+after.DZ-before.Z
 local span=math.sqrt(dx*dx+dz*dz)
 return dx/span,dz/span
end
for i,segment in segments do
 segment.DXHeading,segment.DZHeading=heading(i)
end
function Run.Sample(child,now)
 local t=(now-child.Delay)%Run.Period
 local distance,pace
 if t<ramp then
  distance=speed*t*t/(2*ramp);pace=t/ramp
 elseif t<travel-ramp then
  distance=speed*(t-ramp/2);pace=1
 elseif t<travel then
  local remaining=travel-t
  distance=length-speed*remaining*remaining/(2*ramp);pace=remaining/ramp
 else
  distance=length;pace=0
 end
 local low,high=1,#segments
 while low<high do
  local mid=math.floor((low+high+1)/2)
  if segments[mid].Start<=distance then low=mid else high=mid-1 end
 end
 local segment=segments[low]
 local fraction=math.clamp((distance-segment.Start)/segment.Span,0,1)
 -- A longer chord softens steering and keeps the two lanes parallel at corners.
 local nextSegment=segments[low%#segments+1]
 local dx=segment.DXHeading+(nextSegment.DXHeading-segment.DXHeading)*fraction
 local dz=segment.DZHeading+(nextSegment.DZHeading-segment.DZHeading)*fraction
 local span=math.sqrt(dx*dx+dz*dz)
 dx,dz=dx/span,dz/span
 return segment.X+segment.DX*fraction-dz*child.Lane,segment.Z+segment.DZ*fraction+dx*child.Lane,
  dx,dz,pace,distance,t
end
return Run
