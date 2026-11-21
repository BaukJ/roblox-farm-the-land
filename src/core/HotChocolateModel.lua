local Mug={}

function Mug.Add(parent,frame,scale,anchored)
 local function piece(name,size,offset,color,shape)
  local part=Instance.new("Part")
  part.Name=name
  part.Size=size*scale
  local rotation=offset.Rotation
  part.CFrame=frame*CFrame.new(offset.Position*scale)*rotation
  part:SetAttribute("ConsumptionOffset",CFrame.new(offset.Position*scale)*rotation)
  part.Color=color
  part.Shape=shape or Enum.PartType.Block
  part.Material=Enum.Material.SmoothPlastic
  part.Anchored=anchored
  part.CanCollide=false
  part.CanQuery=false
  part.CanTouch=false
  part.Massless=true
  part.Parent=parent
  return part
 end
 local red=Color3.fromRGB(177,33,46)
 local cream=Color3.fromRGB(255,235,198)
 local cylinder=Enum.PartType.Cylinder
 local upright=CFrame.Angles(0,0,math.pi/2)
 local handle=piece("Handle",Vector3.new(.76,.77,.77),upright,red,cylinder)
 -- The grip and consumption pose follow the upright mug axis.
 handle:SetAttribute("ConsumptionOffset",CFrame.new())
 local function trim(name,size,offset,color,shape)
  local part=piece(name,size,offset,color,shape)
  part:SetAttribute("ConsumptionOffset",handle.CFrame:ToObjectSpace(part.CFrame))
  if not anchored then
   local weld=Instance.new("WeldConstraint")
   weld.Part0=handle
   weld.Part1=part
   weld.Parent=part
  end
 end
 trim("Ceramic rim",Vector3.new(.07,.82,.82),CFrame.new(0,.39,0)*upright,cream,cylinder)
 trim("Cocoa",Vector3.new(.015,.69,.69),CFrame.new(0,.429,0)*upright,Color3.fromRGB(96,47,29),cylinder)
 trim("Foot",Vector3.new(.08,.65,.65),CFrame.new(0,-.37,0)*upright,cream,cylinder)
 for i=0,10 do
  local angle=-math.pi/2+i*math.pi/10
  trim("Ceramic loop",Vector3.new(.12,.12,.13),CFrame.new(.36+.27*math.cos(angle),.28*math.sin(angle),0),red,Enum.PartType.Ball)
 end
 for _,x in {-.14,.12} do
  trim("Marshmallow",Vector3.new(.12,.065,.12),CFrame.new(x,.454,x*.5)*CFrame.Angles(0,x*4,0),cream)
 end
 for i=0,2 do
  trim("Snowflake",Vector3.new(.045,.32,.025),CFrame.new(0,0,.386)*CFrame.Angles(0,0,i*math.pi/3),cream)
 end
 return handle
end

return Mug
