-- Static village finishing, shared by the editable bake and runtime world fallback.
local Architecture={Version=2}
function Architecture.Upgrade(map,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum
 local old=map:FindFirstChild("VillageArchitecture");if old then old:Destroy() end
 local folder=I.new("Folder");folder.Name="VillageArchitecture";folder.Parent=map
 folder:SetAttribute("Version",Architecture.Version)
 local oak=C.fromRGB(88,59,39);local edge=C.fromRGB(150,109,66)
 local plaster=C.fromRGB(225,211,176);local brass=C.fromRGB(203,159,74)
 local function part(frame,name,size,offset,color,material,class)
  local p=I.new(class or "Part");p.Name=name;p.Size=size;p.CFrame=frame*CF.new(offset)
  p.Color=color;p.Material=material or E.Material.Wood;p.Anchored=true
  p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
  p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=folder
  return p
 end
 local function beam(frame,name,a,b,width,color)
  local p=part(frame,name,V.new(width,width,(b-a).Magnitude),(a+b)/2,color)
  p.CFrame=frame*CF.lookAt((a+b)/2,b);return p
 end
 local function gable(frame,z,half,base,peak,tint)
  -- Two opposed wedges form a solid triangle; no rectangular filler above the roof.
  for _,side in {-1,1} do
   local p=part(frame,"Closed plaster gable",V.new(.65,peak-base,half),V.new(side*half/2,(base+peak)/2,z),plaster,E.Material.Plaster,"WedgePart")
   p.CFrame*=CF.Angles(0,-side*math.pi/2,0)
   for _,face in {-1,1} do
    local fz=z+face*.4
    beam(frame,"Gable rake timber",V.new(side*(half+.8),base,fz),V.new(0,peak+.25,fz),.42,oak)
   end
  end
  for _,face in {-1,1} do
   local fz=z+face*.43
   part(frame,"Gable tie timber",V.new(half*2,.42,.35),V.new(0,base+.15,fz),oak)
   part(frame,"Gable king post",V.new(.4,peak-base,.35),V.new(0,(base+peak)/2,fz),oak)
   for _,side in {-1,1} do
    beam(frame,"Gable fan brace",V.new(side*half*.6,base+.25,fz),V.new(0,peak-.5,fz),.26,edge)
   end
   local medallion=part(frame,"Gable diamond",V.new(.9,.9,.18),V.new(0,base+(peak-base)*.52,fz+face*.2),tint,E.Material.Metal)
   medallion.CFrame*=CF.Angles(0,0,math.pi/4)
  end
 end
 local function window(frame,x,y,z,tint)
  -- The backing hides the existing plain neon rectangle; crossbars break up the glow.
  part(frame,"Amber window glass",V.new(3.3,3,.18),V.new(x,y,z),C.fromRGB(222,174,91),E.Material.Glass)
  for _,dx in {-1.9,1.9} do
   part(frame,"Window jamb",V.new(.28,3.65,.38),V.new(x+dx,y,z-.12),oak)
   part(frame,"Painted window shutter",V.new(.95,3.4,.24),V.new(x+dx*1.36,y,z),tint,E.Material.WoodPlanks)
  end
  for _,dy in {-1.8,1.8} do part(frame,"Window sill",V.new(4.3,.28,.65),V.new(x,y+dy,z-.15),edge) end
  part(frame,"Window mullion",V.new(.16,3.3,.3),V.new(x,y,z-.18),oak)
  part(frame,"Window crossbar",V.new(3.7,.16,.3),V.new(x,y,z-.18),oak)
 end
 for _,name in {"PickaxeShop","UpgradeShop","SellShop","MinersShop","WarehouseShop"} do
  local counter=assert(map:FindFirstChild(name),"Missing village counter "..name)
  local warehouse=name=="WarehouseShop"
  local frame=warehouse and counter:GetAttribute("WarehouseFrame") or counter.CFrame*CF.new(0,-2,8)
  local tint=({PickaxeShop=C.fromRGB(63,106,143),UpgradeShop=C.fromRGB(126,81,139),SellShop=C.fromRGB(74,132,92),MinersShop=C.fromRGB(43,128,139),WarehouseShop=C.fromRGB(133,86,61)})[name]
  local extra=name=="MinersShop" and 18 or 0
  local half=warehouse and 18 or 12;local base=warehouse and 18.6 or 12.65
  local peak=warehouse and 24.5 or 17.17;local front=warehouse and -20 or -9
  local back=warehouse and 20 or 9+extra;local eave=warehouse and 19.2 or 13
  gable(frame,front,half,base,peak,tint);gable(frame,back,half,base,peak,tint)
  for _,side in {-1,1} do
   part(frame,"Deep eaves fascia",V.new(.42,.65,back-front+5),V.new(side*(half+1.5),eave,(front+back)/2),oak)
   for _,z in {front+1,back-1} do
    beam(frame,"Eaves knee brace",V.new(side*(half-.25),eave-2,z),V.new(side*(half+1.4),eave-.2,z),.35,edge)
   end
   -- Side wall belts and tall corner posts give the plaster a timber-framed silhouette.
   for _,y in {1.2,base-.35} do part(frame,"Wall timber belt",V.new(.28,.45,back-front),V.new(side*(half+.6),y,(front+back)/2),oak) end
   for _,z in {front,back} do part(frame,"Corner oak post",V.new(.65,base-.6,.7),V.new(side*half,(base+.6)/2,z),oak) end
   local windowFrame=frame*CF.new(side*(half+.72),0,warehouse and 12 or extra/2)*CF.Angles(0,-side*math.pi/2,0)
   window(windowFrame,0,warehouse and 12.5 or 7.6,0,tint)
   for _,z in {front+1,back-1} do
    beam(frame,"Wall diagonal brace",V.new(side*(half+.65),1.6,z),V.new(side*(half+.65),4.8,z+(z==front+1 and 3 or -3)),.3,edge)
   end
  end
  for _,z in {front-2.1,back+2.1} do
   for _,side in {-1,1} do beam(frame,"Roof verge board",V.new(side*(half+1.6),eave,z),V.new(0,peak+.6,z),.5,edge) end
  end
  -- Short overlapping ridge tiles add a readable roof silhouette without tile-by-tile geometry.
  for z=front-2,back+2,4 do part(frame,"Ridge cap tile",V.new(1.2,.38,3.8),V.new(0,peak+.94,z),tint:Lerp(plaster,.12),E.Material.Slate) end
  if warehouse then
   -- Service hatch and delivery doorway remain fully clear.
   for _,x in {4,16} do
    beam(frame,"Warehouse hatch brace",V.new(x,8.4,-20.75),V.new(x+(x==4 and 2 or -2),10.5,-20.75),.32,edge)
   end
   part(frame,"Warehouse loading canopy beam",V.new(.45,.65,12),V.new(19.4,11.4,-3),oak)
   for _,z in {-7,1} do part(frame,"Delivery iron hinge",V.new(.18,1.1,.65),V.new(19.25,7,z+9),brass,E.Material.Metal) end
  else
   for _,x in {-8,8} do window(frame,x,7.4,8.15+extra,tint) end
   local rear=frame*CF.new(0,0,back+.72)*CF.Angles(0,math.pi,0)
   for _,x in {-8,8} do window(rear,x,7.4,0,tint) end
   part(frame,"Rear wall centre post",V.new(.45,base-.6,.3),V.new(0,(base+.6)/2,back+.65),oak)
   for _,y in {1.2,base-.35} do part(frame,"Rear wall timber belt",V.new(half*2,.4,.3),V.new(0,y,back+.65),oak) end
   -- Front corners below the awning: carved corbels, counter panels and iron studs.
   for _,x in {-10.8,10.8} do
    beam(frame,"Carved awning corbel",V.new(x,6.8,-9.7),V.new(x,8,-11.2),.4,edge)
   end
   for _,x in {-6,-3,0,3,6} do
    part(frame,"Counter recessed panel",V.new(2.5,1.7,.12),V.new(x,2,-9.56),edge,E.Material.WoodPlanks)
    for _,dx in {-1,1} do part(frame,"Counter iron stud",V.new(.12,.12,.12),V.new(x+dx,2.6,-9.66),brass,E.Material.Metal) end
   end
  end
  local signY=warehouse and 13 or 9.7;local signZ=warehouse and -21.3 or -10.3;local width=warehouse and 28.6 or 20.6
  for _,dy in {-1,1} do part(frame,"Carved shop sign rail",V.new(width,.24,.3),V.new(0,signY+dy*(warehouse and 2.1 or 1.6),signZ),edge) end
 end
 -- Temple: recessed cornice, door surrounds and banner hardware, retaining the skylight.
 local temple=CF.new(0,4,165)
 for _,side in {-1,1} do
  for _,y in {2,21.7,25.8} do part(temple,"Temple cornice moulding",V.new(.45,.35,44),V.new(side*21.85,y,0),brass,E.Material.Metal) end
  for _,x in {6,24} do part(temple,"Temple facade fluting",V.new(.25,21,.22),V.new(side*x,11.8,-23.12),edge,E.Material.Sandstone) end
  part(temple,"Temple banner rod",V.new(4.3,.2,.3),V.new(side*8,20.25,-23.45),brass,E.Material.Metal)
  part(temple,"Temple banner weighted hem",V.new(3.5,.22,.3),V.new(side*8,10,-23.45),brass,E.Material.Metal)
 end
 -- Replace the original well only; the square, spawn and surrounding routes stay intact.
 local scenery=map:FindFirstChild("Scenery")
 if scenery then for _,p in scenery:GetChildren() do if string.sub(p.Name,1,5)=="Well " then p:Destroy() end end end
 local well=CF.new(0,0,100)
 local stone=C.fromRGB(167,165,145);local iron=C.fromRGB(51,63,66)
 local function ring(name,radius,y,height,depth,count,shift,tint,solid)
  for i=1,count do
   local a=(i+shift)*2*math.pi/count
   local p=part(well,name,V.new(2*radius*math.tan(math.pi/count)+.035,height,depth),V.new(math.sin(a)*radius,y,math.cos(a)*radius),tint:Lerp(C.fromRGB(111,121,112),(i%4)*.055),E.Material.Sandstone)
   p.CFrame*=CF.Angles(0,a,0);p.CanCollide=solid or false;p.CanQuery=solid or false
  end
 end
 ring("Well foundation stone",4.12,.48,.58,1.55,16,0,stone,true)
 for row=1,3 do ring("Well dressed masonry",4.02,.77+(row-.5)*.7,.67,1.12,16,row%2*.5,stone,true) end
 ring("Well broad coping stone",4.02,3.12,.48,1.65,16,0,C.fromRGB(203,194,165),true)
 -- Dark basin and inset water read as depth without cutting the existing village floor.
 local basin=part(well,"Well shaded basin",V.new(.12,6.45,6.45),V.new(0,.37,0),C.fromRGB(24,52,57),E.Material.SmoothPlastic)
 basin.Shape=E.PartType.Cylinder;basin.CFrame*=CF.Angles(0,0,math.pi/2)
 local water=part(well,"Well water",V.new(.08,6.25,6.25),V.new(0,.48,0),C.fromRGB(59,142,149),E.Material.Glass)
 water.Shape=E.PartType.Cylinder;water.CFrame*=CF.Angles(0,0,math.pi/2);water.Transparency=.18
 local function axle(name,pos,length,diameter,color,material)
  local p=part(well,name,V.new(length,diameter,diameter),pos,color,material);p.Shape=E.PartType.Cylinder;return p
 end
 for _,side in {-1,1} do
  local x=side*5.3
  local post=part(well,"Well oak upright",V.new(.8,8.3,.85),V.new(x,4.4,0),oak);post.CanCollide=true;post.CanQuery=true
  part(well,"Well post stone foot",V.new(1.25,.65,1.3),V.new(x,.55,0),stone,E.Material.Sandstone)
  for _,y in {1.2,6.4} do part(well,"Well post iron collar",V.new(.86,.18,.91),V.new(x,y,0),iron,E.Material.Metal) end
  for _,z in {-1,1} do beam(well,"Well curved knee brace",V.new(x,6.7,z*.15),V.new(x,8.25,z*2.15),.32,edge) end
  axle("Well spindle bearing",V.new(x,5.75,0),1.02,.85,iron,E.Material.Metal)
 end
 axle("Well winding spindle",V.new(0,5.75,0),11.8,.48,edge,E.Material.Wood)
 axle("Well rope drum",V.new(0,5.75,0),1.3,.8,oak,E.Material.Wood)
 for _,x in {-.72,.72} do axle("Well drum flange",V.new(x,5.75,0),.14,1.12,iron,E.Material.Metal) end
 for i=-4,4 do axle("Well wound rope",V.new(i*.135,5.75,0),.1,.86,C.fromRGB(190,160,106),E.Material.Fabric) end
 part(well,"Well hanging rope",V.new(.12,2.4,.12),V.new(0,4.55,.44),C.fromRGB(190,160,106),E.Material.Fabric)
 beam(well,"Well crank arm",V.new(6.05,5.75,0),V.new(6.05,4.65,0),.22,iron)
 axle("Well crank wooden grip",V.new(6.45,4.65,0),.9,.32,edge,E.Material.Wood)
 -- Open, stave-built bucket, hung just inside the coping.
 local bucket=well*CF.new(0,2.65,.44)
 for i=1,12 do
  local a=i*math.pi/6
  local p=part(bucket,"Well bucket oak stave",V.new(.31,.92,.13),V.new(math.sin(a)*.53,0,math.cos(a)*.53),edge:Lerp(oak,(i%3)*.14),E.Material.Wood)
  p.CFrame*=CF.Angles(0,a,0)
 end
 for _,y in {-.3,.3} do
  for i=1,12 do local a=i*math.pi/6;local p=part(bucket,"Well bucket iron hoop",V.new(.32,.1,.08),V.new(math.sin(a)*.61,y,math.cos(a)*.61),iron,E.Material.Metal);p.CFrame*=CF.Angles(0,a,0) end
 end
 for _,x in {-.52,.52} do beam(bucket,"Well bucket handle",V.new(x,.3,0),V.new(x,.88,0),.07,iron) end
 beam(bucket,"Well bucket handle",V.new(-.52,.88,0),V.new(.52,.88,0),.07,iron)
 -- Individual staggered slate courses, with a continuous solid roof beneath.
 for _,side in {-1,1} do
  local slope=well*CF.new(side*3,9.25,0)*CF.Angles(0,0,-side*math.atan(2.1/6))
  local roof=part(slope,"Well solid slate roof",V.new(6.65,.28,11.5),V.new(0,0,0),C.fromRGB(53,81,85),E.Material.Slate);roof.CanCollide=true;roof.CanQuery=true
  for row=0,4 do for col=0,6 do
   local p=part(slope,"Well overlapping slate tile",V.new(1.37,.13,1.59),V.new(-2.62+row*1.31,.21+(side==1 and 4-row or row)*.018,-4.8+col*1.6),C.fromRGB(71,111,115):Lerp(C.fromRGB(111,143,139),((row*3+col*7)%5)*.065),E.Material.Slate)
  end end
  part(well,"Well deep eave",V.new(.35,.48,11.9),V.new(side*6.1,8.18,0),oak)
 end
 for z=-5,5,1.25 do part(well,"Well ridge cap",V.new(.85,.28,1.21),V.new(0,10.55,z),C.fromRGB(118,151,146),E.Material.Slate) end
 for _,z in {-5.85,5.85} do
  beam(well,"Well roof truss tie",V.new(-6.2,8.15,z),V.new(6.2,8.15,z),.38,oak)
  for _,side in {-1,1} do
   beam(well,"Well roof carved verge",V.new(side*6.25,8.2,z),V.new(0,10.5,z),.38,edge)
   beam(well,"Well truss fan brace",V.new(side*3.6,8.2,z),V.new(0,10.15,z),.22,oak)
  end
  beam(well,"Well truss king post",V.new(0,8.2,z),V.new(0,10.4,z),.24,oak)
  local crest=part(well,"Well brass diamond",V.new(.5,.5,.12),V.new(0,9.2,z),brass,E.Material.Metal);crest.CFrame*=CF.Angles(0,0,math.pi/4)
 end
 return folder
end
return Architecture
