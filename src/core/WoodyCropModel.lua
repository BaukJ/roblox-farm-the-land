local Woody={}
local V,CF=Vector3,CFrame
local hex=Color3.fromHex
local bark=hex("805337")

-- Width, height, foliage, fruit form, and canopy lobes (x, y, z, width, height, depth).
local profiles={
 Blueberry={5.8,3.6,"577D50","blue",{{0,.43,0,1,.78,.85},{-.26,.68,.12,.55,.6,.57},{.29,.56,-.1,.52,.58,.57}}},
 Raspberry={5.2,4.6,"699043","aggregate",{{-.27,.58,0,.54,.9,.54},{.19,.65,-.17,.54,.71,.55},{.21,.39,.24,.58,.58,.52}}},
 Boysenberry={7,3.35,"466E48","longAggregate",{{-.29,.48,-.06,.66,.82,.7},{.24,.52,.07,.68,.9,.74},{0,.68,-.24,.52,.55,.54},{-.45,.31,.16,.34,.48,.43}}},
 Blackberry={6,4.7,"355F42","aggregate",{{-.35,.59,.06,.53,.61,.51},{.04,.72,-.14,.5,.56,.54},{.31,.41,.14,.58,.59,.56},{.49,.31,-.07,.29,.44,.41}}},
 Gooseberry={5.55,3.15,"8AAB52","goose",{{0,.46,0,.93,.86,.88},{.28,.62,.06,.52,.61,.6},{-.24,.56,.16,.55,.56,.56}}},
 Blackcurrant={5.25,4.2,"3C704E","currant",{{-.28,.46,.13,.58,.68,.64},{.18,.59,.12,.62,.72,.61},{-.05,.72,-.24,.57,.55,.56}}},
 Redcurrant={5.9,4.1,"6C995D","currant",{{-.32,.52,-.05,.55,.54,.52},{.32,.52,.05,.55,.54,.52},{0,.72,0,.59,.56,.65},{.13,.31,.26,.4,.39,.43}}},
 Salmonberry={7.1,4.3,"78933E","aggregate",{{-.35,.52,.13,.53,.69,.59},{.3,.55,-.17,.65,.72,.58},{0,.68,.14,.54,.64,.55}}},
 Elderberry={6.8,5.25,"567754","spray",{{-.32,.62,0,.57,.51,.52},{.32,.68,.14,.58,.54,.57},{0,.74,-.22,.57,.51,.58},{-.02,.43,.17,.63,.5,.51}}},
 GoldenCurrant={6.45,3.8,"9D9C42","currant",{{-.29,.62,-.05,.64,.71,.56},{.2,.41,.13,.75,.67,.61},{.33,.66,-.17,.49,.53,.47}}},
 Huckleberry={5.65,3.45,"426E60","blue",{{0,.46,0,.9,.81,.88},{-.27,.52,-.19,.59,.67,.53},{.27,.64,.13,.58,.59,.58}}},
 Honeyberry={5.05,4.85,"6D8F66","honey",{{-.24,.57,.13,.53,.82,.58},{.24,.53,.1,.54,.75,.54},{0,.72,-.24,.57,.55,.55}}},
 Lingonberry={6.25,2.45,"385B44","blue",{{-.34,.46,.08,.62,.69,.68},{.28,.5,-.07,.69,.69,.75},{0,.67,-.09,.58,.56,.58}}},
 Cloudberry={6.85,3.05,"7D913F","aggregate",{{0,.51,0,.95,.66,.73},{-.33,.55,-.14,.52,.8,.52},{.34,.58,.13,.54,.78,.48}}},
 SeaBuckthorn={6.4,5.05,"688C79","spray",{{-.33,.55,.07,.51,.61,.5},{.22,.64,-.03,.53,.73,.53},{0,.78,-.13,.55,.46,.52},{.32,.36,.17,.42,.45,.51}}},
 Moonberry={7.3,5.1,"6F93AE","moon",{{-.3,.55,.1,.58,.7,.55},{.27,.6,-.06,.6,.74,.58},{0,.8,-.18,.55,.5,.5},{.03,.4,.22,.5,.46,.5}}},
 Emberberry={6.8,4.5,"5E4B3E","ember",{{-.32,.52,.08,.55,.64,.55},{.3,.58,-.08,.58,.7,.56},{.02,.78,-.16,.56,.5,.52},{.06,.36,.2,.48,.44,.5}}},
 Apple={8.7,10.1,"628E43","apple",{{-.26,.64,0,.64,.42,.66},{.27,.64,.05,.62,.44,.67},{0,.8,-.07,.68,.4,.69}}},
 Pear={6.4,11.8,"719653","pear",{{0,.64,0,.91,.35,.77},{-.12,.79,.02,.7,.33,.63},{.08,.91,-.07,.45,.23,.48}}},
 Apricot={8.6,8.8,"879A52","stone",{{-.28,.63,-.08,.61,.4,.59},{.27,.67,.09,.58,.38,.61},{-.07,.81,.17,.52,.37,.55},{.4,.8,-.2,.37,.32,.43}}},
 Orange={7.6,9.65,"3D793D","orange",{{0,.71,0,1,.56,.92},{-.26,.66,.11,.57,.48,.59},{.25,.79,-.08,.57,.41,.61}}},
 Lychee={8.8,10.9,"4A7957","lychee",{{-.26,.64,.17,.63,.43,.61},{.25,.68,.13,.59,.42,.62},{0,.81,-.18,.69,.38,.67},{-.43,.77,-.12,.34,.38,.36}}},
 Peach={9.2,8.4,"8F9E57","stone",{{-.31,.64,0,.66,.43,.62},{.31,.63,.06,.67,.42,.58},{-.03,.74,-.22,.66,.31,.58},{-.47,.58,.12,.35,.29,.49}}},
 Plum={7.35,10.45,"526F52","plum",{{-.25,.68,.04,.63,.46,.59},{.23,.75,-.09,.64,.47,.58},{.02,.87,.09,.54,.32,.55}}},
 Pomegranate={8.25,8.9,"74823C","pomegranate",{{-.33,.61,.04,.58,.43,.59},{.27,.65,-.13,.63,.42,.59},{.08,.78,.2,.58,.39,.6},{-.35,.83,-.16,.36,.34,.42}}},
 Cherry={9.7,10.55,"638E59","cherry",{{-.31,.72,.07,.64,.39,.58},{.28,.77,.02,.69,.43,.61},{0,.83,-.2,.63,.38,.62}}},
 Mango={10.1,11.4,"42754B","mango",{{-.28,.75,.04,.66,.44,.67},{.28,.73,.06,.67,.43,.65},{0,.83,-.16,.79,.38,.7},{.45,.72,.02,.44,.39,.53},{-.46,.72,.16,.37,.36,.51}}},
 Guava={8.9,9.05,"91A765","guava",{{-.3,.7,-.06,.62,.42,.61},{.29,.75,.13,.61,.44,.59},{-.04,.57,.22,.6,.37,.58},{.38,.57,-.18,.39,.32,.41}}},
 Starfruit={7.7,11,"6D975B","star",{{-.31,.61,.05,.55,.4,.57},{.27,.7,.08,.63,.41,.65},{0,.86,-.13,.59,.38,.56}}},
 BloodOrange={8.6,9.9,"34595A","bloodOrange",{{-.34,.65,.04,.61,.49,.6},{.24,.71,-.15,.65,.54,.59},{-.04,.81,.19,.7,.34,.56},{.42,.54,.14,.39,.33,.45}}},
 BlackSapote={10.4,8.45,"3D734E","sapote",{{-.36,.62,-.09,.61,.48,.67},{.31,.64,.03,.65,.53,.66},{0,.78,-.17,.73,.4,.65},{-.12,.55,.24,.67,.37,.54}}},
 IceCreamBean={8.65,12.2,"60854A","bean",{{-.37,.72,.04,.53,.32,.57},{.36,.82,-.03,.58,.31,.56},{0,.86,.16,.64,.33,.59},{-.09,.62,-.18,.49,.3,.51}}},
 CrystalPear={8.2,12.8,"6DB3C8","crystal",{{-.34,.7,.05,.58,.34,.58},{.33,.78,-.04,.6,.33,.57},{0,.88,.16,.62,.32,.58},{-.04,.64,-.2,.5,.3,.5}}},
 EclipseTree={21,25,"2F5870","eclipse",{{-.3,.55,.1,.5,.2,.5},{.3,.58,-.08,.5,.2,.5},{.02,.6,.3,.46,.18,.44},{.05,.62,-.3,.46,.18,.44},{-.2,.76,-.14,.44,.18,.42},{.22,.78,.14,.44,.18,.42},{0,.92,0,.5,.17,.48}}},
 DragonFruit={9.4,10.2,"3E8957","dragon",{{-.35,.66,0,.62,.36,.62},{.34,.7,.06,.6,.38,.6},{.02,.82,-.2,.6,.34,.58},{-.04,.62,.22,.55,.34,.55}}},
}

