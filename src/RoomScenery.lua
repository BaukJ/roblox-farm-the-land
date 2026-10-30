-- Static, streamable room landmarks. Decorative parts never change traversal/mining.
local Scenery={Version=5}
-- Native beam scrolling gives streamable downstream surface motion without loops.
function Scenery.WaterSurface(p,a,b,width,api)
 api=api or {};local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame
 local I=api.Instance or Instance;local RGB=api.Color3 or Color3;local E=api.Enum or Enum
 local CS=api.ColorSequence or ColorSequence;local NS=api.NumberSequence or NumberSequence
 local NK=api.NumberSequenceKeypoint or NumberSequenceKeypoint
 if a.Y<b.Y-.05 then a,b=b,a end
 p.Color=RGB.fromRGB(36,83,90);p.Transparency=.34;p.Reflectance=.04
 p:SetAttribute("FlowFrom",a);p:SetAttribute("FlowTo",b)
 local fast=a.Y-b.Y>.5;local speed=fast and 6 or 1.8
 p:SetAttribute("FlowStudsPerSecond",speed)
 local direction=CF.lookAt(a,b)
 local offset=p.CFrame.UpVector*.09
 for layer=1,2 do
  local lateral=direction.RightVector*(layer==1 and -.35 or .55)
  local first=I.new("Attachment");first.Name="Water flow start "..layer
  first.CFrame=p.CFrame:ToObjectSpace(CF.new(a+offset+lateral)*direction.Rotation*CF.Angles(0,0,math.pi/2));first.Parent=p
  local last=I.new("Attachment");last.Name="Water flow end "..layer
  last.CFrame=p.CFrame:ToObjectSpace(CF.new(b+offset+lateral)*direction.Rotation*CF.Angles(0,0,math.pi/2));last.Parent=p
  local beam=I.new("Beam");beam.Name=layer==1 and "Downstream ripples" or "Drifting foam"
  beam.Attachment0=first;beam.Attachment1=last;beam.FaceCamera=false;beam.Segments=6
  beam.Texture="rbxasset://textures/particles/smoke_main.dds";beam.TextureMode=E.TextureMode.Wrap
  beam.TextureLength=layer==1 and 5.5 or 3.2;beam.TextureSpeed=speed/beam.TextureLength
  beam.Width0=layer==1 and width*.78 or width*.23;beam.Width1=beam.Width0
  beam.Color=CS.new(RGB.fromRGB(174,205,194));beam.LightEmission=.05;beam.LightInfluence=.65;beam.Brightness=1
  local alpha=fast and (layer==1 and .55 or .4) or (layer==1 and .77 or .67)
  beam.Transparency=NS.new({NK.new(0,1),NK.new(.12,alpha),NK.new(.88,alpha),NK.new(1,1)})
  beam.Parent=p
 end
end
-- Organic shallow pools beneath the ceiling tips; client animates only nearby drips.
function Scenery.CavePuddles(room,api)
 api=api or {};local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame
 local I=api.Instance or Instance;local E=api.Enum or Enum;local RGB=api.Color3 or Color3
 local old=room:FindFirstChild("Cavern pool");if old then old:Destroy() end
 old=room:FindFirstChild("Cave puddles");if old then old:Destroy() end
 local tips={};for _,p in room:GetChildren() do if p.Name=="Stalactite" then table.insert(tips,p) end end
 if #tips==0 then return end
 local model=I.new("Model");model.Name="Cave puddles";model.Parent=room
 local center=room:GetAttribute("Center");assert(center,"Cave needs floor center")
 for n,tip in tips do
  -- An inverted wedge narrows at local +Z: emit from its actual lower point.
  local bottom=tip.CFrame:PointToWorldSpace(V.new(0,tip.Size.Y/2,-tip.Size.Z/2))
  local landing=V.new(bottom.X,center.Y+.18,bottom.Z)
  local marker=I.new("Attachment");marker.Name="Cave drip";marker.Position=tip.CFrame:PointToObjectSpace(bottom)
  local prior=tip:FindFirstChild("Cave drip");if prior then prior:Destroy() end
  marker:SetAttribute("CaveDrip",true);marker:SetAttribute("Landing",landing);marker.Parent=tip
  for lobe=1,5 do
   local angle=(lobe-1)*math.pi*2/5+n*.7
   local offset=lobe==1 and V.zero or V.new(math.cos(angle)*1.4,0,math.sin(angle)*1.1)
   local p=I.new("Part");p.Name="Puddle lobe";p.Shape=E.PartType.Cylinder
   p.Size=V.new(.075,4.2+lobe*.23,3.2+(lobe%3)*.35)
   p.CFrame=CF.new(landing+offset+V.new(0,lobe*.006,0))*CF.Angles(0,angle,math.pi/2)
   p.Color=RGB.fromRGB(39,77,79);p.Material=E.Material.SmoothPlastic;p.Transparency=0;p.Reflectance=.09
   p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=model
  end
 end
