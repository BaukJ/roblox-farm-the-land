-- Shared by the avatar attachments and workshop previews: identical art/size stages on either hip.
local BagModel={}
function BagModel.Create(level)
 level=math.clamp(math.floor(level),0,10)
 local scale=1+level*.065
 local model=Instance.new("Model"); model.Name="HipBag"; model:SetAttribute("Level",level)
 local function piece(name,size,position,color,round)
  local p=Instance.new("Part"); p.Name=name; p.Size=size*scale; p.CFrame=CFrame.new(position*scale)
  p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Massless=true
  p.Color=color; p.Material=Enum.Material.Fabric; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
  if round then p.Shape=Enum.PartType.Ball end
  p.Parent=model; return p
 end
 local leather=Color3.fromRGB(123,76,43); local trim=Color3.fromRGB(76,46,30)
 local body=piece("Pouch",Vector3.new(.95,1.15,.72),Vector3.zero,leather,true)
 piece("Flap",Vector3.new(.94,.35,.76),Vector3.new(0,.35,-.03),trim)
 piece("Strap",Vector3.new(.18,1.1,.08),Vector3.new(0,.16,-.39),trim)
 local buckle=piece("Brass buckle",Vector3.new(.28,.24,.1),Vector3.new(0,.17,-.45),Color3.fromRGB(205,168,84))
 buckle.Material=Enum.Material.Metal
 piece("Belt loop",Vector3.new(.22,.5,.13),Vector3.new(0,.65,.23),trim)
 model.PrimaryPart=body
 return model
end
function BagModel.Preview(parent,level,position)
 local view=Instance.new("ViewportFrame"); view.Name="BagPreview"; view.Size=UDim2.fromOffset(74,86); view.Position=position or UDim2.new(); view.BackgroundTransparency=1
 view.Ambient=Color3.fromRGB(210,200,180); view.LightColor=Color3.new(1,1,1); view.Parent=parent
 local camera=Instance.new("Camera"); camera.CFrame=CFrame.lookAt(Vector3.new(2,1.3,-3.7),Vector3.zero); camera.FieldOfView=38; camera.Parent=view; view.CurrentCamera=camera
 BagModel.Create(level).Parent=view
 return view
end
return BagModel
