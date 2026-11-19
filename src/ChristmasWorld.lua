-- Repeat-safe seasonal scenery; the shared entrance is reused in different months.
local World={Version=15}
local function enlargeCalendarNotice(surface,E,U,V2)
 if not surface then return end
 local instructions=surface:FindFirstChild('Instructions') or surface:FindFirstChild('TextLabel')
 if not instructions then return end
 surface.SizingMode=E.SurfaceGuiSizingMode.FixedSize
 surface.CanvasSize=V2.new(720,240)
 instructions.Name='Instructions'
 instructions.Position=U.fromScale(.04,.32)
 instructions.Size=U.fromScale(.92,.65)
 instructions.TextScaled=false
 instructions.TextSize=45
 instructions.Text="Open today's\nnumbered present.\nMissed days stay closed."
 local heading=surface:FindFirstChild('Heading') or instructions:Clone()
 heading.Name='Heading'
 heading.Position=U.fromScale(.04,.03)
 heading.Size=U.fromScale(.92,.28)
 heading.TextSize=62
 heading.Text='1–25 DECEMBER'
 heading.Parent=surface
end
local function addMrsClaus(world,I,V,CF,C,E,U)
 local lodge=world:FindFirstChild('Holly Lodge')
 local floor=lodge and lodge:FindFirstChild('Lodge floor')
 if not floor then return end
 local model=I.new('Model');model.Name='Mrs. Claus';model.Parent=lodge
 local base=floor.CFrame*CF.new(-9,.25,5)*CF.Angles(0,-.24,0)
 local red=C.fromRGB(161,28,45)
 local crimson=C.fromRGB(114,19,37)
 local cream=C.fromRGB(251,238,218)
 local gold=C.fromRGB(221,175,81)
 local skin=C.fromRGB(237,179,141)
 local hair=C.fromRGB(221,217,216)
 local dark=C.fromRGB(42,27,32)
 local function piece(name,size,x,y,z,color,shape,rotation,solid)
  local p=I.new('Part')
  p.Name=name;p.Size=size;p.CFrame=base*CF.new(x,y,z)*(rotation or CF.new())
  p.Color=color;p.Shape=shape or E.PartType.Block;p.Material=E.Material.SmoothPlastic
  p.Anchored=true;p.CanCollide=solid==true;p.CanTouch=false;p.CanQuery=solid==true;p.Parent=model
  return p
 end
 local function soft(name,x,y,z,sx,sy,sz,color,rotation)
  return piece(name,V.new(sx,sy,sz),x,y,z,color,E.PartType.Ball,rotation)
 end
 local function round(name,y,height,width,depth,color)
  return piece(name,V.new(height,width,depth),0,y,0,color,E.PartType.Cylinder,CF.Angles(0,0,math.pi/2))
 end
 for layer=0,15 do
  local t=layer/15
  round('Velvet skirt',.5+layer*.135,.14,3.5-1.37*t,2.35-.85*t,t<.09 and cream or crimson)
 end
 model.PrimaryPart=soft('Coat',0,3.18,0,2.6,2.35,1.77,red)
 round('Waist sash',2.57,.23,2.27,1.7,crimson)
 soft('Apron',0,1.72,-.87,1.96,2.22,.7,cream,CF.Angles(.23,0,0))
 soft('Apron bib',0,3.04,-.84,1.12,1.27,.38,cream)
 soft('Fur collar',0,4.04,-.08,2.25,.57,1.66,cream)
 for _,side in {-1,1} do
  soft('Boot',side*.71,.27,-.3,.93,.55,1.66,dark)
  soft('Sleeve',side*1.25,3.35,-.09,.79,1.64,.8,red,CF.Angles(.22,0,side*.36))
  soft('Fur cuff',side*1.46,2.72,-.29,.74,.44,.71,cream)
  soft('Mitten',side*1.46,2.47,-.37,.59,.62,.63,red)
 end
 soft('Silver hair',0,5.13,.19,2.37,2.28,2.12,hair)
 soft('Face',0,4.99,-.24,1.94,1.96,1.69,skin)
 soft('Hair bun',0,5.91,.93,1.27,1.21,1.07,hair)
 for _,side in {-1,1} do
  soft('Silver curl',side*.83,5.44,-.52,.5,1.04,.7,hair,CF.Angles(0,0,side*.53))
  soft('Cheek',side*.6,4.71,-.845,.39,.26,.15,C.fromRGB(224,116,112))
  soft('Eye',side*.39,5.06,-1.023,.17,.2,.08,dark)
  soft('Catchlight',side*.39-.025,5.095,-1.063,.055,.056,.027,cream)
  soft('Brow',side*.39,5.43,-.991,.38,.09,.095,hair,CF.Angles(0,0,side*.14))
  for i=0,11 do
   local angle=i*math.pi/6
   piece('Spectacle frame',V.new(.145,.048,.058),side*.39+.29*math.cos(angle),5.06+.25*math.sin(angle),-1.09,gold,nil,CF.Angles(0,0,angle+math.pi/2))
  end
  soft('Earring',side*.97,4.57,-.38,.17,.21,.16,gold)
 end
 piece('Spectacle bridge',V.new(.22,.05,.05),0,5.07,-1.1,gold)
 soft('Nose',0,4.9,-1.076,.3,.33,.31,skin)
 for i=-3,3 do soft('Smile',i*.088,4.52+i*i*.011,-1.0,.115,.081,.076,crimson) end
 soft('Teeth',0,4.56,-1.04,.25,.058,.047,cream)
 soft('Bonnet',0,5.99,.16,2.45,.87,2.13,red,CF.Angles(-.21,0,.12))
 soft('Bonnet trim',0,5.77,-.12,2.47,.31,2.01,cream,CF.Angles(-.21,0,.12))
 for _,side in {-1,1} do
  soft('Holly leaf',.68+side*.2,5.99,-.98,.39,.15,.1,C.fromRGB(35,94,55),CF.Angles(0,0,side*.55))
 end
 for i=-1,1 do soft('Holly berry',.68+i*.11,5.99+math.abs(i)*.07,-1.04,.13,.13,.13,crimson) end
 local tag=I.new('BillboardGui')
 tag.Name='Mrs. Claus name';tag.Size=U.fromOffset(134,25)
 tag.StudsOffsetWorldSpace=V.new(0,3.65,0);tag.MaxDistance=31;tag.LightInfluence=0;tag.Parent=model.PrimaryPart
 local title=I.new('TextLabel');title.Size=U.fromScale(1,1)
 title.BackgroundTransparency=1;title.Text='Mrs. Claus';title.Font=E.Font.GothamBold
 title.TextScaled=true;title.TextColor3=cream;title.TextStrokeTransparency=.3;title.Parent=tag
 local wood=C.fromRGB(92,48,32)
 piece('Cocoa counter',V.new(6.6,2.7,2),0,1.35,-2.6,wood,nil,nil,true).Material=E.Material.WoodPlanks
 piece('Counter top',V.new(7,.27,2.35),0,2.77,-2.6,C.fromRGB(146,78,49),nil,nil,true).Material=E.Material.Wood
 piece('Counter runner',V.new(2.4,.03,2.38),0,2.92,-2.6,red).Material=E.Material.Fabric
 for _,x in {-2.35,2.35} do
  piece('Serving tray',V.new(1.45,.1,.85),x,2.95,-2.58,gold)
  for _,dx in {-.34,.34} do
   local cylinder=E.PartType.Cylinder
   local upright=CF.Angles(0,0,math.pi/2)
   piece('Cocoa cup',V.new(.54,.51,.51),x+dx,3.25,-2.58,red,cylinder,upright)
   piece('Cocoa surface',V.new(.025,.42,.42),x+dx,3.53,-2.58,wood,cylinder,upright)
   piece('Marshmallow',V.new(.09,.06,.09),x+dx,3.56,-2.58,cream)
  end
 end
