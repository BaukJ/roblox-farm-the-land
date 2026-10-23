-- Descending exploration loop: quarry, mountain valley, then village foundations.
local Config=require(game.ReplicatedStorage.Mining.Config)
local Layout={}
function Layout.Build(map,helpers)
 local part,rock,sign=helpers.Part,helpers.Rock,helpers.Sign
 local stone,wood,dark=helpers.Colors.Stone,helpers.Colors.Wood,helpers.Colors.Dark
 local function folder(name) local f=Instance.new("Folder"); f.Name=name; f.Parent=map; return f end
 local route,rooms,gates,spots,boundaries=folder("TrailRoute"),folder("ExplorationRooms"),folder("Shortcuts"),folder("MinerSpots"),folder("MapBoundary")
 local points={
  Vector3.new(-60,-4,-60),Vector3.new(-210,-15,-170),Vector3.new(-280,-28,-350),
  Vector3.new(-200,-42,-530),Vector3.new(0,-55,-590),Vector3.new(220,-69,-530),
  Vector3.new(350,-82,-350),Vector3.new(370,-96,-100),Vector3.new(270,-110,100),
  Vector3.new(110,-125,200),Vector3.new(0,-133,110),
 }
 local names={"Willow Clay Quarry","Copper Hollow","Limestone Garden","Old Zinc Workings","Greenstone Basin","Ironwood Reach","The Mountain Mouth","Crystal Galleries","Lantern Grotto","Deepstone Hall","Stonebridge Foundations"}
 local links={{1,3,8,Vector3.new(-105,-16,-250)},{4,6,14,Vector3.new(10,-55.5,-400)},{7,9,20,Vector3.new(220,-96,-225)},{9,11,22,Vector3.new(135,-121.5,30)}}
 local openings={}; for i=1,#points do openings[i]={} end
 local entrance=Vector3.new(0,0,0)
 local lanes=folder("LaneRoutes")
 local laneList={}
 local function flat(v) return Vector3.new(v.X,0,v.Z).Unit end
 local function portDistance(index) return index==1 and 61 or 45 end
 for i=1,#points do
  table.insert(openings[i],flat((i==1 and entrance or points[i-1])-points[i]))
  if i<#points then table.insert(openings[i],flat(points[i+1]-points[i])) end
 end
 for _,link in ipairs(links) do
  table.insert(openings[link[1]],flat(link[4]-points[link[1]]))
  table.insert(openings[link[2]],flat(link[4]-points[link[2]]))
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
 local function gate(id,frame,strength,kind)
  local barrier=part(id,Vector3.new(28,36,5),frame.Position,stone,Enum.Material.Rock,gates)
  barrier.CFrame=frame; barrier.Transparency=1; barrier.CanCollide=false; barrier.CanQuery=false
  barrier:SetAttribute("RequiredStrength",strength); barrier:SetAttribute("Kind",kind)
  barrier:SetAttribute("PickaxeName",Config.Pickaxes[Config.PickaxeOrder[strength-1]].Name)
  if id=="Road1" then sign("PassSign",frame:PointToWorldSpace(Vector3.new(0,-9,4)),-frame.LookVector,"ROCKFALL\nMine with E • Upgrade your pickaxe to explore",23,4,barrier) end
 end
 local function corridor(a,b,underground,id,strength,kind,trimStart,trimEnd)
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
    wing.CFrame=portal*CFrame.new(side*x,cliffHeight/2-2,0); wing:SetAttribute("CorridorId",laneId); wing:SetAttribute("PortalWing",true)
   end end
  end
  local floor=part("Sloping trail floor",Vector3.new(48,6,length+8),frame.Position,underground and dark or stone,Enum.Material.Rock)
  floor.CFrame=frame*CFrame.new(0,-3,0)
  -- Wide, level landing slabs bridge the angled room/corridor joins beneath the rock shoulders.
  for _,port in ipairs({{from,flat(to-from)},{to,flat(from-to)}}) do
   local landing=part("Passage landing",Vector3.new(96,6,26),port[1],stone,Enum.Material.Rock)
   landing.CFrame=CFrame.lookAt(port[1],port[1]+port[2])*CFrame.new(0,-3,0)
  end
  local path=part("Winding road",Vector3.new(kind=="Shortcut" and 8 or 12,.14,length+4),frame.Position,Color3.fromRGB(160,143,119),Enum.Material.Ground)
  path.CFrame=frame*CFrame.new(0,.07,0); path.CanCollide=false
  for _,side in ipairs({-1,1}) do
   local pieces=math.ceil(length/8)
   for piece=1,pieces do
    local z=-length/2+(piece-.5)*length/pieces
    local wall=part(underground and "Tunnel wall" or "Valley cliff",Vector3.new(9,cliffHeight,length/pieces+1.5),frame.Position,stone,Enum.Material.Rock,boundaries)
    wall.CFrame=frame*CFrame.new(side*18.5,cliffHeight/2-2,z); wall:SetAttribute("CorridorId",laneId)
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
  if id and kind~="Shortcut" then gate(id,frame*CFrame.new(0,18,0),strength,kind) end
  if kind=="Shortcut" then
   -- Independent walls conceal both room entrances.
   local z=id and id:match("Exit$") and -length/2+3 or length/2-3
   gate(id or laneId,frame*CFrame.new(0,18,z),strength,kind)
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
 for i,link in ipairs(links) do
  local center=link[4]
  corridor(points[link[1]],center,true,"Link"..i,link[3],"Shortcut",portDistance(link[1]),20)
  corridor(center,points[link[2]],true,"Link"..i.."Exit",link[3],"Shortcut",20,portDistance(link[2]))
  local f=part("Shortcut junction floor",Vector3.new(4,64,64),center-Vector3.new(0,2,0),dark,Enum.Material.Rock)
  f.Shape=Enum.PartType.Cylinder; f.CFrame=CFrame.new(f.Position)*CFrame.Angles(0,0,math.pi/2)
  part("Shortcut junction ceiling",Vector3.new(66,10,66),center+Vector3.new(0,39,0),stone,Enum.Material.Rock)
  local entry,exit=flat(points[link[1]]-center),flat(points[link[2]]-center)
  for segment=0,15 do
   local radial=Vector3.new(math.cos(segment*math.pi/8),0,math.sin(segment*math.pi/8))
   if radial:Dot(entry)<.65 and radial:Dot(exit)<.65 then
    local wall=part("Shortcut chamber wall",Vector3.new(14,44,8),center+radial*29+Vector3.new(0,20,0),stone,Enum.Material.Rock)
    wall.CFrame=CFrame.lookAt(wall.Position,wall.Position-radial)
   end
  end
  light(center,true)
 end
 local wallList={}; local seen={}
 local function deposit(ore,center,radial,suffix)
  local reach=(center-points[1]).Magnitude<1 and 53 or 37
  local position=center+radial*reach+Vector3.new(0,5.5,0); local direction=-radial
  local def=Config.Ores[ore]
  local wall=part(ore..(suffix or "Wall"),Vector3.new(18,11,4),position,stone,Enum.Material.Rock,map)
  wall.CFrame=CFrame.lookAt(position,position+direction); wall:SetAttribute("OreType",ore); table.insert(wallList,wall)
  for _,dx in ipairs({-8,8}) do rock(position+wall.CFrame.RightVector*dx-direction*3+Vector3.new(0,1,0),Vector3.new(6,13,6),stone) end
  for vein=1,15 do
   local offset=Vector3.new(-6.8+(vein%5)*3.2,-3.5+math.floor((vein-1)/5)*3,-2.3)
   local chunk=part(ore.." vein",Vector3.new(1.6,1.3,.35),position,def.Color,Enum.Material.Slate)
   chunk.CFrame=wall.CFrame*CFrame.new(offset)*CFrame.Angles(0,0,vein*.63); chunk.CanCollide=false; chunk.CanQuery=false
  end
  sign(ore.."Sign",position+Vector3.new(0,8,0)+direction*3,direction,string.upper(ore).."\n$"..def.Value.." each",18,3)
  if not suffix then
   local slots=Config.MinerSlots[ore] or 2
   for slot=1,slots do
    local padPosition=center+radial*reach+Vector3.new(0,.18,0)+direction*6+wall.CFrame.RightVector*(slots==1 and 0 or slot==1 and -4.3 or 4.3)
    local pad=part(ore.."_"..slot,Vector3.new(4.7,.36,5.7),padPosition,Color3.fromRGB(111,126,122),Enum.Material.Cobblestone,spots)
    pad.CFrame=CFrame.lookAt(padPosition,padPosition-direction); pad:SetAttribute("OreType",ore)
    pad:SetAttribute("WallContact",padPosition+Vector3.new(0,2.32,0)-direction*4)
   end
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
    block.CFrame=CFrame.lookAt(block.Position,block.Position-radial)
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
   deposit(ore,center,best,suffix); seen[ore]=true
  end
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
  sign("Area marker",mouth,toward,"TO "..string.upper(names[i]),24,3.5,room,"TO "..string.upper(i==1 and "Mining village" or names[i-1]))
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
 part("Village trail connection",Vector3.new(28,4,24),Vector3.new(0,-2,11),stone,Enum.Material.Rock)
 -- The meadow ends at z=20. Fill the exposed eastern shoulder beside the diagonal entrance.
 part("Entrance ground apron",Vector3.new(80,6,50),Vector3.new(40,-3,10),stone,Enum.Material.Rock)
 part("Entrance shoulder cliff",Vector3.new(70,18,8),Vector3.new(45,7,-18),stone,Enum.Material.Rock,boundaries)
 part("Entrance shoulder cliff",Vector3.new(8,18,50),Vector3.new(84,7,10),stone,Enum.Material.Rock,boundaries)
 -- Low terrace walls keep the meadow safe; planted banks and distant peaks provide the skyline.
 for _,x in ipairs({-145,145}) do part("Village terrace wall",Vector3.new(8,7,260),Vector3.new(x,2.5,140),stone,Enum.Material.Cobblestone,boundaries) end
 part("Village southern terrace",Vector3.new(300,7,8),Vector3.new(0,2.5,268),stone,Enum.Material.Cobblestone,boundaries)
 for _,x in ipairs({-90,90}) do part("Village northern terrace",Vector3.new(150,7,8),Vector3.new(x,2.5,x>0 and 10 or 20),stone,Enum.Material.Cobblestone,boundaries) end
 local final=points[#points]
 local sealed=part("Future village return",Vector3.new(10,24,7),final+Vector3.new(0,12,43),dark,Enum.Material.Rock)
 sealed:SetAttribute("FutureShortcut",true)
 sign("Foundation marker",final+Vector3.new(0,7,38),Vector3.new(0,0,-1),"STONEBRIDGE FOUNDATIONS\nThe village well is directly above",23,4)
 map:SetAttribute("MainTrailLength",total); map:SetAttribute("MainTrailSeconds",total/Config.Energy.WalkSpeed)
 map:SetAttribute("FinalChamberCenter",final); map:SetAttribute("LayoutVersion",2)
 return wallList
end
return Layout
