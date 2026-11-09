-- Walk-in sanctuary beside the machinery workshop. Rear sanctum stays sealed.
local Temple={}
local dedicationText="TEMPLE"

function Temple.RefreshBrand(map)
 local temple=map:FindFirstChild("Temple") or map:FindFirstChild("MiningTemple")
 if not temple then return end
 temple.Name="Temple"
 local sign=temple:FindFirstChild("Temple dedication")
 if not sign then return end
 sign:SetAttribute("FrontText",dedicationText)
 sign:SetAttribute("BackText",dedicationText)
 for _,surface in sign:GetChildren() do
  local caption=surface:IsA("SurfaceGui") and surface:FindFirstChild("Caption")
  if caption and caption:IsA("TextLabel") then caption.Text=dedicationText end
 end
end

-- Also used to upgrade the existing editable sanctuary without rebuilding its altar or doors.
function Temple.Upgrade(map,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum
 local sanctuary=assert(map:FindFirstChild("Temple"))
 for _,p in sanctuary:GetChildren() do
  if p.Name=="Sanctuary roof" or p.Name=="Temple roof crossbeam" or p.Name=="Rear chamber roof" then p:Destroy() end
 end
 local old=map:FindFirstChild("TempleArchitecture");if old then old:Destroy() end
 local folder=I.new("Folder");folder.Name="TempleArchitecture";folder.Parent=map
 local frame=CF.new(0,4,165)
 local stone=C.fromRGB(207,199,170);local dark=C.fromRGB(55,74,80)
 local gold=C.fromRGB(202,164,80);local jade=C.fromRGB(61,123,113)
 local function p(name,size,pos,color,material,class,solid)
  local part=I.new(class or "Part");part.Name=name;part.Size=size;part.CFrame=frame*CF.new(pos)
  part.Color=color;part.Material=material or E.Material.Marble;part.Anchored=true
  part.CanCollide=solid==true;part.CanTouch=false;part.CanQuery=solid==true
  part.TopSurface=E.SurfaceType.Smooth;part.BottomSurface=E.SurfaceType.Smooth;part.Parent=folder;return part
 end
 local function beam(name,a,b,width,color,material)
  local part=p(name,V.new(width,width,(b-a).Magnitude),(a+b)/2,color,material)
  part.CFrame=frame*CF.lookAt((a+b)/2,b);return part
 end
 -- A complete pitched roof encloses the sanctuary AND its rear chamber.
 -- A framed glass lantern sits flush in the middle, rather than leaving a hole.
 local slope=.30;local peak=34.2
 local function roof(name,x,width,z,length,glass)
  local part=p(name,V.new(width,1.1,length),V.new(x,peak-math.abs(x)*math.tan(slope),z),glass and C.fromRGB(123,187,180) or dark,glass and E.Material.Glass or E.Material.Slate,nil,true)
  part.CFrame*=CF.Angles(0,0,-math.sign(x)*slope)
  if glass then part.Transparency=.28;part.Reflectance=.08 end
 end
 for _,side in {-1,1} do
  roof("Temple pitched slate roof",side*11.5,24.3,-15,18,false)
  roof("Temple pitched slate roof",side*11.5,24.3,23,22,false)
  roof("Temple skylight roof wing",side*15,16.9,3,18,false)
  roof("Temple glazed skylight",side*3.5,7.45,3,18,true)
  p("Temple eaves cornice",V.new(1.7,1,59),V.new(side*22.4,26.7,5),stone)
  p("Temple gilded eaves edge",V.new(.25,.25,59),V.new(side*23.1,27.25,5),gold,E.Material.Metal)
  p("Closed temple clerestory wall",V.new(1.5,5.3,54),V.new(side*21,24.55,5),stone,nil,nil,true)
  for z=-18,30,8 do
   p("Temple clerestory inset",V.new(.12,2.1,4.5),V.new(side*21.8,24.5,z),jade,E.Material.Slate)
   p("Temple clerestory pilaster",V.new(.65,5.2,.65),V.new(side*21.85,24.55,z+3),stone)
  end
  for _,z in {-21,-10,2,14,30} do
   p("Temple exterior stone pilaster",V.new(.85,22,1.3),V.new(side*21.9,11.5,z),stone)
   for _,y in {1.2,21.8} do p("Temple pilaster capital",V.new(1.3,.6,2),V.new(side*22,y,z),gold,E.Material.Metal) end
  end
  for _,z in {-15,-4,8,23} do
   p("Temple window stone surround",V.new(.4,9,5.3),V.new(side*21.85,12,z),dark,E.Material.Slate)
   local pane=p("Temple jade window",V.new(.18,7.7,4.1),V.new(side*22.12,12,z),jade,E.Material.Glass)
   pane.Reflectance=.12
   p("Temple window gold mullion",V.new(.22,8,.18),V.new(side*22.25,12,z),gold,E.Material.Metal)
   p("Temple window gold crossbar",V.new(.22,.18,4.3),V.new(side*22.25,12,z),gold,E.Material.Metal)
   for _,y in {7.5,16.5} do p("Temple window carved sill",V.new(.8,.4,5.8),V.new(side*22.05,y,z),stone) end
  end
  for _,x in {7.1,23.1} do
   local y=peak-x*math.tan(slope)+.65
   beam("Temple roof standing seam",V.new(side*x,y,-24.1),V.new(side*x,y,34.1),.22,gold,E.Material.Metal)
  end
  for _,z in {-6,0,6,12} do
   beam("Skylight glazing bar",V.new(0,peak+.65,z),V.new(side*7.1,peak-7.1*math.tan(slope)+.65,z),.22,gold,E.Material.Metal)
  end
 end
 p("Temple ridge cap",V.new(.8,.65,59),V.new(0,peak+.55,5),gold,E.Material.Metal)
 for _,z in {-22.8,32.7} do
  for _,side in {-1,1} do
   local g=p("Closed temple pediment",V.new(.8,7.2,22),V.new(side*11,30.1,z),stone,E.Material.Marble,"WedgePart",true)
   g.CFrame*=CF.Angles(0,-side*math.pi/2,0)
   local face=z<0 and z-.5 or z+.5
   beam("Temple pediment border",V.new(side*23,26.7,face),V.new(0,34,face),.48,gold,E.Material.Metal)
   beam("Temple pediment inset",V.new(side*17,27.5,face),V.new(0,32.9,face),.18,jade,E.Material.Slate)
  end
  p("Temple pediment plinth",V.new(45,1,.95),V.new(0,26.5,z),stone)
  local face=z<0 and z-.6 or z+.6
  local jewel=p("Temple pediment gemstone",V.new(2.2,2.2,.4),V.new(0,29.7,face),jade,E.Material.Glass)
  jewel.CFrame*=CF.Angles(0,0,math.pi/4)
 end
 p("Rear temple roof closure",V.new(43,3.6,1),V.new(0,24.8,32),stone,nil,nil,true)
 -- Lift the familiar crossed-pick crown onto the new roof, preserving its original frame.
 for _,part in sanctuary:GetChildren() do
  if part.Name=="Temple crown base" or part.Name=="Temple crown step" or part.Name=="Facade crossed pick" or part.Name=="Facade pick blade" then
   local original=part:GetAttribute("TempleOriginalCFrame") or part.CFrame
   part:SetAttribute("TempleOriginalCFrame",original);part.CFrame=original+V.new(0,6.5,0)
  end
 end
 -- Layered entrance surrounds keep the broad walk-in doorway clear.
 for _,side in {-1,1} do
  p("Temple doorway carved jamb",V.new(.65,21,.6),V.new(side*9.1,10.8,-23.2),gold,E.Material.Metal)
  for _,y in {3,7,11,15,19} do
   p("Temple facade stone course",V.new(10,.14,.18),V.new(side*15,y,-23.12),C.fromRGB(176,169,144))
  end
  local disc=p("Temple entrance jade seal",V.new(3.5,3.5,.5),V.new(side*15,14,-25),jade,E.Material.Slate)
  disc.CFrame*=CF.Angles(0,0,math.pi/4)
  p("Temple seal gold centre",V.new(.65,2.4,.6),V.new(side*15,14,-25.3),gold,E.Material.Metal)
  -- Crystal braziers flank the steps, outside the clear twenty-two-stud approach.
  p("Temple brazier plinth",V.new(2.8,1,2.8),V.new(side*14,1,-28),dark,E.Material.Slate)
  p("Temple brazier pedestal",V.new(1.4,3.3,1.4),V.new(side*14,3,-28),stone)
  p("Temple brazier bowl",V.new(3,.5,3),V.new(side*14,4.8,-28),gold,E.Material.Metal)
  local crystal=p("Temple guardian crystal",V.new(1.1,2.6,1.1),V.new(side*14,6.4,-28),C.fromRGB(126,226,197),E.Material.Neon)
  crystal.CFrame*=CF.Angles(0,0,side*.2)
 end
 p("Temple doorway upper moulding",V.new(19,.5,.7),V.new(0,21.2,-23.2),gold,E.Material.Metal)
 -- Inlaid aisle borders guide visitors toward the priest without adding floor height.
 for _,side in {-1,1} do p("Temple aisle gold inlay",V.new(.14,.025,32),V.new(side*5.2,.465,-4),gold,E.Material.Metal) end
 -- Sanctuary decoration stays above or beside the clear aisle and priest approach.
 local ivory=C.fromRGB(230,220,186);local glow=C.fromRGB(129,219,191)
 for _,side in {-1,1} do
  p("Sanctuary stone dado",V.new(.22,2.8,41),V.new(side*20.12,1.85,-.5),dark,E.Material.Slate)
  for _,y in {3.4,21.6,25.7} do p("Sanctuary gold wall band",V.new(.2,.16,41),V.new(side*19.98,y,-.5),gold,E.Material.Metal) end
  for _,z in {-12,0,12} do
   p("Sanctuary recessed jade panel",V.new(.18,11,6.2),V.new(side*20.08,11,z),jade,E.Material.Slate)
   for _,dz in {-3.2,3.2} do p("Sanctuary panel border",V.new(.24,11.4,.16),V.new(side*19.92,11,z+dz),gold,E.Material.Metal) end
   for _,y in {5.3,16.7} do p("Sanctuary panel cornice",V.new(.5,.3,6.8),V.new(side*19.88,y,z),ivory) end
   -- Cut-stone diamonds and crossed picks read as reliefs rather than flat blank walls.
   local seal=p("Sanctuary carved diamond",V.new(.24,2.7,2.7),V.new(side*19.85,12,z),ivory)
   seal.CFrame*=CF.Angles(math.pi/4,0,0)
   for _,direction in {-1,1} do
    beam("Sanctuary relief pick shaft",V.new(side*19.64,8.3,z-direction*1.1),V.new(side*19.64,11,z+direction*1.1),.18,gold,E.Material.Metal)
    beam("Sanctuary relief pick blade",V.new(side*19.64,10.3,z+direction*.1),V.new(side*19.64,11.6,z+direction*1.7),.3,gold,E.Material.Metal)
   end
  end
  for _,z in {-17,17} do
   beam("Sanctuary vaulted ceiling rib",V.new(side*19.8,27.1,z),V.new(0,33.5,z),.42,ivory)
   beam("Sanctuary gilded rib edge",V.new(side*19.8,26.8,z),V.new(0,33.2,z),.12,gold,E.Material.Metal)
  end
  -- Small offering alcoves remain outside the central walkway.
  for _,z in {-11,1} do
   p("Sanctuary offering pedestal",V.new(2.1,2.5,2.1),V.new(side*16,1.7,z),dark,E.Material.Slate)
   p("Sanctuary offering bowl",V.new(2.5,.25,2.5),V.new(side*16,3.1,z),gold,E.Material.Metal)
   local gem=p("Sanctuary offering crystal",V.new(.65,1.5,.65),V.new(side*16,4,z),glow,E.Material.Glass)
   gem.CFrame*=CF.Angles(0,.4,side*.2)
  end
 end
 -- An octagonal halo frames the miner deity without hiding the sealed rear door.
 for i=0,7 do
  local a=i*math.pi/4;local b=(i+1)*math.pi/4
  beam("Deity gilded halo",V.new(math.sin(a)*6,15+math.cos(a)*6,20.05),V.new(math.sin(b)*6,15+math.cos(b)*6,20.05),.3,gold,E.Material.Metal)
  local ray=p("Halo jade gemstone",V.new(.6,.9,.25),V.new(math.sin(a)*6,15+math.cos(a)*6,19.8),jade,E.Material.Glass)
  ray.CFrame*=CF.Angles(0,0,-a)
 end
 p("Deity shoulder mantle",V.new(7.2,1.4,3),V.new(0,10.1,13.1),dark,E.Material.Slate)
 p("Deity crown band",V.new(3.2,.45,3.2),V.new(0,13.3,13),gold,E.Material.Metal)
 for _,x in {-1,0,1} do
  p("Deity crown stone",V.new(.5,.8,.5),V.new(x,13.9,11.8),jade,E.Material.Slate)
  p("Deity carved beard",V.new(.65,1.5-math.abs(x)*.3,.45),V.new(x*.7,10.5,11.35),ivory)
 end
 for _,x in {-.65,.65} do p("Deity jade eye",V.new(.25,.17,.12),V.new(x,12.2,11.42),jade,E.Material.Glass) end
 -- Brass-edged altar, offering tablets and a floor mosaic add a focal point.
 for _,x in {-3.35,3.35} do p("Altar carved corner",V.new(.35,3,.35),V.new(x,2.8,5.45),gold,E.Material.Metal) end
 for _,x in {-2.4,2.4} do
  p("Altar offering tablet",V.new(1.2,.14,1.6),V.new(x,4.8,7),dark,E.Material.Slate)
  p("Altar tablet gold inlay",V.new(.12,.04,1.2),V.new(x,4.89,7),gold,E.Material.Metal)
 end
 for _,z in {-16,-10,-4,2} do
  local tile=p("Aisle jade diamond",V.new(1.7,.025,1.7),V.new(0,.472,z),jade,E.Material.Slate)
  tile.CFrame*=CF.Angles(0,math.pi/4,0)
 end
 for i=0,11 do
  local a=i*math.pi/6;local b=(i+1)*math.pi/6
  local v=V.new(math.sin(a)*8,.474,8+math.cos(a)*8);local w=V.new(math.sin(b)*8,.474,8+math.cos(b)*8)
  local tile=p("Altar mosaic gold ring",V.new(.16,.022,(w-v).Magnitude),(v+w)/2,gold,E.Material.Metal)
  tile.CFrame=frame*CF.lookAt((v+w)/2,w)
 end
 -- One warm, shadow-free light balances the existing green altar glow.
 local hub=V.new(0,21,-12)
 beam("Sanctuary chandelier chain",V.new(0,33.65,-12),hub,.15,gold,E.Material.Metal)
 for i=0,7 do
  local a=i*math.pi/4;local b=(i+1)*math.pi/4
  local v=hub+V.new(math.sin(a)*3,0,math.cos(a)*3);local w=hub+V.new(math.sin(b)*3,0,math.cos(b)*3)
  beam("Sanctuary chandelier ring",v,w,.22,gold,E.Material.Metal)
  if i%2==0 then
   beam("Chandelier spoke",hub,v,.15,gold,E.Material.Metal)
   beam("Chandelier crystal chain",v,v-V.new(0,1.3,0),.08,gold,E.Material.Metal)
   local crystal=p("Chandelier crystal",V.new(.55,1.2,.55),v-V.new(0,1.8,0),glow,E.Material.Glass)
   crystal.CFrame*=CF.Angles(0,math.pi/4,0)
  end
 end
 local lantern=p("Sanctuary warm lantern",V.new(.7,1,.7),hub,C.fromRGB(255,221,155),E.Material.Neon)
 local light=I.new("PointLight");light.Color=C.fromRGB(255,223,173);light.Range=29;light.Brightness=.7;light.Shadows=false;light.Parent=lantern
 return folder
end
function Temple.Build(map,api)
 local folder=Instance.new("Model");folder.Name="Temple";folder.Parent=map
 local frame=CFrame.new(0,4,165)
 local stone=Color3.fromRGB(207,199,170);local dark=Color3.fromRGB(64,78,87);local gold=Color3.fromRGB(218,174,74);local jade=Color3.fromRGB(74,142,130)
 local function piece(name,size,offset,color,material)
  local p=api.Part(name,size,frame:PointToWorldSpace(offset),color,material or Enum.Material.Marble,folder);p.CFrame=frame*CFrame.new(offset);return p
 end
 piece("Temple foundation",Vector3.new(46,4.4,58),Vector3.new(0,-1.8,3.5),dark,Enum.Material.Slate)
 -- Six shallow, solid treads meet the raised sanctuary floor without jumping.
 for i=1,6 do
  local height=.2+i*.7
  local step=api.Part("Temple entrance step "..i,Vector3.new(22,height,2),Vector3.new(0,height/2,127+i*2),stone,Enum.Material.Marble,folder)
  api.Part("Temple step nosing",Vector3.new(22,.08,.18),step.Position+Vector3.new(0,height/2-.04,-.9),gold,Enum.Material.Metal,folder)
 end
 piece("Temple marble aisle",Vector3.new(11,.05,38),Vector3.new(0,.425,-3),stone)
 for _,x in {-21,21} do
  piece("Sanctuary side wall",Vector3.new(1.5,22,44),Vector3.new(x,11,0),stone)
  for _,z in {-18,-6,6,18} do
   local column=piece("Fluted temple column",Vector3.new(23,2.6,2.6),Vector3.new(x- math.sign(x)*2,11.5,z),stone);column.Shape=Enum.PartType.Cylinder;column.CFrame*=CFrame.Angles(0,0,math.pi/2)
   for _,y in {1,22} do piece("Gilded column capital",Vector3.new(4,1,4),Vector3.new(x-math.sign(x)*2,y,z),gold,Enum.Material.Metal) end
  end
  piece("Front temple facade",Vector3.new(12,24,2),Vector3.new(math.sign(x)*15,12,-22),stone)
 end
 piece("Entrance lintel",Vector3.new(44,5,3),Vector3.new(0,24,-22),dark,Enum.Material.Slate)
 -- Solid roof wings leave a broad skylight over the altar and central aisle.
 for _,x in {-14,14} do piece("Sanctuary roof",Vector3.new(16,1.4,46),Vector3.new(x,27,0),dark,Enum.Material.Slate) end
 for _,z in {-22,21} do piece("Temple roof crossbeam",Vector3.new(44,1.4,4),Vector3.new(0,27,z),gold,Enum.Material.Metal) end
 -- Crown and ceremonial facade distinguish the temple from the trading shops.
 for _,x in {-15,15} do
  local column=piece("Entrance marble column",Vector3.new(23,2.4,2.4),Vector3.new(x,11.7,-23.5),stone);column.Shape=Enum.PartType.Cylinder;column.CFrame*=CFrame.Angles(0,0,math.pi/2)
  for _,y in {1,22.5} do piece("Entrance gold capital",Vector3.new(3.8,.8,3.8),Vector3.new(x,y,-23.5),gold,Enum.Material.Metal) end
 end
 piece("Temple crown base",Vector3.new(15,2,8),Vector3.new(0,29,-19),dark,Enum.Material.Slate)
 piece("Temple crown step",Vector3.new(11,1.5,6),Vector3.new(0,30.7,-19),gold,Enum.Material.Metal)
 for _,side in {-1,1} do
  local shaft=piece("Facade crossed pick",Vector3.new(.45,7,.5),Vector3.new(side*.8,34,-22),gold,Enum.Material.Metal);shaft.CFrame*=CFrame.Angles(0,0,side*.65)
  local blade=piece("Facade pick blade",Vector3.new(4.5,.6,.7),Vector3.new(-side*1.3,36.7,-22),jade,Enum.Material.Metal);blade.CFrame*=CFrame.Angles(0,0,side*.65)
 end
 api.Sign("Temple dedication",frame:PointToWorldSpace(Vector3.new(0,24,-24)),Vector3.new(0,0,-1),dedicationText,29,3.6,folder)
 for _,x in {-8,8} do
  local banner=piece("Sacred teal banner",Vector3.new(3.4,10,.2),Vector3.new(x,15,-23.2),jade,Enum.Material.Fabric);banner.CanCollide=false
 end
 -- A monumental miner deity watches over a glowing crystal altar.
 piece("Altar plinth",Vector3.new(12,1.2,8),Vector3.new(0,.8,10),dark,Enum.Material.Slate)
 piece("Offering altar",Vector3.new(7,3,3),Vector3.new(0,2.8,7),stone)
 piece("Altar gilded top",Vector3.new(8,.4,4),Vector3.new(0,4.5,7),gold,Enum.Material.Metal)
 piece("Deity body",Vector3.new(4,7,2.5),Vector3.new(0,7,13),dark,Enum.Material.Slate)
 local head=piece("Deity stone head",Vector3.new(3,3,3),Vector3.new(0,12,13),stone);head.Shape=Enum.PartType.Ball
 for _,x in {-1,1} do
  piece("Deity leg",Vector3.new(1.7,3,2),Vector3.new(x*1.2,2.7,13),dark,Enum.Material.Slate)
  local handle=piece("Sacred pickaxe shaft",Vector3.new(.5,12,.5),Vector3.new(x*3,12,12),gold,Enum.Material.Metal);handle.CFrame*=CFrame.Angles(0,0,x*.5)
  local cutter=piece("Sacred pickaxe blade",Vector3.new(6,.8,1),Vector3.new(x*.4,17,12),jade,Enum.Material.Metal);cutter.CFrame*=CFrame.Angles(0,0,x*.5)
 end
 local crystal=piece("Heart of the valley",Vector3.new(1.5,2.6,1.5),Vector3.new(0,6,7),Color3.fromRGB(115,237,204),Enum.Material.Neon);crystal.CFrame*=CFrame.Angles(0,0,.3);crystal.CanCollide=false
 local light=Instance.new("PointLight");light.Color=crystal.Color;light.Range=24;light.Brightness=1.2;light.Parent=crystal
 -- Closed door is the only route into the additional rear chamber.
 for _,x in {-12,12} do piece("Rear sanctuary wall",Vector3.new(18,23,1),Vector3.new(x,11.5,21),stone) end
 piece("Sanctum door lintel",Vector3.new(6,13,1),Vector3.new(0,16.5,21),stone)
 local door=piece("Sealed sanctum door",Vector3.new(6,10,1.2),Vector3.new(0,5,21),dark,Enum.Material.Metal);door:SetAttribute("Sealed",true)
 for _,x in {-2,0,2} do piece("Door gold inlay",Vector3.new(.18,8,.15),Vector3.new(x,5,20.3),gold,Enum.Material.Metal) end
 piece("Rear chamber floor",Vector3.new(42,.4,10),Vector3.new(0,.2,27),dark,Enum.Material.Slate)
 piece("Rear chamber wall",Vector3.new(43,23,1),Vector3.new(0,11.5,32),stone)
 for _,x in {-21,21} do piece("Rear chamber side",Vector3.new(1,23,11),Vector3.new(x,11.5,26.5),stone) end
 piece("Rear chamber roof",Vector3.new(43,1,11),Vector3.new(0,24,27),dark,Enum.Material.Slate)
 api.Worker("TempleShop",frame*CFrame.new(4.5,0,10.8),jade)
 piece("Priest ceremonial robe",Vector3.new(2.3,3.8,1.3),Vector3.new(8,2.9,7),jade,Enum.Material.Fabric)
 piece("Priest golden stole",Vector3.new(.55,3.2,1.45),Vector3.new(8,3.2,7),gold,Enum.Material.Fabric)
 piece("Priest staff",Vector3.new(.25,7,.25),Vector3.new(10,3.5,6.5),gold,Enum.Material.Metal)
 local trigger=piece("TempleShop",Vector3.new(3,5,2),Vector3.new(8,2.5,6),jade);trigger.Transparency=1;trigger.CanCollide=false;trigger.CanQuery=false;trigger.Parent=map
 api.Sign("Altar plaque",frame:PointToWorldSpace(Vector3.new(0,2.7,5.4)),Vector3.new(0,0,-1),"OFFER • ENDURE • PROSPER",7,1,folder)
 -- Central approach aligns the temple stairs with the village well.
 local path=api.Part("Temple approach",Vector3.new(16,.15,10),Vector3.new(0,.1,123),Color3.fromRGB(177,158,124),Enum.Material.Cobblestone,folder)
 Temple.Upgrade(map)
end
return Temple
