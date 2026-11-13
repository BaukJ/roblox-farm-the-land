-- Small articulated rigs with hand-built village clothes and faces.
local Child={}
function Child.Create(def,parent)
 local model=Instance.new("Model");model.Name=def.Name
 model:SetAttribute("VillageChild",true)
 local groups={}
 local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
 local skin=rgb(table.unpack(def.Skin))
 local hair=rgb(table.unpack(def.Hair))
 local coat=rgb(table.unpack(def.Coat))
 local trim=rgb(table.unpack(def.Trim))
 local linen=rgb(242,223,185)
 local trousers=coat:Lerp(rgb(29,32,45),.7)
 local leather=rgb(83,54,42)
 local dark=rgb(39,32,37)
 local function part(group,name,size,offset,color,shape,angle)
  local p=Instance.new("Part")
  p.Name=name;p.Size=size*def.Scale;p.Color=color
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
  p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
  if shape then p.Shape=shape end
  local localFrame=CFrame.new(offset*def.Scale)*(angle or CFrame.identity)
  groups[group]=groups[group] or {}
  table.insert(groups[group],{Part=p,Frame=localFrame})
  p.Parent=model
  return p
 end
 local ball=Enum.PartType.Ball
 local function block(g,n,x,y,z,w,h,d,c)
  return part(g,n,Vector3.new(w,h,d),Vector3.new(x,y,z),c)
 end
 local function round(g,n,x,y,z,w,h,d,c,angle)
  return part(g,n,Vector3.new(w,h,d),Vector3.new(x,y,z),c,ball,angle)
 end
 round("Body","Tailored jacket",0,.48,0,1.30,1.39,.76,coat)
 block("Body","Jacket hem",0,.01,0,1.01,.18,.67,coat:Lerp(dark,.18))
 block("Body","Jacket seam",0,.46,-.379,.045,.71,.028,coat:Lerp(dark,.26))
 round("Body","Scarf collar",0,1.12,0,.80,.28,.70,trim)
 round("Body","Scarf knot",-.23,1.04,-.31,.34,.29,.24,trim)
 block("Scarf","Scarf tail",0,0,.29,.27,.075,.62,trim)
 block("Scarf","Woven scarf edge",0,0,.56,.28,.077,.08,linen)
 for _,y in {.31,.55,.79} do round("Body","Wooden button",.12,y,-.385,.09,.09,.05,linen) end
 if def.Scale==1 then
  round("Body","Trail satchel",.48,.34,.28,.57,.61,.46,leather)
  round("Body","Satchel flap",.49,.51,.40,.54,.23,.34,trim:Lerp(leather,.6))
  part("Body","Satchel strap",Vector3.new(.12,1.07,.075),Vector3.new(0,.63,-.382),leather,nil,CFrame.Angles(0,0,.58))
 else
  for _,x in {-.38,.38} do
   block("Body","Overall strap",x,.66,-.33,.13,.79,.09,trousers)
   round("Body","Strap clasp",x,.44,-.39,.13,.13,.06,linen)
  end
  round("Body","Patch pocket",0,.2,-.31,.60,.37,.20,trousers)
 end

 round("Head","Face",0,0,0,1.28,1.20,1.06,skin)
 round("Head","Hair crown",0,.29,.12,1.35,.83,1.12,hair)
 round("Head","Nose",0,-.05,-.51,.17,.18,.16,skin:Lerp(trim,.09))
 for _,side in {-1,1} do
  round("Head","Ear",side*.615,-.04,.015,.23,.32,.29,skin)
  round("Head","Cheek",side*.35,-.16,-.453,.22,.12,.064,skin:Lerp(rgb(219,112,96),.34))
  round("Head","Eye",side*.236,.084,-.488,.21,.19,.098,linen)
  round("Head","Iris",side*.23,.082,-.532,.12,.145,.052,dark)
  round("Head","Catchlight",side*.23-.023,.117,-.556,.045,.045,.022,Color3.new(1,1,1))
  round("Head","Brow",side*.234,.228,-.477,.22,.047,.068,hair,CFrame.Angles(0,0,side*-.1))
  for i=1,3 do round("Head","Freckle",side*(.26+i*.043),-.095+(i%2)*.03,-.50+i*.009,.024,.024,.025,leather) end
 end
 round("Head","Smile",0,-.255,-.488,.28,.125,.08,leather)
 round("Head","Smile highlight",0,-.237,-.526,.18,.038,.024,linen)
 if def.Scale==1 then
  for i=1,5 do
   round("Head","Swept lock",(i-3)*.204,.40+math.sin(i)*.09,-.29,.40,.39,.51,hair:Lerp(trim,i*.019),CFrame.Angles(0,0,.43))
  end
  round("Head","Headband",0,.36,.04,1.37,.12,1.16,trim)
 else
  for i=1,5 do
   round("Head","Copper curl",(i-3)*.22,.43+math.sin(i)*.08,-.31,.34,.37,.41,hair:Lerp(trim,i*.043))
  end
  for _,side in {-1,1} do
   round("Head","Hair tie",side*.55,.0,.30,.33,.28,.32,trim)
   round("Head","Pigtail",side*.67,-.24,.35,.42,.66,.45,hair,CFrame.Angles(0,0,side*.28))
  end
 end
 for _,side in {"L","R"} do
  round(side.."Arm","Sleeve",0,-.25,0,.44,.65,.47,coat)
  round(side.."Forearm","Cuff",0,-.02,0,.38,.21,.40,linen)
  round(side.."Forearm","Forearm",0,-.20,0,.31,.44,.34,skin)
  round(side.."Forearm","Mitten",0,-.42,-.018,.33,.29,.36,skin)
  round(side.."Thigh","Trouser leg",0,-.40,0,.48,1.12,.52,trousers)
  round(side.."Shin","Knee",0,0,0,.41,.40,.46,trousers)
  round(side.."Shin","Trouser cuff",0,-.37,0,.40,.89,.45,trousers)
  block(side.."Shin","Knee patch",0,-.08,-.23,.29,.25,.055,coat)
  round(side.."Foot","Ankle boot",0,.07,-.075,.45,.45,.66,leather)
  round(side.."Foot","Toe cap",0,-.06,-.275,.46,.24,.40,dark)
  round(side.."Foot","Boot sole",0,-.14,-.13,.48,.14,.73,dark)
  for _,z in {-.11,-.19} do block(side.."Foot","Boot lace",0,.15,z,.26,.045,.034,linen) end
 end
 model.Parent=parent
 return {Model=model,Groups=groups,Scale=def.Scale}
