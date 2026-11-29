-- One lightweight visual model for held tools and every inventory/shop preview.
-- IDs, strength, wear, prices and the native tool grip remain unchanged.
local Config=require(script.Parent.Config)
local Model={}
local function rgb(hex)
 return Color3.fromRGB(tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16))
end
-- Head, shaft, fittings, silhouette, span, side gems. Adjacent tiers deliberately contrast.
local designs={
 {"98704A","69452C","423D36","Timber",2.3,0},
 {"ED8B47","E3BE82","633C2F","Hook",2.6,0},
 {"BEC9D4","343B49","687C91","Hammer",2.8,0},
 {"CDA344","215E60","E7C978","Fork",2.7,0},
 {"D8EFF3","254875","7AB6D5","Crescent",3.0,0},
 {"494B57","963C42","DD6C54","Warspike",2.9,0},
 {"E7DED0","67447D","BCA3D6","Vented",3.1,0},
 {"2459CF","7D452B","F6BA71","Talon",3.15,0},
 {"E2E9F4","267A77","58E2CF","Arch",3.35,0},
 {"872F50","394B62","E5B2BD","Maul",3.2,0},
 {"C4E3CC","202D35","AEDE42","Pincer",3.4,0},
 {"9869D6","DBD9EF","554273","Trident",3.4,0},
 {"485563","6C3324","F39442","Cleaver",3.5,0},
 {"DAAE42","282E35","F7DF97","Saw",3.6,0},
 {"F7EEE2","8E366C","E876BC","Spear",3.65,0},
 {"26384B","193F41","48E6DF","Shards",3.8,1},
 {"30A289","5D2841","ED8BA5","Star",3.7,1},
 {"A7E9FA","4F4B81","E7C267","Jewel",3.9,1},
 {"E89BCD","35384F","EAE6F7","Crown",4.05,3},
 {"4D83DF","EEF1F6","9DF5F5","Wings",4.25,1},
 {"AD79F1","2E274A","F0CE76","Scepter",4.35,3},
 {"C4F7FF","1E2D43","FFD26C","Sovereign",4.65,3},
}
function Model.Style(kind)
 local pick=Config.Pickaxes[kind]
 if pick and pick.MiningXPMultiplier then
  return {Index=pick.Tier,Head=rgb("263042"),Shaft=rgb("18202D"),Trim=pick.Color,Form="Runeblade",Span=designs[pick.Tier][5]*1.18,Gems=0,Scale=1.12+pick.Tier*.008}
 end
 if kind=="Novice" then
  return {Index=3,Head=rgb("28474E"),Shaft=rgb("243032"),Trim=rgb("D9A650"),Form="NoviceCrescent",Span=3.35,Gems=0,Scale=1}
 end
 if kind=="Snow" then
  return {Index=5,Head=rgb("BBF0FF"),Shaft=rgb("214265"),Trim=rgb("DAF7FF"),Form="Snowflake",Span=3.35,Gems=0,Scale=1.04}
 end
 local index=table.find(Config.PickaxeOrder,kind) or 1
 local d=designs[index]
 return {Index=index,Head=rgb(d[1]),Shaft=rgb(d[2]),Trim=rgb(d[3]),Form=d[4],Span=d[5],Gems=d[6],Scale=1+(index-1)*.008}
