-- One model family for the workshop, part pictures, bag and owner-local machines.
local Model={}
function Model.Populate(world,build,api,config)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum
 local Config=config or require(script.Parent.Config)
 local steel=C.fromRGB(149,170,180);local dark=C.fromRGB(31,42,48);local brass=C.fromRGB(217,162,65)
 local head=Config.Heads[build.Head];local tier=head.Strength-1
 local paint=Config.Pickaxes[Config.PickaxeOrder[tier]].Color
 local engine=table.find(Config.EngineOrder,build.Engine) or 1
 local basket=table.find(Config.BasketOrder,build.Basket) or 1
 local double=build.Frame=="F2";local frameColor=double and C.fromRGB(161,109,51) or C.fromRGB(55,86,96)
 local function piece(component,name,size,pos,color,shape,material)
  local p=I.new("Part");p.Name=name;p.Size=size;p.CFrame=CF.new(pos);p.Color=color;p.Material=material or E.Material.Metal
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=true;p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth
  p:SetAttribute("Component",component);if shape then p.Shape=shape end;p.Parent=world;return p
 end
 local function cylinder(component,name,size,pos,color,axis)
  local p=piece(component,name,size,pos,color,E.PartType.Cylinder)
  if axis=="Z" then p.CFrame*=CF.Angles(0,math.pi/2,0) end;return p
 end
 piece("Frame","Armoured chassis",V.new(4.3,.5,5),V.new(0,.7,.15),frameColor)
 piece("Frame","Front bumper",V.new(4.5,.32,.4),V.new(0,.85,-2.3),steel)
 piece("Frame","Rear bumper",V.new(4.5,.32,.4),V.new(0,.85,2.6),steel)
 for _,x in {-2.1,2.1} do
  piece("Frame","Crawler track",V.new(.72,.85,5.3),V.new(x,.55,.15),dark,nil,E.Material.DiamondPlate)
  for z=-2,2,1.35 do cylinder("Frame","Track roller",V.new(.78,.66,.66),V.new(x,.6,z),steel) end
  for z=-2.2,2.4,.58 do piece("Frame","Track cleat",V.new(.86,.12,.24),V.new(x,1.02,z),steel) end
 end
 for _,x in {-1.65,1.65} do for _,z in {-1.8,2.1} do
  cylinder("Frame","Brass chassis bolt",V.new(.18,.18,.18),V.new(x,1,z),brass)
 end end
 if double then
  piece("Frame","Twin cross brace",V.new(3.6,.28,.7),V.new(0,1.1,-1.9),brass)
  for _,x in {-.72,.72} do cylinder("Frame","Twin spindle socket",V.new(.4,.75,.75),V.new(x,1.45,-1.9),steel,"Z") end
 end
 local centers=double and {-.72,.72} or {0}
 local radius=double and .62 or .83
 for _,x in centers do
  piece("Head","Drill support",V.new(.48,1.4,.65),V.new(x,1.65,-1.65),steel)
  cylinder("Head","Spindle housing",V.new(1.1,radius*1.6,radius*1.6),V.new(x,2.3,-2.05),dark,"Z")
  for i=1,4 do
   local d=radius*2*(1-(i-1)*.22)
   local p=cylinder("Head","Drill cutter "..i,V.new(.5,d,d),V.new(x,2.3,-2.7-(i-1)*.35),paint,"Z")
   p:SetAttribute("Spindle",x);p:SetAttribute("Rotating",true)
  end
  for i=1,8 do
   local a=i*math.pi/4
   local p=piece("Head","Carbide cutter tooth",V.new(.18,.28,.38),V.new(x+math.sin(a)*radius,2.3+math.cos(a)*radius,-2.9),tier>14 and C.fromRGB(173,235,247) or brass)
   p.CFrame*=CF.Angles(0,0,-a);p:SetAttribute("Spindle",x);p:SetAttribute("Rotating",true)
  end
  local tip=piece("Head","Diamond pilot tip",V.new(.18,.18,.28),V.new(x,2.3,-4.02),tier>14 and C.fromRGB(191,250,255) or steel)
  tip:SetAttribute("Spindle",x);tip:SetAttribute("Rotating",true)
 end
 local motorColor=({C.fromRGB(63,119,139),C.fromRGB(152,86,51),C.fromRGB(65,134,100),C.fromRGB(97,88,161),C.fromRGB(52,145,169)})[math.ceil(engine/2)]
 piece("Engine","Engine block",V.new(2.1,1.6,2),V.new(-.65,1.8,.25),motorColor)
 for i=1,4 do piece("Engine","Cooling fin",V.new(2.27,.1,2.15),V.new(-.65,1.1+i*.34,.25),steel) end
 cylinder("Engine","Flywheel",V.new(.3,1.15,1.15),V.new(-1.8,1.9,.25),brass)
 piece("Engine","Exhaust",V.new(.28,1.3+engine*.035,.28),V.new(-1.25,3,.7),dark)
 piece("Engine","Exhaust rain cap",V.new(.6,.15,.6),V.new(-1.25,3.75+engine*.0175,.7),steel)
 piece("Engine","Fuel tank",V.new(1.3,.65,1.3),V.new(-1,1.5,1.9),motorColor)
 piece("Engine","Fuel filler cap",V.new(.3,.15,.3),V.new(-1,1.9,1.9),brass)
 for i=1,math.ceil(engine/2) do piece("Engine","Power stripe",V.new(.11,.6,.06),V.new(-1.35+i*.23,1.9,-.79),brass) end
 local basketColor=basket<=2 and C.fromRGB(153,104,57) or ({C.fromRGB(152,164,168),C.fromRGB(179,111,67),C.fromRGB(74,107,127),C.fromRGB(131,153,166)})[math.clamp(math.ceil((basket-2)/2),1,4)]
 local material=basket<=2 and E.Material.WoodPlanks or E.Material.Metal
 local height=1.1+basket*.055
 piece("Basket","Basket base",V.new(1.55,.18,2),V.new(1.1,1.1,1.45),basketColor,nil,material)
 for _,x in {.32,1.88} do piece("Basket","Basket side",V.new(.12,height,2),V.new(x,1.2+height/2,1.45),basketColor,nil,material) end
 for _,z in {.45,2.45} do piece("Basket","Basket end",V.new(1.68,height,.12),V.new(1.1,1.2+height/2,z),basketColor,nil,material) end
 for _,x in {.3,1.9} do for _,z in {.4,2.5} do piece("Basket","Basket corner brace",V.new(.16,height+.2,.16),V.new(x,1.2+height/2,z),steel) end end
 for _,z in {.4,2.5} do piece("Basket","Basket rim",V.new(1.8,.14,.18),V.new(1.1,1.25+height,z),brass) end
 return world
end
return Model
