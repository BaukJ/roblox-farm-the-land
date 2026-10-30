-- Layered, jewel-set crown art, shared by the board, nameplates and HUD.
local Crown={}
function Crown.Create(parent,rank,api)
 api=api or {};local I=api.Instance or Instance;local U=api.UDim2 or UDim2;local RGB=api.Color3 or Color3
 local palettes={
  {RGB.fromRGB(243,186,51),RGB.fromRGB(255,235,147),RGB.fromRGB(133,76,20)},
  {RGB.fromRGB(181,204,224),RGB.fromRGB(246,253,255),RGB.fromRGB(79,106,135)},
  {RGB.fromRGB(187,112,65),RGB.fromRGB(255,199,143),RGB.fromRGB(103,52,32)}
 }
 local c=palettes[rank] or palettes[1]
 local f=I.new("Frame");f.Name="Crown";f.Size=U.fromScale(1,1);f.BackgroundTransparency=1;f.Parent=parent
 local function block(name,x,y,w,h,color,rotation,round)
  local p=I.new("Frame");p.Name=name;p.Size=U.fromScale(w,h);p.Position=U.fromScale(x,y);p.Rotation=rotation or 0;p.BackgroundColor3=color;p.BorderSizePixel=0;p.Parent=f
  if round then local r=I.new("UICorner");r.CornerRadius=(api.UDim or UDim).new(round,0);r.Parent=p end
  return p
 end
 -- Dark bevel behind each raised point gives a single crisp silhouette.
 for _,point in {{.13,.25,-28},{.39,.1,0},{.65,.25,28}} do
  block("Point bevel",point[1]-.025,point[2]-.02,.27,.5,c[3],point[3])
  block("Polished point",point[1],point[2],.22,.46,c[1],point[3])
 end
 block("Crown body bevel",.07,.5,.86,.35,c[3],0,.12)
 block("Crown body",.1,.49,.8,.29,c[1],0,.1)
 block("Upper rim",.1,.52,.8,.055,c[2])
 block("Lower rim",.08,.78,.84,.08,c[2],0,.2)
 block("Band shadow",.12,.86,.76,.035,c[3])
 for _,x in {.25,.5,.75} do
  block("Jewel setting",x-.06,.59,.12,.13,c[3],45,.12)
  block("Emerald jewel",x-.037,.605,.074,.082,RGB.fromRGB(38,126,113),45,.12)
  block("Jewel glint",x-.025,.607,.023,.025,RGB.fromRGB(200,255,227),45)
 end
 for _,p in {{.095,.18},{.465,.035},{.835,.18}} do block("Pearl finial",p[1],p[2],.085,.085,c[2],0,1) end
 return f
end
return Crown
