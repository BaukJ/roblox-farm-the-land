local Snowball={ReleaseDelay=.22,ThrowDuration=.54}
local shades={Color3.fromRGB(234,247,255),Color3.fromRGB(211,229,242),Color3.fromRGB(248,253,255)}

function Snowball.ThrowPitch(elapsed)
 local windup=.13
 if elapsed<windup then
  local progress=math.clamp(elapsed/windup,0,1)
  return -.8*math.sin(progress*math.pi/2)
 end
 if elapsed<Snowball.ReleaseDelay then
  local progress=(elapsed-windup)/(Snowball.ReleaseDelay-windup)
  return -.8+2.55*progress^2
 end
 local recovery=math.clamp((elapsed-Snowball.ReleaseDelay)/(Snowball.ThrowDuration-Snowball.ReleaseDelay),0,1)
 return 1.75*(1-recovery)^2
end

function Snowball.Add(parent,frame,size,anchored)
 local function piece(name,offset,scale,color)
  local part=Instance.new('Part');part.Name=name;part.Shape=Enum.PartType.Ball
  part.Size=scale*size;part.CFrame=frame*CFrame.new(offset*size)
  part.Material=Enum.Material.Snow;part.Color=color;part.Anchored=anchored
  part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Massless=true;part.Parent=parent
  return part
 end
 local core=piece('Handle',Vector3.zero,Vector3.new(.95,1,.92),shades[1])
 for i=1,9 do
  local y=(i-5)/5;local angle=i*2.4;local radius=math.sqrt(1-y*y)
  local offset=Vector3.new(math.cos(angle)*radius,y,math.sin(angle)*radius)*.39
  local lump=piece('Packed snow',offset,Vector3.new(.35,.28,.32),shades[i%3+1])
  if not anchored then
   local weld=Instance.new('WeldConstraint');weld.Part0=core;weld.Part1=lump;weld.Parent=lump
  end
 end
 return core
end

function Snowball.Surface(mound,position)
 local point=mound.CFrame:PointToObjectSpace(position)
 local half=mound.Size/2
 local radius=(point/half).Magnitude
 if radius==0 then return mound.CFrame:PointToWorldSpace(Vector3.new(0,half.Y,0)) end
 return mound.CFrame:PointToWorldSpace(point/radius)
end

return Snowball