end
function Scenery.Build(index,frame,model,api)
 api=api or {}
 local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame
 local RGB=api.Color3 or Color3;local E=api.Enum or Enum;local I=api.Instance or Instance
 local function color(r,g,b)return RGB.fromRGB(r,g,b)end
 local wood=color(113,78,47);local dark=color(55,64,65);local stone=color(130,139,129)
 local gold=color(194,153,72);local moss=color(92,123,70);local bone=color(211,201,163)
 model:SetAttribute("SceneryFrame",frame);model:SetAttribute("SceneryVersion",Scenery.Version)
 local function part(name,size,at,tint,material,class)
  local p=I.new(class or "Part");p.Name=name;p.Size=size;p.CFrame=frame*CF.new(at)
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=true
  p.Color=tint;p.Material=material or E.Material.Slate;p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=model
  return p
 end
 local function rod(name,a,b,width,tint,material)
  local p=part(name,V.new(width,width,(b-a).Magnitude),(a+b)/2,tint,material or E.Material.Wood)
  p.CFrame=frame*CF.lookAt((a+b)/2,b);return p
 end
 local function rock(name,at,size,tint,seed)
  local p=part(name,size,at,tint,E.Material.Rock,"WedgePart");p.CFrame*=CF.Angles(.07*(seed%3),seed*.79,.05*(seed%2));return p
 end
 local function ring(name,at,radius,width,tint,material,segments,horizontal)
  segments=segments or 12
  for n=0,segments-1 do
   local a,b=n*2*math.pi/segments,(n+1)*2*math.pi/segments
   local av=horizontal and V.new(math.cos(a)*radius,0,math.sin(a)*radius) or V.new(math.cos(a)*radius,math.sin(a)*radius,0)
   local bv=horizontal and V.new(math.cos(b)*radius,0,math.sin(b)*radius) or V.new(math.cos(b)*radius,math.sin(b)*radius,0)
   rod(name,at+av,at+bv,width,tint,material)
  end
 end
 local function tuft(at,seed,tint)
  for blade=1,3 do
   local p=part("Waterside reed",V.new(.12,1.2+blade*.32,.34),at+V.new((blade-2)*.3,.7,0),tint or moss,E.Material.Grass,"WedgePart")
   p.CFrame*=CF.Angles(.1*blade,seed,.17*(blade-2))
  end
 end
 local function water(name,a,b,width)
  local delta=b-a;local p=part(name,V.new(width,.12,delta.Magnitude+.25),(a+b)/2,color(46,108,121),E.Material.SmoothPlastic)
  p.CFrame=frame*CF.lookAt((a+b)/2,b);p.CastShadow=false;p:SetAttribute("SceneryWater",true)
  local from,to=frame:PointToWorldSpace(a),frame:PointToWorldSpace(b)
  if name=="Turquoise spring basin" then local center=(a+b)/2;from=frame:PointToWorldSpace(center+V.new(0,0,1));to=frame:PointToWorldSpace(center-V.new(0,0,1)) end
  Scenery.WaterSurface(p,from,to,name=="Turquoise spring basin" and (b-a).Magnitude or width,api)
  return p
 end
 local usedMouthWalls={}
 local function rockMouth(x,y)
  local radius=index==1 and 69 or 51;local reach=radius-16
  local z=math.sqrt((radius-3)^2-x*x)-reach
  local endPoint=V.new(x,y,z)
  local desired=frame:PointToWorldSpace(endPoint);local chosen,distance
  for _,wall in model.Parent:GetChildren() do
   if (wall.Name=="Quarry rock face" or wall.Name=="Cavern rock face") and not usedMouthWalls[wall] then
    local p=wall.CFrame.Position;local d=(V.new(p.X,desired.Y,p.Z)-desired).Magnitude
    if not distance or d<distance then chosen,distance=wall,d end
   end
  end
  assert(chosen,"Stream requires a rock face");usedMouthWalls[chosen]=true
  local world=chosen.CFrame.Position+chosen.CFrame.LookVector*(chosen.Size.Z/2-2)
  world=V.new(world.X,frame.Position.Y+y,world.Z);endPoint=frame:PointToObjectSpace(world)
  local radial=V.new(endPoint.X,0,endPoint.Z+reach).Unit
  local mouth=endPoint-radial*2.5
  local mouthFrame=CF.lookAt(mouth,mouth-radial)
  local back=part("Stream rock opening",V.new(3.8,2.6,.14),mouth+V.new(0,1.3,0),color(23,35,35),E.Material.Slate)
  back.CFrame=frame*mouthFrame*CF.new(0,1.3,0);back:SetAttribute("StreamRockMouth",true)
  back:SetAttribute("RockReach",radius-3);back:SetAttribute("StreamEndpoint",frame:PointToWorldSpace(endPoint))
  for n=0,6 do
   local angle=n*math.pi/6
   local block=part("Stream mouth arch stone",V.new(.8,.9,.65),V.zero,stone,E.Material.Rock)
   block.CFrame=frame*mouthFrame*CF.new(math.cos(angle)*2,1.1+math.sin(angle)*1.8,-.15)*CF.Angles(0,0,angle-math.pi/2)
  end
  for _,side in {-1,1} do
   local post=part("Stream mouth jamb",V.new(.7,1.25,.7),V.zero,stone,E.Material.Rock)
   post.CFrame=frame*mouthFrame*CF.new(side*2,.65,-.15)
  end
  return endPoint
 end
 local function stream(points)
  model:SetAttribute("HasStream",true)
  local last=points[#points];table.insert(points,V.new(last.X,.25,1));table.insert(points,rockMouth(last.X<0 and -16 or 16,.25))
  if index~=5 then
   local first=points[1];table.insert(points,1,V.new(first.X,.25,1));table.insert(points,1,rockMouth(first.X<0 and -16 or 16,.25))
  end
  for n=1,#points-1 do
   local a,b=points[n],points[n+1];local side=V.new(-(b-a).Z,0,(b-a).X).Unit
   water("Shallow winding stream",a,b,3.1)
   local bed=part("Stream gravel bed",V.new(4.2,.08,(b-a).Magnitude+.25),(a+b)/2-V.new(0,.12,0),color(94,120,116),E.Material.Pebble)
   bed.CFrame=frame*CF.lookAt((a+b)/2-V.new(0,.12,0),b-V.new(0,.12,0))
   for _,s in {-1,1} do
    local bank=(a+b)/2+side*s*1.8
    local edge=part("Pebbled stream edge",V.new(.65,.18,(b-a).Magnitude+.5),bank,color(73,96,84),E.Material.Pebble);edge.CFrame=frame*CF.lookAt(bank,b+side*s*1.8)
    rock("Mossy stream bank",(a+b)/2+side*s*2.05,V.new(1.4,.42,2.1),n%2==0 and moss or stone,n+s)
    if n%2==0 then tuft(a+side*s*2.1,n+s) end
   end
  end
 end
 local function crystal(at,height,tint,angle)
  local stem=part("Faceted crystal shaft",V.new(1.1,height,1.15),at+V.new(0,height/2,0),tint,E.Material.Glass)
  stem.CFrame*=CF.Angles(.10,angle,.1*math.sin(angle));stem.Transparency=.12;stem.Reflectance=.08
  local cap=part("Pointed crystal crown",V.new(1.1,1.7,1.15),at+V.new(0,height+.7,0),tint,E.Material.Glass,"WedgePart")
  cap.CFrame*=CF.Angles(0,angle,0);cap.Transparency=.12
 end
 local function roots(center,tint)
  for n=0,5 do local a=n*math.pi/3
   rod("Exposed spreading root",center+V.new(0,.65,0),center+V.new(math.cos(a)*5,.18,math.sin(a)*4),.65,tint)
  end
 end
 if index==1 then
  rod("Willow fluted trunk",V.new(0,.2,0),V.new(.5,10,0),2.8,wood)
  rod("Willow leaning trunk",V.new(.5,9,0),V.new(-1,16,0),2.1,wood);roots(V.zero,wood)
  for n=0,7 do
   local angle=n*math.pi/4;local side=V.new(math.cos(angle),0,math.sin(angle))
   local a=V.new(-.7,12.2,0);local b=side*5+V.new(0,17.2,0);local c=side*9+V.new(0,15.4,0)
   rod("Willow rising bough",a,b,1,wood);rod("Willow arching bough",b,c,.64,wood)
   local crown=part("Willow leafy branch",V.new(7,3,4.5),b:Lerp(c,.55),color(91,132+n%3*7,64),E.Material.Grass)
   crown.Shape=E.PartType.Ball;crown.CFrame*=CF.Angles(.15,-angle,0)
   for strand=1,4 do
    local tangent=V.new(-side.Z,0,side.X)
    local start=c+side*((strand%2)*-1.3)+tangent*(strand-2.5)*1.35
    local length=9+(n+strand)%5;local previous=start
    for segment=1,5 do
     local t=segment/5;local point=start+side*(1.5*t*t)+V.new(.35*math.sin(t*4+n),-length*t,.25*math.cos(t*5+n))
     rod("Hanging willow leaf strand",previous,point,.12+(1-t)*.12,color(103,146,71),E.Material.Grass).CastShadow=false
     for _,s in {-1,1} do
      local leaf=part("Willow lance leaf",V.new(.24,1.65,.10),point+V.new(s*.22,.25,0),color(111+(n%2)*12,157,77),E.Material.Grass,"WedgePart")
      leaf.CastShadow=false;leaf.CFrame*=CF.Angles(.12,angle,s*.28)
     end
     previous=point
    end
   end
  end
  stream({V.new(-13,.25,-9),V.new(-8,.25,-7),V.new(-3,.25,-9),V.new(3,.25,-10),V.new(9,.25,-8),V.new(14,.25,-11)})
 elseif index==2 then
  for _,x in {-3.1,3.1} do part("Rusty cart rail",V.new(.3,.25,20),V.new(x,.18,0),color(109,95,75),E.Material.Metal) end
  for z=-9,9,3 do part("Railway sleeper",V.new(8,.25,1),V.new(0,.15,z),wood,E.Material.Wood) end
  part("Wagon underframe",V.new(7,.65,7),V.new(0,1.8,0),dark,E.Material.Metal)
  for _,x in {-3.5,3.5} do part("Wagon plank side",V.new(.35,3.4,7),V.new(x,3.2,0),wood,E.Material.WoodPlanks)
   for _,z in {-2.6,2.6} do
    local p=part("Iron wagon wheel",V.new(.45,2.4,2.4),V.new(x,1.2,z),dark,E.Material.Metal);p.Shape=E.PartType.Cylinder
    for spoke=0,3 do local a=spoke*math.pi/2
     rod("Wagon wheel spoke",V.new(x,1.2,z),V.new(x,1.2+math.sin(a)*1.05,z+math.cos(a)*1.05),.12,gold,E.Material.Metal)
    end
    part("Wagon iron strap",V.new(.43,3.8,.26),V.new(x,3.2,z),dark,E.Material.Metal)
   end
  end
  for _,z in {-3.5,3.5} do part("Wagon plank end",V.new(7,3.3,.35),V.new(0,3.2,z),wood,E.Material.WoodPlanks) end
  for n=1,12 do rock("Rough copper cargo",V.new((n%3-1)*1.8,3.6+math.floor(n/6)*.7,math.floor(n/3)%3*1.8-1.8),V.new(2,1.6,2),color(185+n%3*12,110,65),n) end
  part("Leaning shovel blade",V.new(1.5,2,.22),V.new(6,1.3,0),dark,E.Material.Metal)
  rod("Shovel handle",V.new(6,2,0),V.new(5.2,6,0),.22,wood)
 elseif index==3 then
  for _,x in {-6,6} do for row=0,3 do rock("Weathered limestone block",V.new(x+math.sin(row)*.3,1.6+row*2.7,0),V.new(3.6,3,4.8),color(194+row*4,189+row*3,164),row+x) end end
  for n=0,6 do local a=n*math.pi/6
   local p=part("Limestone arch voussoir",V.new(3,3.2,4.8),V.new(math.cos(a)*6,10+math.sin(a)*5.5,0),bone,E.Material.Limestone)
   p.CFrame*=CF.Angles(0,0,a-math.pi/2)
  end
  for n=1,8 do rock("Garden limestone rubble",V.new(n%4*4-7,.35,math.floor(n/4)*5-3),V.new(2.5,.6,2),stone,n);tuft(V.new(n%4*4-7,.3,-4),n) end
  stream({V.new(-14,.25,-10),V.new(-8,.25,-11),V.new(-2,.25,-8),V.new(4,.25,-8),V.new(10,.25,-10),V.new(14,.25,-8)})
 elseif index==4 then
  for _,x in {-6,6} do
   part("Hoist oak post",V.new(1.2,18,1.4),V.new(x,9,0),wood,E.Material.Wood)
   rod("Hoist diagonal brace",V.new(x,3,0),V.new(x>0 and -3 or 3,15,0),.65,wood)
   part("Hoist footing",V.new(3,.65,3),V.new(x,.35,0),stone,E.Material.Cobblestone)
  end
  part("Hoist lintel",V.new(15,1.5,2),V.new(0,18,0),wood,E.Material.Wood)
  ring("Hoist pulley rim",V.new(0,16.7,.2),1.1,.22,dark,E.Material.Metal)
  rod("Suspended twisted rope",V.new(0,16.5,.3),V.new(0,4.5,.3),.2,color(166,145,98),E.Material.Fabric)
  for n=0,7 do local a=n*math.pi/4
   part("Bucket wooden stave",V.new(.35,3.2,1.6),V.new(math.cos(a)*1.7,3,math.sin(a)*1.7),wood,E.Material.WoodPlanks).CFrame*=CF.Angles(0,-a,0)
  end
  for _,y in {1.7,4.3} do ring("Bucket iron band",V.new(0,y,0),1.9,.2,dark,E.Material.Metal,12,true) end
  rod("Hoist crank axle",V.new(-8,7,0),V.new(-4,7,0),.4,dark,E.Material.Metal)
  ring("Crank wheel",V.new(-8,7,0),2,.25,dark,E.Material.Metal)
  for n=1,5 do rock("Zinc spoil heap",V.new(8+n%2,1,2*n-6),V.new(3,1.7,2),color(127,142,137),n) end
 elseif index==5 then
  for tier=1,3 do
   local y=tier*1.7;rock("Mineral spring terrace",V.new(0,y-.5,tier*2-3),V.new(17-tier*3,2,9-tier),color(71,128+tier*10,101),tier)
   water("Turquoise spring basin",V.new(-5+tier,y+.57,tier*2-3),V.new(5-tier,y+.57,tier*2-3),5.7-tier)
   if tier>1 then water("Spring cascade",V.new(-1,y+.6,tier*2-5),V.new(-1,y-1.05,tier*2-7),2.2) end
  end
  for n=1,6 do rock("Spring tufa boulder",V.new(n%3*6-6,.7,math.floor(n/3)*8-3),V.new(2,1.6,2.4),moss,n) end
  local source=rockMouth(-1,5.67);water("Spring rock-face source",source,V.new(-1,5.67,3),2.2)
  water("Spring outlet cascade",V.new(-1,2.3,-3),V.new(-1,.25,-6),2.2)
  stream({V.new(-1,.25,-6),V.new(-5,.25,-10),V.new(-10,.25,-7),V.new(-14,.25,-10)})
 elseif index==6 then
  rod("Ironwood twisted trunk",V.new(0,.3,0),V.new(2,9,1),3.1,wood);rod("Ironwood upper trunk",V.new(2,8,1),V.new(0,18,0),2.1,wood);roots(V.zero,wood)
  for n=0,5 do local a=n*math.pi/3;local tip=V.new(math.cos(a)*8,16+n%2*3,math.sin(a)*7)
   rod("Ironwood forked bough",V.new(1,10,0),tip,1.1,wood)
   for k=1,3 do local p=part("Copper-red ironwood foliage",V.new(6,3,4),tip+V.new((k-2)*2,k%2,0),color(135+k*9,75+k*10,43),E.Material.Grass);p.Shape=E.PartType.Ball;p.CFrame*=CF.Angles(.15,a+k*.4,.1) end
  end
  for n=1,8 do part("Fallen ironwood leaf",V.new(.7,.045,1),V.new(n%4*3-5,.08,math.floor(n/4)*4-3),color(147,88,47),E.Material.Grass,"WedgePart").CFrame*=CF.Angles(0,n*.7,0) end
  stream({V.new(-14,.25,-11),V.new(-9,.25,-9),V.new(-4,.25,-11),V.new(2,.25,-9),V.new(8,.25,-11)})
 elseif index==7 then
  for n=0,6 do local z=n*1.7-5
   rod("Fossil backbone",V.new(-1,1.3,z),V.new(1,1.5,z+1.8),.8,bone,E.Material.Limestone)
   for _,s in {-1,1} do
    local last=V.new(0,1,z)
    for segment=1,5 do local t=segment/5;local next=V.new(s*math.sin(t*math.pi*.85)*7,1+t*10,z+.6*t)
     rod("Curved fossil rib",last,next,.55,bone,E.Material.Limestone);last=next
    end
   end
  end
  rock("Ancient fossil skull",V.new(0,2,-8),V.new(5,3,4),bone,1)
  for n=1,5 do rock("Excavation rubble",V.new(n%3*5-6,.45,n%2*7-4),V.new(2,.7,2),stone,n) end
 elseif index==8 then
  for n=1,11 do crystal(V.new((n-6)*1.65,.25,math.abs(n-6)*.28),5+(5-math.abs(n-6))*1.7,color(132+n*5,128,208+n%2*16),n*.61) end
  for n=1,6 do rock("Crystal bedrock",V.new(n*3-10,.3,-2),V.new(3,.7,4),dark,n) end
  for n=1,3 do part("Crystal seam glow",V.new(.6,.08,4),V.new(n*4-8,.14,-5),color(136,143,218),E.Material.Neon).Transparency=.45 end
 elseif index==9 then
  for n=1,9 do local x=(n%3-1)*5;local z=math.floor(n/3)*3.6-5;local h=2.4+n%3*1.8
   rod("Curving glowcap stem",V.new(x,0,z),V.new(x+.5,h,z),.55,bone,E.Material.Limestone)
   local cap=part("Luminous mushroom umbrella",V.new(3.8,.85,3.8),V.new(x+.5,h,z),color(67,172+n%3*15,157),E.Material.SmoothPlastic);cap.Shape=E.PartType.Ball
   local under=part("Glowing cap underside",V.new(3.3,.1,3.3),V.new(x+.5,h-.23,z),color(112,218,185),E.Material.Neon);under.Shape=E.PartType.Cylinder;under.CFrame*=CF.Angles(0,0,math.pi/2);under.Size=V.new(.1,3.3,3.3)
   for k=0,3 do local a=k*math.pi/2
    part("Glowcap freckles",V.new(.3,.09,.3),V.new(x+.5+math.cos(a),h+.37,z+math.sin(a)),bone,E.Material.SmoothPlastic)
   end
  end
  stream({V.new(-13,.25,-9),V.new(-8,.25,-7),V.new(-2,.25,-10),V.new(4,.25,-8),V.new(10,.25,-11)})
 elseif index==10 then
  part("Forge masonry base",V.new(12,2,8),V.new(-2,1,1),dark,E.Material.Brick)
  for _,x in {-7,3} do part("Forge firebox pier",V.new(2,6,6),V.new(x,4,-1),stone,E.Material.Brick) end
  part("Forge soot hood",V.new(12,2,7),V.new(-2,8,-1),dark,E.Material.Brick)
  part("Forge flue",V.new(4,14,4),V.new(-2,16,-2),stone,E.Material.Brick)
  part("Banked forge coals",V.new(7,.25,4.5),V.new(-2,2.2,1),color(195,76,31),E.Material.Neon)
  for n=1,10 do rock("Coal in forge",V.new(n%4*1.6-5,2.45,n%3),V.new(.9,.45,.9),n%3==0 and color(232,119,39) or dark,n) end
  part("Anvil oak stump",V.new(3.4,3,3.4),V.new(8,1.5,1),wood,E.Material.Wood)
  part("Anvil foot",V.new(3.8,.5,2.7),V.new(8,3.2,1),dark,E.Material.Metal)
  part("Anvil waist",V.new(1.7,1.4,1.6),V.new(8,4,1),dark,E.Material.Metal)
  part("Anvil face",V.new(5,.6,2.2),V.new(8,4.9,1),color(113,123,125),E.Material.Metal)
  part("Anvil tapered horn",V.new(2,.55,1.6),V.new(11,4.9,1),dark,E.Material.Metal,"WedgePart")
  rod("Smith hammer handle",V.new(7,5.3,.7),V.new(9.3,5.3,1.7),.18,wood);part("Smith hammer head",V.new(.7,.7,1.4),V.new(7,5.4,.7),stone,E.Material.Metal)
 else
  for _,x in {-7,7} do
   for row=0,5 do part("Ancient dressed foundation block",V.new(3.5,2.5,4),V.new(x+(row%2)*.2,1.3+row*2.5,0),stone,E.Material.Cobblestone) end
   part("Foundation capital",V.new(4.5,1,5),V.new(x,15.5,0),bone,E.Material.Limestone)
  end
  for n=0,8 do local a=n*math.pi/8;local block=part("Stonebridge buried arch stone",V.new(2.7,3,5),V.new(math.cos(a)*7,15.5+math.sin(a)*5,0),stone,E.Material.Cobblestone);block.CFrame*=CF.Angles(0,0,a-math.pi/2) end
  local medallion=part("Weathered village crest",V.new(.3,3,3),V.new(0,20.8,2.7),gold,E.Material.Metal);medallion.Shape=E.PartType.Cylinder;medallion.CFrame*=CF.Angles(0,math.pi/2,0)
  for n=1,6 do rock("Collapsed foundation rubble",V.new(n*3-10,.5,-4+n%2*2),V.new(3,1,2),stone,n) end
  for _,s in {-1,1} do for n=1,3 do rod("Hanging foundation root",V.new(s*(7+n*.5),17,1),V.new(s*(7+n*.5)+.4,12-n,1.3),.13,wood) end end
 end
 return model
end
-- One continuous side channel joins the springs and ironwood streams via Road5.
function Scenery.ConnectPassage(map,api)
 api=api or {};local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame
 local I=api.Instance or Instance;local RGB=api.Color3 or Color3;local E=api.Enum or Enum
 local old=map:FindFirstChild("PassageStream");if old then old:Destroy() end
 local model=I.new("Model");model.Name="PassageStream";model:SetAttribute("RouteId","Road5");model.Parent=map
 local rooms,features={},{}
 for _,room in map.ExplorationRooms:GetChildren() do
  local index=room:GetAttribute("Index");rooms[index]=room
  for _,feature in room:GetChildren() do if feature:GetAttribute("RoomLandmark") then features[index]=feature end end
 end
 local lane=map.LaneRoutes.Road5
 local from,to=lane:GetAttribute("From"),lane:GetAttribute("To")
 local right=CF.lookAt(from,to).RightVector
 local a,b=from-right*11+V.new(0,.25,0),to-right*11+V.new(0,.25,0)
 local start=features[5]:GetAttribute("SceneryFrame"):PointToWorldSpace(V.new(-10,.25,-7))
 local finish=features[6]:GetAttribute("SceneryFrame"):PointToWorldSpace(V.new(-9,.25,-9))
 local points={start};local roadSegments={};local cascades={}
 local function arc(room,first,last)
  local center=room:GetAttribute("Center");local firstAngle=math.atan2(first.Z-center.Z,first.X-center.X)
  local lastAngle=math.atan2(last.Z-center.Z,last.X-center.X)
  local delta=(lastAngle-firstAngle+math.pi)%(2*math.pi)-math.pi
  local steps=math.max(1,math.ceil(math.abs(delta)/.23))
  for n=0,steps do local angle=firstAngle+delta*n/steps
   table.insert(points,center+V.new(math.cos(angle)*27,.25,math.sin(angle)*27))
  end
  table.insert(points,last)
 end
 arc(rooms[5],start,a)
 -- The room floor overlaps the start of the slope. Keep water on that rim,
 -- then drop over its edge as a short cascade rather than burying it.
 local center=rooms[5]:GetAttribute("Center");local radius=rooms[5]:GetAttribute("Radius")+7
 local d=b-a;local o=a-center;local square=d.X*d.X+d.Z*d.Z;local dot=o.X*d.X+o.Z*d.Z
 local exit=(-dot+math.sqrt(dot*dot-square*(o.X*o.X+o.Z*o.Z-radius*radius)))/square
 local rim=a:Lerp(b,exit);rim=V.new(rim.X,center.Y+.25,rim.Z)
 table.insert(points,rim);roadSegments[#points-1]=true
 local below=a:Lerp(b,exit+.0005);table.insert(points,below);roadSegments[#points-1]=true;cascades[#points-1]=true
 for n=1,6 do if n/6>exit+.0005 then table.insert(points,a:Lerp(b,n/6));roadSegments[#points-1]=true end end
 arc(rooms[6],b,finish)
 model:SetAttribute("StreamStart",start);model:SetAttribute("StreamEnd",finish)
 local function piece(name,size,frame,tint,material)
  local p=I.new("Part");p.Name=name;p.Size=size;p.CFrame=frame;p.Color=tint;p.Material=material
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=model;return p
 end
 for n=1,#points-1 do
  local p,q=points[n],points[n+1];local delta=q-p
  if delta.Magnitude>.05 then
   local frame=CF.lookAt((p+q)/2,q)
   local water=piece("Passage stream water",V.new(3.1,.12,delta.Magnitude+.3),frame,RGB.fromRGB(46,108,121),E.Material.SmoothPlastic)
   Scenery.WaterSurface(water,p,q,3.1,api);water:SetAttribute("SceneryWater",true);water:SetAttribute("PassageSection",roadSegments[n]==true);water:SetAttribute("SmallCascade",cascades[n]==true)
   water:SetAttribute("From",p);water:SetAttribute("To",q)
   piece("Passage stream gravel",V.new(4.2,.08,delta.Magnitude+.3),frame*CF.new(0,-.12,0),RGB.fromRGB(94,120,116),E.Material.Pebble)
   for _,side in {-1,1} do piece("Passage stream bank",V.new(.55,.18,delta.Magnitude+.3),frame*CF.new(side*1.8,0,0),RGB.fromRGB(73,96,84),E.Material.Pebble) end
  end
 end
 return model
end
-- Replace landmarks only: preserve floors, walls, ores, station IDs and overview.
function Scenery.Upgrade(map,api,frames)
 api=api or {};local CF=api.CFrame or CFrame;local V=api.Vector3 or Vector3;local I=api.Instance or Instance
 local anchors={
  {"Willow trunk",V.new(0,8.5,0)}, {"Copper ore wagon",V.new(0,2.6,0)},
  {"Natural limestone arch",V.new(0,12,0)}, {"Hoist crossbeam",V.new(0,17,0)},
  {"Greenstone spring terrace",V.new(0,1.6,0)}, {"Ironwood red crown",V.new(8,20,0)},
  {"Ancient fossil rib",V.new(9,3,0),CF.Angles(0,0,-math.pi/2)},
  {"Crystal organ pipe",V.new(-7.2,4,0),CF.Angles(0,.3,-.32)},
  {"Glowcap stem",V.new(0,2.5,-4)}, {"Abandoned forge hearth",V.new(0,2,0)},
  {"Lost Stonebridge arch",V.new(0,18,0)},
 }
 local total=0
 for _,room in map.ExplorationRooms:GetChildren() do
  Scenery.CavePuddles(room,api)
  local index=room:GetAttribute("Index");local previous
  for _,child in room:GetChildren() do if child:GetAttribute("RoomLandmark") then previous=child;break end end
  assert(previous,"Missing room landmark "..room.Name)
  if room:GetAttribute("QuarryVersion") then total+=#previous:GetChildren();continue end
  local frame=frames and frames[index] or previous:GetAttribute("SceneryFrame")
  if not frame then
   local anchor=anchors[index];local piece=previous:FindFirstChild(anchor[1]);assert(piece,"Missing old landmark anchor "..room.Name)
   if index==5 then
    local tier=(16-piece.Size.X)/3;frame=piece.CFrame*CF.new(0,-tier*1.6,0)
   elseif index==6 or index==9 or index==7 then
    local sum,count=V.zero,0
    for _,p in previous:GetChildren() do if p.Name==anchor[1] then sum+=p.CFrame.Position;count+=1 end end
    local height=index==6 and 20 or index==9 and 2.5 or 3+10*(2+math.sqrt(3))/7
    local origin=sum/count-V.new(0,height,0)
    frame=index==7 and CF.lookAt(origin,origin+piece.CFrame.LookVector) or CF.new(origin)*piece.CFrame.Rotation
   elseif index==8 then
    for _,p in previous:GetChildren() do if p.Name==anchor[1] and math.abs(p.Size.Y-5)<.01 then piece=p;break end end
    frame=piece.CFrame*CF.Angles(0,-1.5,0)*CF.new(0,-3,0)
   else frame=piece.CFrame*(anchor[3] or CF.new()):Inverse()*CF.new(-anchor[2]) end
  end
  local next=I.new("Model");next.Name=previous.Name;next:SetAttribute("RoomLandmark",true)
  next.Parent=room;Scenery.Build(index,frame,next,api);previous:Destroy();total+=#next:GetChildren()
 end
 Scenery.ConnectPassage(map,api)
 return total
end
return Scenery
