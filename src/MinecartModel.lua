local Config=require(script.Parent.Config)
local Cart={}
local mounts=setmetatable({},{__mode="k"})
function Cart.Create(parent)
 local model=Instance.new("Model");model.Name="Minecart"
 local wood=Color3.fromRGB(116,78,43);local iron=Color3.fromRGB(67,72,72)
 local function part(name,size,at,color,material,shape)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=at;p.Color=color;p.Material=material;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
  if shape then p.Shape=shape end;p.Parent=model;return p
 end
 part("Bed",Vector3.new(4.8,.5,6),CFrame.new(0,1.45,0),wood,Enum.Material.WoodPlanks)
 for _,x in {-2.4,2.4} do
  part("Oak side",Vector3.new(.25,2.2,6),CFrame.new(x,2.6,0),wood,Enum.Material.WoodPlanks)
  part("Side rim",Vector3.new(.35,.22,6.3),CFrame.new(x,3.8,0),iron,Enum.Material.Metal)
  for _,z in {-2.25,2.25} do
   part("Iron strap",Vector3.new(.3,2.35,.25),CFrame.new(x,2.6,z),iron,Enum.Material.Metal)
   part("Axle",Vector3.new(5.6,.25,.25),CFrame.new(0,.95,z),iron,Enum.Material.Metal)
   part("Wheel",Vector3.new(.48,1.85,1.85),CFrame.new(x/2.4*3.1,.95,z),iron,Enum.Material.Metal,Enum.PartType.Cylinder)
   part("Wheel hub",Vector3.new(.55,.5,.5),CFrame.new(x/2.4*3.15,.95,z),Color3.fromRGB(144,122,80),Enum.Material.Metal,Enum.PartType.Cylinder)
  end
 end
 for _,z in {-3,3} do
  part("Oak end",Vector3.new(4.8,2.2,.25),CFrame.new(0,2.6,z),wood,Enum.Material.WoodPlanks)
  part("End rim",Vector3.new(5,.22,.35),CFrame.new(0,3.8,z),iron,Enum.Material.Metal)
 end
 part("Push handle",Vector3.new(4.4,.25,.25),CFrame.new(0,2.3,3.65),iron,Enum.Material.Metal)
 for _,x in {-1.9,1.9} do part("Handle bracket",Vector3.new(.2,.2,1),CFrame.new(x,2.3,3.3),iron,Enum.Material.Metal) end
 local load=Instance.new("Model");load.Name="Cargo";load.Parent=model
 for i=1,12 do
  local p=part("Ore"..i,Vector3.new(1.2,.9,1.4),CFrame.new(),Color3.new(1,1,1),Enum.Material.Rock,Enum.PartType.Ball);p.Parent=load
 end
 local board=Instance.new("BillboardGui");board.Name="CartLoad";board.Size=UDim2.fromOffset(180,40);board.StudsOffsetWorldSpace=Vector3.new(0,4.8,0);board.MaxDistance=30;board.Parent=model
 local anchor=model.Bed;board.Adornee=anchor
 local label=Instance.new("TextLabel");label.Name="Load";label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.TextColor3=Color3.fromRGB(255,226,155);label.TextStrokeTransparency=.25;label.Font=Enum.Font.GothamBold;label.TextSize=15;label.Parent=board
 model.PrimaryPart=model.Bed;model.Bed.PivotOffset=CFrame.new(0,-1.45,0)
 model.WorldPivot=CFrame.new();model.Parent=parent;return model
end
-- Native character joints carry the visual at the same cadence as the avatar.
-- Never PivotTo a welded model: that would move the character assembly too.
function Cart.Mount(model,root,offset)
 local old=mounts[model]
 if old and old.Root==root and old.Offset==offset then return end
 if not old and not root then return end
 if old then
  for part,joint in old.Joints do part.Anchored=true;joint:Destroy() end
  mounts[model]=nil
 end
 if not root then return end
 local binding={Root=root,Offset=offset,Joints={}};mounts[model]=binding
 local pivot=model:GetPivot()
 for _,part in model:GetDescendants() do if part:IsA("BasePart") then
  local joint=Instance.new("Weld");joint.Name="CartMount";joint.Part0=root;joint.Part1=part
  joint.C0=offset*pivot:ToObjectSpace(part.CFrame);joint.Parent=part
  part.Massless=true;part.Anchored=false;binding.Joints[part]=joint
 end end
end
function Cart.Update(model,frame,count,ore,owner)
 -- Use the model pivot only after positioning cargo in model-local coordinates.
 local binding=mounts[model]
 local old=binding and binding.Root.CFrame*binding.Offset or model:GetPivot()
 if model:GetAttribute("ShownCount")~=count or model:GetAttribute("ShownOre")~=ore then
 model:SetAttribute("ShownCount",count);model:SetAttribute("ShownOre",ore)
 for i,p in model.Cargo:GetChildren() do
  local layer=math.ceil(i/6);local slot=(i-1)%6
  local ratio=math.clamp(count/100,0,1);p.Transparency=count>0 and i<=math.max(3,math.ceil(ratio*12)) and 0 or 1
  p.Size=Vector3.new(1.3,.45+ratio*.65,1.5)
  local at=CFrame.new((slot%2-.5)*2,1.65+ratio*.8+(layer-1)*.55,-1.8+math.floor(slot/2)*1.8)*CFrame.Angles(0,i*.7,i*.08)
  if binding then binding.Joints[p].C0=binding.Offset*at else p.CFrame=old*at end
  p.Color=Config.Ores[ore or "Bauxite"].Color
 end
 end
 model.CartLoad.Load.Text=(owner or "Minecart").." · "..count.."/100"
 if not binding then model:PivotTo(frame) end
end
function Cart.Preview(parent)
 local view=Instance.new("ViewportFrame");view.Name="MinecartPreview";view.BackgroundTransparency=1
 view.Ambient=Color3.fromRGB(210,200,180);view.LightColor=Color3.new(1,1,1);view.Parent=parent
 local camera=Instance.new("Camera");camera.CFrame=CFrame.lookAt(Vector3.new(10,8,-14),Vector3.new(0,2,0));camera.FieldOfView=38;camera.Parent=view;view.CurrentCamera=camera
 local model=Cart.Create(view);Cart.Update(model,CFrame.new(),0,"Bauxite");model.CartLoad:Destroy()
 return view
end
return Cart
