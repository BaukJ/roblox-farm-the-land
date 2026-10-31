-- Room three: open limestone quarry. Ore, miner and passage IDs stay untouched.
local Quarry={Version=6}
function Quarry.Upgrade(map,api)
 api=api or {};local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame;local I=api.Instance or Instance;local E=api.Enum or Enum;local RGB=api.Color3 or Color3
 local room=map.ExplorationRooms['Limestone Arch Garden'];local center=room:GetAttribute('Center')
 if room:GetAttribute('QuarryVersion')==Quarry.Version then return room:FindFirstChild('Limestone quarry') end
 local old=room:FindFirstChild('Limestone quarry');if old then old:Destroy() end
 for _,v in room:GetChildren() do if v:IsA('BasePart') or v:GetAttribute('RoomLandmark') then
  if v.Name~='Area marker' and v.Name~='Passage destination' then v:Destroy() end
 end end
 for _,v in map.MapBoundary:GetChildren() do if v.Name=='Cliff collision' and not v:GetAttribute('CorridorId') then
  local d=v.CFrame.Position-center;if V.new(d.X,0,d.Z).Magnitude<63 then v:Destroy() end
 end end
 -- Retire only the old circular-room portal wings, not the connecting roads.
 local wings={};for _,v in map.MapBoundary:GetChildren() do if v:IsA('BasePart') and v:GetAttribute('PortalWing') and (v:GetAttribute('CorridorId')=='Road2' or v:GetAttribute('CorridorId')=='Road3' or v:GetAttribute('CorridorId')=='QuarryLink') then
  local d=v.CFrame.Position-center;if V.new(d.X,0,d.Z).Magnitude<66 then table.insert(wings,v.CFrame.Position);v:Destroy() end
 end end
 for _,v in map.MapBoundary:GetChildren() do if v.Name=='Cliff collision' then for _,p in wings do local d=v.CFrame.Position-p;if V.new(d.X,0,d.Z).Magnitude<.1 then v:Destroy();break end end end end
 -- Remove this room's generic conifers/lanterns; retain every ore visual and sign.
 local names={['Valley pine trunk']=true,['Valley pine canopy']=true,['Trail lantern']=true,['Lantern glass']=true}
 for _,v in map.Scenery:GetChildren() do if v:IsA('BasePart') and names[v.Name] then local d=v.CFrame.Position-center;if V.new(d.X,0,d.Z).Magnitude<58 then v:Destroy() end end end
 local finish=map:FindFirstChild('RoomFinish')
 if finish then for _,v in finish:GetChildren() do if v:IsA('BasePart') then local d=v.CFrame.Position-center;if V.new(d.X,0,d.Z).Magnitude<63 then v:Destroy() end end end end
 local oldFaces=map:FindFirstChild('Valley rock faces')
 if oldFaces then for _,v in oldFaces:GetChildren() do if v:IsA('BasePart') then local d=v.CFrame.Position-center;if V.new(d.X,0,d.Z).Magnitude<63 then v:Destroy() end end end end
 local model=I.new('Model');model.Name='Limestone quarry';model.Parent=room
 local pale=RGB.fromRGB(190,184,161);local wood=RGB.fromRGB(112,81,49);local iron=RGB.fromRGB(69,66,59)
 local function part(name,size,frame,color,material,solid,class)
  local p=I.new(class or 'Part');p.Name=name;p.Size=size;p.CFrame=frame;p.Color=color or pale;p.Material=material or E.Material.Limestone;p.Anchored=true;p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false;p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=model;return p
 end
 local function at(x,y,z)return CF.new(center+V.new(x,y,z))end
 local function rod(name,a,b,width,color,material)
  return part(name,V.new(width,width,(b-a).Magnitude),CF.lookAt(a:Lerp(b,.5),b),color,material)
 end
 local outline={{-58,30},{-42,48},{-14,57},{20,57},{43,42},{63,20},{65,-16},{50,-40},{25,-62},{-7,-61},{-40,-47},{-52,-23},{-33,-2}}
 room:SetAttribute('FloorShape','Dog-leg limestone quarry');room:SetAttribute('QuarryVersion',Quarry.Version)
 for n,p in outline do model:SetAttribute('Outline'..n,center+V.new(p[1],0,p[2])) end
 for z=-62,56,2 do
  local cuts={};local sample=z+1
  for n,a in outline do local b=outline[n%#outline+1];if (a[2]<=sample and b[2]>sample) or (b[2]<=sample and a[2]>sample) then table.insert(cuts,a[1]+(sample-a[2])*(b[1]-a[1])/(b[2]-a[2])) end end
  table.sort(cuts);for n=1,#cuts,2 do if cuts[n+1] then part('Crushed limestone floor',V.new(cuts[n+1]-cuts[n]+10,6,2),at((cuts[n]+cuts[n+1])/2,-3,sample),RGB.fromRGB(158,151,132),E.Material.Rock,true) end end
 end
 local function doorway(position)
  for _,lane in map.LaneRoutes:GetChildren() do if lane.Name=='Road2' or lane.Name=='Road3' or lane.Name=='QuarryLink' then
   local a,b=lane:GetAttribute('From'),lane:GetAttribute('To');local d=V.new(b.X-a.X,0,b.Z-a.Z);local p=V.new(position.X-a.X,0,position.Z-a.Z);local t=p:Dot(d)/d:Dot(d)
   -- Only the authored road segment is an opening. Extending its line into the
   -- concave quarry boundary removed walls behind the actual road mouth.
   if t>=0 and t<=1 and (p-d*t).Magnitude<22 then return true end
  end end;return false
 end
 for n,a in outline do local b=outline[n%#outline+1];local first=center+V.new(a[1],0,a[2]);local last=center+V.new(b[1],0,b[2]);local length=(last-first).Magnitude;local count=math.ceil(length/7)
  for k=1,count do local p=first:Lerp(last,(k-.5)/count)
   if not doorway(p) then
    local f=CF.lookAt(p,last)*CF.Angles(0,-math.pi/2,0);local h=34+(n%3)*4
    part('Limestone cliff core',V.new(length/count+1,h,9),f*CF.new(0,h/2-2,0),pale,nil,true)
    local seal=part('Quarry anti-climb',V.new(length/count+1,128,9),f*CF.new(0,62,0),pale,nil,true);seal.Transparency=1;seal.CanQuery=false;seal:SetAttribute('AntiClimb',true)
    for tier=0,3 do
     local rock=part('Layered limestone shelf',V.new(length/count+1.8,6.3+tier%2,10.5),f*CF.new((tier%2-.5)*.8,4+tier*8.5,-.6),RGB.fromRGB(178+tier*5+n%3*3,174+tier*4,153+tier*3),nil,false,'WedgePart');rock.CFrame*=CF.Angles(0,tier%2*math.pi,.04*(k%3-1))
     part('Limestone bedding seam',V.new(length/count+.4,.17,1),f*CF.new(0,7+tier*8.5,-5.35),RGB.fromRGB(133,131,115),E.Material.Slate)
    end
    if k%2==0 then part('Cliff moss pocket',V.new(4,.24,2.7),f*CF.new(0,h-1,-3),RGB.fromRGB(88,108,65),E.Material.Grass) end
   end
  end
 end
 -- Three real limestone working faces make this a limestone quarry. Extra
 -- manual faces deliberately add no automation pads or new saved station IDs.
 local limestone=map:FindFirstChild('LimestoneOutcrop3_3')
 assert(limestone,'Missing original quarry limestone deposit')
 local source=limestone.CFrame
 local extras={{Name='LimestoneQuarryWest',X=-38,Z=-35,FacingZ=-35},{Name='LimestoneQuarryNorth',X=-15,Z=45,FacingX=-15}}
 for _,site in extras do
  local position=center+V.new(site.X,5.5,site.Z)
  local frame=CF.lookAt(position,center+V.new(site.FacingX or 0,5.5,site.FacingZ or 0))
  local wall=map:FindFirstChild(site.Name)
  if not wall then wall=limestone:Clone();wall.Name=site.Name;wall.Parent=map end
  wall.CFrame=frame;wall:SetAttribute('QuarryExtraLimestone',true)
  for _,v in map.Scenery:GetChildren() do if v:GetAttribute('QuarryDeposit')==site.Name then v:Destroy() end end
  local originals={}
  for _,v in map.Scenery:GetChildren() do
   if v:IsA('BasePart') and (v.Name=='Limestone vein' or v.Name=='LimestoneSign') and not v:GetAttribute('QuarryDeposit') and (v.CFrame.Position-source.Position).Magnitude<22 then table.insert(originals,v) end
  end
  for _,v in originals do
   local copy=v:Clone();copy.CFrame=frame*source:ToObjectSpace(v.CFrame)
   copy:SetAttribute('QuarryDeposit',site.Name);copy.Parent=map.Scenery
  end
 end
 -- Secondary ores have low, dark host-rock bays rather than limestone plinths.
 for _,deposit in map:GetChildren() do if deposit:IsA('BasePart') and deposit:GetAttribute('OreType') and (deposit.CFrame.Position-center).Magnitude<60 then
  local primary=deposit:GetAttribute('OreType')=='Limestone'
  local color=primary and RGB.fromRGB(181,177,154) or RGB.fromRGB(91,96,98)
  deposit.Color=primary and RGB.fromRGB(172,170,151) or color
  deposit.Material=primary and E.Material.Limestone or E.Material.Slate
  local face=part(primary and 'Limestone working face' or 'Secondary ore bay',primary and V.new(27,25,18) or V.new(22,15,10),deposit.CFrame*CF.new(0,primary and 6 or 1,primary and 10 or 6),color,primary and E.Material.Limestone or E.Material.Slate,true)
  face:SetAttribute('DepositName',deposit.Name)
  if primary then for tier=0,2 do part('Working face bedding',V.new(27,.3,1.2),deposit.CFrame*CF.new(0,1+tier*7, .2),RGB.fromRGB(133,133,116),E.Material.Slate) end end
  for _,v in map.Scenery:GetChildren() do if v.Name=='Weathered rock' and (v.CFrame.Position-deposit.CFrame.Position).Magnitude<18 then v.Color=primary and pale or color;v.Material=primary and E.Material.Limestone or E.Material.Slate end end
 end end
 -- Broad weathered arch frames the view from the incoming road; cart clearance 22x14.
 local arch=CF.lookAt(center+V.new(-7,0,8),center+V.new(-42,0,35));model:SetAttribute('ArchFrame',arch)
 local feature=I.new('Model');feature.Name='Limestone Arch Garden landmark';feature:SetAttribute('RoomLandmark',true);feature:SetAttribute('SceneryFrame',arch);feature.Parent=room
 for _,side in {-1,1} do for tier=0,2 do
  local p=part('Natural arch foot',V.new(8-tier*.8,5.5,11-tier*.5),arch*CF.new(side*(15-tier*.4),2.5+tier*4.4,0),RGB.fromRGB(185+tier*5,181+tier*4,158+tier*3),nil,true);p.CFrame*=CF.Angles(0,side*.08,tier*.025*side)
 end end
 for n=0,10 do local angle=n*math.pi/10
  local p=part('Weathered arch crown',V.new(5.8,6.3,9.6),arch*CF.new(math.cos(angle)*13.5,12+math.sin(angle)*10+(n%3-1)*.4,(n%3-1)*.35),RGB.fromRGB(193+n%3*4,188+n%3*3,165+n%3*2),nil,true);p.CFrame*=CF.Angles(0,.02*(n%3-1),angle-math.pi/2)
 end
 for _,p in model:GetChildren() do if p.Name=='Natural arch foot' or p.Name=='Weathered arch crown' then p.Parent=feature end end
 -- Worn, flat trail winds under arch and branches to working faces.
 local trails={{V.new(-42,0,33),V.new(-7,0,8)},{V.new(-7,0,8),V.new(1,0,-12)},{V.new(1,0,-12),V.new(-22,0,-40)}}
 for _,line in trails do local a,b=center+line[1],center+line[2];local f=CF.lookAt(a:Lerp(b,.5),b)
  part('Worn quarry path',V.new(15,.045,(b-a).Magnitude+3),f*CF.new(0,.04,0),RGB.fromRGB(174,165,141),E.Material.Ground)
 end
 -- Sheltered rough stone seat, looking into the quarry rather than blocking a lane.
 local bench=CF.lookAt(center+V.new(-30,0,-18),center+V.new(0,0,8));model:SetAttribute('BenchFrame',bench)
 for _,x in {-3.2,3.2} do part('Bench stone foot',V.new(1.9,1.9,2.4),bench*CF.new(x,.95,0),pale,nil,true) end
 local seat=part('Quarry stone bench',V.new(9,.65,3.2),bench*CF.new(0,2.1,0),RGB.fromRGB(176,172,151),nil,true,'Seat');seat.CanTouch=true;seat:SetAttribute('EnergyRestBench',true);seat:SetAttribute('EnergyRecoveryMultiplier',2);seat:SetAttribute('BenchShopAccess',false)
 local sign=part('Bench plaque',V.new(5,.8,.15),bench*CF.new(0,1.35,-1.65),wood,E.Material.Wood)
 local gui=I.new('SurfaceGui');gui.Face=E.NormalId.Front;gui.CanvasSize=(api.Vector2 or Vector2).new(500,80);gui.Parent=sign
 local text=I.new('TextLabel');text.Size=(api.UDim2 or UDim2).fromScale(1,1);text.BackgroundTransparency=1;text.Text='REST · 2× ENERGY RECOVERY';text.TextColor3=RGB.fromRGB(244,224,181);text.TextScaled=true;text.Font=E.Font.GothamBold;text.Parent=gui
 -- Abandoned hand crane, beside the eastern working area and clear of ore pads.
 local crane=at(20,0,24)
 part('Crane stone plinth',V.new(9,1,8),crane*CF.new(0,.5,0),pale,nil,true)
 part('Quarry crane mast',V.new(1.5,15,1.5),crane*CF.new(0,8,0),wood,E.Material.Wood)
 rod('Crane boom',crane:PointToWorldSpace(V.new(-2,13,0)),crane:PointToWorldSpace(V.new(10,17,0)),.95,wood,E.Material.Wood)
 rod('Crane brace',crane:PointToWorldSpace(V.new(0,5,0)),crane:PointToWorldSpace(V.new(7,16,0)),.55,wood,E.Material.Wood)
 rod('Hanging quarry rope',crane:PointToWorldSpace(V.new(9.5,16.8,0)),crane:PointToWorldSpace(V.new(9.5,3,0)),.16,RGB.fromRGB(151,129,86),E.Material.Fabric)
 part('Iron lifting hook',V.new(.35,1,.35),crane*CF.new(9.5,2.8,0),iron,E.Material.Metal)
 for n=1,6 do part('Stacked cut limestone',V.new(4.5,2,3.2),crane*CF.new(-7+n%2*4.7,1+math.floor((n-1)/2)*2.05,4),RGB.fromRGB(188+n%3*4,183+n%3*4,158+n%3*3),nil,n<=2) end
 local barrow=at(10,0,32)*CF.Angles(0,.4,.09)
 part('Broken wheelbarrow tray',V.new(3.4,.4,4.5),barrow*CF.new(0,1.5,0),wood,E.Material.WoodPlanks)
 for _,x in {-1.6,1.6} do part('Barrow side',V.new(.25,1.1,4.4),barrow*CF.new(x,2,0),wood,E.Material.WoodPlanks);part('Barrow handle',V.new(.22,.22,7),barrow*CF.new(x,1.2,1),wood,E.Material.Wood) end
 local wheel=part('Barrow iron wheel',V.new(.3,2,2),barrow*CF.new(0,.9,-2.5),iron,E.Material.Metal);wheel.Shape=E.PartType.Cylinder
 -- Ground details stay in edge pockets: no trip hazards on the walking surface.
 for n=1,28 do local angle=n*2.39996;local radius=34+n%4*3;local x,z=math.cos(angle)*radius+5,math.sin(angle)*radius
  local pos=center+V.new(x,0,z)
  local safe=not doorway(pos) and (pos-(center+V.new(-30,0,-18))).Magnitude>9
  for _,deposit in map:GetChildren() do if deposit:IsA('BasePart') and deposit:GetAttribute('OreType') and (deposit.CFrame.Position-pos).Magnitude<21 then safe=false end end
  if safe then
   local slab=part('Broken limestone slab',V.new(2+n%3,.35+n%2*.18,1.5+n%3),at(x,.2,z)*CF.Angles(0,angle,.08),pale,nil,false,'WedgePart')
   part('Moss patch',V.new(3.8,.08,3),at(x+1,.08,z+1),RGB.fromRGB(92,111,66),E.Material.Grass)
   for leaf=0,4 do local a=leaf*math.pi*2/5;local stem=center+V.new(x+2,.1,z+2)
    local tip=stem+V.new(math.cos(a)*1.5,1.1,math.sin(a)*1.5);rod('Quarry fern frond',stem,tip,.15,RGB.fromRGB(83,111,61),E.Material.Grass)
    for k=1,3 do for _,side in {-1,1} do local point=stem:Lerp(tip,k/4);rod('Fern leaflet',point,point+V.new(math.cos(a+side*1.1)*.55,.1,math.sin(a+side*1.1)*.55),.12,RGB.fromRGB(104,130,70),E.Material.Grass) end end
   end
   for flower=1,2 do local stem=center+V.new(x-1+flower*.6,.1,z+1);rod('Wildflower stem',stem,stem+V.new(0,1.3,0),.09,RGB.fromRGB(85,119,62),E.Material.Grass)
    for petal=0,4 do local a=petal*math.pi*2/5;part('Quarry wildflower petal',V.new(.32,.09,.5),CF.new(stem+V.new(math.cos(a)*.23,1.3,math.sin(a)*.23))*CF.Angles(0,-a,0),RGB.fromRGB(226,210,150),E.Material.SmoothPlastic) end
   end
  end
 end
 return model
end
return Quarry