local function piece(parent,name,frame,size,color,shape)
 local part=Instance.new("Part")
 part.Name=name;part.Size=size;part.CFrame=frame;part.Color=color
 part.Shape=shape or Enum.PartType.Ball
 part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
 part.CastShadow=name=="Growth"
 part.Parent=parent
 return part
end

local function branch(parent,frame,a,b,width,name)
 local center=(a+b)/2
 local axis=(b-a).Unit
 local cross=math.abs(axis.Y)>.98 and V.zAxis or V.yAxis
 local localFrame=CF.fromMatrix(center,axis,cross:Cross(axis).Unit)
 local part=piece(parent,name or "Growth",frame*localFrame,V.new((b-a).Magnitude,width,width),bark,Enum.PartType.Cylinder)
 part.Material=Enum.Material.Wood
 return part
end

local function fruit(parent,crop,form,frame,scale,detail,compact)
 local tint=hex(crop.Color)
 local function add(x,y,z,w,h,d,color,angle,shape,material,turn)
  if compact and #detail>=6 then return end
  local part=piece(parent,"Fruit",frame*CF.new(V.new(x,y,z)*scale)*(turn or CF.Angles(0,0,angle or 0)),V.new(w,h,d)*scale,color or tint,shape)
  if material then part.Material=material end
  if #detail>0 then part:SetAttribute("FruitDetail",true) end
  table.insert(detail,part)
 end
 local light=tint:Lerp(hex("FFF1B2"),.29)
 local dark=tint:Lerp(hex("30243F"),.31)
 local function stem(y)
  add(.04,y,0,.09,.28,.09,bark,-.28,Enum.PartType.Block)
  add(.21,y+.07,.02,.37,.1,.19,hex("779B43"),.33)
 end
 if form=="aggregate" or form=="longAggregate" then
  local stretch=form=="longAggregate" and 1.28 or .92
  add(0,0,0,.62,.83*stretch,.65,dark)
  for i=0,5 do
   local angle=i*math.pi/3
   add(math.cos(angle)*.245,((i%2)-.5)*.37*stretch,math.sin(angle)*.245,.34,.39*stretch,.34,i%3==0 and light or tint)
  end
  add(0,.35*stretch,0,.29,.3,.29,tint)
 elseif form=="currant" or form=="spray" then
  local spray=form=="spray"
  local points={}
  for i=0,4 do
   local point=V.new((i%2==0 and -1 or 1)*(spray and (.48-i*.075) or (.22-i*.022)),.46-i*.19,i%2==0 and .08 or -.07)
   add(point.X,point.Y,point.Z,spray and .31 or .43,spray and .31 or .43,.36,i%2==0 and tint or light)
   table.insert(points,point)
  end
  local function stemBetween(a,b)
   local stemPart=branch(parent,frame,a*scale,b*scale,.065*scale,"Fruit")
   stemPart:SetAttribute("FruitDetail",true)
   table.insert(detail,stemPart)
  end
  stemBetween(V.new(0,points[1].Y,0),V.new(0,points[#points].Y,0))
  for _,point in points do
   stemBetween(V.new(0,point.Y,0),point)
  end
 elseif form=="moon" then
  -- A pale glowing orb with a crescent of shadow and two small moons beside it.
  add(0,0,0,.92,.92,.92,tint,0,nil,Enum.Material.Neon)
  add(.2,-.1,.32,.74,.74,.3,tint:Lerp(hex("2C3F78"),.62))
  add(.4,.34,.06,.34,.34,.34,light,0,nil,Enum.Material.Neon)
  add(-.36,.38,.02,.24,.24,.24,light,0,nil,Enum.Material.Neon)
  add(.05,-.56,0,.2,.2,.2,hex("FFFFFF"),0,nil,Enum.Material.Neon)
 elseif form=="ember" then
  -- A charred husk split open to show glowing coals and a small flame.
  local husk=hex("34262A")
  add(0,0,0,.94,.84,.9,husk)
  add(0,.04,.44,.5,.1,.08,tint,0,Enum.PartType.Block,Enum.Material.Neon)
  add(-.2,-.2,.4,.3,.09,.08,tint,.5,Enum.PartType.Block,Enum.Material.Neon)
  add(.24,.2,.38,.28,.09,.08,tint,-.6,Enum.PartType.Block,Enum.Material.Neon)
  add(0,.52,0,.3,.5,.3,tint,0,nil,Enum.Material.Neon)
  add(.02,.6,.02,.17,.34,.17,hex("FFD45A"),.2,nil,Enum.Material.Neon)
 elseif form=="crystal" then
  -- A faceted pear: two cut gems stacked on a glowing core, with shards on the side.
  local facets=CF.Angles(.62,.785,.62)
  add(0,-.12,0,.82,.82,.82,tint,0,Enum.PartType.Block,Enum.Material.Ice,facets)
  add(0,-.08,0,.5,.5,.5,hex("FFFFFF"),0,Enum.PartType.Block,Enum.Material.Neon,CF.Angles(.9,.3,.5))
  add(0,.5,0,.5,.5,.5,light,0,Enum.PartType.Block,Enum.Material.Ice,facets)
  add(.42,-.2,.08,.2,.58,.2,light,0,Enum.PartType.Block,Enum.Material.Neon,CF.Angles(.3,.4,-.5))
  add(-.4,-.3,.1,.17,.46,.17,tint,0,Enum.PartType.Block,Enum.Material.Neon,CF.Angles(-.2,.3,.55))
  stem(.82)
 elseif form=="dragon" then
  -- A hot pink fruit wrapped in green scales that flare away from the skin.
  add(0,0,0,1.02,1.26,1.02,tint)
  for i=0,7 do
   local angle=i*math.pi/4
   local lower=i%2==0
   local turn=CF.Angles(0,-angle,0)*CF.Angles(0,0,lower and .62 or .98)
   add(math.cos(angle)*.44,lower and -.22 or .26,math.sin(angle)*.44,.5,.09,.22,lower and hex("6DBF4A") or hex("A6DF5C"),0,Enum.PartType.Block,nil,turn)
  end
  add(0,.68,0,.26,.26,.26,hex("6DBF4A"),0,nil)
  stem(.74)
 elseif form=="eclipse" then
  -- A golden sun: a glowing gold orb in a brighter corona, with amber bands, four flares and white sparks.
  local gold=hex("FFC93C")
  local pale=hex("FFEFA8")
  add(0,0,0,1.1,1.1,1.1,gold,0,nil,Enum.Material.Neon)
  add(0,0,-.14,1.65,1.65,.32,pale,0,nil,Enum.Material.Neon)
  add(0,0,.02,1.18,.2,1.18,hex("FF9F1C"),0,nil,Enum.Material.Neon)
  for i=0,3 do
   local angle=i*math.pi/2+math.pi/4
   add(math.cos(angle)*.92,math.sin(angle)*.92,-.12,.14,.8,.14,pale,angle-math.pi/2,Enum.PartType.Block,Enum.Material.Neon)
  end
  add(-.22,.26,.5,.18,.18,.18,hex("FFFFFF"),0,nil,Enum.Material.Neon)
  add(.28,-.14,.48,.11,.11,.11,hex("FFFFFF"),0,nil,Enum.Material.Neon)
 elseif form=="bloodOrange" then
  add(0,0,0,1.1,1.02,1.06,tint)
  add(-.22,-.12,.35,.52,.58,.31,hex("BA394E"),-.27)
  add(.18,.2,.42,.28,.21,.16,light,.2)
  stem(.49)
 elseif form=="sapote" then
  add(0,0,0,1.17,.81,1.14,tint)
  add(0,.29,0,.8,.23,.75,hex("566841"))
  for i=0,3 do
   local angle=i*math.pi/2
   add(math.cos(angle)*.3,.36,math.sin(angle)*.3,.29,.13,.25,hex("405435"))
  end
  stem(.43)
 elseif form=="bean" then
  add(0,-.13,0,.45,1.49,.52,tint,-.21)
  for i=0,4 do
   local y=.49-i*.295
   add(y*.21,y-.16,.14,.48,.4,.5,i%2==0 and tint or dark,-.21)
  end
  add(-.09,-.78,.11,.15,.24,.16,dark,-.41)
  stem(.63)
 elseif form=="cherry" then
  add(-.26,-.13,.07,.57,.55,.56,tint)
  add(.27,.04,-.04,.55,.56,.55,dark)
  add(-.12,.29,.02,.07,.67,.07,bark,-.43,Enum.PartType.Block)
  add(.19,.35,0,.07,.53,.07,bark,.38,Enum.PartType.Block)
  add(.18,.64,0,.53,.1,.23,hex("779B43"),.35)
 elseif form=="star" then
  for i=0,4 do
   local angle=i*2*math.pi/5
   local part=piece(parent,"Fruit",frame*CF.Angles(0,angle,0)*CF.new(0,0,.19*scale),V.new(.29,1,.52)*scale,i%2==0 and tint or light)
   if i>0 then part:SetAttribute("FruitDetail",true) end
   table.insert(detail,part)
  end
 else
  local shapes={blue={.93,.72,.91},goose={.77,.86,.74},honey={.68,1.12,.67},apple={1.04,.89,1},pear={.86,.81,.82},stone={.98,.94,.91},orange={1,.97,1},lychee={.84,.85,.85},plum={.81,1.04,.83},pomegranate={1,.89,.96},mango={.81,1.17,.72},guava={.83,.98,.82}}
  local s=shapes[form]
  add(0,0,0,s[1],s[2],s[3],form=="mango" and light or tint,form=="mango" and -.36 or 0)
  if form=="pear" then add(0,.39,0,.55,.71,.56,tint);stem(.75)
  elseif form=="blue" then
   add(0,.35,0,.31,.1,.29,dark)
   add(0,.39,0,.16,.07,.19,light)
  elseif form=="honey" then add(.02,-.51,.04,.26,.08,.24,dark)
  elseif form=="goose" then
   for _,x in {-.23,0,.23} do add(x,.02,.32-math.abs(x)*.45,.06,.65,.045,light,-x) end
  elseif form=="lychee" then
   for i=0,5 do local a=i*math.pi/3;add(math.cos(a)*.32,(i%2-.5)*.34,math.sin(a)*.32,.22,.21,.22,i%2==0 and light or tint) end
  elseif form=="pomegranate" then
   for _,x in {-.14,0,.14} do add(x,.46,.04,.15,.22,.19,dark,-x*2) end
  else
   if form=="stone" or form=="plum" or form=="mango" then add(.16,.05,.29,.45,.68,.27,form=="mango" and tint or light,-.24) end
   if form=="orange" or form=="guava" or form=="apple" then add(-.18,.13,.39,.28,.27,.17,light) end
   stem(.49)
  end
 end
end

function Woody.Produce(model,crop)
 local profile=profiles[crop.Id]
 fruit(model,crop,profile[4],CF.new(),1,{})
end

local surfaceTrees={BloodOrange=true,BlackSapote=true,IceCreamBean=true,CrystalPear=true,DragonFruit=true,EclipseTree=true}
local lean={BloodOrange=.14,BlackSapote=-.09,IceCreamBean=.18,CrystalPear=-.1,DragonFruit=.16,Apricot=-.11,Peach=.1,Pomegranate=-.14,Guava=.14,Starfruit=-.08}

local function surfaceFruit(model,crop,frame,form,leaves,tint,index,outward,scale)
 local edge,attachment=-math.huge,nil
 for _,lobe in leaves do
  local center,radius=lobe[1],lobe[2]
  local drop=radius.Y*(.08+index%3*.25)
  local span=V.new(radius.X*outward.X,0,radius.Z*outward.Z).Magnitude
  local slice=math.sqrt(1-(drop/radius.Y)^2)
  local surface=center+V.new(radius.X^2*outward.X,0,radius.Z^2*outward.Z)*(slice/span)-V.yAxis*drop
  local support=surface:Dot(outward)
  if support>edge then
   edge=support
   attachment=surface:Lerp(center,.095)
  end
 end

 local right=V.new(-outward.Z,0,outward.X)
 for _,side in {-1,1} do
  local leafRoot=attachment+V.yAxis*.08
  local tip=leafRoot+outward*.37+right*(side*.5)+V.yAxis*(side==1 and .23 or .08)
  local length=(tip-leafRoot).Magnitude
  local leafFrame=CF.lookAt((leafRoot+tip)/2,tip,V.yAxis)
  piece(model,"Growth",frame*leafFrame,V.new(.29,.105,length),tint:Lerp(hex("C4D995"),side==1 and .32 or .14))
 end

 local position=attachment+(outward*.46-V.yAxis*.16)*scale
 local pieces={}
 fruit(model,crop,form,frame*CF.lookAt(position,position-outward),scale,pieces,false)
 -- The stem runs from inside the canopy to the first berry, including on sprays.
 local firstBerry=frame:PointToObjectSpace(pieces[1].CFrame.Position)
 local stalk=branch(model,frame,attachment,firstBerry,.075,"Fruit")
 stalk.Color=tint:Lerp(bark,.42)
 stalk:SetAttribute("FruitDetail",true)
 table.insert(pieces,stalk)
 for _,part in pieces do
  part:SetAttribute("FruitGroup",index+1)
  part:SetAttribute("FruitPivot",frame*attachment)
 end
 return pieces
end

-- Light flecks that make the last bushes and trees stand out; they stay on the plant all year.
local sparkle={
 Moonberry={"E8F3FF",.22},
 Emberberry={"FF8A2B",.22},
 CrystalPear={"CFF3FF",.34},
 DragonFruit={"FF5FA8",.4},
 EclipseTree={"FFD86B",.8},
}
local function sparkles(model,frame,crop,leaves)
 local spec=sparkle[crop.Id]
 if not spec then return end
 local tint=hex(spec[1])
 local count=0
 for _,leaf in leaves do
  local center,radius=leaf[1],leaf[2]
  for _=1,4 do
   count+=1
   local around=count*2.399
   local rise=.3+(count*37%10)/15
   local ring=math.sqrt(math.max(0,1-rise*rise))
   local direction=V.new(math.cos(around)*ring,rise,math.sin(around)*ring)
   local position=center+V.new(direction.X*radius.X,direction.Y*radius.Y,direction.Z*radius.Z)*1.02
   local fleck=piece(model,"Growth",frame*CF.new(position)*CF.Angles(around,around*.7,around*1.3),V.new(spec[2],spec[2],spec[2]),tint,Enum.PartType.Block)
   fleck.Material=Enum.Material.Neon
   fleck.CastShadow=false
  end
 end
end

-- The Eclipse Tree's crown: buttress roots, two tilted rings of light and drifting diamonds.
local function crown(model,frame,width,height)
 local gold,violet=hex("FFC93C"),hex("9D7CFF")
 for index=0,6 do
  local angle=index*2*math.pi/7+.3
  local outward=V.new(math.cos(angle),0,math.sin(angle))
  local root=branch(model,frame,outward*width*.04+V.yAxis*height*.12,outward*width*.19-V.yAxis*.3,width*.05)
  root.Color=bark:Lerp(hex("2B2038"),.4)
 end
 for ring=1,2 do
  local radius=width*(ring==1 and .58 or .46)
  local tilt=CF.Angles(ring==1 and .22 or -.3,ring*1.1,ring==1 and -.12 or .2)
  local centre=V.new(0,height*(ring==1 and .66 or .84),0)
  for index=0,27 do
   local angle=index*2*math.pi/28
   local bead=piece(model,"Growth",frame*CF.new(centre)*tilt*CF.new(math.cos(angle)*radius,0,math.sin(angle)*radius)*CF.Angles(0,-angle,0),V.new(.5,.3,1.3),ring==1 and gold or violet,Enum.PartType.Block)
   bead.Material=Enum.Material.Neon
   bead.CastShadow=false
  end
 end
 for index=0,9 do
  local angle=index*2.4+.4
  local radius=width*(.62+(index%3)*.05)
  local position=V.new(math.cos(angle)*radius,height*(.5+(index*37%10)/16),math.sin(angle)*radius)
  local diamond=piece(model,"Growth",frame*CF.new(position)*CF.Angles(.7,angle,.7),V.new(.85,.85,.85),index%2==0 and gold or violet,Enum.PartType.Block)
  diamond.Material=Enum.Material.Neon
  diamond.CastShadow=false
 end
end

function Woody.Plant(model,crop,frame,ripe)
 local width,height,green,form,lobes=table.unpack(profiles[crop.Id])
 local tree=crop.Category=="Saplings"
 local tint=hex(green)
 local leaves={}
 local trunk
 local trunkX=width*(lean[crop.Id] or 0)
 if tree then
  trunk=branch(model,frame,V.zero,V.new(trunkX,height*.71,0),width*.085)
 end
 for index,lobe in lobes do
  local x,y,z,w,h,d=table.unpack(lobe)
  local center=V.new(x*width,y*height,z*width)
  local size=V.new(w*width,h*height,d*width)
  local shade=tint:Lerp(index%2==0 and hex("B3CB72") or hex("304C36"),index==1 and 0 or .23)
  branch(model,frame,V.new(trunkX*.58,tree and height*.42 or 0,0),center,width*(tree and .045 or .037))
  piece(model,"Growth",frame*CF.new(center),size,shade)
  table.insert(leaves,{center,size/2})
 end
 sparkles(model,frame,crop,leaves)
 if crop.Id=="EclipseTree" then crown(model,frame,width,height) end
 local count=crop.Id=="EclipseTree" and 10 or 6
 for index=0,count-1 do
  local angle=2*math.pi*index/count+math.pi/13
  local outward=V.new(math.cos(angle),0,math.sin(angle))
  if not tree or surfaceTrees[crop.Id] then
   local berries=surfaceFruit(model,crop,frame,form,leaves,tint,index,outward,tree and (crop.Id=="EclipseTree" and 2.1 or 1.05) or .69)
   if not ripe then for _,part in berries do part.Transparency=1 end end
   continue
  end
  local edge,best=-math.huge,nil
  for _,lobe in leaves do
   local center,radius=lobe[1],lobe[2]
   local support=center:Dot(outward)+V.new(radius.X*outward.X,0,radius.Z*outward.Z).Magnitude
   if support>edge then edge,best=support,lobe end
  end
  local size=.78
  local center=best[1]
  local lip=center+outward*(edge-center:Dot(outward)+size*.14)
  local position=lip-V.yAxis*(best[2].Y*(.52+index%3*.19))
  local pieces={}
  local hang=frame*CF.lookAt(position,position-outward)
  fruit(model,crop,form,hang,size,pieces,not ripe)
  for _,part in pieces do part:SetAttribute("FruitGroup",index+1);part:SetAttribute("FruitPivot",hang.Position) end
  local top=center:Lerp(lip,.78)
  local stalk=branch(model,frame,top,position+V.yAxis*size*.25,.075,"Fruit")
  stalk:SetAttribute("FruitDetail",true)
  stalk:SetAttribute("FruitGroup",index+1);stalk:SetAttribute("FruitPivot",frame*top)
  table.insert(pieces,stalk)
  if not ripe then
   for _,part in pieces do part.Transparency=1 end
  end
 end
 return trunk
end

return Woody