end

local function configureElves(world,I,V,CF)
 -- Compact loops keep the trail, gifts and lodge doorway open.
 local loops={
  {{-27,80},{-35,103},{-28,124},{-9,116}},
  {{22,114},{43,118},{47,141},{57,119}},
  {{72,212},{109,210},{113,230},{72,230}},
  {{-47,237},{-37,256},{-17,246},{-30,232}},
  {{-54,160},{-59,185},{-55,211},{-48,185}},
  {{50,167},{57,179},{55,201},{48,190}},
  {{12,240},{25,261},{43,254},{32,229}},
 }
 local frame=world:GetAttribute('SeasonFrame')
 local seventh=world['Christmas elf 5']:Clone()
 seventh.Name='Christmas elf 7';seventh.Parent=world
 for index,loop in loops do
  local elf=world['Christmas elf '..index]
  for leg,point in loop do elf:SetAttribute('ElfRoute'..leg,V.new(point[1],.13,point[2])) end
  elf:SetAttribute('ElfSpeed',3.3+(index%3)*.25)
  elf:SetAttribute('ElfPhase',index*5.7)
  local first=frame*elf:GetAttribute('ElfRoute1')
  local second=frame*elf:GetAttribute('ElfRoute2')
  local torso=CF.lookAt(first,second)*CF.new(0,2.5,0)
  local offset=torso*elf.PrimaryPart.CFrame:Inverse()
  for _,part in elf:GetChildren() do if part:IsA('BasePart') then
   part.CFrame=offset*part.CFrame
   part.CanCollide=false;part.CanQuery=false;part.CanTouch=false
  end end
  local target=I.new('Part');target.Name='Snowball target';target.Size=V.new(2.7,6.7,2)
  target.CFrame=torso*CF.new(0,.85,0);target.Transparency=1;target.Anchored=true
  target.CanCollide=false;target.CanTouch=false;target.CanQuery=true;target.Parent=elf
 end
