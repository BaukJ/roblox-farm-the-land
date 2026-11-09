-- Room two's asymmetric quarry and walk-in rail adit. Stable ore/pad IDs survive.
local Hollow={Version=8}
local function updateOutdoorDeposits(map,room,geometry,CF)
 local copper,limestone=map.CopperOutcrop2_3,map.LimestoneWall
 local copperSite,limestoneSite=copper.CFrame,limestone.CFrame
 -- Viewed from the quarry, positive local X is left. Follow the adjacent cliff bend.
 local extraSite=limestoneSite*CF.new(21.9,0,-6.95)*CF.Angles(0,math.rad(62),0)
 local extra=copper:Clone()
 extra.Name="CopperOutcrop2_4";extra.CFrame=extraSite;extra.Parent=map
 for _,part in map.Scenery:GetDescendants() do
  if not part:IsA("BasePart") then continue end
  if (part.Name=="Copper vein" or part.Name=="CopperSign") and (part.CFrame.Position-copperSite.Position).Magnitude<10 then
   local offset=copperSite:ToObjectSpace(part.CFrame)
   local copy=part:Clone()
   copy.CFrame=extraSite*offset;copy.Parent=part.Parent
   part.CFrame=limestoneSite*offset
  elseif (part.Name=="Limestone vein" or part.Name=="LimestoneSign") and (part.CFrame.Position-limestoneSite.Position).Magnitude<10 then
   part.CFrame=copperSite*limestoneSite:ToObjectSpace(part.CFrame)
  end
 end
 local pad=map.MinerSpots.Copper_1
 pad.CFrame=limestoneSite*copperSite:ToObjectSpace(pad.CFrame)
 local contact=pad:GetAttribute("WallContact")
 pad:SetAttribute("WallContact",limestoneSite:PointToWorldSpace(copperSite:PointToObjectSpace(contact)))
 copper.CFrame=limestoneSite;limestone.CFrame=copperSite
 room:SetAttribute("HollowVersion",Hollow.Version)
 return geometry
end

