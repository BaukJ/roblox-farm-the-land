-- Shared authored geometry for the village and seasonal forest return gate.
local Gate={Version=6}
function Gate.Build(parent,frame,forest,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum;local U=api.UDim2 or UDim2
 local model=I.new('Model');model.Name='Halloween gate';model:SetAttribute('GateFrame',frame);model:SetAttribute('ArrivalFrame',frame*CF.new(0,3,-19));model.Parent=parent
 local stone=C.fromRGB(95,98,103);local iron=C.fromRGB(37,43,45);local gold=C.fromRGB(161,121,59)
 local function part(name,size,cf,color,material,solid,class)
  local p=I.new(class or 'Part');p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color or stone;p.Material=material or E.Material.Slate;p.Anchored=true;p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false;p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=model;return p
 end
 local function at(x,y,z)return frame*CF.new(x,y,z)end
 local function rod(name,a,b,w,color,material)
  return part(name,V.new(w,w,(b-a).Magnitude),CF.lookAt(a:Lerp(b,.5),b),color,material)
 end
 for _,side in {-1,1} do
  for row=0,4 do
   local p=part('Weathered gate pier',V.new(3.8-(row%2)*.12,3.05,4),at(side*11,1.5+row*3,0),C.fromRGB(90+row%2*9,94+row%2*8,100+row%2*7),nil,true)
   part('Moss in stone joint',V.new(3.7,.13,4.05),at(side*11,3+row*3,0),C.fromRGB(58,79,56),E.Material.Grass)
  end
  part('Pier cap',V.new(4.6,.75,4.7),at(side*11,15.35,0),stone,nil,true)
  local cap=part('Gothic pier tip',V.new(3.5,3.5,3.5),at(side*11,17.3,0),stone,nil,false,'WedgePart');cap.CFrame*=CF.Angles(0,side*math.pi/2,0)
  -- Leaves stand open along the verges; the central18-stud opening remains clear.
  local hinge=at(side*9,0,0)*CF.Angles(0,side*math.rad(105),0)
  for _,y in {1,5,9} do part('Open gate horizontal',V.new(8.8,.28,.3),hinge*CF.new(-side*4.4,y,0),iron,E.Material.Metal) end
  for n=0,7 do local x=-side*(.25+n*1.17);local h=10.3+math.sin(n/7*math.pi)*1.2
   part('Open iron gate bar',V.new(.22,h,.23),hinge*CF.new(x,h/2+.6,0),iron,E.Material.Metal)
   local tip=part('Iron spear finial',V.new(.6,.9,.4),hinge*CF.new(x,h+1,0),gold,E.Material.Metal,false,'WedgePart')
  end
  for n=0,4 do local x=-side*(1+n*1.55)
   local ring=part('Gate scroll diamond',V.new(1.1,1.1,.18),hinge*CF.new(x,6.8,0)*CF.Angles(0,0,math.pi/4),gold,E.Material.Metal);local inner=part('Scroll inset',V.new(.72,.72,.2),ring.CFrame,iron,E.Material.Metal)
  end
  for n=1,6 do local x=side*(14+n*2.1)
   part('Graveyard fence bar',V.new(.18,6+n%2*.5,.22),at(x,3.1,0),iron,E.Material.Metal,true)
   part('Fence pointed tip',V.new(.55,.8,.35),at(x,6.5+n%2*.5,0),gold,E.Material.Metal,false,'WedgePart')
  end
  for _,y in {1.5,4.5} do part('Graveyard fence rail',V.new(15,.2,.25),at(side*20.3,y,0),iron,E.Material.Metal) end
  -- Carved jack-o-lanterns have dim, warm flames instead of permanent trail torches.
  local pumpkin=part('Ribbed gate pumpkin',V.new(2.7,2.5,2.7),at(side*15,1.35,-3),C.fromRGB(177,77,28),E.Material.SmoothPlastic);pumpkin.Shape=E.PartType.Ball
  for rib=0,5 do local a=rib*math.pi/3;local p=part('Pumpkin rib',V.new(1.1,2.3,1.1),at(side*15+math.cos(a)*.9,1.35,-3+math.sin(a)*.9),C.fromRGB(195+rib%2*12,88,28),E.Material.SmoothPlastic);p.Shape=E.PartType.Ball end
  part('Pumpkin stalk',V.new(.28,.6,.3),at(side*15,2.8,-3)*CF.Angles(0,0,.2),C.fromRGB(76,85,41),E.Material.Wood)
  for _,dx in {-.55,.55} do part('Pumpkin carved eye',V.new(.5,.6,.1),at(side*15+dx,1.6,-4.22),C.fromRGB(255,190,78),E.Material.Neon,false,'WedgePart') end
  part('Pumpkin jagged grin',V.new(1.3,.25,.1),at(side*15,1,-4.28),C.fromRGB(255,169,65),E.Material.Neon)
  local glow=I.new('PointLight');glow.Color=C.fromRGB(255,156,67);glow.Range=12;glow.Brightness=.4;glow.Shadows=true;glow.Parent=pumpkin
 end
 local portal=part('Event crossing',V.new(18,12,6),at(0,6,-2),stone,nil,false);portal.Transparency=1;model.PrimaryPart=portal
 local anchor=part('Event title anchor',V.one,at(0,forest and 32 or 48,0),stone,nil,false);anchor.Transparency=1
 local board=I.new('BillboardGui');board.Name='EventTitle';board.Size=U.fromOffset(forest and 650 or 570,forest and 110 or 96);board:SetAttribute('TitleWidth',forest and 650 or 570);board:SetAttribute('TitleHeight',forest and 110 or 96);if not forest then board.Size=U.fromScale(132,22.275);board:SetAttribute('WorldTitleWidth',132);board:SetAttribute('WorldTitleHeight',22.275) end;board.MaxDistance=260;board.AlwaysOnTop=forest;board.LightInfluence=0;board.Parent=anchor
 local title=I.new('TextLabel');title.Name='Title';title.Size=U.fromScale(1,1);title.BackgroundTransparency=1;title.Text=forest and 'MINING VALLEY' or 'HALLOWEEN EVENT';title.TextScaled=true;title.Font=E.Font.Creepster;title.TextColor3=forest and C.fromRGB(255,175,65) or C.fromRGB(220,146,56);title.TextStrokeColor3=C.fromRGB(52,20,70);title.TextStrokeTransparency=.08;title.Parent=board
 local shadow=I.new('UIGradient');shadow.Color=(api.ColorSequence or ColorSequence).new(forest and C.fromRGB(255,210,106) or C.fromRGB(225,178,85),forest and C.fromRGB(194,109,244) or C.fromRGB(160,86,205));shadow.Rotation=90;shadow.Parent=title
 return model
end
return Gate
