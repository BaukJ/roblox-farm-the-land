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
 local function add(x,y,z,w,h,d,color,angle,shape)
  if compact and #detail>=6 then return end
  local part=piece(parent,"Fruit",frame*CF.new(V.new(x,y,z)*scale)*CF.Angles(0,0,angle or 0),V.new(w,h,d)*scale,color or tint,shape)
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
  for i=0,4 do
   local x=(i%2==0 and -1 or 1)*(spray and (.48-i*.075) or (.22-i*.022))
   add(x,.46-i*.19,i%2==0 and .08 or -.07,spray and .31 or .43,spray and .31 or .43,.36,i%2==0 and tint or light)
  end
  add(0,.31,0,.085,.68,.085,hex("947C46"),.2,Enum.PartType.Block)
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

local lean={Apricot=-.11,Peach=.1,Pomegranate=-.14,Guava=.14,Starfruit=-.08}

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
 local count=6
 for index=0,count-1 do
  local angle=2*math.pi*index/count+math.pi/13
  local outward=V.new(math.cos(angle),0,math.sin(angle))
  local edge,best=-math.huge,nil
  for _,lobe in leaves do
   local center,radius=lobe[1],lobe[2]
   local support=center:Dot(outward)+V.new(radius.X*outward.X,0,radius.Z*outward.Z).Magnitude
   if support>edge then edge,best=support,lobe end
  end
  local size=tree and .78 or .59
  local center=best[1]
  local lip=center+outward*(edge-center:Dot(outward)+size*.14)
  local drop=best[2].Y*(tree and (.52+index%3*.19) or (.04+index%3*.21))
  local position=lip-V.yAxis*drop
  local attachment
  if not tree then
   -- Place berries on the actual surface at their height, where the lobe narrows.
   local radius=best[2]
   local horizontal=V.new(radius.X*outward.X,0,radius.Z*outward.Z).Magnitude
   local slice=math.sqrt(1-(drop/radius.Y)^2)
   local surface=center+V.new(radius.X^2*outward.X,0,radius.Z^2*outward.Z)*(slice/horizontal)-V.yAxis*drop
   attachment=surface:Lerp(center,.13)
   position=surface+outward*size*.23
  end
  local pieces={}
  local hang=frame*CF.lookAt(position,position-outward)
  fruit(model,crop,form,hang,size,pieces,not ripe)
  local top=attachment or center:Lerp(lip,.78)
  if attachment then
   for _,part in pieces do part:SetAttribute("FruitPivot",frame*top) end
  end
  local tip=tree and position+V.yAxis*size*.25 or position
  local stalk=branch(model,frame,top,tip,tree and .075 or .055,"Fruit")
  stalk.Color=tree and bark or tint:Lerp(bark,.46)
  stalk:SetAttribute("FruitDetail",true)
  if attachment then stalk:SetAttribute("FruitPivot",frame*top) end
  table.insert(pieces,stalk)
  if not ripe then
   for _,part in pieces do part.Transparency=1 end
  end
 end
 return trunk
end

return Woody
