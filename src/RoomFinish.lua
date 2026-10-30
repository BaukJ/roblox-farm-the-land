-- Static surface dressing: never changes the room's collision, deposits or routes.
local Finish={Version=1}
function Finish.Upgrade(map,api)
 api=api or {};local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame
 local I=api.Instance or Instance;local E=api.Enum or Enum;local RGB=api.Color3 or Color3
 local old=map:FindFirstChild("RoomFinish");if old then old:Destroy() end
 local model=I.new("Model");model.Name="RoomFinish";model:SetAttribute("Version",Finish.Version);model.Parent=map
 local function part(name,size,frame,color,material,class)
  local p=I.new(class or "Part");p.Name=name;p.Size=size;p.CFrame=frame;p.Color=color;p.Material=material
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=model
  return p
 end
 local stone=RGB.fromRGB(139,132,116);local wood=RGB.fromRGB(104,73,45);local iron=RGB.fromRGB(62,65,60)
 local roofs={}
 for _,p in map:GetDescendants() do if p:IsA("BasePart") and (p.Name=="Tunnel ceiling" or p.Name=="Cavern ceiling") then table.insert(roofs,p) end end
 local function covered(position)
  for _,roof in roofs do
   local at=roof.CFrame:PointToObjectSpace(position)
   if at.Y<0 and at.Y> -150 and math.abs(at.X)<=roof.Size.X/2 and math.abs(at.Z)<=roof.Size.Z/2 then return true end
  end
  return false
 end
 local remove={}
 for _,p in map:GetDescendants() do
  if p:IsA("BasePart") and (p.Name=="Lantern glass" or p.Name=="Trail lantern") and covered(p.CFrame.Position) then table.insert(remove,p) end
  if p.Name=="Landmark glow" and p:IsA("PointLight") then table.insert(remove,p) end
 end
 for _,p in remove do p:Destroy() end
 -- Replace bare luminous cubes with framed lanterns throughout the trail and rooms.
 for _,glass in map:GetDescendants() do if glass:IsA("BasePart") and glass.Name=="Lantern glass" then
  glass.Material=E.Material.Glass;glass.Color=RGB.fromRGB(239,186,103);glass.Transparency=.28
  local f=glass.CFrame
  for _,y in {-.82,.82} do part("Trail lantern iron rim",V.new(1.45,.16,1.45),f*CF.new(0,y,0),iron,E.Material.Metal) end
  for _,x in {-.6,.6} do for _,z in {-.6,.6} do part("Trail lantern corner",V.new(.1,1.6,.1),f*CF.new(x,0,z),iron,E.Material.Metal) end end
  part("Trail lantern candle",V.new(.26,.7,.26),f,RGB.fromRGB(255,205,119),E.Material.Neon).CastShadow=false
  for _,side in {-1,1} do
   local roof=part("Trail lantern pitched hood",V.new(1.7,.5,.88),f*CF.new(0,1.1,side*.43),iron,E.Material.Metal,"WedgePart")
   if side==1 then roof.CFrame*=CF.Angles(0,math.pi,0) end
  end
 end end
 for _,room in map.ExplorationRooms:GetChildren() do
  if room:GetAttribute("Index")==3 then continue end
  local index=room:GetAttribute("Index");local center=room:GetAttribute("Center")
  local walls={};for _,wall in room:GetDescendants() do
   if wall.Name=="Quarry rock face" or wall.Name=="Cavern rock face" then table.insert(walls,wall) end
  end
  table.sort(walls,function(a,b)if a.CFrame.Position.X==b.CFrame.Position.X then return a.CFrame.Position.Z<b.CFrame.Position.Z end;return a.CFrame.Position.X<b.CFrame.Position.X end)
  for n,wall in walls do
   local underground=index>=7
   wall.Color=underground and RGB.fromRGB(103+n%3*5,111+n%3*4,113+n%3*4) or RGB.fromRGB(123+n%3*5,122+n%3*4,109+n%3*3)
   -- Offset shelves above ore signs; variation breaks the repeated rectangular wall silhouette.
   for tier=1,3 do
    local y=math.min(wall.Size.Y-2,14+(tier-1)*9+(n%3)*.55)
    if tier==1 or y<wall.Size.Y-2 then
     local band=part("Weathered rock stratum",V.new(wall.Size.X+.35,1.3+(n+tier)%3*.4,1.5),wall.CFrame*CF.new(0,y-wall.Size.Y/2+2,-5.05),underground and RGB.fromRGB(89,100,103) or stone,E.Material.Slate)
     band.CFrame*=CF.Angles(0,0,((n+tier)%3-1)*.025)
     for side=-1,1,2 do
      local flake=part("Split cliff facet",V.new(wall.Size.X*.34,5.5,1.3),wall.CFrame*CF.new(side*wall.Size.X*.31,y-wall.Size.Y/2+4,-5.45),wall.Color,E.Material.Rock,"WedgePart")
      flake.CFrame*=CF.Angles(0,side*math.pi/2,.06*side)
     end
    end
   end
   if not underground then
    part("Mossy cliff crown",V.new(wall.Size.X+.5,.65,5.5),wall.CFrame*CF.new(0,wall.Size.Y/2+.15,-2.3),RGB.fromRGB(86,111+n%3*6,65),E.Material.Grass)
   end
   for side=-1,1,2 do
    local height=math.max(7,wall.Size.Y*.48)
    local shoulder=part("Angular cliff buttress",V.new(wall.Size.X*.25,height,2.4),wall.CFrame*CF.new(side*wall.Size.X*.38,wall.Size.Y/2-height/2-.8,-5.5),wall.Color,E.Material.Rock,"WedgePart")
    shoulder.CFrame*=CF.Angles(0,side*math.pi/2,side*.045)
   end
  end
  if index==1 then
   -- Pale, irregular worn trails terminate before the miner pads; no physical steps.
   for _,deposit in map:GetChildren() do if deposit:IsA("BasePart") and deposit:GetAttribute("OreType") and (deposit.CFrame.Position-center).Magnitude<70 then
    local direction=V.new(deposit.CFrame.Position.X-center.X,0,deposit.CFrame.Position.Z-center.Z).Unit
    local frame=CF.lookAt(center,center+direction)
    for step=1,8 do
     local p=part("Worn quarry trail",V.new(.045,8.8+(step%3),8.8+(step%2)),frame*CF.new(math.sin(step*1.7)*.7,.035+step*.004,-step*6),RGB.fromRGB(151+step%3*3,137+step%3*3,111+step%3*2),E.Material.Ground)
     p.Shape=E.PartType.Cylinder;p.CFrame*=CF.Angles(0,0,math.pi/2);p.CastShadow=false
    end
    local face=deposit.CFrame*CF.new(0,-5.5,-2.7)
    for _,side in {-1,1} do
     part("Quarry oak pit prop",V.new(.8,11.6,.8),face*CF.new(side*10.4,5.8,0),wood,E.Material.Wood)
     for _,y in {1.1,9.9} do part("Pit prop iron collar",V.new(.89,.27,.89),face*CF.new(side*10.4,y,0),iron,E.Material.Metal) end
     local brace=part("Pit prop corner brace",V.new(.48,3.2,.48),face*CF.new(side*9.4,10.1,0),wood,E.Material.Wood)
     brace.CFrame*=CF.Angles(0,0,-side*math.pi/4)
    end
    part("Quarry oak lintel",V.new(22,1,.9),face*CF.new(0,11.7,0),RGB.fromRGB(132,94,55),E.Material.Wood)
   end end
   local landmark;for _,v in room:GetChildren() do if v:GetAttribute("RoomLandmark") then landmark=v end end
   local f=landmark and landmark:GetAttribute("SceneryFrame")
   if f then
    -- Small supply nook beside the willow, clear of the stream and central walking space.
    local nook=f*CF.new(15,0,0)
    for _,x in {-2.2,2.2} do for _,z in {-1,1} do part("Quarry bench leg",V.new(.35,2.5,.35),nook*CF.new(x,1.25,z),wood,E.Material.Wood) end end
    for plank=-1,1 do part("Quarry workbench plank",V.new(5.4,.28,.83),nook*CF.new(0,2.65,plank*.86),RGB.fromRGB(143+plank*5,102+plank*4,61),E.Material.WoodPlanks) end
    for _,x in {-2.2,2.2} do part("Bench iron strap",V.new(.18,.08,2.65),nook*CF.new(x,2.83,0),iron,E.Material.Metal) end
    for n=1,4 do
     local clay=part("Clay sample on bench",V.new(.7,.45,.65),nook*CF.new(-1+n*.48,3.05,-.2+n%2*.5),RGB.fromRGB(168+n*5,108+n*3,70),E.Material.Slate,"WedgePart");clay.CFrame*=CF.Angles(0,n*.9,0)
    end
    for n=1,2 do
     local box=nook*CF.new(4.2+(n-1)*1.7,.65,1)
     part("Quarry supply crate",V.new(1.6,1.3,1.5),box,wood,E.Material.WoodPlanks)
     for _,x in {-.61,.61} do part("Crate iron band",V.new(.12,1.35,1.55),box*CF.new(x,0,0),iron,E.Material.Metal) end
    end
    for n=1,9 do
     local angle=n*2.399;local base=f*CF.new(math.cos(angle)*12,.14,math.sin(angle)*7)
     local p=part("Willow bank stone",V.new(1.7+n%3*.35,.5,1.3),base,stone,E.Material.Rock,"WedgePart");p.CFrame*=CF.Angles(0,angle,0)
     for blade=1,3 do
      local leaf=part("Quarry fern frond",V.new(.35,1.4+blade*.15,.12),base*CF.new((blade-2)*.3,.75,.9),RGB.fromRGB(78,113+blade*7,61),E.Material.Grass,"WedgePart")
      leaf.CFrame*=CF.Angles(.2,angle,(blade-2)*.5);leaf.CastShadow=false
     end
    end
   end
  end
  if index>=7 then
   local chosen
   for _,p in room:GetDescendants() do
    if p:IsA("BasePart") and (p.Name=="Crystal seam glow" or p.Name=="Glowing cap underside" or p.Name=="Banked forge coals") then chosen=p;break end
   end
   if chosen then local light=I.new("PointLight");light.Name="Landmark glow";light.Color=chosen.Color;light.Range=12;light.Brightness=.4;light.Shadows=false;light.Parent=chosen end
  end
 end
 return model
end
return Finish