end

local function enableSnowMining(world,I)
 local mounds=I.new('Folder');mounds.Name='Snow mounds';mounds.Parent=world
 for _,hill in world:GetChildren() do
  if hill:IsA('BasePart') and hill.Name=='Perimeter snow hill' then
   hill.CanCollide=true;hill.CanQuery=true;hill:SetAttribute('SnowMound',true);hill.Parent=mounds
  end
 end
end
function World.Upgrade(map,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum;local U=api.UDim2 or UDim2
 local old=map:FindFirstChild('Christmas valley');if old and old:GetAttribute('ChristmasVersion')==World.Version then return old end
 local version=old and old:GetAttribute('ChristmasVersion')
 if version and version>=10 and version<World.Version then
  if version==10 then enableSnowMining(old,I) end
  if version<12 then addMrsClaus(old,I,V,CF,C,E,U) end
  if version<13 then configureElves(old,I,V,CF) end
  local lodge=old:FindFirstChild('Holly Lodge')
  local sign=lodge and lodge:FindFirstChild('Lodge welcome board')
  if sign then sign:Destroy() end
  local notice=old:FindFirstChild('Advent calendar notice')
  enlargeCalendarNotice(notice and notice:FindFirstChild('Calendar instructions'),E,U,api.Vector2 or Vector2)
  old:SetAttribute('ChristmasVersion',World.Version)
  return old
 end
 if old then old:Destroy() end
 local world=I.new('Model');world.Name='Christmas valley';world.ModelStreamingMode=E.ModelStreamingMode.Persistent;world:SetAttribute('ChristmasVersion',World.Version);world:SetAttribute('EventId','Christmas');world.Parent=map
 local frame=CF.lookAt(V.new(-146,0,95),V.new(-145,0,95))
 world:SetAttribute('SeasonFrame',frame);world:SetAttribute('SeasonHalfWidth',180);world:SetAttribute('SeasonMinX',-95);world:SetAttribute('SeasonMaxX',180);world:SetAttribute('SeasonDepth',380)
 local white=C.fromRGB(236,246,255);local wood=C.fromRGB(101,54,35);local red=C.fromRGB(173,35,47);local green=C.fromRGB(26,92,63);local gold=C.fromRGB(255,207,87)
 local function part(name,size,at,color,material,solid,parent,class)
  local p=I.new(class or 'Part');p.Name=name;p.Size=size;p.CFrame=frame*at;p.Color=color;p.Material=material or E.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false;p.Parent=parent or world;return p
 end
 local function ball(name,size,at,color,parent)
  local p=part(name,V.new(size,size,size),at,color,nil,false,parent);p.Shape=E.PartType.Ball;return p
 end
 local function label(parent,name,text,width,height,offset)
  local gui=I.new('BillboardGui');gui.Name=name;gui.Size=U.fromOffset(width,height);gui.StudsOffsetWorldSpace=V.new(0,offset,0);gui.MaxDistance=110;gui.LightInfluence=0;gui.Parent=parent
  local textLabel=I.new('TextLabel');textLabel.Name='Title';textLabel.Size=U.fromScale(1,1);textLabel.BackgroundTransparency=1;textLabel.Text=text;textLabel.TextScaled=true;textLabel.Font=E.Font.GothamBold;textLabel.TextColor3=gold;textLabel.TextStrokeTransparency=.15;textLabel.Parent=gui;return gui
 end
 part('Winter ground',V.new(351,8,418),CF.new(42.5,-4,209),white,E.Material.Snow,true)
 part('Snowy welcome trail',V.new(18,.08,150),CF.new(0,.06,75),C.fromRGB(201,219,230),E.Material.Snow)
 local plaza=part('Christmas tree plaza',V.new(108,.12,108),CF.new(0,.07,185),C.fromRGB(212,229,237),E.Material.Snow);plaza.Shape=E.PartType.Cylinder;plaza.Size=V.new(.12,108,108);plaza.CFrame=frame*CF.new(0,.07,185)*CF.Angles(0,0,math.pi/2)
 for n=1,35 do local z=12+n*3.6;local x=math.sin(n*2.4)*3.5
  local footprint=part('Footprints in snow',V.new(.8,.03,1.9),CF.new(x,.12,z)*CF.Angles(0,math.sin(n)*.2,0),C.fromRGB(172,194,211));footprint.Shape=E.PartType.Ball
 end
 -- Overlapping tapered tiers form rounded fir silhouettes without external meshes.
 local function fir(x,z,height,radius,parent,decorated)
  local trunk=part('Fir trunk',V.new(radius*.22,height*.8,radius*.22),CF.new(x,height*.4,z),wood,E.Material.Wood,true,parent)
  for tier=0,3 do
   local r=radius*(1-tier*.21);local h=height*.39;local y=height*.15+tier*height*.19
   local slices=decorated and 15 or 7
   for step=0,slices-1 do
    local size=r*(1-step/slices);local thickness=h/slices+.12;local at=CF.new(x,y+(step+.5)*h/slices,z)*CF.Angles(0,0,math.pi/2)
    local bough=part('Fir bough',V.new(thickness,size*2,size*2),at,green,E.Material.Grass,false,parent);bough.Shape=E.PartType.Cylinder
    if step==0 or not decorated and step%3==0 then
     local cap=part('Fir snow cap',V.new(.16,size*1.96,size*1.96),CF.new(x,y+(step+1)*h/slices+.1,z)*CF.Angles(0,0,math.pi/2),white,E.Material.Snow,false,parent);cap.Shape=E.PartType.Cylinder
    end
   end
  end
  if decorated then
   local function surface(y)
    local result=0
    for tier=0,3 do
     local base=height*.15+tier*height*.19;local h=height*.39;local r=radius*(1-tier*.21)
     if y>=base and y<base+h then result=math.max(result,r*(1-math.floor((y-base)/(h/15))/15)) end
    end
    return result+1
   end
   for n=1,84 do
    local y=12+n*.66;local a=n*.8;local r=surface(y)
    local bulb=ball('Christmas tree light',.9,CF.new(x+math.cos(a)*r,y,z+math.sin(a)*r),n%3==0 and red or gold,parent);bulb.Material=E.Material.Neon
    if n%14==0 then local light=I.new('PointLight');light.Color=gold;light.Range=18;light.Brightness=.65;light.Parent=bulb end
   end
   for n=1,36 do local y=12+n*1.6;local a=n*2.4;local r=surface(y)
    local ornament=ball('Tree bauble',2.2,CF.new(x+math.cos(a)*r,y,z+math.sin(a)*r),n%2==0 and red or gold,parent);ornament.Material=E.Material.Metal
   end
   local top=CF.new(x,height*1.12,z)
   for n=0,3 do part('Golden tree star',V.new(1.8,9,1.2),top*CF.Angles(0,0,n*math.pi/4),gold,E.Material.Neon,false,parent) end
  end
  return trunk
 end
 local tree=I.new('Model');tree.Name='Grand Christmas tree';tree.Parent=world
 fir(0,185,70,34,tree,true)
 for n=1,52 do
  local side=n%2==0 and -1 or 1;local x=side>0 and 133+(n%4)*7 or -(68+(n%3)*3);local z=18+math.floor((n-1)/2)*13.3
  fir(x,z,16+n%5*2.5,7+n%3,nil,false)
 end
 for _,z in {345,365} do for x=-45,150,30 do fir(x,z,20+(x%3)*2,9,nil,false) end end
 -- The clear ring gives every day its own reachable gift.
 local presents=I.new('Folder');presents.Name='Advent presents';presents.Parent=world
 for day=1,25 do
  local angle=(day-1)/25*math.pi*2;local radius=day%2==0 and 37 or 43;local x,z=math.sin(angle)*radius,185-math.cos(angle)*radius
  local present=I.new('Model');present.Name=string.format('Present%02d',day);present.Parent=presents
  local at=CF.new(x,1.7,z)*CF.Angles(0,angle,0);local color=day%3==0 and green or day%3==1 and red or C.fromRGB(45,87,151)
  local box=part('Advent present',V.new(4.5,3.2,4.5),at,color,nil,false,present);box:SetAttribute('AdventDay',day);present.PrimaryPart=box
  part('Present lid',V.new(4.8,.4,4.8),at*CF.new(0,1.7,0),color,nil,false,present)
  for _,size in {V.new(.65,3.2,4.55),V.new(4.55,3.2,.65)} do part('Gold ribbon',size,at,gold,E.Material.Fabric,false,present) end
  for _,size in {V.new(.65,.43,4.85),V.new(4.85,.43,.65)} do part('Lid ribbon',size,at*CF.new(0,1.7,0),gold,E.Material.Fabric,false,present) end
  for side=-1,1,2 do local bow=part('Ribbon bow',V.new(1.4,.3,.65),at*CF.new(side*.55,2.05,0)*CF.Angles(0,0,side*.4),gold,E.Material.Fabric,false,present) end
  local number=label(box,'Advent number',tostring(day),60,45,3.5);number.Size=U.fromScale(3.3,2.4);number.MaxDistance=85
  local prompt=I.new('ProximityPrompt');prompt.Name='Open advent present';prompt.Enabled=false;prompt.ActionText='Open present';prompt.ObjectText=day..' December';prompt.MaxActivationDistance=10;prompt.HoldDuration=.4;prompt.RequiresLineOfSight=true;prompt.Parent=box
 end
 for _,z in {30,70,110} do for _,side in {-1,1} do
  part('Winter lantern post',V.new(.6,7,.6),CF.new(side*16,3.5,z),green,E.Material.Metal,true)
  local glass=part('Winter lantern glow',V.new(1.6,2,1.6),CF.new(side*16,7.5,z),gold,E.Material.Neon,false)
  part('Winter lantern snowy cap',V.new(2.5,.3,2.5),CF.new(side*16,8.6,z),white,E.Material.Snow,false)
  local lamp=I.new('PointLight');lamp.Color=gold;lamp.Range=28;lamp.Brightness=1.4;lamp.Parent=glass
 end end
 local function lodge(x,z,name)
  local model=I.new('Model');model.Name=name;model.Parent=world
  local base=CF.new(x,0,z)
  part('Lodge floor',V.new(64,.5,48),base*CF.new(0,.25,0),wood,E.Material.WoodPlanks,true,model)
  part('Lodge back',V.new(64,15,1),base*CF.new(0,7.8,24),wood,E.Material.WoodPlanks,true,model)
  for _,side in {-1,1} do
   part('Lodge side',V.new(1,15,48),base*CF.new(side*31.5,7.8,0),wood,E.Material.WoodPlanks,true,model)
   part('Lodge front',V.new(25,15,1),base*CF.new(side*19.5,7.8,-24),wood,E.Material.WoodPlanks,true,model)
   part('Snowy lodge roof',V.new(68,15,26),base*CF.new(0,22,side*13)*CF.Angles(0,side==1 and 0 or math.pi,0),white,E.Material.Snow,true,model,'WedgePart')
   for _,dx in {-1,1} do
    local window=part('Warm lodge window',V.new(8,7,.25),base*CF.new(side*19.5,9,-24.65),C.fromRGB(255,198,105),E.Material.Neon,false,model)
    if dx==1 then part('Window crossbar',V.new(8,.35,.35),base*CF.new(side*19.5,9,-24.85),gold,nil,false,model) else part('Window mullion',V.new(.35,7,.35),base*CF.new(side*19.5,9,-24.85),gold,nil,false,model) end
   end
  end
  part('Door lintel',V.new(14,3,1),base*CF.new(0,14.5,-24),wood,E.Material.WoodPlanks,true,model)
  part('Red lodge runner',V.new(10,.05,32),base*CF.new(0,.53,-6),red,E.Material.Fabric,false,model)
  for n=-5,5 do local bulb=ball('Lodge fairy light',.6,base*CF.new(n*5.5,15.6,-25),n%2==0 and red or gold,model);bulb.Material=E.Material.Neon end
  local lamp=part('Lodge ceiling lamp',V.new(2,1,2),base*CF.new(0,13,0),gold,E.Material.Neon,false,model)
  local light=I.new('PointLight');light.Color=gold;light.Range=45;light.Brightness=1.5;light.Parent=lamp
  local stone=C.fromRGB(112,77,71)
  part('Lodge chimney',V.new(6,28,6),base*CF.new(0,23,20),stone,E.Material.Brick,true,model)
  part('Fireplace dark recess',V.new(10,7,.4),base*CF.new(0,4,23.2),C.fromRGB(26,20,24),nil,false,model)
  part('Fireplace hearth',V.new(14,.7,8),base*CF.new(0,.85,20),stone,E.Material.Slate,true,model)
  for _,side in {-1,1} do part('Fireplace stone pillar',V.new(2,7,5),base*CF.new(side*6,4,21),stone,E.Material.Brick,true,model) end
  part('Fireplace mantel',V.new(15,1.2,6),base*CF.new(0,8,21),wood,E.Material.Wood,true,model)
  for _,side in {-1,1} do part('Hearth log',V.new(7,.8,1),base*CF.new(0,1.65,20)*CF.Angles(0,side*.35,0),wood,E.Material.Wood,false,model) end
  local ember=part('Hearth embers',V.new(5,.2,2.5),base*CF.new(0,1.4,20),C.fromRGB(255,111,35),E.Material.Neon,false,model)
  local fire=I.new('Fire');fire.Color=C.fromRGB(255,173,66);fire.SecondaryColor=C.fromRGB(255,73,25);fire.Size=5;fire.Heat=4;fire.Parent=ember
  local glow=I.new('PointLight');glow.Color=C.fromRGB(255,161,73);glow.Range=30;glow.Brightness=2;glow.Shadows=true;glow.Parent=ember
  for _,side in {-1,1} do
   part('Lodge bench seat',V.new(4,1,14),base*CF.new(side*24,2,0),green,E.Material.WoodPlanks,true,model)
   part('Lodge bench back',V.new(.6,3,14),base*CF.new(side*26,3.5,0),green,E.Material.WoodPlanks,true,model)
   for _,dz in {-4.5,0,4.5} do
    local seat=part('Lodge resting seat',V.new(3,.2,3.5),base*CF.new(side*24,2.6,dz)*CF.Angles(0,side*math.pi/2,0),green,nil,true,model,'Seat')
    seat.Transparency=1;seat.CanTouch=true;seat.Disabled=false;seat:SetAttribute('EnergyRestBench',true);seat:SetAttribute('EnergyRecoveryMultiplier',5);seat:SetAttribute('BenchShopAccess',false)
   end
   for _,dz in {-5,5} do part('Bench leg',V.new(1,2,1),base*CF.new(side*24,1,dz),wood,E.Material.Wood,true,model) end
  end
 end
 lodge(91,265,'Holly Lodge')
 addMrsClaus(world,I,V,CF,C,E,U)
 local function elf(x,z,n)
  local model=I.new('Model');model.Name='Christmas elf '..n;model:SetAttribute('ChristmasElf',true);model.Parent=world
  local at=CF.new(x,0,z)*CF.Angles(0,x>0 and .5 or -.5,0)
  local torso=part('Elf coat',V.new(1.8,2.1,1.1),at*CF.new(0,2.5,0),n%2==0 and red or green,E.Material.Fabric,false,model);model.PrimaryPart=torso
  ball('Elf head',1.9,at*CF.new(0,4.35,0),C.fromRGB(243,197,157),model)
  ball('Elf nose',.3,at*CF.new(0,4.3,-.96),C.fromRGB(240,167,138),model)
  for step=-2,2 do ball('Elf smile',.09,at*CF.new(step*.1,3.98+step*step*.035,-.88),C.fromRGB(108,46,39),model) end
  for _,side in {-1,1} do
   part('Elf sleeve',V.new(.55,1.8,.65),at*CF.new(side*1.1,2.7,0)*CF.Angles(0,0,side*.2),green,E.Material.Fabric,false,model)
   ball('Elf mitten',.58,at*CF.new(side*1.28,1.85,0),red,model)
   part('Elf boot',V.new(.7,.65,1.3),at*CF.new(side*.48,.4,-.24),red,E.Material.Fabric,false,model)
   part('Elf striped stocking',V.new(.5,1.25,.6),at*CF.new(side*.48,1.25,0),white,E.Material.Fabric,false,model)
   ball('Pointed elf ear',.45,at*CF.new(side*.8,4.3,0),C.fromRGB(243,197,157),model)
   ball('Elf eye white',.31,at*CF.new(side*.33,4.55,-.83),white,model)
   ball('Elf eye',.18,at*CF.new(side*.33,4.55,-.98),C.fromRGB(30,35,40),model)
   ball('Elf eye glint',.06,at*CF.new(side*.33-.035,4.6,-1.06),white,model)
   ball('Elf rosy cheek',.28,at*CF.new(side*.6,4.2,-.71),C.fromRGB(232,130,123),model)
   part('Elf eyebrow',V.new(.32,.09,.12),at*CF.new(side*.33,4.86,-.85)*CF.Angles(0,0,side*.12),wood,nil,false,model)
   for stripe=0,2 do part('Stocking stripe',V.new(.52,.14,.62),at*CF.new(side*.48,.85+stripe*.3,0),red,E.Material.Fabric,false,model) end
  end
  part('Elf belt',V.new(1.9,.25,1.2),at*CF.new(0,2.1,0),gold,nil,false,model)
  -- Closely spaced circular slices give a round cone from every viewing angle.
  local hatColor=n%2==0 and red or green
  for slice=0,23 do
   local t=slice/24;local diameter=2.1*(1-t)
   local cone=part('Conical elf hat',V.new(2.1/24+.015,diameter,diameter),at*CF.new(0,5.25+(slice+.5)*2.1/24,0)*CF.Angles(0,0,math.pi/2),hatColor,E.Material.Fabric,false,model)
   cone.Shape=E.PartType.Cylinder
  end
  ball('Elf hat bell',.35,at*CF.new(0,7.38,0),gold,model)
  local brim=part('Elf hat brim',V.new(.25,2.2,2.2),at*CF.new(0,5.23,0)*CF.Angles(0,0,math.pi/2),white,E.Material.Fabric,false,model);brim.Shape=E.PartType.Cylinder
  local faceLight=I.new('PointLight');faceLight.Color=C.fromRGB(255,224,192);faceLight.Range=8;faceLight.Brightness=.35;faceLight.Parent=model.PrimaryPart
 end
 -- Full-size side/rear drifts have a snow-floor apron beneath them.
 -- Positive local X is the player's left when entering along local +Z.
 -- No front hills: that side meets the village square.
 local function mound(x,z,size)
  local hill=part('Perimeter snow hill',size,CF.new(x,5,z),white,E.Material.Snow,true)
  hill.Shape=E.PartType.Ball
 end
 for _,x in {-107,192} do
  for z=24,354,30 do
   mound(x,z,V.new(52,36+(z%4)*3,48))
  end
 end
 for x=-107,193,30 do
  mound(x,392,V.new(48,38,52))
 end
 for n,point in {{-18,119},{18,119},{80,232},{-38,245},{-53,187},{53,187}} do elf(point[1],point[2],n) end
 configureElves(world,I,V,CF)
 local path=map:FindFirstChild('Seasonal event path');assert(path,'Missing seasonal entrance')
 local prior=path:FindFirstChild('Christmas gate');if prior then prior:Destroy() end
 local gate=I.new('Model');gate.Name='Christmas gate';gate:SetAttribute('EventId','Christmas');gate.Parent=path
 for _,side in {-1,1} do
  part('Candy cane gate post',V.new(2.5,18,2.5),CF.new(side*11,9,0),white,nil,true,gate)
  for n=0,7 do part('Candy cane stripe',V.new(2.6,1,2.6),CF.new(side*11,n*2.2+.5,0)*CF.Angles(0,.1,0),red,nil,false,gate) end
  part('Gate snow cap',V.new(4,.6,4),CF.new(side*11,18.2,0),white,E.Material.Snow,false,gate)
 end
 part('Christmas arch beam',V.new(27,2.5,3),CF.new(0,18,0),green,E.Material.Wood,false,gate)
 for n=-5,5 do local light=ball('Arch fairy light',.7,CF.new(n*2.2,17,-1.8),n%2==0 and red or gold,gate);light.Material=E.Material.Neon end
 local anchor=part('Christmas title anchor',V.one,CF.new(0,45,0),white,nil,false,gate);anchor.Transparency=1
 local board=label(anchor,'EventTitle','CHRISTMAS EVENT',650,110,0);board.MaxDistance=400;board:SetAttribute('WorldTitleWidth',132);board:SetAttribute('WorldTitleHeight',22.275)
 local notice=part('Advent calendar notice',V.new(18,6,1),CF.new(30,4,100)*CF.Angles(0,-.3,0),green,E.Material.Wood,false)
 local surface=I.new('SurfaceGui');surface.Name='Calendar instructions';surface.Face=E.NormalId.Front;surface.CanvasSize=(api.Vector2 or Vector2).new(720,240);surface.LightInfluence=0;surface.Parent=notice
 local instructions=I.new('TextLabel');instructions.BackgroundTransparency=1;instructions.Font=E.Font.GothamBold;instructions.TextColor3=gold;instructions.Parent=surface
 enlargeCalendarNotice(surface,E,U,api.Vector2 or Vector2)
 enableSnowMining(world,I)
 return world
end
return World
