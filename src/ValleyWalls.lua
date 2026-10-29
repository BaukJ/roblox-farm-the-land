-- Joined faceted rock surfaces and broken crowns over the existing safe cliff barriers.
local Walls={Version=1}
function Walls.Upgrade(map,api)
 api=api or {};local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame
 local I=api.Instance or Instance;local E=api.Enum or Enum;local RGB=api.Color3 or Color3
 local old=map:FindFirstChild("Valley rock faces");if old then old:Destroy() end
 local art=I.new("Model");art.Name="Valley rock faces";art:SetAttribute("Version",Walls.Version);art.Parent=map
 local function noise(p,seed) return (math.sin(p.X*12.9898+p.Z*7.233+seed*37.719)*43758.5453)%1 end
 local function part(name,size,frame,color,class)
  local p=I.new(class or "WedgePart");p.Name=name;p.Size=size;p.CFrame=frame;p.Color=color;p.Material=E.Material.Rock
  p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=art;return p
 end
 local function triangle(a,b,c,color)
  local ab,ac,bc=b-a,c-a,c-b
  if ab:Dot(ab)>ac:Dot(ac) and ab:Dot(ab)>bc:Dot(bc) then c,a=a,c
  elseif ac:Dot(ac)>bc:Dot(bc) then a,b=b,a end
  ab,ac,bc=b-a,c-a,c-b
  local right=ac:Cross(ab).Unit;local back=bc.Unit;local up=back:Cross(right).Unit
  local height=math.abs(ab:Dot(up))
  if height<.02 then return end
  part("Fractured rock plane",V.new(.12,height,math.max(.05,math.abs(ab:Dot(back)))),CF.fromMatrix((a+b)/2,right,up,back),color)
  part("Fractured rock plane",V.new(.12,height,math.max(.05,math.abs(ac:Dot(back)))),CF.fromMatrix((a+c)/2,-right,up,-back),color)
 end
 local lanes={}
 for _,lane in map.LaneRoutes:GetChildren() do lanes[lane.Name]=lane end
 local targets={};local crowns={};local obsolete={}
 for _,p in map:GetDescendants() do if p:IsA("BasePart") then
  if p.Name=="Valley cliff" or p.Name=="Quarry rock face" or p.Name=="Cavern rock face" or p.Name=="Portal shoulder" then table.insert(targets,p) end
  if p.Name=="Weathered rock" then table.insert(crowns,p) end
  if p.Parent==map.RoomFinish and (p.Name=="Weathered rock stratum" or p.Name=="Split cliff facet" or p.Name=="Angular cliff buttress" or p.Name=="Mossy cliff crown") then table.insert(obsolete,p) end
  if p.Name=="Hollow moss crown" then table.insert(obsolete,p) end
 end end
 for _,p in obsolete do p:Destroy() end
 table.sort(targets,function(a,b) local x,y=a.CFrame.Position,b.CFrame.Position;if x.X~=y.X then return x.X<y.X end;if x.Z~=y.Z then return x.Z<y.Z end;return x.Y<y.Y end)
 for _,wall in targets do
  local frame=wall.CFrame;local width,depth=wall.Size.X,wall.Size.Z
  if wall.Name=="Valley cliff" or wall.Name=="Portal shoulder" then
   local lane=lanes[wall:GetAttribute("CorridorId")]
   if lane then
    local a,b=lane:GetAttribute("From"),lane:GetAttribute("To");local d=b-a
    local t=math.clamp((frame.Position-a):Dot(d)/d:Dot(d),0,1)
    local side=(frame.Position-a-d*t):Dot(frame.RightVector)>=0 and 1 or -1
    frame*=CF.Angles(0,side*math.pi/2,0);width,depth=wall.Size.Z,wall.Size.X
   end
  end
  local underground=wall.Name=="Cavern rock face"
  local base=underground and V.new(100,108,110) or V.new(121,119,105)
  local columns=width>14 and 2 or 1;local rows=wall.Size.Y>25 and 3 or 2
  local grid={}
  for x=0,columns do grid[x]={};for y=0,rows do
   local u=-width/2+x*width/columns
   local v=-wall.Size.Y/2+y*wall.Size.Y/rows
   if y==rows then v+=.7+noise(frame.Position+V.new(u,0,0),1)*3.8
   elseif y>0 then v+=(noise(frame.Position+V.new(u,0,y),2)-.5)*2.4 end
   -- Keep the walking/ore zone close to the old face; upper rock can jut much further.
   local relief=y<2 and .65 or 5.5
   local inset=.18+noise(frame.Position+V.new(u,0,y),3)*relief
   grid[x][y]=frame:PointToWorldSpace(V.new(u,v,-depth/2-inset))
  end end
  for x=1,columns do for y=1,rows do
   local shade=(noise(frame.Position+V.new(x,0,y),4)-.5)*12
   local tint=RGB.fromRGB(base.X+shade,base.Y+shade,base.Z+shade)
   local a,b,c,d=grid[x-1][y-1],grid[x][y-1],grid[x][y],grid[x-1][y]
   if (x+y)%2==0 then triangle(a,b,c,tint);triangle(a,c,d,tint)
   else triangle(a,b,d,tint);triangle(b,c,d,tint) end
  end end
  -- Sloping, uneven cap stones conceal the straight top edge without a row of balls.
  for x=1,columns do
   local a,b=grid[x-1][rows],grid[x][rows]
   local c=frame:PointToWorldSpace(V.new(-width/2+(x-.5)*width/columns,wall.Size.Y/2+noise(frame.Position,x+5)*2,depth*.3))
   triangle(a,b,c,RGB.fromRGB(base.X-5,base.Y-4,base.Z-4))
  end
  if wall.Size.Y>25 then
   local ledge=part("Eroded cliff shoulder",V.new(width*.8,wall.Size.Y*.38,4.8),frame*CF.new(width*.12,wall.Size.Y*.24,-depth/2-1.5)*CF.Angles(0,0,(noise(frame.Position,8)-.5)*.22),RGB.fromRGB(base.X-7,base.Y-6,base.Z-5),"CornerWedgePart")
   ledge.CastShadow=true
  end
 end
 -- Keep old collision untouched, but replace rounded decorative crowns with rock shards.
 for _,rock in crowns do
  rock.Transparency=1
  for n=1,3 do
   local size=rock.Size*V.new(.55,.65,.65)
   local f=rock.CFrame*CF.new((n-2)*rock.Size.X*.22,(n%2)*rock.Size.Y*.1,0)*CF.Angles(.1*(n-2),n*1.7,.16*(n-2))
   part("Broken ridge stone",size,f,RGB.fromRGB(112+n*4,115+n*3,102+n*3),n==2 and "CornerWedgePart" or "WedgePart")
  end
 end
 art:SetAttribute("WallCount",#targets);art:SetAttribute("ReplacedCrowns",#crowns)
 return art
end
return Walls
