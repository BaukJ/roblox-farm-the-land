-- First-room working faces and a shallow coal hollow; saved IDs stay stable.
local FirstRoom={Version=9}
local function applyCollision(map,room)
 local center=room:GetAttribute('Center')
 local function update(part)
  if not part:IsA('BasePart') or not part.Anchored then return end
  if part.Transparency==1 then
   if part.CanCollide then part:Destroy() end
   return
  end
  -- Fading signs, animated foliage, ore overlays and the water surface are visual only.
  local name=part.Name
  if part:GetAttribute('FadeOnApproach') or name:sub(-5)==' vein'
   or name=='Hanging willow leaf strand' or name=='Willow lance leaf'
   or name=='Shallow winding stream' then return end
  part.CanCollide=true
 end
 for _,part in room:GetDescendants() do update(part) end
 -- The baked cliff skin and adjoining passage pieces live outside the room model.
 for _,root in {map.MapBoundary,map.Scenery,map:FindFirstChild('Valley rock faces'),map:FindFirstChild('RoomFinish')} do
  for _,part in root:GetDescendants() do
   if part:IsA('BasePart') then
    local offset=part.CFrame.Position-center
    -- A tall shield's centre can be far above the face it covers.
    local distance=part:GetAttribute('AntiClimb') and math.sqrt(offset.X^2+offset.Z^2) or offset.Magnitude
    if distance<90 then update(part) end
   end
  end
 end
end
local function setSign(sign,ore,text)
 sign.Name=ore..'Sign';sign:SetAttribute('FrontText',text);sign:SetAttribute('BackText',text)
 for _,label in sign:GetDescendants() do if label:IsA('TextLabel') then label.Text=text end end
end

local function convertWillowFace(map)
 -- CopperWall is the stable ID of the manual deposit beside the willow.
 local wall=map.CopperWall
 local clay=map.ClayWall
 local clayColor,clayText
 local veins,sign={}
 for _,part in map.Scenery:GetDescendants() do
  if not part:IsA('BasePart') then continue end
  if (part.CFrame.Position-clay.CFrame.Position).Magnitude<10 then
   if part.Name=='Clay vein' then clayColor=part.Color end
   if part.Name=='ClaySign' then clayText=part:GetAttribute('FrontText') end
  end
  if (part.CFrame.Position-wall.CFrame.Position).Magnitude<10 then
   if part.Name=='Copper vein' then table.insert(veins,part) end
   if part.Name=='CopperSign' then sign=part end
  end
 end
 for _,vein in veins do vein.Name='Clay vein';vein.Color=clayColor end
 setSign(sign,'Clay',clayText)
 wall:SetAttribute('OreType','Clay')
end

