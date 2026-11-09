-- Authored entrance dressing; the server owns which barriers collide.
local Entrance={Version=4}
local leaves={['Open gate horizontal']=true,['Open iron gate bar']=true,['Iron spear finial']=true,['Gate scroll diamond']=true,['Scroll inset']=true}
local function visible(model,shown)
 for _,v in model:GetDescendants() do
  if v:IsA('BasePart') then
   v.Transparency=shown and v:GetAttribute('ShownTransparency') or 1
   v.CanCollide=shown and v:GetAttribute('ShownCollision')==true
   v.CanQuery=shown and v:GetAttribute('ShownQuery')==true
  elseif v:IsA('SurfaceGui') then v.Enabled=shown end
 end
end
function Entrance.Apply(root,mode,halloweenGate)
 for _,name in {'Works','Halloween','Christmas'} do visible(root[name],mode==name) end
 local stop=root['Passage stop'];stop.CanCollide=mode~='Open';stop.CanQuery=mode~='Open'
 if halloweenGate then for _,v in halloweenGate:GetDescendants() do if v:IsA('BasePart') and leaves[v.Name] then
  if v:GetAttribute('OpenLeafTransparency')==nil then v:SetAttribute('OpenLeafTransparency',v.Transparency) end
  v.Transparency=mode=='Halloween' and 1 or v:GetAttribute('OpenLeafTransparency')
 end end end
 root:SetAttribute('StatusMode',mode)
