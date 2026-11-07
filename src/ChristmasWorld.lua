-- Repeat-safe seasonal scenery; the shared entrance is reused in different months.
local World={Version=5}
function World.Upgrade(map,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum;local U=api.UDim2 or UDim2
 local old=map:FindFirstChild('Christmas valley');if old and old:GetAttribute('ChristmasVersion')==World.Version then return old end
 if old then old:Destroy() end
 local world=I.new('Model');world.Name='Christmas valley';world.ModelStreamingMode=E.ModelStreamingMode.Persistent;world:SetAttribute('ChristmasVersion',World.Version);world:SetAttribute('EventId','Christmas');world.Parent=map
 local frame=CF.lookAt(V.new(-146,0,95),V.new(-145,0,95))
 world:SetAttribute('SeasonFrame',frame);world:SetAttribute('SeasonHalfWidth',180);world:SetAttribute('SeasonDepth',380)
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
 part('Winter ground',V.new(360,8,380),CF.new(0,-4,190),white,E.Material.Snow,true)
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
  local side=n%2==0 and -1 or 1;local x=side*(133+(n%4)*11);local z=18+math.floor((n-1)/2)*13.3
  fir(x,z,16+n%5*2.5,7+n%3,nil,false)
 end
 for _,z in {345,365} do for x=-120,120,30 do fir(x,z,20+(x%3)*2,9,nil,false) end end
 -- The clear ring gives every day its own reachable gift.
 local presents=I.new('Folder');presents.Name='Advent presents';presents.Parent=world
 for day=1,25 do
  local angle=(day-1)/25*math.pi*2;local radius=day%2==0 and 37 or 43;local x,z=math.sin(angle)*radius,185-math.cos(angle)*radius
  local present=I.new('Model');present.Name=string.format('Present%02d',day);present.Parent=presents
  local at=CF.new(x,1.7,z)*CF.Angles(0,angle,0);local color=day%3==0 and green or day%3==1 and red or C.fromRGB(45,87,151)
  local box=part('Advent present',V.new(4.5,3.2,4.5),at,color,nil,false,present);box:SetAttribute('AdventDay',day);present.PrimaryPart=box
  part('Present lid',V.new(4.8,.4,4.8),at*CF.new(0,1.7,0),color,nil,false,present)
  for _,size in {V.new(.65,3.65,4.85),V.new(4.85,3.65,.65)} do part('Gold ribbon',size,at*CF.new(0,.1,0),gold,E.Material.Fabric,false,present) end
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
  local sign=part('Lodge welcome board',V.new(15,2,.4),base*CF.new(0,12,-24.7),green,nil,false,model);label(sign,'Lodge name',name,170,25,2)
  for n=-5,5 do local bulb=ball('Lodge fairy light',.6,base*CF.new(n*5.5,15.6,-25),n%2==0 and red or gold,model);bulb.Material=E.Material.Neon end
  local lamp=part('Lodge ceiling lamp',V.new(2,1,2),base*CF.new(0,13,0),gold,E.Material.Neon,false,model)
  local light=I.new('PointLight');light.Color=gold;light.Range=45;light.Brightness=1.5;light.Parent=lamp
  part('Lodge chimney',V.new(6,20,6),base*CF.new(18,25,10),C.fromRGB(112,77,71),E.Material.Brick,true,model)
  for _,side in {-1,1} do
   part('Lodge bench seat',V.new(4,1,14),base*CF.new(side*24,2,0),green,E.Material.WoodPlanks,true,model)
   for _,dz in {-5,5} do part('Bench leg',V.new(1,2,1),base*CF.new(side*24,1,dz),wood,E.Material.Wood,true,model) end
  end
 end
 lodge(-91,265,'Holly Lodge');lodge(91,265,'Starfall Lodge')
 local function elf(x,z,n)
  local model=I.new('Model');model.Name='Christmas elf '..n;model:SetAttribute('ChristmasElf',true);model.Parent=world
  local at=CF.new(x,0,z)*CF.Angles(0,(n-2)*.55,0)
  local torso=part('Elf coat',V.new(1.8,2.1,1.1),at*CF.new(0,2.5,0),n%2==0 and red or green,E.Material.Fabric,false,model);model.PrimaryPart=torso
  ball('Elf head',1.5,at*CF.new(0,4.25,0),C.fromRGB(243,197,157),model)
  for _,side in {-1,1} do
   part('Elf sleeve',V.new(.55,1.8,.65),at*CF.new(side*1.1,2.7,0)*CF.Angles(0,0,side*.2),green,E.Material.Fabric,false,model)
   ball('Elf mitten',.58,at*CF.new(side*1.28,1.85,0),red,model)
   part('Elf boot',V.new(.7,.65,1.3),at*CF.new(side*.48,.4,-.24),red,E.Material.Fabric,false,model)
   part('Elf striped stocking',V.new(.5,1.25,.6),at*CF.new(side*.48,1.25,0),white,E.Material.Fabric,false,model)
   ball('Pointed elf ear',.45,at*CF.new(side*.8,4.3,0),C.fromRGB(243,197,157),model)
   ball('Elf eye',.12,at*CF.new(side*.27,4.4,-.69),C.fromRGB(30,35,40),model)
  end
  part('Elf belt',V.new(1.9,.25,1.2),at*CF.new(0,2.1,0),gold,nil,false,model)
  part('Pointed elf hat',V.new(1.9,2,1.6),at*CF.new(0,5.2,0)*CF.Angles(0,math.pi,0),green,E.Material.Fabric,false,model,'WedgePart');ball('Elf hat bell',.45,at*CF.new(0,6.2,.7),gold,model)
 end
 for n,point in {{-18,119},{18,119},{-80,232},{80,232},{-53,187},{53,187}} do elf(point[1],point[2],n) end
 -- Keep the complete perimeter contained, leaving the shared entrance clear.
 for _,edge in {{-180,190,2,380},{180,190,2,380},{0,380,360,2},{-98,0,164,2},{98,0,164,2}} do
  local wall=part('Winter boundary',V.new(edge[3],100,edge[4]),CF.new(edge[1],45,edge[2]),white,nil,true);wall.Transparency=1;wall.CanQuery=false
 end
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
 local notice=part('Advent calendar notice',V.new(18,6,1),CF.new(18,4,112)*CF.Angles(0,-.18,0),green,E.Material.Wood,false)
 local surface=I.new('SurfaceGui');surface.Name='Calendar instructions';surface.Face=E.NormalId.Front;surface.CanvasSize=(api.Vector2 or Vector2).new(720,240);surface.LightInfluence=0;surface.Parent=notice
 local instructions=I.new('TextLabel');instructions.Size=U.fromScale(.92,.9);instructions.Position=U.fromScale(.04,.05);instructions.BackgroundTransparency=1;instructions.Font=E.Font.GothamBold;instructions.TextColor3=gold;instructions.TextScaled=true;instructions.Text='1–25 DECEMBER\nOpen today\'s numbered present.\nMissed days stay closed. Dates use UTC.';instructions.Parent=surface
 return world
end
return World