end
function Model.Create(kind)
 local style=Model.Style(kind)
 local model=Instance.new("Model");model.Name="PickaxeAppearance"
 model:SetAttribute("Kind",kind);model:SetAttribute("Form",style.Form)
 local head,shaft,trim=style.Head,style.Shaft,style.Trim
 local metal=Enum.Material.Metal;local wood=Enum.Material.Wood
 local function part(name,size,cf,color,material,class,shape)
  local p=Instance.new(class or "Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material or metal
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Massless=true
  if shape then p.Shape=shape end
  p.Parent=model;return p
 end
 local function block(name,x,y,z,w,h,d,color,angle,material)
  return part(name,Vector3.new(w,h,d),CFrame.new(x,y,z)*CFrame.Angles(0,0,angle or 0),color,material)
 end
 local function cylinder(name,x,y,z,r,length,color,axis)
  local rotation=axis=="Z" and CFrame.Angles(0,math.pi/2,0) or CFrame.Angles(0,0,math.pi/2)
  return part(name,Vector3.new(length,r*2,r*2),CFrame.new(x,y,z)*rotation,color,metal,nil,Enum.PartType.Cylinder)
 end
 local function blade(name,x,y,w,h,angle,color)
  return part(name,Vector3.new(.36,h,w),CFrame.new(x,y,0)*CFrame.Angles(0,0,angle or 0)*CFrame.Angles(0,x<0 and math.pi/2 or -math.pi/2,0),color or head,metal,"WedgePart")
 end
 local length=3*style.Scale;local y=1.25;local half=style.Span/2
 cylinder("Shaft",0,0,0,.145,length,shaft)
 if style.Index==1 then model.Shaft.Material=wood end
 for i=0,3 do cylinder("GripWrap",0,-.95+i*.19,0,.18,.1,style.Index<5 and rgb("49372C") or trim) end
 cylinder("Pommel",0,-length/2,0,.22,.18,trim)
 block("HeadSocket",0,y,0,.55,.66,.57,trim)
 local form=style.Form
 if form=="Runeblade" then
  for _,side in {-1,1} do
   local width=half-.23
   block("Forged wing",side*width*.53,y+.06,0,width,.44,.54,head,-side*.23)
   blade("Bright cutting edge",side*(half-.22),y-.2,.83,.9,-side*.5,trim)
   blade("Raised crest",side*half*.43,y+.49,.5,.87,math.pi+side*.26,head)
   for _,face in {-1,1} do
    for mark=1,3 do
     block("Runic inlay",side*width*(.24+mark*.19),y+.18-mark*.07,face*.286,.08,.24,.035,trim,side*(.28+style.Index*.035),Enum.Material.Neon)
    end
   end
  end
  for _,face in {-1,1} do
   cylinder("Core setting",0,y,face*.31,.36,.14,head,"Z")
   block("Rune core",0,y,face*.42,.37,.37,.18,trim,math.pi/4,Enum.Material.Neon)
  end
  block("Shaft inlay",0,.35,.15,.07,.75,.04,trim,0,Enum.Material.Neon)
 elseif form=="NoviceCrescent" then
  local edge=rgb("9ABFC4")
  local crystal=rgb("55E9C1")
  for _,side in {-1,1} do
   block("Forged shoulder",side*.55,y+.07,0,.83,.37,.48,head,-side*.13)
   block("Swept steel",side*1.04,y-.08,0,.64,.32,.43,head,-side*.42)
   blade("Honed crescent tip",side*(half-.27),y-.34,.76,.58,-side*.43,edge)
   for _,face in {-1,1} do
    block("Brass inlay",side*.63,y+.09,face*.25,.66,.065,.048,trim,-side*.13)
   end
  end
  for _,face in {-1,1} do
   block("Crystal setting",0,y,face*.31,.49,.49,.12,trim,math.pi/4)
   block("Turquoise crystal",0,y,face*.39,.33,.33,.11,crystal,math.pi/4,Enum.Material.Neon)
  end
  cylinder("Brass grip collar",0,-.28,0,.19,.12,trim)
 elseif form=="Snowflake" then
  local ice=Enum.Material.Glass
  local glow=rgb("75DFFF")
  for _,side in {-1,1} do
   block("Silver spine",side*.72,y+.06,0,1.25,.27,.4,trim,-side*.22)
   blade("Glacier edge",side*(half-.35),y-.25,.96,1.04,-side*.32,head).Material=ice
   blade("Frost spur",side*.7,y+.46,.5,.84,math.pi+side*.25,head).Material=ice
   block("Frozen inlay",side*.74,y+.14,.22,.88,.06,.05,glow,-side*.22,Enum.Material.Neon)
  end
  for _,face in {-1,1} do
   cylinder("Silver medallion",0,y,face*.32,.32,.12,trim,"Z")
   for spoke=0,2 do
    block("Snowflake",0,y,face*.397,.045,.5,.05,glow,spoke*math.pi/3,Enum.Material.Neon)
   end
  end
 elseif form=="Timber" then
  block("RoughOakHead",0,y,0,1.5,.42,.43,head,.03,wood)
  for _,side in {-1,1} do local tip=blade("OakPickTip",side*.95,y-.12,.7,.5,-side*.2,head);tip.Material=wood end
  for _,x in {-.35,.35} do block("IronBinding",x,y,0,.12,.48,.5,trim) end
 elseif form=="Hook" then
  block("CopperShoulder",-.2,y,0,1.8,.45,.45,head)
  blade("SweptCopperBeak",.95,y-.22,.85,.75,-.38)
  block("HammerHeel",-1.04,y,0,.42,.62,.56,trim)
 elseif form=="Hammer" or form=="Maul" then
  block("Crossbar",0,y,0,style.Span-.4,.44,.48,head)
  block("HammerFace",-half+.15,y,0,.6,form=="Maul" and 1.0 or .7,.75,head)
  blade("Chisel",half-.45,y-.18,.85,.55,-.16,form=="Maul" and trim or head)
  if form=="Maul" then for _,z in {-.42,.42} do block("MaulPlate",-half+.15,y,z,.5,.75,.08,trim) end end
 elseif form=="Fork" or form=="Pincer" or form=="Trident" then
  block("Yoke",0,y+.08,0,style.Span-.8,.33,.45,head)
  for _,side in {-1,1} do
   blade("SplitProng",side*(half-.35),y-.35,.72,.95,side*.22)
   if form=="Pincer" then blade("InnerTalon",side*(half-.72),y-.55,.45,.65,-side*.4,trim) end
  end
  if form=="Trident" then blade("CrestSpike",0,y+.65,.5,.9,math.pi,trim) end
 elseif form=="Crescent" or form=="Talon" then
  for _,side in {-1,1} do
   block("SweptArm",side*.65,y-.04,0,1.0,.35,.4,head,-side*.2)
   blade("HookedTip",side*(half-.28),y-.4,.75,.9,-side*.42)
   if form=="Talon" then blade("RearClaw",side*.55,y+.38,.45,.6,math.pi+side*.35,trim) end
  end
 elseif form=="Warspike" or form=="Cleaver" then
  block("HeavyHead",-.22,y,0,style.Span-.65,.58,.6,head)
  blade("BroadEdge",half-.45,y-.2,form=="Cleaver" and 1.2 or .85,1.05,-.2,trim)
  if form=="Warspike" then blade("BackSpike",-half+.1,y+.2,.7,.9,math.pi+.45,head) end
 elseif form=="Vented" then
  block("NickelCore",0,y,0,style.Span,.36,.45,head)
  for _,x in {-.95,-.48,.48,.95} do block("CoolingFin",x,y,0,.17,.78,.55,trim,-.22) end
 elseif form=="Arch" then
  for _,side in {-1,1} do
   block("OpenTitaniumRail",side*.68,y+.26,0,1.05,.23,.42,head,side*.2)
   blade("TitaniumTip",side*(half-.35),y-.1,.9,.85,-side*.45)
  end
  block("InnerBrace",0,y-.24,0,1.75,.18,.4,trim)
 elseif form=="Saw" then
  block("CarbideSpine",0,y,0,style.Span,.34,.45,head)
  for i=-2,2 do blade("CarbideTooth",i*.55,y-.36,.4,.6,.15,style.Index%2==0 and trim or head) end
 elseif form=="Spear" then
  block("CeramicBar",0,y,0,2.45,.27,.4,head)
  for _,side in {-1,1} do blade("IvorySpear",side*(half-.45),y,.95,.7,side*math.pi/2,head) end
  blade("CeramicCrest",0,y+.52,.45,.75,math.pi,trim)
 elseif form=="Shards" or form=="Star" then
  block("CrystalMount",0,y,0,2.5,.36,.5,shaft)
  for _,side in {-1,1} do
   blade("CrystalEdge",side*1.15,y-.05,1.05,1.0,-side*.22,trim)
   blade("CrystalShard",side*.75,y+.52,.48,.92,math.pi+side*.25,head)
  end
  if form=="Star" then blade("StarCrest",0,y+.72,.7,.95,math.pi,trim) end
 else
  -- Jewelled late-game silhouettes: rising crowns, broad crystal wings and a gold crest.
  for _,side in {-1,1} do
   block("RoyalArm",side*.8,y+.12,0,1.35,.38,.5,trim,-side*.14)
   blade("DiamondBlade",side*(half-.4),y-.2,1.12,1.25,-side*.35,head)
   if form=="Crown" or form=="Scepter" then
    blade("CrownPoint",side*.82,y+.72,.5,1.2,math.pi+side*.2,head)
   elseif form=="Wings" then
    blade("CrystalWing",side*1.25,y+.53,1.05,.85,math.pi-side*.6,head)
   elseif form=="Sovereign" then
    blade("GoldenWing",side*.95,y+.65,.75,1.2,math.pi+side*.45,trim)
    blade("FloatingEdge",side*1.6,y+.25,.5,.85,-side*.25,head)
   end
  end
  if form~="Jewel" then blade("RoyalCrest",0,y+.85,.58,1.15,math.pi,form=="Sovereign" and head or trim) end
 end
 -- Visible on both broad sides, with a metal bezel and a faceted luminous core.
 if style.Gems>0 then
  for _,side in {-1,1} do
   cylinder("GemBezel",0,y,side*.33,.36,.13,trim,"Z")
   local gem=block("SideGem",0,y,side*.43,.46,.46,.22,style.Gems>1 and head or trim,math.pi/4,Enum.Material.Neon)
   gem.Reflectance=.15
   if style.Gems==3 then for _,x in {-.72,.72} do block("WingGem",x,y+.22,side*.3,.26,.26,.16,head,math.pi/4,Enum.Material.Neon) end end
  end
 end
 if style.Index>=10 then
  for _,side in {-1,1} do cylinder("SocketRivet",0,y-.15,side*.32,.1,.12,trim,"Z") end
 end
 -- Size the art around the existing grip origin. For specials, match the
 -- preceding model's largest dimension before applying the 10% increase.
 local scale=.8+.7*(style.Index-1)/(#designs-1)
 if form=="Runeblade" then
  local previous=Model.Create(Config.PickaxeOrder[style.Index])
  local before,after=previous:GetExtentsSize(),model:GetExtentsSize()
  scale=1.1*math.max(before.X,before.Y,before.Z)/math.max(after.X,after.Y,after.Z)
  previous:Destroy()
 elseif kind=="Snow" or kind=="Novice" then
  scale=.8+.7*2/(#designs-1)
 end
 model.WorldPivot=CFrame.identity
 model:ScaleTo(scale)
 return model
end
return Model
