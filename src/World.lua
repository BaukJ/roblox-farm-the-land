-- Deterministic, code-built alpine village and a physically winding mining valley.
local Config=require(game.ReplicatedStorage.Mining.Config)
local World={}
function World.Build()
 local old=workspace:FindFirstChild("MiningValley"); if old then old:Destroy() end
 local map=Instance.new("Model"); map.Name="MiningValley"; map.Parent=workspace
 local rng=Random.new(417)
 local colors={Grass=Color3.fromRGB(94,126,87),Stone=Color3.fromRGB(101,112,113),Dark=Color3.fromRGB(57,69,74),Wood=Color3.fromRGB(106,73,48),Plaster=Color3.fromRGB(225,211,176),Path=Color3.fromRGB(177,158,124)}
 local scenery=Instance.new("Folder"); scenery.Name="Scenery"; scenery.Parent=map
 local function part(name,size,position,color,material,parent,class)
  local p=Instance.new(class or "Part"); p.Name=name; p.Size=size; p.Position=position; p.Anchored=true
  p.Color=color; p.Material=material or Enum.Material.Slate; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent or scenery
  return p
 end
 local function rock(position,size,tint,parent)
  local p=part("Weathered rock",size,position,tint or colors.Stone,Enum.Material.Rock,parent)
  p.CFrame*=CFrame.Angles(rng:NextNumber(-.15,.15),rng:NextNumber(-.35,.35),rng:NextNumber(-.13,.13))
  local bevel=Instance.new("SpecialMesh"); bevel.MeshType=Enum.MeshType.Sphere; bevel.Scale=Vector3.new(1.08,1.05,1.08); bevel.Parent=p
  return p
 end
 local function beam(name,a,b,width,color,parent)
  local p=part(name,Vector3.new(width,width,(b-a).Magnitude),(a+b)/2,color,Enum.Material.Wood,parent)
  p.CFrame=CFrame.lookAt((a+b)/2,b); return p
 end
 local function sign(name,position,direction,text,width,height,parent)
  local board=part(name,Vector3.new(width or 16,height or 3,.45),position,colors.Dark,Enum.Material.WoodPlanks,parent)
  board.CFrame=CFrame.lookAt(position,position+direction); board.CanCollide=false
  for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
   local surface=Instance.new("SurfaceGui"); surface.Face=face; surface.CanvasSize=Vector2.new(800,200); surface.Parent=board
   local label=Instance.new("TextLabel"); label.Name="Caption"; label.Size=UDim2.fromScale(.96,.9); label.Position=UDim2.fromScale(.02,.05); label.BackgroundTransparency=1
   label.TextColor3=Color3.fromRGB(249,237,204); label.Font=Enum.Font.GothamBold; label.TextSize=36; label.TextWrapped=true; label.Text=text; label.Parent=surface
  end
  return board
 end
 local function path(a,b,width)
  local cap=part("Trail bend",Vector3.new(.16,width,width),a+Vector3.new(0,.08,0),colors.Path,Enum.Material.Ground); cap.Shape=Enum.PartType.Cylinder; cap.CFrame*=CFrame.Angles(0,0,math.pi/2)
  local p=part("Worn valley trail",Vector3.new(width,.16,(b-a).Magnitude+width*.35),(a+b)/2+Vector3.new(0,.08,0),colors.Path,Enum.Material.Ground)
  p.CFrame=CFrame.lookAt(p.Position,b+Vector3.new(0,.08,0)); return p
 end
 local function lamp(position)
  local stem=part("Lantern post",Vector3.new(.5,7,.5),position+Vector3.new(0,3.5,0),colors.Wood,Enum.Material.Wood)
  local light=part("Warm lantern",Vector3.new(1.1,1.5,1.1),position+Vector3.new(0,7,0),Color3.fromRGB(255,211,125),Enum.Material.Neon)
  part("Lantern cap",Vector3.new(1.6,.3,1.6),position+Vector3.new(0,7.9,0),colors.Dark,Enum.Material.Metal)
  local glow=Instance.new("PointLight"); glow.Color=light.Color; glow.Range=19; glow.Brightness=.7; glow.Shadows=true; glow.Parent=light
  stem.CanCollide=false
 end
 local function tree(x,z,scale)
  local y=0; local trunk=part("Alpine trunk",Vector3.new(1.3,8,1.3)*scale,Vector3.new(x,4*scale,z),colors.Wood,Enum.Material.Wood)
  for i=1,3 do
   local crown=part("Tree crown",Vector3.new(9-i,8-i,9-i)*scale,Vector3.new(x+(i==2 and 1.3 or -.3)*scale,(6+i*2.2)*scale,z),Color3.fromRGB(51+i*8,91+i*8,64+i*3),Enum.Material.Grass)
   crown.Shape=Enum.PartType.Ball; crown.CanCollide=false; crown.CanQuery=false
  end
  trunk.CanQuery=false
 end
 local function crate(position)
  part("Supply crate",Vector3.new(3,3,3),position+Vector3.new(0,1.5,0),Color3.fromRGB(149,111,72),Enum.Material.WoodPlanks)
  for _,y in ipairs({.3,2.7}) do part("Crate band",Vector3.new(3.1,.25,3.1),position+Vector3.new(0,y,0),colors.Wood,Enum.Material.Wood) end
 end
 part("Meadow",Vector3.new(310,4,490),Vector3.new(0,-2,-45),colors.Grass,Enum.Material.Grass)
 -- Square and radial paving, with a complete stone well at its heart.
 local square=part("Village square",Vector3.new(85,.18,80),Vector3.new(0,.09,100),Color3.fromRGB(145,145,132),Enum.Material.Cobblestone)
 for _,x in ipairs({-42,42}) do part("Square kerb",Vector3.new(1,.5,80),Vector3.new(x,.25,100),colors.Stone,Enum.Material.Cobblestone) end
 for _,z in ipairs({60,140}) do part("Square kerb",Vector3.new(85,.5,1),Vector3.new(0,.25,z),colors.Stone,Enum.Material.Cobblestone) end
 local water=part("Well water",Vector3.new(7,.2,7),Vector3.new(0,.45,100),Color3.fromRGB(68,151,166),Enum.Material.Glass); water.Transparency=.25; water.CanCollide=false
 for i=1,12 do
  local angle=i*math.pi/6; local block=part("Well stone",Vector3.new(2.4,3,1.5),Vector3.new(math.sin(angle)*4,1.5,100+math.cos(angle)*4),Color3.fromRGB(157,160,148),Enum.Material.Cobblestone)
  block.CFrame=CFrame.new(block.Position)*CFrame.Angles(0,angle,0)
 end
 for _,x in ipairs({-5.3,5.3}) do part("Well roof post",Vector3.new(.7,9,.7),Vector3.new(x,4.5,100),colors.Wood,Enum.Material.Wood) end
 beam("Well crossbeam",Vector3.new(-6,8,100),Vector3.new(6,8,100),.7,colors.Wood)
 part("Well rope",Vector3.new(.12,5,.12),Vector3.new(0,5.4,100),Color3.fromRGB(193,167,112),Enum.Material.Fabric)
 part("Well bucket",Vector3.new(1.4,1.4,1.4),Vector3.new(0,3,100),colors.Wood,Enum.Material.WoodPlanks)
 for _,side in ipairs({-1,1}) do local roof=part("Well shingle roof",Vector3.new(7,.5,11),Vector3.new(side*3,9.6,100),Color3.fromRGB(82,112,111),Enum.Material.Slate); roof.CFrame*=CFrame.Angles(0,0,side*-.35) end
 local spawn=Instance.new("SpawnLocation"); spawn.Name="CampSpawn"; spawn.Size=Vector3.new(5,.25,5); spawn.Position=Vector3.new(0,.3,110); spawn.Anchored=true; spawn.Neutral=true; spawn.Duration=0; spawn.Transparency=1; spawn.CanCollide=false; spawn.Parent=map
 local workers=Instance.new("Folder"); workers.Name="ShopWorkers"; workers.Parent=map
 local workerNames={PickaxeShop="Rowan • Toolsmith",UpgradeShop="Ada • Tinkerer",SellShop="Milo • Ore trader",WarehouseShop="Nora • Storekeeper",MinersShop="Finn • Engineer"}
 local function worker(shopName,frame,uniform)
  local model=Instance.new("Model"); model.Name=shopName.."Worker"; model:SetAttribute("Shop",shopName); model.Parent=workers
  local skin=Color3.fromRGB(232,189,143)
  local function body(name,size,offset,color)
   local p=part(name,size,frame:PointToWorldSpace(offset),color,Enum.Material.SmoothPlastic,model)
   p.CFrame=frame*CFrame.new(offset); p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; return p
  end
  local base=Vector3.new(3.5,0,-3.8)
  body("Torso",Vector3.new(2,2,1),base+Vector3.new(0,4,0),uniform)
  body("Apron",Vector3.new(1.4,2.2,.12),base+Vector3.new(0,3.7,-.56),Color3.fromRGB(96,72,48))
  body("Left Leg",Vector3.new(.9,2,1),base+Vector3.new(-.5,2,0),colors.Dark)
  body("Right Leg",Vector3.new(.9,2,1),base+Vector3.new(.5,2,0),colors.Dark)
  body("Left Arm",Vector3.new(.8,2,.9),base+Vector3.new(-1.45,4,0),skin)
  body("Right Arm",Vector3.new(.8,2,.9),base+Vector3.new(1.45,4,0),skin)
  local head=body("Head",Vector3.new(1.5,1.5,1.25),base+Vector3.new(0,5.75,0),skin)
  local face=Instance.new("Decal"); face.Face=Enum.NormalId.Front; face.Texture="rbxasset://textures/face.png"; face.Parent=head
  body("Work cap",Vector3.new(1.8,.5,1.5),base+Vector3.new(0,6.6,0),uniform:Lerp(colors.Dark,.25))
  body("Cap brim",Vector3.new(1.9,.15,.8),base+Vector3.new(0,6.4,-.85),uniform:Lerp(colors.Dark,.25))
  local board=Instance.new("BillboardGui"); board.Name="WorkerName"; board.Size=UDim2.fromOffset(180,30); board.StudsOffset=Vector3.new(0,2,0); board.MaxDistance=32; board.Parent=head
  local text=Instance.new("TextLabel"); text.Size=UDim2.fromScale(1,1); text.BackgroundTransparency=1; text.Text=workerNames[shopName]; text.TextColor3=Color3.fromRGB(248,232,190); text.TextStrokeTransparency=.4; text.TextSize=14; text.Font=Enum.Font.GothamBold; text.Parent=board
 end
 local function shop(name,position,title,roofColor)
  local facing=Vector3.new(-position.X,0,100-position.Z).Unit
  local frame=CFrame.lookAt(position,position+facing)
  local function piece(label,size,offset,color,material)
   local p=part(label,size,frame:PointToWorldSpace(offset),color,material); p.CFrame=frame*CFrame.new(offset); return p
  end
  piece("Stone shop foundation",Vector3.new(27,1,21),Vector3.new(0,.5,0),colors.Stone,Enum.Material.Cobblestone)
  piece("Warm plaster back wall",Vector3.new(25,12,1),Vector3.new(0,7,9),colors.Plaster,Enum.Material.Plaster)
  for _,x in ipairs({-12,12}) do piece("Timber side wall",Vector3.new(1,12,19),Vector3.new(x,7,0),colors.Plaster,Enum.Material.Plaster) end
  for _,x in ipairs({-12,0,12}) do piece("Exposed timber frame",Vector3.new(.7,12,.8),Vector3.new(x,7,-9),colors.Wood,Enum.Material.Wood) end
  piece("Lintel",Vector3.new(25,.7,1),Vector3.new(0,12,-9),colors.Wood,Enum.Material.Wood)
  local counter=piece(name,Vector3.new(18,3,3),Vector3.new(0,2,-8),colors.Wood,Enum.Material.WoodPlanks); counter.Parent=map
  piece("Counter worktop",Vector3.new(19,.3,4),Vector3.new(0,3.6,-8),Color3.fromRGB(165,124,78),Enum.Material.Wood)
  for _,side in ipairs({-1,1}) do
   local roof=piece("Sloping slate roof",Vector3.new(15,1,24),Vector3.new(side*6.5,15.3,0),roofColor,Enum.Material.Slate)
   roof.CFrame*=CFrame.Angles(0,0,side*-.36)
   for line=1,4 do local trim=piece("Shingle seam",Vector3.new(.18,.15,24),Vector3.new(side*line*2.8,17-line*.95,0),roofColor:Lerp(colors.Dark,.22),Enum.Material.Slate); trim.CanCollide=false end
  end
  piece("Roof ridge",Vector3.new(.9,.7,24),Vector3.new(0,18,0),roofColor,Enum.Material.Slate)
  sign(name.."Sign",frame:PointToWorldSpace(Vector3.new(0,9.7,-10)),facing,title,20,3)
  path(Vector3.new(position.X,0,position.Z)+facing*12,Vector3.new(position.X,0,position.Z)+facing*27,10)
  for _,x in ipairs({-8,8}) do
   local pane=piece("Shop window",Vector3.new(3.4,3,.2),Vector3.new(x,7.4,8.4),Color3.fromRGB(247,199,111),Enum.Material.Neon); pane.CanCollide=false
  end
  if name=="PickaxeShop" then
   for _,x in ipairs({-5,0,5}) do piece("Display pickaxe handle",Vector3.new(.2,2.7,.2),Vector3.new(x,5,-7.8),colors.Wood,Enum.Material.Wood); piece("Display pickaxe head",Vector3.new(2.2,.4,.5),Vector3.new(x,6.2,-7.8),Color3.fromRGB(166,177,177),Enum.Material.Metal) end
  elseif name=="MinersShop" then
   piece("Display engine",Vector3.new(3,2.2,2),Vector3.new(0,4.8,-7.6),roofColor,Enum.Material.Metal); piece("Display exhaust",Vector3.new(.4,2,.4),Vector3.new(-1,6.2,-7.6),colors.Dark,Enum.Material.Metal)
  elseif name=="SellShop" then
   for i=1,7 do local sample=piece("Ore sample",Vector3.new(1.2,1,1.2),Vector3.new(-5+i*1.4,4.2,-7.5),Config.Ores[Config.OreOrder[i]].Color,Enum.Material.Slate); sample.CFrame*=CFrame.Angles(0,i*.7,.2) end
  end
  crate(frame:PointToWorldSpace(Vector3.new(-9,0,-13)))
  lamp(frame:PointToWorldSpace(Vector3.new(11,0,-13)))
  worker(name,frame,roofColor)
  return counter,frame
 end
 local _,pickFrame=shop("PickaxeShop",Vector3.new(-59,0,82),"PICKAXES • THE PICK & ANVIL",Color3.fromRGB(74,111,128))
 shop("UpgradeShop",Vector3.new(-59,0,126),"UPGRADES • TINKER'S WORKSHOP",Color3.fromRGB(110,91,121))
 local sell=shop("SellShop",Vector3.new(0,0,158),"SELL ORE • VALLEY EXCHANGE",Color3.fromRGB(92,118,91))
 shop("WarehouseShop",Vector3.new(59,0,126),"STONEBRIDGE WAREHOUSE",Color3.fromRGB(136,99,72))
 shop("MinersShop",Vector3.new(59,0,82),"MINERS • MOUNTAIN MACHINERY",Color3.fromRGB(64,116,120))
 -- Shop props, benches and flower beds give the square scale and character.
 for _,x in ipairs({-27,27}) do
  part("Village bench",Vector3.new(12,.65,2.7),Vector3.new(x,2,111),colors.Wood,Enum.Material.WoodPlanks)
  for _,dx in ipairs({-4,0,4}) do
   local seat=part("VillageBenchSeat",Vector3.new(3.5,.2,2),Vector3.new(x+dx,2.4,111),colors.Wood,Enum.Material.WoodPlanks,nil,"Seat")
   seat.Transparency=1; seat:SetAttribute("EnergyRestBench",true)
  end
  part("Bench back",Vector3.new(12,2.5,.4),Vector3.new(x,3,112.3),colors.Wood,Enum.Material.Wood)
  for _,dx in ipairs({-4,4}) do part("Bench leg",Vector3.new(.6,2,.6),Vector3.new(x+dx,1,111),colors.Dark,Enum.Material.Metal) end
 end
 for _,x in ipairs({-28,28}) do for _,z in ipairs({75,132}) do
  part("Raised flower bed",Vector3.new(9,.8,5),Vector3.new(x,.4,z),colors.Stone,Enum.Material.Cobblestone)
  part("Garden soil",Vector3.new(8,.2,4),Vector3.new(x,.9,z),Color3.fromRGB(82,65,46),Enum.Material.Ground)
  for flower=1,8 do local f=part("Wildflowers",Vector3.new(.6,.65,.6),Vector3.new(x+rng:NextNumber(-3.5,3.5),1.3,z+rng:NextNumber(-1.5,1.5)),flower%2==0 and Color3.fromRGB(229,184,83) or Color3.fromRGB(172,129,186),Enum.Material.SmoothPlastic); f.Shape=Enum.PartType.Ball; f.CanCollide=false end
 end end
 sign("VillageWelcome",Vector3.new(0,6,55),Vector3.new(0,0,1),"STONEBRIDGE • MINING VALLEY\nShops in the square • Mines through the pass",28,4)
 path(Vector3.new(0,0,60),Vector3.new(0,0,20),14)
 -- Two great rocks frame the valley entrance; outer mountains contain the trail.
 rock(Vector3.new(-23,17,24),Vector3.new(28,36,34),colors.Stone)
 rock(Vector3.new(23,21,24),Vector3.new(30,44,36),colors.Stone)
 for _,x in ipairs({-119,119}) do
  part("Valley boundary",Vector3.new(16,60,285),Vector3.new(x,30,-100),colors.Stone,Enum.Material.Rock)
  for z=-225,0,45 do
   rock(Vector3.new(x*.92,12,z),Vector3.new(20,29,32),colors.Stone)
  end
  for z=-230,10,38 do
   local peak=part("Mountain peak",Vector3.new(48,rng:NextNumber(72,125),65),Vector3.new(x+(x<0 and -15 or 15),42,z),colors.Stone:Lerp(colors.Dark,rng:NextNumber(0,.3)),Enum.Material.Rock,nil,"WedgePart")
   peak.CFrame*=CFrame.Angles(0,x<0 and math.pi/2 or -math.pi/2,0)
   local cap=part("Distant snow",Vector3.new(21,20,25),peak.Position+Vector3.new(0,peak.Size.Y*.4,0),Color3.fromRGB(228,234,227),Enum.Material.Snow,nil,"WedgePart"); cap.CFrame=CFrame.new(cap.Position)*peak.CFrame.Rotation
  end
 end
 part("Head of valley",Vector3.new(250,70,18),Vector3.new(0,35,-242),colors.Stone,Enum.Material.Rock)
 -- A 980-stud main trail (~61 sec at WalkSpeed 16). Rock spurs block cross-country cuts.
 local route={Vector3.new(0,0,80),Vector3.new(0,0,30),Vector3.new(0,0,0),Vector3.new(-75,0,0),Vector3.new(-75,0,-50),Vector3.new(75,0,-50),Vector3.new(75,0,-100),Vector3.new(-75,0,-100),Vector3.new(-75,0,-150),Vector3.new(75,0,-150),Vector3.new(75,0,-200),Vector3.new(-74,0,-200)}
 local routeFolder=Instance.new("Folder"); routeFolder.Name="TrailRoute"; routeFolder.Parent=map
 local length=0
 for i=1,#route do
  if i<#route then length+=(route[i+1]-route[i]).Magnitude end
  local waypoint=part(string.format("%02d",i),Vector3.one,route[i],colors.Path,nil,routeFolder); waypoint.Transparency=1; waypoint.CanCollide=false; waypoint.CanQuery=false
 end
 local smooth={route[1]}
 for i=2,#route-1 do
  local corner=route[i]
  local before=corner+(route[i-1]-corner).Unit*10
  local after=corner+(route[i+1]-corner).Unit*10
  table.insert(smooth,before)
  for step=1,5 do
   local t=step/5
   table.insert(smooth,before*(1-t)^2+corner*(2*(1-t)*t)+after*t^2)
  end
 end
 table.insert(smooth,route[#route])
 for i=1,#smooth-1 do path(smooth[i],smooth[i+1],12) end
 map:SetAttribute("MainTrailLength",length+20); map:SetAttribute("MainTrailSeconds",(length+20)/16)
 local shortcuts=Instance.new("Folder"); shortcuts.Name="Shortcuts"; shortcuts.Parent=map
 for i=1,4 do
  local z=-25-(i-1)*50; local lo=i%2==1 and -57 or -110; local hi=i%2==1 and 110 or 57
  local gap=i%2==1 and 20 or -20; local width=14
  for _,ends in ipairs({{lo,gap-width/2},{gap+width/2,hi}}) do
   local mid=(ends[1]+ends[2])/2; local span=ends[2]-ends[1]
   part("Mountain spur",Vector3.new(span,33,23),Vector3.new(mid,16.5,z),colors.Stone,Enum.Material.Rock)
   for x=ends[1]+8,ends[2]-5,18 do rock(Vector3.new(x,31,z),Vector3.new(23,rng:NextNumber(12,23),25),colors.Stone) end
  end
  path(Vector3.new(gap,0,z+25),Vector3.new(gap,0,z-25),10)
  for _,x in ipairs({gap-8.5,gap+8.5}) do part("Pass arch pillar",Vector3.new(3,22,25),Vector3.new(x,11,z),colors.Dark,Enum.Material.Rock) end
  part("Pass arch lintel",Vector3.new(20,7,25),Vector3.new(gap,24,z),colors.Dark,Enum.Material.Rock)
  local barrier=part("Pass"..i,Vector3.new(14,20,24),Vector3.new(gap,10,z),colors.Stone,Enum.Material.Rock,shortcuts)
  barrier.Transparency=1; barrier.CanCollide=false; barrier.CanQuery=false
  local strength=({4,8,13,18})[i]; barrier:SetAttribute("RequiredStrength",strength)
  barrier:SetAttribute("PickaxeName",Config.Pickaxes[Config.PickaxeOrder[strength-1]].Name)
  if i==1 then sign("PassSign",Vector3.new(gap,6,z+14),Vector3.new(0,0,1),"CRACKED PASSAGE\nMine with E • 10 hits to break",17,4,barrier) end
 end
 local spots=Instance.new("Folder"); spots.Name="MinerSpots"; spots.Parent=map
 local walls={}
 for index,ore in ipairs(Config.OreOrder) do
  local row=math.floor((index-2)/5); local slot=(index-2)%5
  local position,direction
  if index==1 then position=Vector3.new(-38,5.5,-12); direction=Vector3.new(0,0,1)
  else
   local positions=row%2==0 and {-45,-23,-1,48,74} or {45,23,1,-48,-74}
   local x=positions[slot+1]
   position=Vector3.new(x,5.5,-50-row*50+14); direction=Vector3.new(0,0,-1)
  end
  local def=Config.Ores[ore]; local wall=part(ore.."Wall",Vector3.new(18,11,4),position,colors.Stone,Enum.Material.Rock,map)
  wall.CFrame=CFrame.lookAt(position,position+direction); wall:SetAttribute("OreType",ore); table.insert(walls,wall)
  -- Deposits emerge as irregular rock outcrops, with exposed colored veins.
  for _,dx in ipairs({-8,8}) do local b=rock(position+wall.CFrame.RightVector*dx-direction*3+Vector3.new(0,1,0),Vector3.new(6,13,6),colors.Stone); b.CanQuery=false end
  for vein=1,15 do
   local offset=Vector3.new(rng:NextNumber(-7,7),rng:NextNumber(-4.1,4.1),-2.3)
   local chunk=part(ore.." vein",Vector3.new(rng:NextNumber(.65,2.4),rng:NextNumber(.65,2),.35),wall.CFrame:PointToWorldSpace(offset),def.Color,(ore=="Diamond" or ore=="Quartz") and Enum.Material.Glass or Enum.Material.Slate)
   -- The conditional material is assigned explicitly to avoid boolean-valued properties.
   chunk.Material=(ore=="Diamond" or ore=="Quartz") and Enum.Material.Glass or Enum.Material.Slate
   chunk.CFrame=wall.CFrame*CFrame.new(offset)*CFrame.Angles(0,0,rng:NextNumber(-.7,.7)); chunk.CanCollide=false; chunk.CanQuery=false
  end
  sign(ore.."Sign",position+Vector3.new(0,8,0)+direction*3,direction,string.upper(ore).."\n$"..def.Value.." each • "..Config.Pickaxes[Config.PickaxeOrder[def.Strength-1]].Name.." pickaxe",21,3.4)
  for minerSlot=1,2 do
   local padPosition=Vector3.new(position.X,.18,position.Z)+direction*6+wall.CFrame.RightVector*(minerSlot==1 and -4.3 or 4.3)
   local pad=part(ore.."_"..minerSlot,Vector3.new(4.7,.36,5.7),padPosition,Color3.fromRGB(111,126,122),Enum.Material.Cobblestone,spots)
   pad.CFrame=CFrame.lookAt(padPosition,padPosition-direction); pad:SetAttribute("OreType",ore)
   pad:SetAttribute("WallContact",Vector3.new(padPosition.X,2.5,padPosition.Z)-direction*4)
   for _,dx in ipairs({-1.8,1.8}) do local rail=part("Miner mounting rail",Vector3.new(.2,.12,4.8),pad.CFrame:PointToWorldSpace(Vector3.new(dx,.25,0)),colors.Dark,Enum.Material.Metal); rail.CFrame=pad.CFrame*CFrame.new(dx,.25,0); rail.CanCollide=false end
  end
 end
 -- Trail markers and pockets of foliage stay outside the walking lanes and ore pads.
 for row=0,4 do for _,x in ipairs({-96,96}) do
  local z=-row*50+9; tree(x,z,rng:NextNumber(.8,1.2)); lamp(Vector3.new(x+(x<0 and 7 or -7),0,z+9))
 end end
 for _,site in ipairs({{-34,151},{34,151},{-89,65},{89,65},{-88,145},{88,145},{-25,46},{25,46},{-96,105},{96,105}}) do tree(site[1],site[2],rng:NextNumber(.9,1.4)) end
 for _,x in ipairs({-96,96}) do for z=57,170,18 do
  part("Village fence post",Vector3.new(.6,3,.6),Vector3.new(x,1.5,z),colors.Wood,Enum.Material.Wood)
  for _,y in ipairs({1,2.4}) do part("Village fence rail",Vector3.new(.3,.3,18),Vector3.new(x,y,z+9),colors.Wood,Enum.Material.Wood) end
 end end
 -- Continuous rock faces seal every ground edge, with peaks and trees disguising the boundary.
 local boundary=Instance.new("Folder"); boundary.Name="MapBoundary"; boundary.Parent=map
 for _,x in ipairs({-145,145}) do
  part("Mountain boundary",Vector3.new(16,70,482),Vector3.new(x,35,-45),colors.Stone,Enum.Material.Rock,boundary)
  for z=-263,175,30 do
   local b=rock(Vector3.new(x,25,z),Vector3.new(25,56+rng:NextNumber(0,18),36),colors.Stone,boundary)
   local peak=part("Boundary peak",Vector3.new(30,40,40),Vector3.new(x,67,z),colors.Stone,Enum.Material.Rock,boundary,"WedgePart"); peak.CFrame*=CFrame.Angles(0,x<0 and math.pi/2 or -math.pi/2,0)
  end
 end
 for _,z in ipairs({-280,190}) do
  part("Mountain boundary",Vector3.new(290,70,16),Vector3.new(0,35,z),colors.Stone,Enum.Material.Rock,boundary)
  for x=-130,130,26 do
   rock(Vector3.new(x,29,z),Vector3.new(34,61+rng:NextNumber(0,15),25),colors.Stone,boundary)
   part("Boundary peak",Vector3.new(35,38,30),Vector3.new(x,70,z),colors.Stone,Enum.Material.Rock,boundary,"WedgePart")
  end
 end
 for _,x in ipairs({-118,118}) do for z=65,165,25 do tree(x,z,rng:NextNumber(1,1.3)) end end
 -- Atmospheric lighting keeps the valley readable while warm shop lights add contrast.
 local lighting=game:GetService("Lighting"); lighting.ClockTime=14.2; lighting.ExposureCompensation=.1; lighting.Brightness=2.5; lighting.GlobalShadows=true
 lighting.Ambient=Color3.fromRGB(137,145,148); lighting.OutdoorAmbient=Color3.fromRGB(162,168,165)
 for _,name in ipairs({"ValleyAtmosphere","ValleyGrade","ValleyBloom"}) do local oldEffect=lighting:FindFirstChild(name); if oldEffect then oldEffect:Destroy() end end
 local atmosphere=Instance.new("Atmosphere"); atmosphere.Name="ValleyAtmosphere"; atmosphere.Density=.24; atmosphere.Offset=.2; atmosphere.Color=Color3.fromRGB(203,219,222); atmosphere.Decay=Color3.fromRGB(144,161,162); atmosphere.Haze=1.4; atmosphere.Parent=lighting
 local grade=Instance.new("ColorCorrectionEffect"); grade.Name="ValleyGrade"; grade.Saturation=.08; grade.Contrast=.06; grade.TintColor=Color3.fromRGB(255,244,225); grade.Parent=lighting
 local bloom=Instance.new("BloomEffect"); bloom.Name="ValleyBloom"; bloom.Intensity=.15; bloom.Size=16; bloom.Threshold=1.6; bloom.Parent=lighting
 local pile=part("TestCoinPile",Vector3.new(5,1.2,5),Vector3.new(-6,.7,43),Color3.fromRGB(255,193,36),Enum.Material.Metal,map)
 pile.Transparency=1; pile.CanCollide=false; pile:SetAttribute("CoinValue",1000)
 for i=1,9 do local coin=part("Coin",Vector3.new(.25,1.25,1.25),pile.Position+Vector3.new((i%3-1)*1.15,math.floor(i/3)*.15,math.floor(i/3)*.8),Color3.fromRGB(245,188,63),Enum.Material.Metal,pile); coin.Shape=Enum.PartType.Cylinder; coin.CanCollide=false; coin.CFrame*=CFrame.Angles(0,0,math.pi/2) end
 return walls,sell,pile
end
return World
