-- Standalone moonlit seasonal forest, sharing the ordinary player/tool services.
local Forest={Version=7}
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
 part('Forest earth',V.new(260,8,320),CF.new(0,-4,130),C.fromRGB(70,81,70),E.Material.Ground,true)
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
  local p=part('Forest boundary',V.new(edge[3],100,edge[4]),CF.new(edge[1],45,edge[2]),bark,E.Material.Rock,true);p.Transparency=1;p.CanQuery=false
 end
 local Gate=api.Gate or require(script.Parent.EventGate);local gate=Gate.Build(map,CF.lookAt(V.zero,V.new(0,0,1)),true,api)
 local spawn=I.new('SpawnLocation');spawn.Name='CampSpawn';spawn.Size=V.new(6,.2,6);spawn.CFrame=CF.lookAt(V.new(0,.1,19),V.new(0,.1,60));spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=0;spawn.Transparency=1;spawn.CanCollide=false;spawn.Parent=map
 -- A crooked, hooded leg trader waits in the safe entrance clearing.
 local man=part('ForestTrader',V.new(2.2,5,2),CF.new(-9,2.5,23),C.fromRGB(22,23,30),E.Material.Fabric,true);man.Parent=map;man.Transparency=1
 local robe=part('Tattered coat',V.new(2.1,3.5,1.35),CF.new(-9,2.15,23)*CF.Angles(0,-.3,.06),C.fromRGB(23,25,29),E.Material.Fabric,false,'WedgePart')
 local hood=part('Deep pointed hood',V.new(2.2,2.3,1.6),CF.new(-9,4.6,23)*CF.Angles(0,-.3,0),C.fromRGB(29,27,33),E.Material.Fabric,false,'WedgePart')
 local face=part('Pale gaunt face',V.new(1.15,1.5,.55),CF.new(-9,4.25,22.2),C.fromRGB(151,156,135),E.Material.SmoothPlastic,false);face.Shape=E.PartType.Ball
 for _,x in {-9.3,-8.8} do part('Sunken eye',V.new(.17,.12,.09),CF.new(x,4.5,21.9),C.fromRGB(11,13,13),E.Material.SmoothPlastic) end
 local nose=part('Crooked nose',V.new(.22,.5,.55),CF.new(-9.05,4.15,21.85)*CF.Angles(-.5,0,0),C.fromRGB(137,145,124),E.Material.SmoothPlastic,false,'WedgePart')
 rod('Gnarled walking stick',V.new(-7.3,.1,22.4),V.new(-7.5,3.7,22.5),.18,C.fromRGB(60,43,31),false)
 for _,x in {-9.6,-8.5} do part('Pointed worn boot',V.new(.7,.55,1.4),CF.new(x,.3,22.8),C.fromRGB(33,27,24),E.Material.Fabric,false) end
 local sign=I.new('BillboardGui');sign.Name='Trader name';sign.Size=U.fromOffset(160,35);sign.StudsOffsetWorldSpace=V.new(0,3.6,0);sign.MaxDistance=45;sign.Parent=man
 local label=I.new('TextLabel');label.Size=U.fromScale(1,1);label.BackgroundTransparency=1;label.Font=E.Font.Creepster;label.Text='THE LEG COLLECTOR';label.TextScaled=true;label.TextColor3=C.fromRGB(212,192,137);label.TextStrokeTransparency=.2;label.Parent=sign
 if integrated then
  map.ModelStreamingMode=E.ModelStreamingMode.Persistent
  spawn:Destroy()
  local offset=CF.new(-2400,0,0);for _,p in map:GetDescendants() do if p:IsA('BasePart') then p.CFrame=offset*p.CFrame end end;map:SetAttribute('ForestFrame',offset)
  gate:SetAttribute('GateFrame',offset*gate:GetAttribute('GateFrame'));gate:SetAttribute('ArrivalFrame',offset*gate:GetAttribute('ArrivalFrame'))
  local board=gate['Event title anchor'].EventTitle;board.Title.Text='MINING VILLAGE';board.AlwaysOnTop=false;board.Size=U.fromScale(132,22.275);board:SetAttribute('WorldTitleWidth',132);board:SetAttribute('WorldTitleHeight',22.275)
  gate['Event title anchor'].CFrame=offset*CF.new(0,48,0)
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
