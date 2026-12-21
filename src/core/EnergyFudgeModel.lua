-- The same unwrapped sweet is used by the tool, item cards and eating animation.
local Fudge={}

function Fudge.Add(parent,origin,scale,anchored)
 local handle
 local function piece(name,size,position,color,yaw,material)
  local offset=CFrame.new(position*scale)*CFrame.Angles(0,yaw or 0,0)
  local part=Instance.new("Part")
  part.Name=handle and name or "Handle"
  part.Size=size*scale;part.CFrame=origin*offset
  part.Color=Color3.fromHex(color);part.Material=material or Enum.Material.SmoothPlastic
  part.Anchored=anchored;part.Massless=true;part.CastShadow=false
  part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
  part:SetAttribute("ConsumptionOffset",offset)
  part.Parent=parent
  if not handle then handle=part
  elseif not anchored then
   local weld=Instance.new("WeldConstraint",part)
   weld.Part0=handle;weld.Part1=part
  end
 end
 local function box(name,x,y,z,px,py,pz,color,yaw,material)
  piece(name,Vector3.new(x,y,z),Vector3.new(px,py,pz),color,yaw,material)
 end
 box("Cocoa fudge",1.96,.55,1.2,0,0,0,"593022")
 box("Caramel filling",1.96,.08,1.2,0,.045,0,"CB8546")
 box("Chocolate cap",1.92,.16,1.16,0,.26,0,"78452E")
 for _,x in {-.54,.02,.58} do
  box("Caramel drizzle",.11,.035,1.06,x,.35,0,"D6985B",.31)
 end
 box("Teal paper sleeve",1.00,.70,1.27,-.55,.03,0,"226B64")
 box("Dark wrapper seam",.09,.71,1.29,-.98,.03,0,"1E4949")
 box("Gold foil edge",.07,.72,1.29,-.05,.03,0,"DBB669",nil,Enum.Material.Metal)
 box("Gold label",.62,.025,.59,-.55,.395,0,"E4BB6D",math.pi/4)
 box("Label inset",.48,.027,.48,-.55,.407,0,"276861",math.pi/4)
 box("Bolt top",.10,.026,.28,-.55,.429,-.10,"FFE5A3",-.48)
 box("Bolt middle",.22,.026,.08,-.55,.429,.01,"FFE5A3")
 box("Bolt tip",.10,.026,.25,-.52,.429,.10,"FFE5A3",-.48)
 for index,z in {-.38,-.13,.27,.43} do
  box("Sea salt",.068,.036,.053,.38+index*.094,.351,z,"F3DDB5",index*.61)
 end
 return handle
end

return Fudge