function Hollow.Upgrade(map,api)
 api=api or {};local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame
 local I=api.Instance or Instance;local E=api.Enum or Enum;local RGB=api.Color3 or Color3
 local room=map.ExplorationRooms:FindFirstChild("Copper Cart Hollow")
 assert(room,"Missing Copper Cart Hollow")
 local version=room:GetAttribute("HollowVersion")
 if version==Hollow.Version then return room["Hollow expansion"] end
 if version==7 then return updateOutdoorDeposits(map,room,room["Hollow expansion"],CF) end
 local center=room:GetAttribute("Center");local landmark
 for _,v in room:GetChildren() do if v:GetAttribute("RoomLandmark") then landmark=v end end
 assert(landmark,"Missing cart landmark")
 local cart=landmark:GetAttribute("SceneryFrame");assert(cart,"Missing cart frame")
 -- Turn the spur away from the outgoing main road, leaving both full-width lanes.
 if not room:GetAttribute("RailCaveTurn") then
  local turned=cart*CF.Angles(0,math.rad(20),0)
  for _,p in landmark:GetDescendants() do if p:IsA("BasePart") then p.CFrame=turned*cart:ToObjectSpace(p.CFrame) end end
  cart=turned;landmark:SetAttribute("SceneryFrame",cart);room:SetAttribute("RailCaveTurn",true)
 end
 local cave=cart*CF.new(0,0,18)
 -- Old circular-room shoulder pieces overlap the new rail entrance.
 for _,p in map.MapBoundary:GetChildren() do if p:IsA("BasePart") and p:GetAttribute("CorridorId")=="Road2" then
  local obsolete=false
  for _,mouth in {cave,cart*CF.Angles(0,math.rad(-20),0)*CF.new(0,0,18)} do
   local at=mouth:PointToObjectSpace(p.CFrame.Position)
   if math.abs(at.X)<24 and at.Z> -12 and at.Z<40 then obsolete=true end
  end
  if obsolete and (p:GetAttribute("PortalWing") or p.Name=="Cliff collision" or p.Name=="Valley cliff") then p:Destroy() end
 end end
 -- Dorin's spare cart replaces the old permanent loaded-wagon prop.
 for _,p in landmark:GetChildren() do if p:IsA("BasePart") and p.Name~="Rusty cart rail" and p.Name~="Railway sleeper" then p:Destroy() end end
 local previous=room:FindFirstChild("Hollow expansion");if previous then previous:Destroy() end
 local geometry=I.new("Model");geometry.Name="Hollow expansion";geometry.Parent=room
 local stone=RGB.fromRGB(117,119,109);local iron=RGB.fromRGB(100,86,68)
 local function part(name,size,frame,color,material,solid,class)
  local p=I.new(class or "Part");p.Name=name;p.Size=size;p.CFrame=frame;p.Color=color or stone;p.Material=material or E.Material.Rock
  p.Anchored=true;p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false
  p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=geometry;return p
 end
 -- Remove only this room's old round shell and its matching invisible seals.
 for _,v in room:GetChildren() do
  if v:IsA("BasePart") and (v.Name=="Room floor" or v.Name=="Quarry rock face" or v.Name=="Weathered rock") then v:Destroy() end
 end
 for _,v in map.MapBoundary:GetChildren() do if v.Name=="Cliff collision" and not v:GetAttribute("CorridorId") then
  local d=v.CFrame.Position-center
  if V.new(d.X,0,d.Z).Magnitude<65 then v:Destroy() end
 end end
 -- Relocate complete outcrops to the new bays, keeping all saved miner-pad names.
 local reaches={Limestone=78,Bauxite=70,Copper=70}
 for _,wall in map:GetChildren() do if wall:IsA("BasePart") and reaches[wall:GetAttribute("OreType")] then
  local old=wall.CFrame.Position;local d=old-center
  if V.new(d.X,0,d.Z).Magnitude<60 then
   local radial=V.new(d.X,0,d.Z).Unit;local delta=radial*(reaches[wall:GetAttribute("OreType")]-47)
   for _,p in map.Scenery:GetChildren() do if p:IsA("BasePart") then
    local name=p.Name;local ore=wall:GetAttribute("OreType")
    if (p.CFrame.Position-old).Magnitude<22 and (name==ore.." vein" or name==ore.."Sign" or name=="Weathered rock") then p.CFrame+=delta end
   end end
   for _,pad in map.MinerSpots:GetChildren() do if pad:GetAttribute("DepositName")==wall.Name then
    pad.CFrame+=delta;local contact=pad:GetAttribute("WallContact");if contact then pad:SetAttribute("WallContact",contact+delta) end
   end end
   wall.CFrame+=delta
  end
 end end
 -- Two open-air bays; Bauxite now belongs to the rail cave.
 local outline={{50,18},{32,44},{12,75},{-20,75},{-43,51},{-78,43},{-90,12},{-70,-10},{-46,-28},{-20,-42},{4,-55},{24,-51},{48,-32}}
 room:SetAttribute("FloorShape","Asymmetric quarry")
 for n,p in outline do geometry:SetAttribute("Outline"..n,center+V.new(p[1],0,p[2])) end
 -- Flat scan-line slabs exactly fill the irregular outline, including its re-entrant bay.
 for z=-56,74,2 do
  local cuts={};local sample=z+1
  for n,a in outline do local b=outline[n%#outline+1]
   if (a[2]<=sample and b[2]>sample) or (b[2]<=sample and a[2]>sample) then table.insert(cuts,a[1]+(sample-a[2])*(b[1]-a[1])/(b[2]-a[2])) end
  end
  table.sort(cuts)
  for n=1,#cuts,2 do if cuts[n+1] then part("Hollow floor",V.new(cuts[n+1]-cuts[n]+10,6,2),CF.new(center+V.new((cuts[n]+cuts[n+1])/2,-3,sample)),RGB.fromRGB(125,121,110),E.Material.Rock,true) end end
 end
 geometry:SetAttribute("CaveFrame",cave);geometry:SetAttribute("CaveLength",48)
 local function doorway(position)
  local localCave=cave:PointToObjectSpace(position)
  if math.abs(localCave.X)<16 and localCave.Z> -10 and localCave.Z<40 then return true end
  for _,lane in map.LaneRoutes:GetChildren() do if lane.Name=="Road1" or lane.Name=="Road2" then
   local a,b=lane:GetAttribute("From"),lane:GetAttribute("To")
   local d=V.new(b.X-a.X,0,b.Z-a.Z);local p=V.new(position.X-a.X,0,position.Z-a.Z)
   local t=p:Dot(d)/d:Dot(d)
   if t>=-.5 and t<=1.5 and (p-d*t).Magnitude<20 then return true end
  end end
  return false
 end
 for n,a in outline do local b=outline[n%#outline+1];local first=center+V.new(a[1],0,a[2]);local last=center+V.new(b[1],0,b[2])
  local length=(last-first).Magnitude;local count=math.ceil(length/8)
  for k=1,count do
   local at=first:Lerp(last,(k-.5)/count)
   if not doorway(at) then
    local f=CF.lookAt(at,last)*CF.Angles(0,-math.pi/2,0)
    local wall=part("Quarry rock face",V.new(length/count+1,44,10),f*CF.new(0,20,0),stone,E.Material.Rock,true)
    local seal=part("Hollow cliff collision",V.new(length/count+1,128,10),f*CF.new(0,62,0),stone,E.Material.Rock,true)
    seal.Transparency=1;seal.CanQuery=false;seal:SetAttribute("AntiClimb",true)
    local physical=api.PhysicalProperties or PhysicalProperties
    if physical then seal.CustomPhysicalProperties=physical.new(.7,0,0,100,100) end
    part("Hollow moss crown",V.new(length/count+2,1.2,11),f*CF.new(0,42.4,0),RGB.fromRGB(82,108,64),E.Material.Grass)
    wall:SetAttribute("HollowWall",true)
   end
  end
 end
 -- Keep the entrance narrow; a small wider working bay separates miners from the rails.
 part("Rail cave floor",V.new(44,6,58),cave*CF.new(0,-3,21),stone,E.Material.Slate,true)
 for _,side in {-1,1} do
  part("Rail cave wall",V.new(8,24,30),cave*CF.new(side*16,10,9),stone,E.Material.Rock,true)
  part("Rail cave bay wall",V.new(8,24,24),cave*CF.new(side*22,10,36),stone,E.Material.Rock,true)
  part("Rail cave shoulder",V.new(6,24,4),cave*CF.new(side*19,10,23),stone,E.Material.Rock,true)
  for z=-5,45,9 do
   local p=part("Adit fractured cheek",V.new(6,19,10),cave*CF.new(side*(z>=24 and 26 or 20),9,z),RGB.fromRGB(106+z%8,113,109),E.Material.Slate,false,"WedgePart")
   p.CFrame*=CF.Angles(0,side*math.pi/2,.08*side)
  end
 end
 part("Tunnel ceiling",V.new(52,10,58),cave*CF.new(0,18,21),stone,E.Material.Rock,true)
 part("Rail cave end",V.new(52,24,8),cave*CF.new(0,10,50),RGB.fromRGB(72,82,80),E.Material.Rock,true)
 local bauxite=map:FindFirstChild("BauxiteWall");assert(bauxite,"Missing Bauxite deposit")
 local oldFace=bauxite.CFrame;local face=cave*CF.new(17,5.5,35)*CF.Angles(0,math.pi/2,0)
 for _,p in map.Scenery:GetChildren() do if p:IsA("BasePart") and (p.CFrame.Position-oldFace.Position).Magnitude<22 then
  if p.Name=="Bauxite vein" or p.Name=="Weathered rock" then p.CFrame=face*oldFace:ToObjectSpace(p.CFrame)
  end
 end end
 local bauxiteSign=map.Scenery:FindFirstChild("BauxiteSign")
 if bauxiteSign then bauxiteSign.CFrame=cave*CF.new(22,6,-14) end
 for _,pad in map.MinerSpots:GetChildren() do if pad:GetAttribute("DepositName")==bauxite.Name then
  pad.CFrame=face*oldFace:ToObjectSpace(pad.CFrame)
  local contact=pad:GetAttribute("WallContact");if contact then pad:SetAttribute("WallContact",face:PointToWorldSpace(oldFace:PointToObjectSpace(contact))) end
 end end
 bauxite.CFrame=face
 -- A broken natural arch silhouette blends the mouth into the quarry cliff.
 for n=-2,2 do
  local p=part("Adit arch keystone",V.new(9,7,10),cave*CF.new(n*7,17-math.abs(n)*.8,-5),RGB.fromRGB(127+n*3,127+n*2,113),E.Material.Rock,false,"WedgePart")
  p.CFrame*=CF.Angles(0,n*.13,n*.08)
 end
 -- Continue the existing cart track into the adit; sleepers never trip the player.
 for _,x in {-3.1,3.1} do part("Rusty cart rail",V.new(.3,.25,48),cart*CF.new(x,.18,34),iron,E.Material.Metal) end
 for z=12,57,3 do part("Railway sleeper",V.new(8,.25,1),cart*CF.new(0,.15,z),RGB.fromRGB(99,72,46),E.Material.Wood) end

 -- The outdoor spur bends left along the quarry wall to the midpoint of the signs.
 local lime=cave:PointToObjectSpace(map.LimestoneWall.CFrame.Position)
 local endAt=V.new((22+lime.X)/2,0,(-14+lime.Z)/2)
 local a,b,c,d=V.new(0,0,-28),V.new(0,0,-47),V.new(endAt.X*.58,0,endAt.Z-6),endAt
 local function curve(t)return a*(1-t)^3+b*(3*(1-t)^2*t)+c*(3*(1-t)*t^2)+d*t^3 end
 local previous=curve(0);local sleeperDistance=0
 for i=1,32 do
  local at=curve(i/32);local first,last=cave:PointToWorldSpace(previous),cave:PointToWorldSpace(at)
  local frame=CF.lookAt((first+last)/2,last);local length=(last-first).Magnitude
  for _,x in {-3.1,3.1} do part("Curved cart rail",V.new(.3,.25,length+.08),frame*CF.new(x,.18,0),iron,E.Material.Metal) end
  sleeperDistance+=length
  if sleeperDistance>=2.7 then part("Curved railway sleeper",V.new(8,.25,1),frame*CF.new(0,.15,0),RGB.fromRGB(99,72,46),E.Material.Wood);sleeperDistance-=2.7 end
  previous=at
 end
 local endFrame=CF.lookAt(cave:PointToWorldSpace(endAt),cave:PointToWorldSpace(curve(.97)))
 geometry:SetAttribute("RailEndFrame",endFrame)
 geometry:SetAttribute("MinecartSpawnFrame",endFrame*CF.new(0,0,-8))
 local dorin=I.new("Model");dorin.Name="Dorin";dorin.Parent=geometry
 local dwarfFrame=endFrame*CF.new(4.8,0,0);dorin:SetAttribute("DorinFrame",dwarfFrame)
 local coat=RGB.fromRGB(79,103,83);local skin=RGB.fromRGB(217,165,125);local beard=RGB.fromRGB(202,176,143)
 local function body(name,size,offset,color,material,class)
  local p=part(name,size,dwarfFrame*CF.new(offset),color,material or E.Material.SmoothPlastic,false,class);p.Parent=dorin;return p
 end
 for _,side in {-1,1} do
  body("Dorin boot",V.new(.9,1.2,1.5),V.new(side*.5,.65,-.15),RGB.fromRGB(62,43,31),E.Material.Fabric)
  body("Dorin sleeve",V.new(.65,1.7,.8),V.new(side*1.12,2.7,0),coat)
  body("Dorin hand",V.new(.64,.6,.65),V.new(side*1.13,1.8,-.05),skin)
 end
 body("Dorin coat",V.new(1.9,2,1.2),V.new(0,2.35,0),coat)
 body("Leather belt",V.new(1.96,.22,1.25),V.new(0,1.8,0),RGB.fromRGB(77,52,34))
 body("Belt buckle",V.new(.35,.3,.1),V.new(0,1.8,-.69),RGB.fromRGB(190,146,66),E.Material.Metal)
 local head=body("Head",V.new(1.55,1.4,1.3),V.new(0,3.9,0),skin)
 for _,side in {-1,1} do
  body("Dorin eye",V.new(.12,.12,.08),V.new(side*.34,4,-.69),RGB.fromRGB(31,30,26))
  body("Dorin brow",V.new(.4,.12,.14),V.new(side*.34,4.18,-.69),beard)
  body("Braided beard",V.new(.45,1.15,.46),V.new(side*.42,3.05,-.68),beard,E.Material.SmoothPlastic,"WedgePart")
 end
 body("Dorin nose",V.new(.38,.4,.37),V.new(0,3.83,-.76),skin)
 body("Dorin beard",V.new(1.25,.7,.5),V.new(0,3.38,-.7),beard)
 body("Dorin cap",V.new(1.8,.65,1.55),V.new(0,4.65,0),coat)
 body("Dorin cap brim",V.new(2,.12,1.8),V.new(0,4.38,-.05),RGB.fromRGB(105,123,90))
 local gui=I.new("BillboardGui");gui.Name="DorinName";gui.Size=(api.UDim2 or UDim2).fromOffset(180,42);gui.StudsOffset=V.new(0,1.6,0);gui.MaxDistance=50;gui.Parent=head
 local label=I.new("TextLabel");label.Size=(api.UDim2 or UDim2).fromScale(1,1);label.BackgroundTransparency=1;label.Font=E.Font.GothamBold;label.TextSize=19;label.Text="Dorin";label.TextColor3=RGB.fromRGB(255,224,144);label.TextStrokeTransparency=.3;label.Parent=gui
 return updateOutdoorDeposits(map,room,geometry,CF)
end
return Hollow
