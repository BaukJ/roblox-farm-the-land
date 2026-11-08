-- Cosmetic quarry routines. Coordinates are offsets from room 1's authored centre.
-- No Players, resources, transactions, network requests or saved state.
local Rules={}
Rules.Residents={
 {Id="Tomas",Name="Tomas",Role="Quarry miner",Pickaxe="Wooden",Phase=0,
  Skin={199,149,112},Coat={59,113,112},Hat={196,148,66},
  Stops={
   {X=-57.3,Z=15.36,Seconds=23,Action="Mine",LookX=-61.34,LookZ=16.44},
   {X=-45,Z=12,Seconds=2,Action="Look",LookX=-20,LookZ=12},
   {X=-33,Z=12,Seconds=10,Action="Rest",LookX=-15,LookZ=27},
   {X=-35,Z=27,Seconds=7,Action="Inspect",LookX=-43,LookZ=32},
   {X=-47,Z=26,Seconds=3,Action="Look",LookX=-61.34,LookZ=16.44},
  }},
 {Id="Mira",Name="Mira",Role="Copper prospector",Pickaxe="Copper",Phase=31,
  Skin={133,89,66},Coat={143,78,61},Hat={77,100,128},
  Stops={
   {X=15.36,Z=57.3,Seconds=19,Action="Mine",LookX=16.44,LookZ=61.34},
   {X=15,Z=39,Seconds=3,Action="Look",LookX=35,LookZ=20},
   {X=1,Z=30,Seconds=8,Action="Inspect",LookX=-8,LookZ=36},
   {X=-12,Z=36,Seconds=12,Action="Rest",LookX=-20,LookZ=20},
   {X=1,Z=42,Seconds=3,Action="Look",LookX=16.44,LookZ=61.34},
  }},
}
-- Keep the residents at matching ore faces after the first-room rearrangement.
for index,resident in Rules.Residents do
 local angle=index==1 and -math.pi/4 or math.pi/2
 local c,s=math.cos(angle),math.sin(angle)
 for _,stop in resident.Stops do
  stop.X,stop.Z=stop.X*c-stop.Z*s,stop.X*s+stop.Z*c
  stop.LookX,stop.LookZ=stop.LookX*c-stop.LookZ*s,stop.LookX*s+stop.LookZ*c
 end
end
Rules.Residents[1].Stops[1].X+=7*math.cos(math.pi/6)
Rules.Residents[1].Stops[1].Z+=7*math.sin(math.pi/6)
Rules.Speed=5.2
Rules.RoomRadius=60
function Rules.InRoom(x,z) return x*x+z*z<=Rules.RoomRadius^2 end
local function smooth(t) return t*t*(3-2*t) end
function Rules.Duration(resident)
 local total=0
 for i,stop in resident.Stops do
  local nextStop=resident.Stops[i%#resident.Stops+1]
  local distance=math.sqrt((nextStop.X-stop.X)^2+(nextStop.Z-stop.Z)^2)
  total+=stop.Seconds+distance/Rules.Speed+1
 end
 return total
end
-- Exact, frame-rate independent position; slower starts/stops without sliding feet.
function Rules.Sample(resident,time)
 local t=(time+resident.Phase)%Rules.Duration(resident)
 for i,stop in resident.Stops do
  if t<stop.Seconds then
   return {X=stop.X,Z=stop.Z,LookX=stop.LookX,LookZ=stop.LookZ,Action=stop.Action,Time=t,Speed=0,Stop=i}
  end
  t-=stop.Seconds
  local nextStop=resident.Stops[i%#resident.Stops+1]
  local dx,dz=nextStop.X-stop.X,nextStop.Z-stop.Z
  local duration=math.sqrt(dx*dx+dz*dz)/Rules.Speed+1
  if t<duration then
   -- Integrate a trapezoid velocity profile with half-second acceleration ramps.
   local ramp=.5;local area=duration-ramp;local fraction,speed
   if t<ramp then fraction=t*t/(2*ramp*area);speed=t/(ramp*area)
   elseif t>duration-ramp then local left=duration-t;fraction=1-left*left/(2*ramp*area);speed=left/(ramp*area)
   else fraction=(t-ramp/2)/area;speed=1/area end
   local distance=math.sqrt(dx*dx+dz*dz)
   return {X=stop.X+dx*fraction,Z=stop.Z+dz*fraction,LookX=nextStop.X+dx,LookZ=nextStop.Z+dz,Action="Walk",Time=t,Speed=speed*distance,Stop=i}
  end
  t-=duration
 end
end
function Rules.Pose(action,time,speed,phase)
 local breathe=math.sin(time*1.8+phase)*.025
 local pose={Bob=breathe,Lean=0,Head=math.sin(time*.55+phase)*.10,LeftArm=.04,RightArm=.04,LeftLeg=0,RightLeg=0,Tool=0}
 if action=="Walk" then
  local stride=math.sin(time*7.2);local strength=math.clamp(speed/Rules.Speed,0,1)
  pose.LeftLeg=stride*.42*strength;pose.RightLeg=-pose.LeftLeg
  pose.LeftArm=-stride*.28*strength;pose.RightArm=stride*.20*strength
  pose.Bob=math.abs(math.sin(time*7.2))*.075*strength;pose.Lean=.035*strength
 elseif action=="Mine" then
  local cycle=time%2.7
  if cycle<.85 then pose.RightArm=.45+1.75*smooth(cycle/.85)
  elseif cycle<1.15 then pose.RightArm=2.2-1.2*smooth((cycle-.85)/.3)
  elseif cycle<1.5 then pose.RightArm=1-.55*smooth((cycle-1.15)/.35)
  else pose.RightArm=.45 end
  pose.LeftArm=.22;pose.Lean=.10;pose.Tool=-2;pose.Head=0
 elseif action=="Inspect" then
  pose.RightArm=.8;pose.LeftArm=.9;pose.Head=0;pose.Lean=.12
 elseif action=="Rest" then
  pose.LeftArm=.15;pose.RightArm=.12;pose.Lean=-.035
  if time%10>6 then pose.LeftArm=1.35+math.sin(time*1.1)*.08 end
 elseif action=="Wave" then
  pose.LeftArm=2.4+math.sin(time*10)*.15;pose.Head=0
 end
 return pose
end
return Rules
