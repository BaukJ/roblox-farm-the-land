-- Static rooted wildflowers; also upgrades the original round blossom markers.
local Flowers={}
function Flowers.Plant(parent,frame,color,height,scale,name,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local C=api.CFrame or CFrame;local RGB=api.Color3 or Color3;local E=api.Enum or Enum
 height=height or 1;scale=scale or 1
 local plant=I.new("Model");plant.Name=name or "Wildflower";plant.Parent=parent
 local function piece(name,size,offset,color,class)
  local p=I.new(class or "Part");p.Name=name;p.Size=size*scale;p.CFrame=frame*C.new(offset*scale)
  p.Color=color;p.Material=E.Material.SmoothPlastic;p.Anchored=true
  p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=plant;return p
 end
 local green=RGB.fromRGB(65,112,52)
 piece("Slender stem",V.new(.09,height,.09),V.new(0,height/2,0),green)
 for _,side in {-1,1} do
  local leaf=piece("Pointed leaf",V.new(.2,.1,.6),V.new(side*.16,height*(side==1 and .35 or .6),0),RGB.fromRGB(77,132,59),"WedgePart")
  leaf.CFrame*=C.Angles(0,side*math.pi/2,side*.4)
 end
 -- A low, open five-petal silhouette with a contrasting pollen disc.
 for petal=1,5 do
  local angle=petal*math.pi*2/5
  local p=piece("Flower petal",V.new(.42,.1,.7),V.new(math.sin(angle)*.25,height,math.cos(angle)*.25),color)
  local mesh=I.new("SpecialMesh");mesh.MeshType=E.MeshType.Sphere;mesh.Parent=p
  p.CFrame*=C.Angles(.12,angle,0)
 end
 local center=piece("Pollen disc",V.new(.09,.23,.23),V.new(0,height+.055,0),RGB.fromRGB(174,112,37))
 center.Shape=E.PartType.Cylinder;center.CFrame*=C.Angles(0,0,math.pi/2)
 return plant
end
function Flowers.Upgrade(map,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local C=api.CFrame or CFrame;local E=api.Enum or Enum
 local garden=map:FindFirstChild("Wildflower garden")
 if not garden then garden=I.new("Folder");garden.Name="Wildflower garden";garden.Parent=map end
 local originals={}
 for _,p in map:GetDescendants() do
  if p:IsA("BasePart") and (p.Name=="Wildflowers" or p.Name=="Meadow wildflower") then table.insert(originals,p) end
 end
 for index,old in originals do
  local bed=old.Name=="Wildflowers";local at=old.CFrame.Position
  local base=V.new(at.X,bed and 1 or .15,at.Z)
  local height=.85+(index%4)*.13;local scale=bed and 1.05 or .85
  local frame=C.new(base)*C.Angles(0,index*2.399,0)
  Flowers.Plant(garden,frame,old.Color,height,scale,bed and "Garden daisy" or "Meadow wildflower plant",api)
  old:Destroy()
 end
 for _,plant in garden:GetChildren() do
  local stem=plant:FindFirstChild("Slender stem")
  if stem then for _,p in plant:GetChildren() do
   if p.Name=="Flower petal" then
    p.Shape=E.PartType.Block;p.Size=V.new(.42,.1,.7)*(stem.Size.X/.09)
    if not p:FindFirstChildOfClass("SpecialMesh") then local mesh=I.new("SpecialMesh");mesh.MeshType=E.MeshType.Sphere;mesh.Parent=p end
   end
  end end
 end
 return garden
end
return Flowers
