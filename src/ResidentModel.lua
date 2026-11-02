-- Classic Roblox silhouettes with layered work clothes and articulated cosmetic limbs.
local Model={}
function Model.Create(definition,parent,api)
 local I=api and api.Instance or Instance;local CF=api and api.CFrame or CFrame
 local V=api and api.Vector3 or Vector3;local C=api and api.Color3 or Color3;local E=api and api.Enum or Enum
 local U=api and api.UDim2 or UDim2
 local Pickaxe=api and api.Pickaxe or require(script.Parent.PickaxeModel)
 local model=I.new("Model");model.Name=definition.Id;model:SetAttribute("QuarryResident",true)
 local groups={};local all={}
 local function part(group,name,size,frame,color,material,shape)
  local p=I.new("Part");p.Name=name;p.Size=size;p.CFrame=frame;p.Color=color;p.Material=material or E.Material.SmoothPlastic
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=true
  if shape then p.Shape=shape end
  p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=model
  groups[group]=groups[group] or {};table.insert(groups[group],{Part=p,Local=frame});table.insert(all,p);return p
 end
 local function block(g,n,x,y,z,w,h,d,c,m) return part(g,n,V.new(w,h,d),CF.new(x,y,z),c,m) end
 local skin=C.fromRGB(table.unpack(definition.Skin));local coat=C.fromRGB(table.unpack(definition.Coat));local hat=C.fromRGB(table.unpack(definition.Hat))
 local dark=C.fromRGB(44,46,51);local leather=C.fromRGB(82,57,39);local brass=C.fromRGB(199,164,87);local cloth=C.fromRGB(50,64,78)
 block("Body","Work shirt",0,3.15,0,1.85,1.95,1.02,coat)
 block("Body","Overall bib",0,2.95,-.54,1.4,1.35,.10,cloth)
 for _,x in {-.58,.58} do
  block("Body","Overall strap",x,3.83,-.55,.21,.85,.11,cloth)
  block("Body","Brass strap button",x,3.43,-.63,.13,.13,.07,brass,E.Material.Metal)
 end
 block("Body","Stitched bib pocket",0,3.02,-.62,.65,.45,.08,coat)
 block("Body","Leather belt",0,2.38,0,1.94,.20,1.08,leather)
 block("Body","Belt buckle",0,2.38,-.58,.30,.24,.1,brass,E.Material.Metal)
 block("Body","Ore satchel",.98,2.48,.28,.55,.85,.72,leather)
 block("Body","Satchel flap",.98,2.82,.27,.58,.16,.76,C.fromRGB(109,77,48))
 block("Body","Small pack",0,3.18,.75,1.36,1.5,.64,leather)
 for _,x in {-.43,.43} do block("Body","Pack strap",x,3.18,1.09,.14,1.5,.05,brass) end
 block("Body","Rolled blanket",0,4.03,.76,1.72,.43,.54,hat)
 for _,side in {-1,1} do
  local g=side<0 and "LeftArm" or "RightArm"
  block(g,"Sleeve",0,-.55,0,.69,1.16,.80,coat)
  block(g,"Rolled cuff",0,-1.02,0,.73,.23,.84,C.fromRGB(207,195,166))
  block(g,"Forearm",0,-1.35,0,.62,.56,.70,skin)
  block(g,"Leather glove",0,-1.74,0,.66,.40,.74,leather)
  local leg=side<0 and "LeftLeg" or "RightLeg"
  block(leg,"Work trousers",0,-.73,0,.81,1.50,.91,cloth)
  block(leg,"Knee patch",0,-.95,-.48,.57,.48,.08,coat)
  block(leg,"Boot",0,-1.80,-.13,.85,.60,1.16,dark)
  block(leg,"Boot sole",0,-2.08,-.17,.89,.12,1.21,leather)
 end
 local head=block("Head","Head",0,0,0,1.5,1.5,1.4,skin)
 local mesh=I.new("SpecialMesh");mesh.MeshType=E.MeshType.Head;mesh.Scale=V.new(1,1,1);mesh.Parent=head
 local face=I.new("Decal");face.Face=E.NormalId.Front;face.Texture="rbxasset://textures/face.png";face.Parent=head
 block("Head","Hair",0,.51,.10,1.53,.52,1.29,dark)
 block("Head","Hair back",0,.05,.64,1.45,.82,.14,dark)
 block("Head","Miner cap",0,.84,0,1.73,.48,1.63,hat)
 block("Head","Cap brim",0,.63,-.48,1.94,.13,1.36,hat)
 block("Head","Cap band",0,.65,0,1.77,.14,1.67,leather)
 block("Head","Lamp housing",0,.87,-.84,.48,.42,.18,brass,E.Material.Metal)
 block("Head","Lamp glass",0,.87,-.95,.30,.27,.06,C.fromRGB(255,231,170),E.Material.Neon)
 local board=I.new("BillboardGui");board.Name="ResidentName";board.Size=U.fromOffset(180,44);board.StudsOffset=V.new(0,1.9,0);board.MaxDistance=26;board.AlwaysOnTop=false;board.Parent=head
 local name=I.new("TextLabel");name.BackgroundTransparency=1;name.Size=U.fromScale(1,.52);name.Font=E.Font.GothamBold;name.TextSize=13;name.TextColor3=C.fromRGB(245,231,195);name.TextStrokeTransparency=.45;name.Text=definition.Name;name.Parent=board
 local role=name:Clone();role.Position=U.fromScale(0,.52);role.TextSize=10;role.TextColor3=C.fromRGB(196,209,207);role.Text=definition.Role.." · NPC";role.Parent=board
 local tool=Pickaxe.Create(definition.Pickaxe)
 groups.Tool={}
 for _,p in tool:GetDescendants() do if p:IsA("BasePart") then
  p.Size*=.62;p.CFrame=CF.new(p.CFrame.Position*.62)*p.CFrame.Rotation
  table.insert(groups.Tool,{Part=p,Local=p.CFrame});table.insert(all,p)
 end end
 tool.Parent=model;model.Parent=parent
 return {Model=model,Groups=groups,Parts=all,Tool=tool,Head=head,Board=board}
end
function Model.Pose(rig,frame,pose,api)
 local CF=api and api.CFrame or CFrame
 local body=frame*CF.new(0,pose.Bob,0)*CF.Angles(pose.Lean,0,0)
 local right=body*CF.new(1.30,4.02,0)*CF.Angles(pose.RightArm,0,-.055)
 local transforms={Body=body,Head=body*CF.new(0,4.94,0)*CF.Angles(.02,pose.Head,0),
  LeftArm=body*CF.new(-1.30,4.02,0)*CF.Angles(pose.LeftArm,0,.055),RightArm=right,
  LeftLeg=frame*CF.new(-.48,2.14,0)*CF.Angles(pose.LeftLeg,0,0),RightLeg=frame*CF.new(.48,2.14,0)*CF.Angles(pose.RightLeg,0,0),
  Tool=right*CF.new(0,-1.80,-.30)*CF.Angles(pose.Tool,0,0)*CF.Angles(0,math.pi/2,0)}
 for group,parts in rig.Groups do for _,record in parts do record.Part.CFrame=transforms[group]*record.Local end end
end
return Model
