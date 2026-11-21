local Crown={}
function Crown.Create(head,rank)
 local palette={Color3.fromRGB(237,180,50),Color3.fromRGB(190,207,222),Color3.fromRGB(184,108,59)}
 local color=palette[rank];if not color then return end
 local model=Instance.new("Model");model.Name="WealthCrown3D";model:SetAttribute("Rank",rank)
 local function part(name,size,at,tint,shape)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.Color=tint;p.Material=Enum.Material.Metal
  p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CastShadow=false
  p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;if shape then p.Shape=shape end
  p.CFrame=head.CFrame*at;p.Parent=model
  local weld=Instance.new("WeldConstraint");weld.Part0=head;weld.Part1=p;weld.Parent=p;return p
 end
 for i=0,15 do
  local a=i*math.pi/8;local frame=CFrame.new(0,3.65,0)*CFrame.Angles(0,a,0)*CFrame.new(0,0,-.72)
  part("Crown band",Vector3.new(.3,.32,.13),frame,color)
  for _,y in {-.19,.19} do part("Rolled rim",Vector3.new(.31,.08,.18),frame*CFrame.new(0,y,0),color:Lerp(Color3.new(1,1,1),.2)) end
 end
 for i=0,7 do
  local a=i*math.pi/4;local frame=CFrame.new(0,3.8,0)*CFrame.Angles(0,a,0)*CFrame.new(0,0,-.72)
  for _,side in {-1,1} do
   part("Crown point",Vector3.new(.11,.6,.14),frame*CFrame.new(side*.1,.23,0)*CFrame.Angles(0,0,side*-.35),color)
  end
  part("Tip pearl",Vector3.new(.16,.16,.16),frame*CFrame.new(0,.53,0),color:Lerp(Color3.new(1,1,1),.35),Enum.PartType.Ball)
  local gem=part("Set gemstone",Vector3.new(.18,.2,.1),frame*CFrame.new(0,-.1,-.1)*CFrame.Angles(0,0,math.pi/4),rank==1 and Color3.fromRGB(35,155,116) or Color3.fromRGB(76,125,201));gem.Material=Enum.Material.Glass
 end
 model.Parent=head;return model
end
return Crown
