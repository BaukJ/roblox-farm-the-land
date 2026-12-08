-- One shared village notice board; two parchment lists on the same wooden frame.
local Board={}
function Board.Upgrade(map,api)
 api=api or {};local Crown=api.Crown or require(game.ReplicatedStorage.Mining.CrownIcon);local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local C=api.CFrame or CFrame;local RGB=api.Color3 or Color3;local E=api.Enum or Enum;local U=api.UDim2 or UDim2
 local old=map:FindFirstChild("Village leaderboard");if old then old:Destroy() end
 local model=I.new("Model");model.Name="Village leaderboard";model.Parent=map
 if api.Farm then model:SetAttribute("FarmEarningsBoard",true) end
 local frame=api.Frame or C.lookAt(V.new(-25,-2,42),V.new(-25,-2,43));model:SetAttribute("BoardFrame",frame)
 local wood=RGB.fromRGB(104,67,39);local edge=RGB.fromRGB(157,111,62);local ink=RGB.fromRGB(66,45,29)
 local function part(name,size,offset,color,material,solid)
  local p=I.new("Part");p.Name=name;p.Size=size;p.CFrame=frame*C.new(offset);p.Color=color;p.Material=material or E.Material.WoodPlanks
  p.Anchored=true;p.CanCollide=solid==true;p.CanTouch=false;p.CanQuery=solid==true;p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=model;return p
 end
 for _,x in {-14,14} do
  part("Oak notice board post",V.new(1.2,18,1.2),V.new(x,11,.2),wood,E.Material.Wood,true)
  part("Post iron shoe",V.new(1.35,.8,1.35),V.new(x,2.4,.2),RGB.fromRGB(66,67,61),E.Material.Metal)
  part("Carved post cap",V.new(1.8,.5,1.8),V.new(x,20,.2),edge,E.Material.Wood)
 end
 for y=5,18,2 do part("Aged oak backing plank",V.new(28,1.95,.9),V.new(0,y,.1),wood:Lerp(edge,(y%4)*.06),E.Material.WoodPlanks,true) end
 for _,x in {-13.8,0,13.8} do part("Timber border",V.new(.55,x==0 and 12.2 or 15,1.2),V.new(x,x==0 and 10.6 or 11.5,-.1),edge,E.Material.Wood) end
 for _,y in {4,19} do part("Timber cross rail",V.new(30,.65,1.4),V.new(0,y,0),edge,E.Material.Wood) end
 for _,side in {-1,1} do
  local roof=part("Notice board rain hood",V.new(16,.45,3),V.new(side*7.4,20.5,.1),RGB.fromRGB(87,65,45),E.Material.WoodPlanks)
  roof.CFrame*=C.Angles(0,0,-side*.08)
 end
 local function surface(p,width,height)
  local gui=I.new("SurfaceGui");gui.Name="Notice";gui.Face=E.NormalId.Front;gui.CanvasSize=(api.Vector2 or Vector2).new(width,height)
  gui.LightInfluence=0;gui.MaxDistance=100;gui.Parent=p;return gui
 end
 local function text(parent,name,value,size,pos,font)
  local t=I.new("TextLabel");t.Name=name;t.Text=value;t.Size=size;t.Position=pos;t.BackgroundTransparency=1
  t.TextColor3=ink;t.Font=E.Font.Gotham;t.TextSize=font or 28;t.TextTruncate=E.TextTruncate.AtEnd;t.Parent=parent;return t
 end
 local header=part("Leaderboard heading",V.new(26,2,.2),V.new(0,17.8,-.48),edge,E.Material.Wood)
 local title=text(surface(header,1300,100),"Heading","VILLAGE LEADERBOARD",U.fromScale(1,1),U.new(),55);title.Font=E.Font.GothamBold;title.TextColor3=RGB.fromRGB(255,231,177)
 for _,definition in {{"AllTime",api.Farm and "ALL-TIME EARNINGS" or "ALL TIME",6.7},{"Server",api.Farm and "SERVER EARNINGS" or "SERVER",-6.7}} do
  local sheet=part(definition[1],V.new(12.5,11.8,.12),V.new(definition[3],10.7,-.5),RGB.fromRGB(232,215,174),E.Material.Fabric)
  local gui=surface(sheet,625,590)
  local paper=I.new("Frame");paper.Name="Parchment";paper.Size=U.fromScale(1,1);paper.BorderSizePixel=0;paper.BackgroundColor3=RGB.fromRGB(240,224,187);paper.Parent=gui
  local heading=text(gui,"Heading",definition[2],U.new(1,0,0,60),U.new(),38);heading.Font=E.Font.GothamBold
  local line=I.new("Frame");line.Name="Rule";line.BorderSizePixel=0;line.BackgroundColor3=RGB.fromRGB(152,116,70);line.Position=U.fromOffset(28,62);line.Size=U.new(1,-56,0,3);line.Parent=gui
  text(gui,"LevelHeading",api.Farm and "REBIRTHS" or "LEVEL",U.new(.14,0,0,20),U.new(.65,0,0,66),19)
  if api.Farm then text(gui,"EarningsHeading","EARNED",U.new(.21,0,0,20),U.new(.79,0,0,66),19).TextXAlignment=E.TextXAlignment.Right end
  for row=1,6 do
   local cell=I.new("Frame");cell.Name="Row"..row;cell.Size=U.new(1,-36,0,72);cell.Position=U.fromOffset(18,92+(row-1)*78);cell.BorderSizePixel=0
   cell.BackgroundColor3=RGB.fromRGB(172,137,87);cell.BackgroundTransparency=row%2==0 and .92 or 1;cell.Parent=gui
   local rank=text(cell,"Rank",tostring(row),U.new(.1,0,1,0),U.new(),36);rank.Font=E.Font.GothamBold
   if definition[1]=="Server" and row<=3 then
    rank.Text="";local icon=I.new("Frame");icon.Name="RankIcon";icon.Size=U.fromOffset(43,43);icon.Position=U.fromOffset(7,13);icon.BackgroundTransparency=1;icon.Parent=cell;Crown.Create(icon,row,api)
   end
   local name=text(cell,"PlayerName","",U.new(.55,-8,1,0),U.new(.1,6,0,0),40);name.TextXAlignment=E.TextXAlignment.Left;name.TextScaled=true
   local size=I.new("UITextSizeConstraint");size.MaxTextSize=40;size.MinTextSize=16;size.Parent=name
   text(cell,"Level","",U.new(.14,0,1,0),U.new(.65,0,0,0),36)
   local money=text(cell,"Money","",U.new(.21,-6,1,0),U.new(.79,0,0,0),39);money.TextXAlignment=E.TextXAlignment.Right;money.Font=E.Font.GothamBold
  end
  text(gui,"Status",definition[1]=="AllTime" and "Loading…" or "Waiting for miners…",U.new(1,-50,0,100),U.fromOffset(25,220),29)
  for _,x in {-5.7,5.7} do
   local nail=part("Parchment tack",V.new(.15,.15,.1),V.new(definition[3]+x,16.1,-.61),RGB.fromRGB(78,71,52),E.Material.Metal);nail.Shape=E.PartType.Ball
  end
 end
 if api.Scale then model.WorldPivot=frame;model:ScaleTo(api.Scale) end
 return model
end
return Board