end
function Entrance.Upgrade(map,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum;local U=api.UDim2 or UDim2
 local old=map:FindFirstChild('Event entrance status');if old and old:GetAttribute('Version')==Entrance.Version then return old end
 if old then old:Destroy() end
 local root=I.new('Model');root.Name='Event entrance status';root.ModelStreamingMode=E.ModelStreamingMode.Persistent;root:SetAttribute('Version',Entrance.Version);root.Parent=map
 local frame=CF.lookAt(V.new(-146,0,95),V.new(-145,0,95));root:SetAttribute('EntranceFrame',frame)
 local wood=C.fromRGB(107,68,40);local pale=C.fromRGB(168,121,71);local iron=C.fromRGB(37,43,45);local gold=C.fromRGB(225,177,75);local yellow=C.fromRGB(244,183,40);local white=C.fromRGB(235,245,255)
 local function model(name)local m=I.new('Model');m.Name=name;m.Parent=root;return m end
 local function part(parent,name,size,at,color,material,solid,class)
  local p=I.new(class or 'Part');p.Name=name;p.Size=size;p.CFrame=frame*at;p.Color=color;p.Material=material or E.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false;p:SetAttribute('ShownTransparency',0);p:SetAttribute('ShownCollision',solid==true);p:SetAttribute('ShownQuery',solid==true);p.Parent=parent;return p
 end
 local function ball(parent,name,size,at,color,material,solid)
  local p=part(parent,name,size,at,color,material,solid);p.Shape=E.PartType.Ball;return p
 end
 local works=model('Works')
 for n=-7,7 do
  part(works,'Weathered works hoarding',V.new(2.15,9+(n%3)*.35,.7),CF.new(n*2.1,4.5+(n%3)*.175,.5)*CF.Angles(0,0,(n%2-.5)*.01),n%2==0 and wood or pale,E.Material.WoodPlanks,true)
 end
 for _,x in {-15,0,15} do part(works,'Hoarding post',V.new(.8,11,1),CF.new(x,5.5,1),wood,E.Material.Wood,true) end
 for _,y in {1.5,6.5} do part(works,'Hoarding brace',V.new(32,.6,.6),CF.new(0,y,-.05),wood,E.Material.Wood,true) end
 for _,x in {-10,0,10} do
  part(works,'Warning barricade beam',V.new(9.5,1.3,.5),CF.new(x,3.4,-3),yellow,nil,true)
  for n=-3,3 do part(works,'Black warning stripe',V.new(.55,1.6,.08),CF.new(x+n*1.25,3.4,-3.3)*CF.Angles(0,0,-.4),iron,nil,false) end
  for _,side in {-1,1} do
   part(works,'Barricade foot',V.new(1.2,.3,3),CF.new(x+side*3.5,.15,-3),wood,E.Material.Wood,true)
   part(works,'Barricade support',V.new(.4,3.3,.5),CF.new(x+side*3.5,1.7,-3)*CF.Angles(.15,0,side*.15),wood,E.Material.Wood,true)
  end
 end
 for _,x in {-12,12} do
  part(works,'Safety cone base',V.new(2.4,.18,2.4),CF.new(x,.12,-6),iron,nil,false)
  for tier=0,4 do local r=1.6-tier*.26;local p=part(works,'Safety cone',V.new(.45,r,r),CF.new(x,.4+tier*.42,-6)*CF.Angles(0,0,math.pi/2),tier==2 and white or yellow,nil,false);p.Shape=E.PartType.Cylinder end
 end
 for n=1,13 do
  ball(works,'Construction gravel',V.new(2+n%3,1.3+n%2,2.5),CF.new(8+math.sin(n*2)*4,.6,5+math.cos(n*3)*3)*CF.Angles(.2,n,.1),C.fromRGB(108+n%4*9,106+n%3*7,96),E.Material.Rock,false)
 end
 for n=0,5 do part(works,'Stacked building timber',V.new(9,.55,.8),CF.new(-8,.4+n*.55,5+n%2*.7)*CF.Angles(0,.08,0),pale,E.Material.Wood,false) end
 local halloween=model('Halloween')
 for _,side in {-1,1} do
  for _,y in {1,5,9} do part(halloween,'Closed gate rail',V.new(9,.3,.45),CF.new(side*4.5,y,0),iron,E.Material.Metal,true) end
  for n=0,7 do
   local x=side*(.55+n*1.17);local h=10.5+math.sin(n/7*math.pi)*1.2
   part(halloween,'Closed gate iron bar',V.new(.24,h,.35),CF.new(x,h/2+.5,0),iron,E.Material.Metal,true)
   part(halloween,'Closed gate spear',V.new(.6,.9,.5),CF.new(x,h+1,0),gold,E.Material.Metal,false,'WedgePart')
  end
 end
 for n=-4,4 do part(halloween,'Heavy gate chain',V.new(.55,.85,.16),CF.new(n*.68,5.3+math.abs(n)*.13,-.4)*CF.Angles(0,n%2*math.pi/2,.25),gold,E.Material.Metal,false) end
 part(halloween,'Gate padlock',V.new(1.1,1.3,.55),CF.new(0,4.9,-.7),gold,E.Material.Metal,false)
 local snow=model('Christmas')
 part(snow,'Packed snow bank',V.new(32,5,7),CF.new(0,2.5,.5),white,E.Material.Snow,true)
 for n=-3,3 do ball(snow,'Snow bank drift',V.new(8.5,5.2+(n%2)*1.3,9),CF.new(n*4.4,3.3+(n%2)*.45,-.6),white,E.Material.Snow,true) end
 for _,x in {-13,13} do part(snow,'Snowed-in candy marker',V.new(.45,8,.45),CF.new(x,4,-.1)*CF.Angles(0,0,x*.009),C.fromRGB(179,37,48),nil,false) end
 local stop=part(root,'Passage stop',V.new(32,64,2),CF.new(0,32,0),white,nil,true);stop.Transparency=1;stop:SetAttribute('ShownTransparency',1)
 -- Stop the body on the village side, well before the server recovery boundary.
 for _,group in {works,halloween,snow} do for _,p in group:GetDescendants() do
  if p:IsA('BasePart') then p.CFrame=frame*CF.new(0,0,-8)*frame:Inverse()*p.CFrame end
 end end
 stop.CFrame=frame*CF.new(0,32,-8)
 local board=model('Notice board')
 for _,x in {7.6,14.4} do part(board,'Notice board post',V.new(.65,6.6,.7),CF.new(x,3.3,-13),wood,E.Material.Wood,true) end
 local face=part(board,'Writing panel',V.new(8.2,4.3,.45),CF.new(11,4.7,-13),C.fromRGB(160,116,74),E.Material.Wood,true)
 for n=-2,2 do part(board,'Notice board plank',V.new(8.5,.82,.2),CF.new(11,4.7+n*.82,-12.65),wood,E.Material.WoodPlanks,false) end
 for _,x in {6.8,15.2} do part(board,'Notice board side trim',V.new(.35,4.6,.6),CF.new(x,4.7,-13.05),pale,E.Material.Wood,false) end
 part(board,'Notice board top cap',V.new(9.2,.4,1.15),CF.new(11,7.05,-13),wood,E.Material.Wood,true)
 local gui=I.new('SurfaceGui');gui.Name='EventNotice';gui.Face=E.NormalId.Front;gui.CanvasSize=(api.Vector2 or Vector2).new(720,360);gui.LightInfluence=0;gui.Parent=face
 local function text(name,at,size,limit,bold)
  local label=I.new('TextLabel');label.Name=name;label.Position=at;label.Size=size;label.BackgroundTransparency=1;label.TextColor3=C.fromRGB(31,19,11);label.TextStrokeColor3=C.fromRGB(185,139,86);label.TextStrokeTransparency=.55;label.Font=bold and E.Font.GothamBold or E.Font.Gotham;label.TextScaled=true;label.TextWrapped=true;label.Parent=gui
  local constraint=I.new('UITextSizeConstraint');constraint.MinTextSize=12;constraint.MaxTextSize=limit;constraint.Parent=label;return label
 end
 local title=text('Title',U.fromScale(.05,.12),U.fromScale(.9,.34),64,true);title.Text='Special events';title.Visible=false
 local detail=text('Countdown',U.fromScale(.05,.1),U.fromScale(.9,.8),54,true);detail.TextColor3=C.fromRGB(255,238,197);detail.TextStrokeColor3=C.fromRGB(35,20,10);detail.TextStrokeTransparency=.15;detail.Text='There is no special event on at the moment. Come back another day.'
 local turn=frame*CF.new(11,0,-13)*CF.Angles(0,math.rad(30),0)*CF.new(-11,0,13)*frame:Inverse()
 for _,p in board:GetDescendants() do if p:IsA('BasePart') then p.CFrame=turn*p.CFrame end end
 visible(halloween,false);visible(snow,false);root:SetAttribute('StatusMode','Works')
 return root
end
return Entrance
