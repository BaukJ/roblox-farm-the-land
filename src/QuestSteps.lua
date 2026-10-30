-- A step is three studs of grounded horizontal travel. Discontinuities reset the sample.
local Steps={}
function Steps.Sample(previous,sample,dt)
 if not sample or not sample.Active then return nil,0 end
 local nextState={Root=sample.Root,X=sample.X,Y=sample.Y,Z=sample.Z,Distance=0}
 if not previous or previous.Root~=sample.Root or dt<=0 or dt>.75 then return nextState,0 end
 local dx,dz=sample.X-previous.X,sample.Z-previous.Z
 local distance=math.sqrt(dx*dx+dz*dz)
 local speed=math.clamp(sample.Speed or 16,16,122)
 if distance>speed*dt*1.6+.25 or math.abs(sample.Y-previous.Y)>math.max(4,distance*1.5) then return nextState,0 end
 local total=previous.Distance+distance
 local count=math.floor(total/3);nextState.Distance=total-count*3
 return nextState,count
end
return Steps
