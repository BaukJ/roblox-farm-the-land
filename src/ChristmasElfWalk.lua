local Walk={}
local turnTime=.6
Walk.HopTime=.95

function Walk.Route(elf,frame)
 local points,legs={},{}
 for index=1,4 do
  local point=elf:GetAttribute('ElfRoute'..index)
  if not point then return end
  points[index]=frame*point
 end
 local speed=elf:GetAttribute('ElfSpeed')
 local total=0
 for index,point in points do
  local target=points[index%4+1]
  local delta=target-point
  local time=delta.Magnitude/speed
  legs[index]={Start=point,Finish=target,Time=time,Facing=CFrame.lookAt(point,target).Rotation}
  total+=time+turnTime
 end
 return {Legs=legs,Duration=total,Phase=elf:GetAttribute('ElfPhase')}
end

function Walk.Pose(route,now,hitAt,direction)
 local elapsed=(now+route.Phase)%route.Duration
 local pose,stride
 for index,leg in route.Legs do
  if elapsed<leg.Time then
   local blend=math.min(elapsed,leg.Time-elapsed,.32)/.32
   stride=math.sin(elapsed*math.pi*3.2)*blend
   pose=CFrame.new(leg.Start:Lerp(leg.Finish,elapsed/leg.Time)+Vector3.yAxis*(.09*math.abs(stride)))*leg.Facing
   break
  end
  elapsed-=leg.Time
  if elapsed<turnTime then
   local t=elapsed/turnTime
   pose=CFrame.new(leg.Finish)*leg.Facing:Lerp(route.Legs[index%4+1].Facing,t*t*(3-2*t))
   stride=0
   break
  end
  elapsed-=turnTime
 end
 local age=hitAt and now-hitAt
 if age and direction and age>=0 and age<Walk.HopTime then
  local air=math.min(age/.48,1)
  local retreat=math.clamp((age-.57)/.38,0,1)
  local travel=(1-(1-air)^2)*(1-retreat^2*(3-2*retreat))
  pose+=direction*(2.3*travel)+Vector3.yAxis*(6*air*(1-air))
  stride=0
 end
 return pose,stride
end

function Walk.Bind(elf,frame)
 local route=Walk.Route(elf,frame)
 if not route then return end
 local origin=elf:GetPivot()
 local limbs={}
 for _,part in elf:GetChildren() do
  local name=part.Name
  local leg=name=='Elf boot' or name=='Elf striped stocking' or name=='Stocking stripe'
  if leg or name=='Elf sleeve' or name=='Elf mitten' then
   local offset=origin:ToObjectSpace(part.CFrame)
   local joint=CFrame.new(offset.X,leg and -.52 or .88,0)
   limbs[part]={Joint=joint,Offset=joint:ToObjectSpace(offset),Swing=(leg and 1 or -.68)*math.sign(offset.X)}
  end
 end
 return {Elf=elf,Origin=origin,Route=route,Limbs=limbs,Target=elf:FindFirstChild('Snowball target')}
end

function Walk.Draw(record,torso,stride)
 record.Elf:PivotTo(torso)
 if record.Target then record.Target.CFrame=torso*CFrame.new(0,.85,0) end
 for part,limb in record.Limbs do
  part.CFrame=torso*limb.Joint*CFrame.Angles(stride*.39*limb.Swing,0,0)*limb.Offset
 end
end

return Walk
