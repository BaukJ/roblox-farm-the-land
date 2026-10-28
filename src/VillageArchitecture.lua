-- Static village finishing, shared by the editable bake and runtime world fallback.
local Architecture={Version=1}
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
 -- The well stays open-sided, with a visible timber truss at each roof end.
 local well=CF.new(0,0,100)
 for _,z in {-5.4,5.4} do
  beam(well,"Well roof truss tie",V.new(-6,8.5,z),V.new(6,8.5,z),.32,oak)
  for _,side in {-1,1} do beam(well,"Well roof truss rake",V.new(side*6,8.5,z),V.new(0,10.6,z),.32,edge) end
  beam(well,"Well truss king post",V.new(0,8.5,z),V.new(0,10.6,z),.26,oak)
 end
 return folder
end
return Architecture