function FirstRoom.Upgrade(map,api)
 api=api or {};local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame;local I=api.Instance or Instance;local E=api.Enum or Enum
 local room=map.ExplorationRooms['Willow Clay Quarry']
 local version=room:GetAttribute('FirstRoomVersion')
 local function finish(model)
  convertWillowFace(map)
  room:SetAttribute('FirstRoomVersion',FirstRoom.Version)
  applyCollision(map,room)
  return model
 end
 local function clearFaces()
  local faces=map:FindFirstChild('Valley rock faces');local finish=map:FindFirstChild('RoomFinish')
  for _,wall in map:GetChildren() do if wall:IsA('BasePart') and wall:GetAttribute('OreType') and (wall.CFrame.Position-room:GetAttribute('Center')).Magnitude<90 then
   for _,root in {faces,finish} do if root then for _,p in root:GetDescendants() do if p:IsA('BasePart') then
    local at=wall.CFrame:PointToObjectSpace(p.CFrame.Position)
    if math.abs(at.X)<15 and math.abs(at.Y)<14 and at.Z> -8 and at.Z<8 and (root==faces or p.Name=='Angular cliff buttress' or p.Name=='Split cliff facet' or p.Name=='Weathered rock stratum') then p:Destroy() end
   end end end end
  end end
 end
 local function depth(x,z)return -1.5*math.clamp((18-math.abs(x))/6,0,1)*math.clamp((z+24)/16,0,1)end
 local function exposeCores(model)
  for _,p in model:GetChildren() do if p.Name=='Working face return' then p:Destroy() end end
  for _,wall in map:GetChildren() do if wall:IsA('BasePart') and wall:GetAttribute('OreType') and (wall.CFrame.Position-room:GetAttribute('Center')).Magnitude<90 then
   for _,coreRoot in {room,map.MapBoundary} do for _,p in coreRoot:GetChildren() do if p:IsA('BasePart') and (p.Name=='Quarry rock face' or p.Name=='Portal shoulder') then
    local at=wall.CFrame:PointToObjectSpace(p.CFrame.Position)
    if math.abs(at.X)>3 and math.abs(at.X)<28 and math.abs(at.Z)<16 then
     local half=math.abs(wall.CFrame.RightVector:Dot(p.CFrame.RightVector))*p.Size.X/2+math.abs(wall.CFrame.RightVector:Dot(p.CFrame.LookVector))*p.Size.Z/2
     local shift=(at.X<0 and -1 or 1)*math.max(0,11+half-math.abs(at.X))
     local original=p.CFrame.Position;local delta=wall.CFrame.RightVector*shift;p.CFrame+=delta
     for _,seal in map.MapBoundary:GetChildren() do if seal:IsA('BasePart') and seal.Name=='Cliff collision' then
      local d=seal.CFrame.Position-original;if V.new(d.X,0,d.Z).Magnitude<.1 then seal.CFrame+=delta end
     end end
    end
   end end end
   for _,side in {-1,1} do
    local p=I.new('Part');p.Name='Working face return';p.Size=V.new(3,14,8);p.CFrame=wall.CFrame*CF.new(side*10,0,3);p.Color=wall.Color;p.Material=E.Material.Rock;p.Anchored=true;p.CanCollide=true;p.CanQuery=true;p.CanTouch=false;p.Parent=model
   end
  end end
 end
 local function rebuildFloor(model,ground,radius,color,material)
 local function part(name,size,frame,color,material,class)
  local p=I.new(class or 'Part');p.Name=name;p.Size=size;p.CFrame=frame;p.Color=color;p.Material=material;p.Anchored=true;p.CanCollide=true;p.CanQuery=true;p.CanTouch=false;p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=model;return p
 end
 local localCenter=ground:PointToObjectSpace(room:GetAttribute('Center'))
 local disk={};for i=0,95 do local a=i*math.pi/48;table.insert(disk,{localCenter.X+math.cos(a)*radius,localCenter.Z+math.sin(a)*radius}) end
 local function clip(poly,axis,edge,greater)
  local out={}
  for i,a in poly do local b=poly[i%#poly+1];local aa=a[axis]-edge;local bb=b[axis]-edge
   if greater and aa>=0 or not greater and aa<=0 then table.insert(out,a) end
   if aa*bb<0 then local t=aa/(aa-bb);table.insert(out,{a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t}) end
  end;return out
 end
 local function depth(x,z)return -1.5*math.clamp((18-math.abs(x))/6,0,1)*math.clamp((z+24)/16,0,1)end
 local function triangle(a,b,c)
  local centroid=(a+b+c)/3
  a+=(a-centroid).Unit*.14;b+=(b-centroid).Unit*.14;c+=(c-centroid).Unit*.14
  local ab,ac,bc=b-a,c-a,c-b
  if ab.Magnitude>ac.Magnitude and ab.Magnitude>bc.Magnitude then c,a=a,c elseif ac.Magnitude>bc.Magnitude then a,b=b,a end
  ab,ac,bc=b-a,c-a,c-b
  if ac:Cross(ab).Magnitude<.001 then return end
  local right=ac:Cross(ab).Unit;local up=bc:Cross(right).Unit;local back=bc.Unit;local h=math.abs(ab:Dot(up))
  local normal=right.Y>0 and right or -right
  for _,d in {{(a+b)/2-normal*3,right,back,math.abs(ab:Dot(back))},{(a+c)/2-normal*3,-right,-back,math.abs(ac:Dot(back))}} do
   if d[4]>.001 then part('Quarry ground',V.new(6,h+.04,d[4]+.04),CF.fromMatrix(d[1],d[2],up,d[3]),color,material,'WedgePart') end
  end
 end
 local function surface(poly,lower)
  if #poly<3 then return end
  local points={};for _,p in poly do table.insert(points,ground:PointToWorldSpace(V.new(p[1],lower and depth(p[1],p[2]) or 0,p[2]))) end
  for i=2,#points-1 do triangle(points[1],points[i],points[i+1]) end
 end
 surface(clip(disk,1,-18,false));surface(clip(disk,1,18,true))
 local middle=clip(clip(disk,1,-18,true),1,18,false);surface(clip(middle,2,-24,false))
 local xs={-18,-12,0,12,18};local zs={-24,-16,-8,0,16}
 for x=1,#xs-1 do for z=1,#zs-1 do surface(clip(clip(clip(clip(disk,1,xs[x],true),1,xs[x+1],false),2,zs[z],true),2,zs[z+1],false),true) end end

 end
 if version==FirstRoom.Version then
  applyCollision(map,room)
  return room['First room workings']
 end
 if version==8 then return finish(room['First room workings']) end
 if version and version>=5 then local model=room['First room workings'];clearFaces();exposeCores(model);return finish(model) end
 if version then
  local model=room['First room workings'];local color,material
  for _,p in model:GetChildren() do if p:IsA('WedgePart') then color=p.Color;material=p.Material;p:Destroy() end end
  rebuildFloor(model,model:GetAttribute('CoalGroundFrame'),76,color,material)
  clearFaces();exposeCores(model);return finish(model)
 end
 local center=room:GetAttribute('Center')
 local ids={'ClayWall','ClayOutcrop1_2','ClayOutcrop1_3','CopperWall','CoalWall'}
 local frames,assemblies,styles={},{},{}
 for _,id in ids do
  local wall=map[id];local ore=wall:GetAttribute('OreType');frames[id]=wall.CFrame
  local list={wall}
  for _,p in map.Scenery:GetDescendants() do if p:IsA('BasePart') then
   local at=wall.CFrame:PointToObjectSpace(p.CFrame.Position)
   if math.abs(at.X)<14 and math.abs(at.Y)<10 and math.abs(at.Z)<6 and (p.Name==ore..' vein' or p.Name==ore..'Sign' or p.Name=='Weathered rock') then table.insert(list,p) end
   if p.Name==ore..' vein' then styles[ore]=styles[ore] or {};styles[ore].Color=p.Color end
   if p.Name==ore..'Sign' then styles[ore]=styles[ore] or {};styles[ore].Text=p:GetAttribute('FrontText') end
  end end
  if map:FindFirstChild('RoomFinish') then for _,p in map.RoomFinish:GetChildren() do if p:IsA('BasePart') and (p.CFrame.Position-wall.CFrame.Position).Magnitude<17 and (p.Name:find('pit prop') or p.Name:find('Pit prop') or p.Name=='Quarry oak lintel') then table.insert(list,p) end end end
  assemblies[id]=list
 end
 local model=I.new('Model');model.Name='First room workings';model.Parent=room
 local function part(name,size,frame,color,material,class)
  local p=I.new(class or 'Part');p.Name=name;p.Size=size;p.CFrame=frame;p.Color=color;p.Material=material;p.Anchored=true;p.CanCollide=true;p.CanQuery=true;p.CanTouch=false;p.TopSurface=E.SurfaceType.Smooth;p.BottomSurface=E.SurfaceType.Smooth;p.Parent=model;return p
 end
 local destination={ClayWall=frames.ClayWall,ClayOutcrop1_2=frames.CoalWall,ClayOutcrop1_3=frames.ClayOutcrop1_3,CopperWall=frames.ClayOutcrop1_2,CoalWall=frames.CopperWall*CF.new(0,-1.5,3)}
 local ores={ClayWall='Clay',ClayOutcrop1_2='Clay',ClayOutcrop1_3='Copper',CopperWall='Copper',CoalWall='Coal'}
 for _,id in ids do
  local wall=map[id];local oldOre=wall:GetAttribute('OreType');local ore=ores[id]
  for _,p in assemblies[id] do
   local f=frames[id]:ToObjectSpace(p.CFrame)
   if p.Name=='Weathered rock' then local at=f.Position;f=CF.new(at.X<0 and -13 or 13,at.Y,at.Z)*f.Rotation end
   p.CFrame=destination[id]*f
   if p.Name==oldOre..' vein' then p.Name=ore..' vein';p.Color=styles[ore].Color end
   if p.Name==oldOre..'Sign' then setSign(p,ore,styles[ore].Text) end
  end
  wall:SetAttribute('OreType',ore)
 end
 local coalBase=frames.CopperWall
 local delta=destination.CoalWall.Position-coalBase.Position
 for _,root in {room,map.MapBoundary} do for _,p in root:GetChildren() do if p:IsA('BasePart') and (p.Name=='Quarry rock face' or p.Name=='Cliff collision') then
  local at=coalBase:PointToObjectSpace(p.CFrame.Position)
  if math.abs(at.X)<2 and math.abs(at.Z-5.5)<2 then p.CFrame+=delta end
 end end end
 for _,entry in {{'Clay_1','ClayWall'},{'Clay_2','ClayOutcrop1_2'},{'Coal_1','CoalWall'}} do
  local pad=map.MinerSpots[entry[1]];local wall=map[entry[2]]
  pad.CFrame=wall.CFrame*CF.new(0,-5.32,-6)*CF.Angles(0,math.pi,0)
  pad:SetAttribute('DepositName',wall.Name);pad:SetAttribute('WallContact',wall.CFrame:PointToWorldSpace(V.new(0,-3,-2)))
 end
 local floor=room['Room floor']
 local ground=CF.new(coalBase.Position.X,center.Y,coalBase.Position.Z)*coalBase.Rotation
 rebuildFloor(model,ground,floor.Size.Y/2,floor.Color,floor.Material)
 floor:Destroy()
 for _,root in {map.Scenery,map:FindFirstChild('RoomFinish')} do if root then for _,p in root:GetDescendants() do if p:IsA('BasePart') then
  local at=ground:PointToObjectSpace(p.CFrame.Position)
  if math.abs(at.X)<18 and at.Z> -24 and at.Z<0 and math.abs(p.CFrame.Position.Y-center.Y)<.5 then p.CFrame+=V.new(0,depth(at.X,at.Z),0) end
 end end end end
 clearFaces();exposeCores(model);model:SetAttribute('CoalGroundFrame',ground)
 return finish(model)
end
return FirstRoom
