-- Standalone moonlit seasonal forest, sharing the ordinary player/tool services.
local Forest={Version=10}
function Forest.Build(world,lighting,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum;local U=api.UDim2 or UDim2
 world.StreamingEnabled=true
 local integrated=api.Integrated==true
 local old=not integrated and world:FindFirstChild('MiningValley');if old then old:Destroy() end
 local map=I.new('Model');map.Name=integrated and 'Halloween forest' or 'MiningValley';map:SetAttribute('EventWorld',true);map:SetAttribute('ForestVersion',Forest.Version);map.Parent=integrated and world.MiningValley or world
 for _,name in {'MinerSpots','Shortcuts','ExplorationRooms','LaneRoutes','MapBoundary','Scenery','ShopWorkers'} do local f=I.new('Folder');f.Name=name;f.Parent=map end
 local function part(name,size,cf,color,material,solid,class)
  local p=I.new(class or 'Part');p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material or E.Material.Rock;p.Anchored=true;p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false;p.Parent=map.Scenery;return p
 end
 local function rod(name,a,b,width,color,solid)
  local p=part(name,V.new(width,width,(b-a).Magnitude),CF.lookAt(a:Lerp(b,.5),b),color,E.Material.Wood,solid);return p
 end
 part('Forest earth',V.new(260,8,integrated and 290 or 320),CF.new(0,-4,integrated and 145 or 130),C.fromRGB(70,81,70),E.Material.Ground,true)
 local function trail(a,b,width)
  part('Forest winding path',V.new(width,.06,(b-a).Magnitude+5),CF.lookAt(a:Lerp(b,.5)+V.new(0,.05,0),b+V.new(0,.05,0)),C.fromRGB(97,92,80),E.Material.Ground)
 end
 local points={V.new(0,0,0),V.new(0,0,42),V.new(-23,0,73),V.new(-16,0,108),V.new(15,0,132),V.new(41,0,170),V.new(24,0,214)}
 for n=1,#points-1 do trail(points[n],points[n+1],12) end
 local function nearPath(p)
  for n=1,#points-1 do local a,b=points[n],points[n+1];local d=b-a;local t=math.clamp((p-a):Dot(d)/d:Dot(d),0,1);if (p-a-d*t).Magnitude<16 then return true end end;return (p-V.new(0,0,0)).Magnitude<30
 end
 local bark=C.fromRGB(61,55,57)
 for n=1,150 do
  local x=math.sin(n*19.37)*112;local z=18+(math.sin(n*31.73)+1)*126;local base=V.new(x,0,z)
  if not nearPath(base) then
   local h=20+n%6*3;local lean=V.new(math.sin(n)*3,0,math.cos(n)*3);local top=base+lean+V.new(0,h,0)
   rod('Crooked forest trunk',base,top,2+n%3*.4,bark,true)
   for branch=1,4 do local a=n+branch*1.7;local start=base:Lerp(top,.4+branch*.1);local finish=start+V.new(math.cos(a)*(6+branch),3+branch,math.sin(a)*(6+branch))
    rod('Twisted reaching bough',start,finish,.65,bark,false);rod('Bare forked twig',finish,finish+V.new(math.sin(a)*3,3,math.cos(a)*3),.25,bark,false)
   end
   for root=0,2 do local a=root*math.pi*2/3+n;rod('Gnarled forest root',base+V.new(0,1,0),base+V.new(math.cos(a)*3.5,.1,math.sin(a)*3.5),.65,bark,false) end
   if n%3~=0 then for tier=0,2 do
    local crown=part('Dark ragged canopy',V.new(13-tier*2,6,12-tier),CF.new(top+V.new(math.sin(tier+n)*3,-tier*3,math.cos(tier+n)*2))*CF.Angles(.06,n*.8,.09),C.fromRGB(36+n%3*5,53+n%3*4,48+n%3*4),E.Material.Grass,false,'WedgePart')
   end end
   if n%4==0 then local rock=part('Mossy forest stone',V.new(4+n%3,1.4,3),CF.new(base+V.new(4,.6,2))*CF.Angles(.12,n,.15),C.fromRGB(65,77,72),E.Material.Rock,false,'WedgePart') end
  end
 end
 -- Distinct little graveyard pockets, away from the clear main route.
 for n=1,12 do local x=n%2==0 and -45 or 46;local z=40+n*11
  local grave=CF.new(x,0,z)*CF.Angles(0,(n%3-1)*.19,(n%2-.5)*.12)
  part('Old headstone',V.new(2.2,3.4,.65),grave*CF.new(0,1.7,0),C.fromRGB(102,110,107),E.Material.Slate,true)
  part('Grave cap',V.new(2.2,.8,.65),grave*CF.new(0,3.4,0)*CF.Angles(0,0,.15),C.fromRGB(102,110,107),E.Material.Slate,false,'WedgePart')
  part('Headstone cross upright',V.new(.18,1.3,.08),grave*CF.new(0,2.4,-.36),C.fromRGB(56,65,64),E.Material.Slate)
  part('Headstone cross bar',V.new(.9,.18,.08),grave*CF.new(0,2.55,-.36),C.fromRGB(56,65,64),E.Material.Slate)
 end
 for _,edge in {{-128,130,4,320},{128,130,4,320},{0,-28,260,4},{0,288,260,4}} do
  if integrated and edge[2]==-28 then continue end
  local p=part('Forest boundary',V.new(edge[3],100,edge[4]),CF.new(edge[1],45,edge[2]),bark,E.Material.Rock,true);p.Transparency=1;p.CanQuery=false
 end
 local Gate=api.Gate or require(script.Parent.EventGate);local gate=Gate.Build(map,CF.lookAt(V.zero,V.new(0,0,1)),true,api)
 local spawn=I.new('SpawnLocation');spawn.Name='CampSpawn';spawn.Size=V.new(6,.2,6);spawn.CFrame=CF.lookAt(V.new(0,.1,19),V.new(0,.1,60));spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=0;spawn.Transparency=1;spawn.CanCollide=false;spawn.Parent=map
 -- A crooked, hooded leg trader waits in the safe entrance clearing.
 local man=part('ForestTrader',V.new(2.2,5,2),CF.new(-10.5,2.5,23),C.fromRGB(22,23,30),E.Material.Fabric,true);man.Parent=map;man.Transparency=1
 -- Layered, hunched travelling collector, facing the entrance path.
 local origin=CF.new(-10.5,0,23)*CF.Angles(0,-.28,0)
 local cloth=C.fromRGB(35,39,43);local trim=C.fromRGB(74,69,58);local skin=C.fromRGB(163,166,139);local leather=C.fromRGB(64,43,31)
 local function detail(name,size,frame,color,material,shape)
  local v=part(name,size,origin*frame,color,material or E.Material.SmoothPlastic,false)
  if shape then v.Shape=shape;v.Size=size end;return v
 end
 detail('Long worn coat',V.new(2,3.1,1.25),CF.new(0,2,0)*CF.Angles(.1,0,.06),cloth)
 for n=-2,2 do detail('Overlapping ragged coat hem',V.new(.49,1.5+(n%2)*.25,1.4),CF.new(n*.43,1.05,0)*CF.Angles(0,n*.05,n*.025),C.fromRGB(29+n%2*5,32+n%2*5,35+n%2*5)) end
 detail('Hunched shoulder mantle',V.new(2.65,.95,1.6),CF.new(0,3.65,.12)*CF.Angles(.12,0,.08),C.fromRGB(45,47,47),nil,E.PartType.Ball)
 detail('Hood back',V.new(1.95,2.05,.65),CF.new(-.06,4.55,.4)*CF.Angles(.13,0,.08),cloth)
 for _,x in {-.91,.79} do detail('Folded hood edge',V.new(.32,1.9,1.25),CF.new(x,4.55,-.25)*CF.Angles(.1,0,x*.1),cloth) end
 detail('Overhanging hood brow',V.new(1.95,.35,1.4),CF.new(-.06,5.36,-.22)*CF.Angles(.12,0,.06),cloth)
 detail('Deep hood opening',V.new(1.5,1.62,.26),CF.new(-.06,4.48,-.86),C.fromRGB(13,16,19),nil,E.PartType.Ball)
 detail('Gaunt face',V.new(1.03,1.35,.44),CF.new(-.07,4.42,-1.01),skin,E.Material.SmoothPlastic)
 for _,x in {-.34,.22} do
  detail('Sunken eye socket',V.new(.31,.23,.09),CF.new(x,4.64,-1.23),C.fromRGB(59,65,55),E.Material.SmoothPlastic,E.PartType.Ball)
  detail('Watchful amber eye',V.new(.10,.09,.05),CF.new(x,4.65,-1.29),C.fromRGB(193,159,83),E.Material.SmoothPlastic,E.PartType.Ball)
  detail('Heavy slanted eyebrow',V.new(.38,.11,.1),CF.new(x,4.83,-1.24)*CF.Angles(0,0,x*.6),C.fromRGB(76,78,68))
 end
 detail('Long crooked nose',V.new(.22,.57,.38),CF.new(-.07,4.35,-1.3)*CF.Angles(-.22,0,-.1),skin,E.Material.SmoothPlastic,E.PartType.Ball)
 detail('Thin grim mouth',V.new(.42,.06,.05),CF.new(-.07,4.02,-1.23),C.fromRGB(69,65,57),E.Material.SmoothPlastic)
 for n=-2,2 do detail('Straggling grey beard',V.new(.18,.55-math.abs(n)*.08,.15),CF.new(n*.15-.07,3.76,-1.13)*CF.Angles(0,0,n*.1),C.fromRGB(115+n%2*15,119+n%2*12,104+n%2*10)) end
 detail('Leather belt',V.new(2.08,.27,1.34),CF.new(0,2.25,-.02),leather)
 detail('Tarnished belt buckle',V.new(.38,.34,.09),CF.new(0,2.25,-.74),C.fromRGB(136,112,64),E.Material.Metal)
 for _,x in {-1,1} do
  detail('Bent upper sleeve',V.new(.65,1.35,.7),CF.new(x*1.14,3.05,-.08)*CF.Angles(.2,0,x*.27),cloth,nil,E.PartType.Ball)
  detail('Folded lower sleeve',V.new(.56,.95,.62),CF.new(x*1.38,2.4,-.48)*CF.Angles(-.55,0,x*.15),cloth)
  detail('Knuckled pale hand',V.new(.43,.5,.39),CF.new(x*1.42,2.04,-.74),skin,E.Material.SmoothPlastic,E.PartType.Ball)
  detail('Worn leather boot',V.new(.72,.55,1.35),CF.new(x*.57,.29,-.31),leather,E.Material.Fabric)
 end
 detail('Bulging collectors satchel',V.new(.9,1.12,.8),CF.new(-1.05,1.67,.16)*CF.Angles(0,0,-.13),leather,nil,E.PartType.Ball)
 detail('Satchel flap',V.new(.85,.4,.17),CF.new(-1.05,1.93,-.27),trim)
 for n=1,4 do
  detail('Collected spider leg',V.new(.12,.82,.13),CF.new(-1.25+n*.13,2.3,.09)*CF.Angles(0,0,(n-2)*.2),C.fromRGB(17,18,22),E.Material.SmoothPlastic)
 end
 rod('Gnarled walking staff',origin:PointToWorldSpace(V.new(1.48,.08,-.73)),origin:PointToWorldSpace(V.new(1.56,4,-.73)),.17,leather,false)
 -- A permanent village-style lamp marks the safe entrance clearing.
 local lamp=CF.new(8,0,9)
 part('Entrance lantern post',V.new(.5,7,.5),lamp*CF.new(0,3.5,0),leather,E.Material.Wood,true)
 part('Entrance lantern foot',V.new(1.3,.4,1.3),lamp*CF.new(0,.2,0),trim,E.Material.Slate,true)
 local glass=part('Entrance lantern glass',V.new(1.1,1.5,1.1),lamp*CF.new(0,7,0),C.fromRGB(255,211,125),E.Material.Neon)
 for _,y in {6.15,7.85} do part('Entrance lantern cap',V.new(1.6,.25,1.6),lamp*CF.new(0,y,0),C.fromRGB(36,39,40),E.Material.Metal) end
 for _,x in {-.62,.62} do for _,z in {-.62,.62} do part('Entrance lantern iron',V.new(.12,1.6,.12),lamp*CF.new(x,7,z),C.fromRGB(36,39,40),E.Material.Metal) end end
 local glow=I.new('PointLight');glow.Name='Entrance lantern light';glow.Color=C.fromRGB(255,211,155);glow.Range=32;glow.Brightness=2;glow.Shadows=true;glow:SetAttribute('ForestSightLight',true);glow.Parent=glass
 local sign=I.new('BillboardGui');sign.Name='Trader name';sign.Size=U.fromOffset(160,35);sign.StudsOffsetWorldSpace=V.new(0,3.6,0);sign.MaxDistance=45;sign.Parent=man
 local label=I.new('TextLabel');label.Size=U.fromScale(1,1);label.BackgroundTransparency=1;label.Font=E.Font.Creepster;label.Text='THE LEG COLLECTOR';label.TextScaled=true;label.TextColor3=C.fromRGB(212,192,137);label.TextStrokeTransparency=.2;label.Parent=sign
 if integrated then
  map.ModelStreamingMode=E.ModelStreamingMode.Persistent
  spawn:Destroy();gate:Destroy()
  local offset=CF.lookAt(V.new(-146,0,95),V.new(-145,0,95));for _,p in map:GetDescendants() do if p:IsA('BasePart') then p.CFrame=offset*p.CFrame end end;map:SetAttribute('ForestFrame',offset);map:SetAttribute('WalkThrough',true)
  return map
 end
 lighting.ClockTime=0.2;lighting.Brightness=1.7;lighting.ExposureCompensation=.08;lighting.GlobalShadows=true
 lighting.Ambient=C.fromRGB(85,94,111);lighting.OutdoorAmbient=C.fromRGB(110,123,143);lighting.EnvironmentDiffuseScale=.5;lighting.EnvironmentSpecularScale=.35
 lighting.FogColor=C.fromRGB(55,65,79);lighting.FogStart=80;lighting.FogEnd=420
 for _,v in lighting:GetChildren() do if v:IsA('Atmosphere') or v:IsA('ColorCorrectionEffect') or v:IsA('BloomEffect') then v:Destroy() end end
 local air=I.new('Atmosphere');air.Name='Forest mist';air.Density=.28;air.Offset=.15;air.Color=C.fromRGB(149,165,184);air.Decay=C.fromRGB(59,70,92);air.Haze=1.5;air.Parent=lighting
 local grade=I.new('ColorCorrectionEffect');grade.Name='Forest moonlight';grade.Saturation=-.2;grade.Contrast=.07;grade.TintColor=C.fromRGB(207,221,246);grade.Parent=lighting
 return map
end
function Forest.Integrate(map,api)
 local existing=map:FindFirstChild('Halloween forest');if existing and existing:GetAttribute('ForestVersion')==Forest.Version then return existing end
 if existing then existing:Destroy() end
 local options={};for k,v in pairs(api or {}) do options[k]=v end;options.Integrated=true
 return Forest.Build(map.Parent,nil,options)
end
return Forest
