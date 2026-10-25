-- Local, code-built village landmarks: no external art or asset downloads required.
local Details={}
function Details.Build(map,api)
 local part,rock,tree,beam=api.Part,api.Rock,api.Tree,api.Beam
 local colors=api.Colors; local rng=Random.new(930)
 local folder=Instance.new("Folder"); folder.Name="VillageLandmarks"; folder.Parent=map
 local brass=Color3.fromRGB(220,173,72); local iron=Color3.fromRGB(94,108,120)
 local function piece(frame,name,size,offset,color,material,class)
  local p=part(name,size,frame:PointToWorldSpace(offset),color,material,folder,class)
  p.CFrame=frame*CFrame.new(offset); p.CanCollide=false; p.CanQuery=false; return p
 end
 for name,frame in pairs(api.Frames) do
  -- Broad fabric awnings and strong colour accents distinguish the street fronts.
  local tint=({PickaxeShop=Color3.fromRGB(66,122,164),UpgradeShop=Color3.fromRGB(145,96,153),SellShop=Color3.fromRGB(78,145,101),MinersShop=Color3.fromRGB(48,140,146),WarehouseShop=Color3.fromRGB(168,111,66)})[name]
  local front=name=="WarehouseShop" and -23 or -12
  local stripes=name=="WarehouseShop" and 2 or 3;local width=name=="WarehouseShop" and 2.6 or 3;local center=name=="WarehouseShop" and 10 or 0
  for i=-stripes,stripes do
   local awning=piece(frame,"Striped shop awning",Vector3.new(width,.25,6),Vector3.new(center+i*width,8.4,front),i%2==0 and tint or Color3.fromRGB(237,224,185),Enum.Material.Fabric)
   awning.CFrame*=CFrame.Angles(.12,0,0)
   piece(frame,"Awning scallop",Vector3.new(width,1,.22),Vector3.new(center+i*width,7.9,front-3),i%2==0 and tint or Color3.fromRGB(237,224,185),Enum.Material.Fabric)
  end
  if name=="PickaxeShop" then
   -- Oversized crossed picks above a forge: readable across the whole square.
   for _,side in ipairs({-1,1}) do
    local icon=frame*CFrame.new(0,22,-4)*CFrame.Angles(0,0,side*.65)
    piece(icon,"Toolsmith landmark handle",Vector3.new(.65,8,.65),Vector3.zero,colors.Wood,Enum.Material.Wood)
    piece(icon,"Toolsmith landmark pick head",Vector3.new(6.5,1,1.1),Vector3.new(0,3.5,0),Color3.fromRGB(183,195,205),Enum.Material.Metal)
   end
   piece(frame,"Forge hearth",Vector3.new(5,2.5,4),Vector3.new(-8,2,-3),colors.Dark,Enum.Material.Cobblestone)
   piece(frame,"Forge coals",Vector3.new(3,.4,2),Vector3.new(-8,3.4,-3),Color3.fromRGB(246,119,48),Enum.Material.Neon)
   piece(frame,"Smith chimney",Vector3.new(3,16,3),Vector3.new(-9,15,6),Color3.fromRGB(133,115,102),Enum.Material.Brick)
  elseif name=="UpgradeShop" then
   local hub=frame*CFrame.new(0,22,-4)
   local disc=piece(hub,"Tinkerer gear",Vector3.new(1,6,6),Vector3.zero,brass,Enum.Material.Metal); disc.Shape=Enum.PartType.Cylinder; disc.CFrame*=CFrame.Angles(0,math.pi/2,0)
   for i=1,10 do
    local angle=i*math.pi/5
    local tooth=piece(hub,"Gear tooth",Vector3.new(1.3,1.4,1),Vector3.new(math.cos(angle)*3,math.sin(angle)*3,0),brass,Enum.Material.Metal)
    tooth.CFrame*=CFrame.Angles(0,0,angle)
   end
   piece(hub,"Gear axle",Vector3.new(1.4,1.4,1.3),Vector3.zero,colors.Dark,Enum.Material.Metal)
   for i=1,3 do piece(frame,"Workshop copper pipe",Vector3.new(.5,5+i,.5),Vector3.new(-8+i*2,5,3),Color3.fromRGB(180,117,77),Enum.Material.Metal) end
  elseif name=="SellShop" then
   local hub=frame*CFrame.new(0,22,-4)
   local coin=piece(hub,"Exchange golden coin",Vector3.new(1,6,6),Vector3.zero,brass,Enum.Material.Metal); coin.Shape=Enum.PartType.Cylinder; coin.CFrame*=CFrame.Angles(0,math.pi/2,0)
   api.Sign("Exchange coin emblem",hub.Position+frame.LookVector*.7,frame.LookVector,"◉ ",3,3,folder)
   piece(frame,"Trading scale stem",Vector3.new(.35,4,.35),Vector3.new(-3,5.8,-7),brass,Enum.Material.Metal)
   piece(frame,"Trading scale beam",Vector3.new(6,.3,.3),Vector3.new(-3,7.8,-7),brass,Enum.Material.Metal)
   for _,x in ipairs({-5.5,-.5}) do
    piece(frame,"Scale chain",Vector3.new(.1,1.8,.1),Vector3.new(x,6.8,-7),iron,Enum.Material.Metal)
    piece(frame,"Scale pan",Vector3.new(2.3,.2,2),Vector3.new(x,5.8,-7),brass,Enum.Material.Metal)
   end
  elseif name=="MinersShop" then
   piece(frame,"Machinery display chassis",Vector3.new(8,2.5,7),Vector3.new(-5,2,-16),tint,Enum.Material.Metal)
   for _,x in ipairs({-9,-1}) do piece(frame,"Display caterpillar track",Vector3.new(1.5,2,9),Vector3.new(x,1.4,-16),colors.Dark,Enum.Material.DiamondPlate) end
   piece(frame,"Display drill shaft",Vector3.new(1.4,1.4,6),Vector3.new(-5,3.8,-22),iron,Enum.Material.Metal)
   for i=1,5 do
    local ring=piece(frame,"Display drill spiral",Vector3.new(2.8,2.8,.3),Vector3.new(-5,3.8,-19-i),brass,Enum.Material.Metal)
    ring.CFrame*=CFrame.Angles(0,0,i*.8)
   end
   piece(frame,"Engineer exhaust",Vector3.new(1,9,1),Vector3.new(-7,7,-14),iron,Enum.Material.Metal)
  else
   for i=1,3 do
    piece(frame,"Warehouse crate emblem",Vector3.new(3.8,3.8,3.8),Vector3.new((i-2)*4,27+(i==2 and 3 or 0),-4),Color3.fromRGB(179,139,83),Enum.Material.WoodPlanks)
   end
  end
 end
 -- Open-sky garden terrace. Hills sit outside the walkable meadow, behind low stone walls.
 for _,side in ipairs({-1,1}) do
  for z=37,257,25 do
   rock(Vector3.new(side*158,-2,z),Vector3.new(40,25+rng:NextNumber(0,12),36),Color3.fromRGB(102,137,88),folder)
   tree(side*rng:NextNumber(127,140),z+rng:NextNumber(-5,5),rng:NextNumber(1,1.5))
   local hedge=part("Terrace juniper",Vector3.new(9,5,14),Vector3.new(side*140,3,z),Color3.fromRGB(66,108,76),Enum.Material.Grass,folder); hedge.Shape=Enum.PartType.Ball
  end
 end
 for x=-125,125,25 do
  rock(Vector3.new(x,-1,281),Vector3.new(38,25,35),Color3.fromRGB(108,141,90),folder)
  if x~=0 then tree(x==25 and 39 or x,256,1.1+rng:NextNumber(0,.4)) end
 end
 for _,side in ipairs({-1,1}) do for i=1,4 do
  -- Peaks are scenic silhouettes rather than four vertical enclosing faces.
  local center=Vector3.new(side*(220+i*28),15,190+i*28)
  local mountain=part("Distant alpine peak",Vector3.new(105,90+i*12,120),center,Color3.fromRGB(125+i*5,148+i*3,145+i*4),Enum.Material.Rock,folder,"WedgePart")
  mountain.CFrame*=CFrame.Angles(0,side*(.3+i*.35),0); mountain.CanCollide=false; mountain.CanQuery=false
 end end
 -- Orchard corners, a low timber fence and lantern-lit garden edges soften the square.
 for _,x in ipairs({-112,112}) do for _,z in ipairs({47,91,145,214,244}) do tree(x,z,.9) end end
 for _,side in ipairs({-1,1}) do
  for z=35,255,15 do
   part("Meadow fence post",Vector3.new(.7,4,.7),Vector3.new(side*132,2,z),colors.Wood,Enum.Material.Wood,folder)
   for _,y in ipairs({1.5,3}) do beam("Meadow fence rail",Vector3.new(side*132,y,z),Vector3.new(side*132,y,z+15),.35,colors.Wood,folder) end
  end
  for i=1,36 do
   local blossom=part("Meadow wildflower",Vector3.new(.55,.65,.55),Vector3.new(side*rng:NextNumber(97,123),.7,rng:NextNumber(38,250)),i%3==0 and Color3.fromRGB(240,193,83) or Color3.fromRGB(192,154,204),Enum.Material.SmoothPlastic,folder)
   blossom.Shape=Enum.PartType.Ball; blossom.CanCollide=false; blossom.CanQuery=false
  end
 end
 map:SetAttribute("VillageVersion",2)
end
return Details
