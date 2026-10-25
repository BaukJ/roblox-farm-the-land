-- Descending exploration loop: quarry, mountain valley, then village foundations.
local Config=require(game.ReplicatedStorage.Mining.Config)
local Plan=require(script.Parent.RoutePlan)
local Layout={}
function Layout.Build(map,helpers)
 local part,rock,sign=helpers.Part,helpers.Rock,helpers.Sign
 local stone,wood,dark=helpers.Colors.Stone,helpers.Colors.Wood,helpers.Colors.Dark
 local function folder(name) local f=Instance.new("Folder"); f.Name=name; f.Parent=map; return f end
 local route,rooms,gates,spots,boundaries=folder("TrailRoute"),folder("ExplorationRooms"),folder("Shortcuts"),folder("MinerSpots"),folder("MapBoundary")
 local points={}
 for _,position in ipairs(Plan.Rooms) do table.insert(points,Vector3.new(table.unpack(position))) end
 local names={"Willow Clay Quarry","Copper Cart Hollow","Limestone Arch Garden","Old Zinc Hoist","Greenstone Springs","Ironwood Reach","The Fossil Mouth","Crystal Organ Galleries","Glowcap Grotto","Emberstone Forge","Stonebridge Foundations"}
 local links=Plan.Shortcuts
 local openings={}; for i=1,#points do openings[i]={} end
 local entrance=Vector3.new(0,0,0)
 local lanes=folder("LaneRoutes")
 local laneList={}
 local function flat(v) return Vector3.new(v.X,0,v.Z).Unit end
 -- Smooth upright collision extends above reachable rock ledges without changing scenery.
 local function antiClimb(wall,underground)
  local look=flat(wall.CFrame.LookVector)
  local height=underground and wall.Size.Y+12 or 128
  local seal=part("Cliff collision",Vector3.new(wall.Size.X,height,wall.Size.Z),wall.Position,stone,Enum.Material.Rock,boundaries)
  seal.CFrame=CFrame.lookAt(wall.Position,wall.Position+look)*CFrame.new(0,height/2-12-wall.Size.Y/2,0)
  seal.Transparency=1;seal.CanTouch=false;seal.CanQuery=false;seal:SetAttribute("AntiClimb",true)
  seal.CustomPhysicalProperties=PhysicalProperties.new(.7,0,0,100,100)
  seal:SetAttribute("CorridorId",wall:GetAttribute("CorridorId"))
 end
 local function portDistance(index) return index==1 and 61 or 45 end
 for i=1,#points do
  table.insert(openings[i],flat((i==1 and entrance or points[i-1])-points[i]))
  if i<#points then table.insert(openings[i],flat(points[i+1]-points[i])) end
 end
 for _,link in ipairs(links) do
  local from=link.FromRoom and points[link.FromRoom] or Vector3.new(table.unpack(link.Village))
  if link.FromRoom then table.insert(openings[link.FromRoom],flat(points[link.ToRoom]-from)) end
  table.insert(openings[link.ToRoom],flat(from-points[link.ToRoom]))
 end
 local function light(position,underground)
  local post=part("Trail lantern",Vector3.new(.55,6,.55),position+Vector3.new(0,3,0),wood,Enum.Material.Wood)
  local glow=part("Lantern glass",Vector3.new(1.1,1.5,1.1),post.Position+Vector3.new(0,2.5,0),Color3.fromRGB(255,211,139),Enum.Material.Neon)
  glow.CanCollide=false
  local lamp=Instance.new("PointLight"); lamp.Color=glow.Color; lamp.Range=underground and 44 or 28; lamp.Brightness=underground and 2 or 1; lamp.Shadows=false; lamp.Parent=glow
 end
 local function pine(position,scale)
  part("Valley pine trunk",Vector3.new(1.4,10,1.4)*scale,position+Vector3.new(0,5,0)*scale,wood,Enum.Material.Wood)
  for tier=1,3 do
   local crown=part("Valley pine canopy",Vector3.new(12-tier*2,9,12-tier*2)*scale,position+Vector3.new(0,8+tier*3,0)*scale,Color3.fromRGB(56,96+tier*6,67),Enum.Material.Grass)
   crown.Shape=Enum.PartType.Ball; crown.CanCollide=false
  end
 end
 local function gate(id,frame,strength,kind,underground)
  frame=CFrame.lookAt(frame.Position,frame.Position+flat(frame.LookVector))
  local barrier=part(id,Vector3.new(28,36,5),frame.Position,stone,Enum.Material.Rock,gates)
  barrier.CFrame=frame; barrier.Transparency=1; barrier.CanCollide=false; barrier.CanQuery=false
  barrier:SetAttribute("CollisionHeight",underground and 52 or 128)
  barrier:SetAttribute("RequiredStrength",strength); barrier:SetAttribute("Kind",kind)
  barrier:SetAttribute("PickaxeName",Config.Pickaxes[Config.PickaxeOrder[strength-1]].Name)
  sign("PassSign",frame:PointToWorldSpace(Vector3.new(0,-9,4)),-frame.LookVector,"ROCKFALL\nMine with E • "..Config.Pickaxes[Config.PickaxeOrder[strength-1]].Name.." pickaxe or better",23,4,barrier)
 end
 local function corridor(a,b,underground,id,strength,kind,trimStart,trimEnd,exitId)
  local horizontal=Vector3.new(b.X-a.X,0,b.Z-a.Z).Magnitude
  local direction=flat(b-a)
  local from=a+direction*(trimStart or 45); local to=b-direction*(trimEnd or 45)
  local frame=CFrame.lookAt((from+to)/2,to); local length=(to-from).Magnitude
  local laneId=id or (kind=="Shortcut" and "Branch"..#laneList or "Entrance")
  local cliffHeight=laneId=="Entrance" and 18 or 44
  table.insert(laneList,{Id=laneId,From=from,To=to})
  local record=part(laneId,Vector3.one,frame.Position,stone,nil,lanes)
  record.Transparency=1; record.CanCollide=false; record.CanQuery=false
  record:SetAttribute("From",from); record:SetAttribute("To",to); record:SetAttribute("Kind",kind)
  -- Seal the shoulders of room openings against the narrower connecting road.
  for _,port in ipairs({{from,flat(to-from)},{to,flat(from-to)}}) do
   local portal=CFrame.lookAt(port[1],port[1]+port[2])
   for _,side in ipairs({-1,1}) do for x=18,42,8 do
    local wing=part("Portal shoulder",Vector3.new(8,cliffHeight,12),portal.Position,stone,Enum.Material.Rock,boundaries)
    wing.CFrame=portal*CFrame.new(side*x,cliffHeight/2-2,0); wing:SetAttribute("CorridorId",laneId); wing:SetAttribute("PortalWing",true);antiClimb(wing,underground)
   end end
  end
  local floor=part("Sloping trail floor",Vector3.new(32,6,length+8),frame.Position,underground and dark or stone,Enum.Material.Rock)
  floor.CFrame=frame*CFrame.new(0,-3,0)
  -- Wide, level landing slabs bridge the angled room/corridor joins beneath the rock shoulders.
  for _,port in ipairs({{from,flat(to-from)},{to,flat(from-to)}}) do
   local landing=part("Passage landing",Vector3.new(48,6,kind=="Shortcut" and 8 or 16),port[1],stone,Enum.Material.Rock)
   -- Village landings tuck below the meadow instead of sharing its rendered surface.
   landing.CFrame=CFrame.lookAt(port[1],port[1]+port[2])*CFrame.new(0,-3-(port[1].Y==0 and .12 or 0),0)
  end
  local path=part("Winding road",Vector3.new(kind=="Shortcut" and 8 or 12,.14,length+4),frame.Position,Color3.fromRGB(160,143,119),Enum.Material.Ground)
  path.CFrame=frame*CFrame.new(0,.07,0); path.CanCollide=false
  for _,side in ipairs({-1,1}) do
   local pieces=math.ceil(length/8)
   for piece=1,pieces do
    local z=-length/2+(piece-.5)*length/pieces
    local wall=part(underground and "Tunnel wall" or "Valley cliff",Vector3.new(9,cliffHeight,length/pieces+1.5),frame.Position,stone,Enum.Material.Rock,boundaries)
    wall.CFrame=frame*CFrame.new(side*18.5,cliffHeight/2-2,z); wall:SetAttribute("CorridorId",laneId);antiClimb(wall,underground)
   end
   if not underground then
    for z=-length/2+10,length/2-5,42 do rock(frame:PointToWorldSpace(Vector3.new(side*24,cliffHeight-2,z)),Vector3.new(18,9,35),laneId=="Entrance" and Color3.fromRGB(100,134,88) or stone,boundaries) end
   end
  end
  if underground then
   local roof=part("Tunnel ceiling",Vector3.new(48,10,length+10),frame.Position,stone,Enum.Material.Rock,boundaries)
   roof.CFrame=frame*CFrame.new(0,39,0)
   for z=-length/2+12,length/2-8,38 do
    for _,side in ipairs({-1,1}) do
     local post=part("Mine support",Vector3.new(1.1,28,1.1),frame.Position,wood,Enum.Material.Wood); post.CFrame=frame*CFrame.new(side*14.5,14,z); post:SetAttribute("CorridorId",laneId)
    end
    local lintel=part("Mine crossbeam",Vector3.new(30,1.3,1.3),frame.Position,wood,Enum.Material.Wood); lintel.CFrame=frame*CFrame.new(0,28,z)
   end
  end
  for z=-length/2+14,length/2-8,60 do light(frame:PointToWorldSpace(Vector3.new(10,0,z)),underground) end
  if id and kind~="Shortcut" then gate(id,frame*CFrame.new(0,18,0),strength,kind,underground) end
  if kind=="Shortcut" then
   gate(id,frame*CFrame.new(0,18,length/2-3),strength,kind,underground)
   gate(exitId,frame*CFrame.new(0,18,-length/2+3),strength,kind,underground)
  end
 end
 local total=110; local previous=entrance
 for i,p in ipairs(points) do
  total+=(p-previous).Magnitude
  local marker=part(string.format("%02d",i+1),Vector3.one,p,stone,nil,route); marker.Transparency=1; marker.CanCollide=false; marker.CanQuery=false
  corridor(previous,p,i>=7,i>1 and "Road"..(i-1) or nil,i>1 and math.min(23,i*2+1) or nil,"MainRoad",i==1 and 0 or portDistance(i-1),portDistance(i))
  previous=p
 end
 local marker=part("01",Vector3.one,entrance,stone,nil,route); marker.Transparency=1; marker.CanCollide=false; marker.CanQuery=false
 local shortcutRoutes=folder("ShortcutRoutes")
 for _,link in ipairs(links) do
  local from=link.FromRoom and points[link.FromRoom] or Vector3.new(table.unpack(link.Village))
  local to=points[link.ToRoom]
  corridor(from,to,true,link.Id,link.Strength,"Shortcut",link.FromRoom and portDistance(link.FromRoom) or 0,portDistance(link.ToRoom),link.ExitId)
  local record=Instance.new("Folder");record.Name=link.Id;record:SetAttribute("FromRoom",link.FromRoom or 0);record:SetAttribute("ToRoom",link.ToRoom);record:SetAttribute("From",from);record:SetAttribute("To",to);record:SetAttribute("RequiredStrength",link.Strength);record.Parent=shortcutRoutes
  local via=0
  for room=link.FromRoom or 0,link.ToRoom-1 do
   local a=room==0 and entrance or points[room];via+=(points[room+1]-a).Magnitude
  end
  if not link.FromRoom then via+=(from-entrance).Magnitude end
  record:SetAttribute("MainDistance",via);record:SetAttribute("ShortcutDistance",(to-from).Magnitude)
 end
 local wallList={}; local seen={};local padsPlaced={}
 local function deposit(ore,center,radial,suffix,roomIndex)
  -- Set deposits into the cliff, with extra clearance at the quarry passage shoulders.
  local reach=roomIndex==1 and 63.5 or 47
  local position=center+radial*reach+Vector3.new(0,5.5,0); local direction=-radial
  local def=Config.Ores[ore]
  local wall=part(ore..(suffix or "Wall"),Vector3.new(18,11,4),position,stone,Enum.Material.Rock,map)
  wall.CFrame=CFrame.lookAt(position,position+direction); wall:SetAttribute("OreType",ore); table.insert(wallList,wall)
  for _,dx in ipairs({-8,8}) do rock(position+wall.CFrame.RightVector*dx-direction*3+Vector3.new(0,1,0),Vector3.new(6,13,6),stone) end
  for vein=1,15 do
   local offset=Vector3.new(-6.8+(vein%5)*3.2,-3.5+math.floor((vein-1)/5)*3,-1.92)
   local chunk=part(ore.." vein",Vector3.new(1.6,1.3,.35),position,def.Color,Enum.Material.Slate)
   chunk.CFrame=wall.CFrame*CFrame.new(offset)*CFrame.Angles(0,0,vein*.63); chunk.CanCollide=false; chunk.CanQuery=false
  end
  sign(ore.."Sign",position+Vector3.new(0,8,0)+direction*3,direction,string.upper(ore).."\n◉ "..def.Value.." each",18,3)
  if not padsPlaced[ore] and Config.OrePadRooms[ore]==roomIndex then
   padsPlaced[ore]=true
   local slots=Config.MinerSlots[ore] or 2
   for slot=1,slots do
    local padPosition=center+radial*reach+Vector3.new(0,.18,0)+direction*6+wall.CFrame.RightVector*(slots==1 and 0 or slot==1 and -4.3 or 4.3)
    local pad=part(ore.."_"..slot,Vector3.new(4.7,.36,5.7),padPosition,Color3.fromRGB(111,126,122),Enum.Material.Cobblestone,spots)
    pad.CFrame=CFrame.lookAt(padPosition,padPosition-direction); pad:SetAttribute("OreType",ore);pad:SetAttribute("DepositName",wall.Name)
    pad:SetAttribute("WallContact",padPosition+Vector3.new(0,2.32,0)-direction*4)
   end
  end
 end
 local function landmark(index,center,radial,room,radius)
  local origin=center+radial*(radius-16)
  local frame=CFrame.lookAt(origin,origin-radial)
  local feature=Instance.new("Model");feature.Name=names[index].." landmark";feature:SetAttribute("RoomLandmark",true);feature.Parent=room
  local function piece(name,size,offset,tint,material,shape)
   local p=part(name,size,frame:PointToWorldSpace(offset),tint,material or Enum.Material.Slate,feature)
   p.CFrame=frame*CFrame.new(offset);p.CanCollide=false;p.CanQuery=false
   if shape then p.Shape=shape end
   return p
  end
  local function limb(name,a,b,width,tint)
   local p=piece(name,Vector3.new(width,width,(b-a).Magnitude),(a+b)/2,tint,Enum.Material.Wood)
   p.CFrame=CFrame.lookAt(frame:PointToWorldSpace((a+b)/2),frame:PointToWorldSpace(b));return p
  end
  if index==1 then
   piece("Willow trunk",Vector3.new(3,17,3),Vector3.new(0,8.5,0),wood,Enum.Material.Wood)
   for branch=0,5 do
    local angle=branch*math.pi/3;local tip=Vector3.new(math.cos(angle)*8,16,math.sin(angle)*8)
    limb("Willow branch",Vector3.new(0,10,0),tip,1.1,wood)
    piece("Willow crown",Vector3.new(10,5,8),tip,Color3.fromRGB(105,143,73),Enum.Material.Grass,Enum.PartType.Ball)
    for strand=-1,1 do piece("Drooping willow frond",Vector3.new(.65,10+strand,1.3),tip+Vector3.new(strand*2,-5,0),Color3.fromRGB(113,155,75),Enum.Material.Grass,Enum.PartType.Ball) end
   end
  elseif index==2 then
   for x=-4,4,8 do piece("Cart rail",Vector3.new(.5,.4,17),Vector3.new(x,.3,0),Color3.fromRGB(105,103,98),Enum.Material.Metal) end
   piece("Copper ore wagon",Vector3.new(7,3,6),Vector3.new(0,2.6,0),wood,Enum.Material.WoodPlanks)
   for x=-2.8,2.8,5.6 do for z=-2,2,4 do piece("Cart wheel",Vector3.new(1.8,1.8,.6),Vector3.new(x,1,z),dark,Enum.Material.Metal,Enum.PartType.Ball) end end
   for n=1,5 do piece("Copper cargo",Vector3.new(2,1.7,2),Vector3.new((n%3-1)*1.8,4,n%2*2-1),Config.Ores.Copper.Color) end
  elseif index==3 then
   for x=-6,6,12 do piece("Limestone arch pillar",Vector3.new(3,12,4),Vector3.new(x,6,0),Config.Ores.Limestone.Color) end
   piece("Natural limestone arch",Vector3.new(15,3,4),Vector3.new(0,12,0),Config.Ores.Limestone.Color)
   for n=1,5 do piece("Fossil stepping stone",Vector3.new(3,.5,2),Vector3.new(n*2-6,.3,5),Color3.fromRGB(218,208,164)) end
  elseif index==4 then
   for x=-6,6,12 do piece("Old hoist timber",Vector3.new(1.5,17,1.5),Vector3.new(x,8.5,0),wood,Enum.Material.Wood) end
   piece("Hoist crossbeam",Vector3.new(15,2,2),Vector3.new(0,17,0),wood,Enum.Material.Wood)
   piece("Hoist rope",Vector3.new(.2,12,.2),Vector3.new(0,10,0),Color3.fromRGB(164,141,97),Enum.Material.Fabric)
   piece("Ore bucket",Vector3.new(4,3,4),Vector3.new(0,3,0),Color3.fromRGB(110,114,124),Enum.Material.Metal)
  elseif index==5 then
   for tier=1,3 do
    piece("Greenstone spring terrace",Vector3.new(16-tier*3,2,10-tier),Vector3.new(0,tier*1.6,0),Config.Ores.Malachite.Color)
    local water=piece("Spring water",Vector3.new(14-tier*3,.2,8-tier),Vector3.new(0,tier*1.6+1.1,0),Color3.fromRGB(72,173,151),Enum.Material.Glass);water.Transparency=.3
   end
  elseif index==6 then
   limb("Ironwood gnarled trunk",Vector3.zero,Vector3.new(2,18,1),3,Color3.fromRGB(85,60,43))
   for n=0,4 do local angle=n*math.pi*.4;local tip=Vector3.new(math.cos(angle)*8,20,math.sin(angle)*6)
    limb("Ironwood bough",Vector3.new(2,12,1),tip,1.5,wood)
    piece("Ironwood red crown",Vector3.new(9,7,8),tip,Color3.fromRGB(134,87,56),Enum.Material.Grass,Enum.PartType.Ball)
   end
  elseif index==7 then
   for n=0,6 do local angle=n*math.pi/6
    local rib=piece("Ancient fossil rib",Vector3.new(2,8,2),Vector3.new(math.cos(angle)*9,3+math.sin(angle)*10,0),Color3.fromRGB(194,186,151))
    rib.CFrame*=CFrame.Angles(0,0,angle-math.pi/2)
   end
  elseif index==8 then
   for n=1,9 do
    local shard=piece("Crystal organ pipe",Vector3.new(1.7,5+(n%5)*2,1.7),Vector3.new((n-5)*1.8,3+(n%5),0),Color3.fromRGB(132+n*5,126,211),Enum.Material.Glass)
    shard.CFrame*=CFrame.Angles(0,n*.3,.08*(n-5))
   end
  elseif index==9 then
   for n=1,7 do local x=(n%3-1)*5;local z=math.floor(n/3)*4-4;local height=3+n%3*2
    piece("Glowcap stem",Vector3.new(.7,height,.7),Vector3.new(x,height/2,z),Color3.fromRGB(172,181,155))
    piece("Glowing mushroom cap",Vector3.new(4.5,1.6,4.5),Vector3.new(x,height,z),Color3.fromRGB(88,197,171),Enum.Material.Neon,Enum.PartType.Ball)
   end
  elseif index==10 then
   piece("Abandoned forge hearth",Vector3.new(14,4,9),Vector3.new(0,2,0),dark,Enum.Material.Brick)
   piece("Forge embers",Vector3.new(10,.4,6),Vector3.new(0,4.2,0),Color3.fromRGB(244,117,46),Enum.Material.Neon)
   piece("Forge chimney",Vector3.new(5,22,5),Vector3.new(0,13,-3),stone,Enum.Material.Brick)
   piece("Old anvil",Vector3.new(5,2,3),Vector3.new(8,3,2),Color3.fromRGB(76,82,88),Enum.Material.Metal)
  else
   for x=-7,7,14 do piece("Buried village foundation",Vector3.new(4,18,4),Vector3.new(x,9,0),stone,Enum.Material.Cobblestone) end
   piece("Lost Stonebridge arch",Vector3.new(19,4,5),Vector3.new(0,18,0),stone,Enum.Material.Cobblestone)
   piece("Old village seal",Vector3.new(5,5,1),Vector3.new(0,18,3),Color3.fromRGB(194,164,91),Enum.Material.Metal,Enum.PartType.Ball)
  end
 end
 for i,center in ipairs(points) do
  local room=Instance.new("Model"); room.Name=names[i]; room:SetAttribute("Index",i); room:SetAttribute("Underground",i>=7); room:SetAttribute("Center",center); room.Parent=rooms
  local radius=i==1 and 69 or 51
  room:SetAttribute("Radius",radius)
  local floor=part("Room floor",Vector3.new(6,(radius+7)*2,(radius+7)*2),center-Vector3.new(0,3,0),i>=7 and dark or Color3.fromRGB(103,124,91),i>=7 and Enum.Material.Rock or Enum.Material.Ground,room)
  floor.Shape=Enum.PartType.Cylinder; floor.CFrame=CFrame.new(floor.Position)*CFrame.Angles(0,0,math.pi/2)
  local occupied={}
  for segment=0,23 do
   local angle=segment*math.pi/12; local radial=Vector3.new(math.cos(angle),0,math.sin(angle))
   local open=false
   for _,direction in ipairs(openings[i]) do if radial:Dot(direction)>.87 then open=true end end
   if not open then
    local height=i==1 and radial.Z>.25 and 22 or 44
    local block=part(i>=7 and "Cavern rock face" or "Quarry rock face",Vector3.new(i==1 and 20 or 15,height,10),center+radial*radius+Vector3.new(0,height/2-2,0),stone,Enum.Material.Rock,room)
    block.CFrame=CFrame.lookAt(block.Position,block.Position-radial);antiClimb(block,i>=7)
    if segment%2==0 then rock(center+radial*(radius+2)+Vector3.new(0,height-1,0),Vector3.new(20,9,20),height==22 and Color3.fromRGB(100,134,88) or stone,room) end
    table.insert(occupied,radial)
   end
  end
  if i>=7 then
   part("Cavern ceiling",Vector3.new(114,10,114),center+Vector3.new(0,39,0),stone,Enum.Material.Rock,room)
   for _,offset in ipairs({Vector3.new(-18,28,-15),Vector3.new(22,29,18)}) do
    local tip=part("Stalactite",Vector3.new(4,12,4),center+offset,stone,Enum.Material.Rock,room,"WedgePart"); tip.CFrame*=CFrame.Angles(math.pi,0,0)
   end
  end
  local chosen={}
  local deposits=table.clone(Config.RoomOres[i])
  if i==1 then table.insert(deposits,2,"Clay"); table.insert(deposits,3,"Clay") end
  for _,ore in ipairs(Config.OreOrder) do if Config.OrePadRooms[ore]==i and not table.find(deposits,ore) then table.insert(deposits,ore) end end
  for n,ore in ipairs(deposits) do
   local best,score
   for _,radial in ipairs(occupied) do
    local value=2
    for _,opening in ipairs(openings[i]) do value=math.min(value,1-radial:Dot(opening)) end
    for _,other in ipairs(chosen) do value=math.min(value,1-radial:Dot(other)) end
    if not score or value>score then best,score=radial,value end
   end
   table.insert(chosen,best)
   local suffix=seen[ore] and "Outcrop"..i.."_"..n or nil
   deposit(ore,center,best,suffix,i); seen[ore]=true
  end
  local featureDirection,featureScore
  for _,radial in ipairs(occupied) do
   local score=2
   for _,direction in ipairs(chosen) do score=math.min(score,1-radial:Dot(direction)) end
   for _,direction in ipairs(openings[i]) do score=math.min(score,1-radial:Dot(direction)) end
   if not featureScore or score>featureScore then featureDirection,featureScore=radial,score end
  end
  landmark(i,center,featureDirection,room,radius);table.insert(chosen,featureDirection)
  for _,offset in ipairs({Vector3.new(-15,0,10),Vector3.new(17,0,-14)}) do light(center+offset,i>=7) end
  if i<7 then
   for _,radial in ipairs(occupied) do
    local free=true; for _,oreDirection in ipairs(chosen) do if radial:Dot(oreDirection)>.7 then free=false end end
    if free then pine(center+radial*(radius-4),.7+(i%3)*.12) end
   end
  else
   local pool=part("Cavern pool",Vector3.new(15,.15,9),center+Vector3.new(18,.1,12),Color3.fromRGB(63,133,146),Enum.Material.Glass,room); pool.Transparency=.3; pool.CanCollide=false
   for crystal=1,5 do
    local shard=part("Cavern crystal",Vector3.new(1.2,2+crystal*.5,1.2),center+Vector3.new(-20+crystal*1.5,2,-12),Color3.fromRGB(94,175,186),Enum.Material.Glass,room)
    shard.CFrame*=CFrame.Angles(0,crystal*.7,.2); shard.CanCollide=false
   end
  end
  local toward=flat((i==1 and entrance or points[i-1])-center)
  local mouth=center+toward*portDistance(i)+Vector3.new(0,6,0)
  if i<#points then
   local onward=flat(points[i+1]-center)
   sign("Passage destination",center+onward*(portDistance(i)-6)+Vector3.new(0,7,0),-onward,"TO "..string.upper(names[i+1]),26,3.5,room,string.upper(names[i]))
  end
  sign("Area marker",mouth,toward,string.upper(names[i]),24,3.5,room,"TO "..string.upper(i==1 and "Mining village" or names[i-1]))
 end
 -- Carve shared junctions where branches meet, rather than letting one tunnel's wall block another.
 for _,piece in ipairs(map:GetDescendants()) do
  local owner=piece:GetAttribute("CorridorId")
  if owner then
   local remove=false
   if not remove then for _,lane in ipairs(laneList) do
    if lane.Id~=owner then
     local delta=lane.To-lane.From; local horizontal=Vector3.new(delta.X,0,delta.Z)
     local offset=piece.Position-lane.From
     local t=Vector3.new(offset.X,0,offset.Z):Dot(horizontal)/horizontal:Dot(horizontal)
     if t>=0 and t<=1 then
      local nearest=lane.From:Lerp(lane.To,t); local distance=piece.Position-nearest
      if Vector3.new(distance.X,0,distance.Z).Magnitude<20 and distance.Y> -10 and distance.Y<44 then remove=true; break end
     end
    end
   end end
   if remove then piece:Destroy() end
  end
 end
 local bedrock=part("Distant bedrock",Vector3.new(1200,20,1200),Vector3.new(20,-190,-200),dark,Enum.Material.Rock)
 bedrock.CanCollide=false; bedrock.CanQuery=false
 -- This bridge also stops at the meadow edge; its old tail fought the grass surface.
 part("Village trail connection",Vector3.new(28,4,11),Vector3.new(0,-2,4.5),stone,Enum.Material.Rock)
 -- Meet the meadow at z=10 without coplanar grass/rock overlap.
 part("Entrance ground apron",Vector3.new(60,6,25),Vector3.new(30,-3,-2.5),stone,Enum.Material.Rock)
 part("Entrance shoulder cliff",Vector3.new(70,18,8),Vector3.new(45,7,-18),stone,Enum.Material.Rock,boundaries)
 -- The warehouse descent now occupies the old eastern entrance shoulder.
 -- Low terrace walls keep the meadow safe; planted banks and distant peaks provide the skyline.
 for _,x in ipairs({-145,145}) do part("Village terrace wall",Vector3.new(8,7,260),Vector3.new(x,2.5,140),stone,Enum.Material.Cobblestone,boundaries) end
 part("Village southern terrace",Vector3.new(300,7,8),Vector3.new(0,2.5,268),stone,Enum.Material.Cobblestone,boundaries)
 part("Village northern terrace",Vector3.new(150,7,8),Vector3.new(-90,2.5,20),stone,Enum.Material.Cobblestone,boundaries)
 -- Leave a 32-stud opening at X75; its own breakable wall seals the hidden descent.
 for _,section in ipairs({{37,44},{128,74}}) do part("Village northern terrace",Vector3.new(section[2],7,8),Vector3.new(section[1],2.5,10),stone,Enum.Material.Cobblestone,boundaries) end
 local final=points[#points]
 local sealed=part("Future village return",Vector3.new(10,24,7),final+Vector3.new(0,12,43),dark,Enum.Material.Rock)
 sealed:SetAttribute("FutureShortcut",true)
 sign("Foundation marker",final+Vector3.new(0,7,38),Vector3.new(0,0,-1),"STONEBRIDGE FOUNDATIONS\nThe village well is directly above",23,4)
 map:SetAttribute("MainTrailLength",total); map:SetAttribute("MainTrailSeconds",total/Config.Energy.WalkSpeed)
 map:SetAttribute("FinalChamberCenter",final); map:SetAttribute("LayoutVersion",Plan.Version)
 return wallList
end
return Layout