end

function Child.Pose(rig,frame,pace,distance,time,look,bank)
 local scale=rig.Scale
 local function offset(x,y,z) return CFrame.new(x*scale,y*scale,z*scale) end
 local stride=distance/(4.65*scale)*math.pi*2
 local bounce=(math.abs(math.sin(stride))*.11-.04)*pace
 local hip=frame*offset(0,1.91+bounce,0)
 local sway=math.sin(stride)*pace
 local body=hip*CFrame.Angles(-.16*pace,sway*.10,bank+sway*.047)
 local transforms={
  Body=body,
  Head=body*offset(0,1.63,0)*CFrame.Angles(.14*pace,look,-sway*.06),
  Scarf=body*offset(0,1.10,.25)*CFrame.Angles(.42*(1-pace)+.18*math.sin(time*12)*pace,sway*.2,0),
 }
 for side,sign in {L=-1,R=1} do
  local phase=stride+(sign==1 and math.pi or 0)
  local swing=math.sin(phase)
  local lift=math.max(0,math.cos(phase))
  local thigh=.73*swing*pace
  local knee=-1.21*lift*pace
  local arm=body*offset(sign*.68,.96,0)*CFrame.Angles(-swing*.72*pace+.10,0,sign*.16)
  transforms[side.."Arm"]=arm
  transforms[side.."Forearm"]=arm*offset(0,-.52,0)*CFrame.Angles(.14+.97*pace,0,0)
  local upper=hip*offset(sign*.29,0,0)*CFrame.Angles(thigh,0,0)
  local lower=upper*offset(0,-.85,0)*CFrame.Angles(knee,0,0)
  transforms[side.."Thigh"]=upper
  transforms[side.."Shin"]=lower
  transforms[side.."Foot"]=lower*offset(0,-.85,0)*CFrame.Angles(-thigh-knee-.25*lift*pace,0,0)
 end
 for group,parts in rig.Groups do
  local transform=transforms[group]
  for _,piece in parts do piece.Part.CFrame=transform*piece.Frame end
 end
end
return Child
