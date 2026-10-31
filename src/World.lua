-- Deterministic, code-built alpine village and a physically winding mining valley.
local Config=require(game.ReplicatedStorage.Mining.Config)
local formatGold=require(game.ReplicatedStorage.Mining.UI).GoldText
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
 local function sign(name,position,direction,text,width,height,parent,backText)
  local board=part(name,Vector3.new(width or 16,height or 3,.45),position,colors.Dark,Enum.Material.WoodPlanks,parent)
  board:SetAttribute("FadeOnApproach",backText~=nil or name=="PassSign");board:SetAttribute("FrontText",text);board:SetAttribute("BackText",backText or text);board:SetAttribute("Directional",backText~=nil)
  board.CFrame=CFrame.lookAt(position,position+direction); board.CanCollide=false; board.CanQuery=false; game:GetService("CollectionService"):AddTag(board,"PlaceSign")
  for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
   local surface=Instance.new("SurfaceGui"); surface.Face=face; surface.CanvasSize=Vector2.new(800,200); surface.Parent=board
   local label=Instance.new("TextLabel"); label.Name="Caption"; label.Size=UDim2.fromScale(.96,.9); label.Position=UDim2.fromScale(.02,.05); label.BackgroundTransparency=1
   label.TextColor3=Color3.fromRGB(249,237,204); label.Font=Enum.Font.GothamBold; label.TextSize=64; label.TextScaled=true; label.TextWrapped=true; label.RichText=true; label.Text=formatGold(face==Enum.NormalId.Back and (backText or text) or text); if text=="◉ " then label.TextColor3=Color3.fromRGB(244,198,93) end; label.Parent=surface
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
  -- Reserve both building footprints and the temple stair approach, including crowns.
  if x>=-30 and x<=30 and z>=120 and z<=205 then return end
  if x>=35 and x<=110 and z>=130 and z<=210 then return end
  local y=0; local trunk=part("Alpine trunk",Vector3.new(1.3,8,1.3)*scale,Vector3.new(x,4*scale,z),colors.Wood,Enum.Material.Wood)
  for i=1,3 do
   local crown=part("Tree crown",Vector3.new(9-i,8-i,9-i)*scale,Vector3.new(x+(i==2 and 1.3 or -.3)*scale,(6+i*2.2)*scale,z),Color3.fromRGB(51+i*8,91+i*8,64+i*3),Enum.Material.Grass)
   crown.Shape=Enum.PartType.Ball; crown.CanCollide=false; crown.CanQuery=false
  end
  trunk.CanQuery=false
 end
 local function crate(position,parent)
  part("Supply crate",Vector3.new(3,3,3),position+Vector3.new(0,1.5,0),Color3.fromRGB(149,111,72),Enum.Material.WoodPlanks,parent)
  for _,y in ipairs({.3,2.7}) do part("Crate band",Vector3.new(3.1,.25,3.1),position+Vector3.new(0,y,0),colors.Wood,Enum.Material.Wood,parent) end
 end
 part("Meadow",Vector3.new(310,4,260),Vector3.new(0,-2,140),colors.Grass,Enum.Material.Grass)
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
 local workerNames={PickaxeShop="Rowan • Toolsmith",UpgradeShop="Ada • Quartermaster",TempleShop="Elder Orin • Valley priest",SellShop="Milo • Ore trader",WarehouseShop="Nora • Storekeeper",MinersShop="Finn • Engineer"}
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
  local facing=name=="MinersShop" and Vector3.new(-math.sin(math.rad(40)),0,-math.cos(math.rad(40))) or Vector3.new(-position.X,0,100-position.Z).Unit
  local frame=CFrame.lookAt(position,position+facing)
  local extra=name=="MinersShop" and 18 or 0
  local function piece(label,size,offset,color,material)
   local p=part(label,size,frame:PointToWorldSpace(offset),color,material); p.CFrame=frame*CFrame.new(offset); return p
  end
  piece("Stone shop foundation",Vector3.new(27,1,21+extra),Vector3.new(0,.5,extra/2),colors.Stone,Enum.Material.Cobblestone)
  piece("Warm plaster back wall",Vector3.new(25,12,1),Vector3.new(0,7,9+extra),colors.Plaster,Enum.Material.Plaster)
  for _,x in ipairs({-12,12}) do piece("Timber side wall",Vector3.new(1,12,19+extra),Vector3.new(x,7,extra/2),colors.Plaster,Enum.Material.Plaster) end
  for _,x in ipairs({-12,0,12}) do piece("Exposed timber frame",Vector3.new(.7,12,.8),Vector3.new(x,7,-9),colors.Wood,Enum.Material.Wood) end
  piece("Lintel",Vector3.new(25,.7,1),Vector3.new(0,12,-9),colors.Wood,Enum.Material.Wood)
  local counter=piece(name,Vector3.new(18,3,3),Vector3.new(0,2,-8),colors.Wood,Enum.Material.WoodPlanks); counter.Parent=map
  piece("Counter worktop",Vector3.new(19,.3,4),Vector3.new(0,3.6,-8),Color3.fromRGB(165,124,78),Enum.Material.Wood)
  for _,side in ipairs({-1,1}) do
   local roof=piece("Sloping slate roof",Vector3.new(15,1,24+extra),Vector3.new(side*6.5,15.3,extra/2),roofColor,Enum.Material.Slate)
   roof.CFrame*=CFrame.Angles(0,0,side*-.36)
   for line=1,4 do local trim=piece("Shingle seam",Vector3.new(.18,.15,24+extra),Vector3.new(side*line*2.8,17-line*.95,extra/2),roofColor:Lerp(colors.Dark,.22),Enum.Material.Slate); trim.CanCollide=false end
  end
  piece("Roof ridge",Vector3.new(.9,.7,24+extra),Vector3.new(0,18,extra/2),roofColor,Enum.Material.Slate)
  sign(name.."Sign",frame:PointToWorldSpace(Vector3.new(0,9.7,-10)),facing,title,20,3)
  path(Vector3.new(position.X,0,position.Z)+facing*12,Vector3.new(position.X,0,position.Z)+facing*27,10)
  for _,x in ipairs({-8,8}) do
   local pane=piece("Shop window",Vector3.new(3.4,3,.2),Vector3.new(x,7.4,8.4+extra),Color3.fromRGB(247,199,111),Enum.Material.Neon); pane.CanCollide=false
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
 local _,pickFrame=shop("PickaxeShop",Vector3.new(-61,0,66),"PICKAXES",Color3.fromRGB(63,106,143))
 local _,upgradeFrame=shop("UpgradeShop",Vector3.new(-61,0,123),"ITEM SHOP",Color3.fromRGB(126,81,139))
 local sell,sellFrame=shop("SellShop",Vector3.new(65,0,85),"SELL ORE",Color3.fromRGB(74,132,92))
 local _,minerFrame=shop("MinersShop",Vector3.new(65,0,158),"MINERS & MACHINERY",Color3.fromRGB(43,128,139))
 require(script.Parent.Temple).Build(map,{Part=part,Sign=sign,Worker=worker})
 require(script.Parent.SharedBinWorld).Upgrade(map)
 -- A working goods hall, with a real open service hatch and a separate delivery bay.
 local warehouseFrame=CFrame.lookAt(Vector3.new(43,0,37),Vector3.new(43,0,38))
 local function warehousePiece(label,size,offset,color,material)
  local p=part(label,size,warehouseFrame:PointToWorldSpace(offset),color,material)
  p.CFrame=warehouseFrame*CFrame.new(offset); return p
 end
 local timber=Color3.fromRGB(128,91,57); local warehouseRoof=Color3.fromRGB(133,86,61)
 warehousePiece("Warehouse stone plinth",Vector3.new(38,.6,42),Vector3.new(0,.3,0),colors.Stone,Enum.Material.Cobblestone)
 warehousePiece("Warehouse rear wall",Vector3.new(36,18,1),Vector3.new(0,9.6,20),Color3.fromRGB(193,159,112),Enum.Material.WoodPlanks)
 warehousePiece("Warehouse west wall",Vector3.new(1,18,40),Vector3.new(-18,9.6,0),colors.Plaster,Enum.Material.Plaster)
 -- Split the east wall around an eight-stud-wide open doorway.
 for _,section in ipairs({{-14,12},{12,16}}) do
  warehousePiece("Warehouse delivery wall",Vector3.new(1,18,section[2]),Vector3.new(18,9.6,section[1]),colors.Plaster,Enum.Material.Plaster)
 end
 warehousePiece("Delivery door lintel",Vector3.new(1,8,10),Vector3.new(18,14.6,-3),colors.Plaster,Enum.Material.Plaster)
 warehousePiece("Open sliding barn door",Vector3.new(.7,10,8),Vector3.new(18.8,5.6,9),timber,Enum.Material.WoodPlanks)
 warehousePiece("Barn door rail",Vector3.new(.5,.4,23),Vector3.new(19,11,0),colors.Dark,Enum.Material.Metal)
 warehousePiece("Warehouse front sill",Vector3.new(36,3,1),Vector3.new(0,2.1,-20),colors.Plaster,Enum.Material.Plaster)
 warehousePiece("Warehouse hatch header",Vector3.new(36,9.8,1),Vector3.new(0,13.7,-20),colors.Plaster,Enum.Material.Plaster)
 -- Small hatch on the viewer's left: local X +10 maps to square-side world X 33.
 for _,section in ipairs({{-7,22},{17,2}}) do warehousePiece("Hatch side wall",Vector3.new(section[2],5.2,1),Vector3.new(section[1],6.2,-20),colors.Plaster,Enum.Material.Plaster) end
 for _,x in ipairs({-18,4,16,18}) do warehousePiece("Warehouse oak frame",Vector3.new(.8,18,1.3),Vector3.new(x,9.6,-20),colors.Wood,Enum.Material.Wood) end
 local warehouseCounter=warehousePiece("WarehouseShop",Vector3.new(12,3,3),Vector3.new(10,2.1,-20),timber,Enum.Material.WoodPlanks); warehouseCounter.Parent=map
 warehouseCounter:SetAttribute("WarehouseFrame",warehouseFrame)
 warehousePiece("Warehouse service window ledge",Vector3.new(14,.4,4),Vector3.new(10,3.8,-20),Color3.fromRGB(186,144,88),Enum.Material.Wood)
 for _,side in ipairs({-1,1}) do
  local roof=warehousePiece("Warehouse tiled roof",Vector3.new(21,1,46),Vector3.new(side*9.2,22,0),warehouseRoof,Enum.Material.Slate)
  roof.CFrame*=CFrame.Angles(0,0,-side*.32)
 end
 warehousePiece("Warehouse roof ridge",Vector3.new(.9,.8,46),Vector3.new(0,25.3,0),warehouseRoof,Enum.Material.Slate)
 sign("WarehouseShopSign",warehouseFrame:PointToWorldSpace(Vector3.new(0,13,-21)),warehouseFrame.LookVector,"WAREHOUSE",28,4)
 sign("WarehouseDeliverySign",warehouseFrame:PointToWorldSpace(Vector3.new(22,9,-3)),warehouseFrame.RightVector,"ORE DROP-OFF\nWalk in to store ores",14,4)
 worker("WarehouseShop",warehouseFrame*CFrame.new(10,0,-15),Color3.fromRGB(164,112,61))
 path(warehouseFrame:PointToWorldSpace(Vector3.new(10,0,-23)),Vector3.new(32,0,65),12)
 path(warehouseFrame:PointToWorldSpace(Vector3.new(24,0,-3)),Vector3.new(12,0,40),10)
 -- Shelves, ore bins and stacked freight are visible through the hatch.
 for _,z in ipairs({7,17}) do
  local shelf=Instance.new("Model");shelf.Name=z==17 and "WarehouseBackShelf" or "WarehouseFrontShelf";shelf.Parent=map
  local function shelfPiece(label,size,offset,color,material)
   local p=warehousePiece(label,size,offset,color,material);p.Parent=shelf;return p
  end
  for _,y in ipairs({1,5,9,13}) do shelfPiece("Warehouse storage shelf",Vector3.new(29,.5,4),Vector3.new(0,y,z),timber,Enum.Material.WoodPlanks) end
  for _,x in ipairs({-14,0,14}) do shelfPiece("Shelf upright",Vector3.new(.6,16,.6),Vector3.new(x,8,z),colors.Dark,Enum.Material.Metal) end
  for _,p in shelf:GetDescendants() do if p:IsA("BasePart") then
   p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
   if z==17 then game:GetService("CollectionService"):AddTag(p,"DoubleWarehouseShelf") end
  end end
 end
 for i=1,24 do
  local offset=Vector3.new(18+rng:NextNumber(0,9),rng:NextNumber(.4,1.1),-3+rng:NextNumber(-3,3))
  local ore=warehousePiece("Spilled delivery ore",Vector3.new(1.3,1.2,1.4)*rng:NextNumber(.7,1.4),offset,Config.Ores[Config.OreOrder[1+(i%6)]].Color,Enum.Material.Slate)
  ore.CFrame*=CFrame.Angles(i*.4,i*.7,.2); ore.CanCollide=false; ore.CanQuery=false
 end
 local delivery=warehousePiece("WarehouseDelivery",Vector3.new(15,9,8),Vector3.new(21,4,-3),colors.Grass,Enum.Material.SmoothPlastic)
 delivery.Transparency=1; delivery.CanCollide=false; delivery.CanTouch=false; delivery.CanQuery=false; delivery.Parent=map
 lamp(warehouseFrame:PointToWorldSpace(Vector3.new(15,0,-24)))
 require(script.Parent.VillageDetails).Build(map,{Part=part,Rock=rock,Tree=tree,Beam=beam,Sign=sign,Colors=colors,Frames={PickaxeShop=pickFrame,UpgradeShop=upgradeFrame,SellShop=sellFrame,MinersShop=minerFrame,WarehouseShop=warehouseFrame}})
 require(script.Parent.VillageArchitecture).Upgrade(map)
 require(script.Parent.WorkshopScenery).Upgrade(map)
 path(Vector3.new(42,0,134),Vector3.new(65,0,137),10)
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
 sign("VillageWelcome",Vector3.new(0,6,32),Vector3.new(0,0,1),"TO THE MINING VALLEY",28,4,nil,"MINING VILLAGE\nStonebridge • Shops and storage")
 path(Vector3.new(0,0,60),Vector3.new(0,0,20),14)
 rock(Vector3.new(-32,10,24),Vector3.new(28,22,34),colors.Stone)
 -- Keep the eastern approach low and narrow so deliveries have a clear spur from the trail.
 -- Keep the warehouse shortcut mouth clear.
 rock(Vector3.new(-35,22,21),Vector3.new(25,7,30),Color3.fromRGB(101,137,89)); tree(-35,19,1)
 path(Vector3.new(0,0,43),Vector3.new(20,0,43),12)
 local walls=require(script.Parent.MineLayout).Build(map,{Part=part,Rock=rock,Sign=sign,Colors=colors})
 -- A paved service apron along the deep workshop's east wall.
 local apron=part("Workshop service apron",Vector3.new(13,.3,38),minerFrame:PointToWorldSpace(Vector3.new(19,.15,9)),colors.Stone,Enum.Material.Cobblestone)
 apron.CFrame=minerFrame*CFrame.new(19,.15,9)
 for _,z in ipairs({-9,3,15,27}) do
  local post=part("Workshop side timber",Vector3.new(.7,12,.8),minerFrame:PointToWorldSpace(Vector3.new(12.6,7,z)),colors.Wood,Enum.Material.Wood)
  post.CFrame=minerFrame*CFrame.new(12.6,7,z)
 end
 sign("WorkshopStationsSign",minerFrame:PointToWorldSpace(Vector3.new(12.85,10.5,9)),minerFrame.RightVector,"Miner repair and testing stations",34,3.5)
 -- Two quiet service bays and one deliberately worthless live drilling test.
 for i,id in ipairs({"WorkshopRepair_1","WorkshopRepair_2","MudTest_1"}) do
  local frame=minerFrame*CFrame.new(17.25,.48,-15+i*12)*CFrame.Angles(0,math.pi/2,0)
  local pad=part(id,Vector3.new(10,.35,10),frame.Position,Color3.fromRGB(120,133,137),Enum.Material.DiamondPlate,map.MinerSpots)
  pad.CFrame=frame;pad:SetAttribute("OreType","Mud");pad:SetAttribute("RepairOnly",i<3)
  if i==3 then
   local wall=part("WorkshopMudWall",Vector3.new(10,7,1),frame:PointToWorldSpace(Vector3.new(0,3.3,-4.55)),Config.Ores.Mud.Color,Enum.Material.Ground)
   wall.CFrame=frame*CFrame.new(0,3.3,-4.55)
  end
 end
 for _,site in ipairs({{-89,65},{89,65},{-88,145},{88,145},{-96,105},{96,105}}) do tree(site[1],site[2],1) end
 -- Atmospheric lighting keeps the valley readable while warm shop lights add contrast.
 local lighting=game:GetService("Lighting"); lighting.ClockTime=14.2; lighting.ExposureCompensation=.1; lighting.Brightness=2.5; lighting.GlobalShadows=true
 lighting.Ambient=Color3.fromRGB(137,145,148); lighting.OutdoorAmbient=Color3.fromRGB(162,168,165)
 for _,name in ipairs({"ValleyAtmosphere","ValleyGrade","ValleyBloom"}) do local oldEffect=lighting:FindFirstChild(name); if oldEffect then oldEffect:Destroy() end end
 local atmosphere=Instance.new("Atmosphere"); atmosphere.Name="ValleyAtmosphere"; atmosphere.Density=.24; atmosphere.Offset=.2; atmosphere.Color=Color3.fromRGB(203,219,222); atmosphere.Decay=Color3.fromRGB(144,161,162); atmosphere.Haze=1.4; atmosphere.Parent=lighting
 local grade=Instance.new("ColorCorrectionEffect"); grade.Name="ValleyGrade"; grade.Saturation=.08; grade.Contrast=.06; grade.TintColor=Color3.fromRGB(255,244,225); grade.Parent=lighting
 local bloom=Instance.new("BloomEffect"); bloom.Name="ValleyBloom"; bloom.Intensity=.15; bloom.Size=16; bloom.Threshold=1.6; bloom.Parent=lighting
 require(script.Parent.FlowerScenery).Upgrade(map)
 require(script.Parent.ValleyWalls).Upgrade(map)
 require(script.Parent.LeaderboardBoard).Upgrade(map)
 require(script.Parent.EventEntrance).Upgrade(map)
 require(script.Parent.EventForest).Integrate(map)
 return walls,sell
end
return World
