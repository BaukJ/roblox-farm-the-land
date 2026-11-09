local PassageFloors={}

-- Level runs measured from the lane markers to beyond the adjoining floor rims.
-- The remaining rooms have circular floors extending 13 studs beyond the markers.
local runs={
 Entrance={11.5,16.5},
 Road1={16.5,16.5},
 Road2={24.5,24.5},
 Road3={21,14.5},
 QuarryLink={18,18},
 WarehouseLink={6,14.5},
}

function PassageFloors.Upgrade(map,api)
 local CF=api and api.CFrame or CFrame
 local V=api and api.Vector3 or Vector3
 local floors,paths={},{}
 for _,part in map.Scenery:GetChildren() do
  if part.Name=="Sloping trail floor" then table.insert(floors,part) end
  if part.Name=="Winding road" then table.insert(paths,part) end
 end
 local changed=false
 for _,lane in map.LaneRoutes:GetChildren() do
  if lane:GetAttribute("GradeFrom") then continue end
  local from,to=lane:GetAttribute("From"),lane:GetAttribute("To")
  local middle=from:Lerp(to,.5)
  local function atMiddle(parts)
   for index,part in parts do
    local offset=part.CFrame.Position-middle
    if V.new(offset.X,0,offset.Z).Magnitude<3 then return table.remove(parts,index) end
   end
   error("Missing passage surface for "..lane.Name)
  end
  local floor,path=atMiddle(floors),atMiddle(paths)
  local direction=V.new(to.X-from.X,0,to.Z-from.Z).Unit
  local function level(point)
   -- Clear coplanar room geometry. Keep village floors below the meadow.
   return point+V.new(0,point.Y==0 and -.12 or .035,0)
  end
  local start,finish=level(from),level(to)
  local run=runs[lane.Name]
  local gradeFrom=start+direction*(run and run[1] or 14.5)
  local gradeTo=finish-direction*(run and run[2] or 14.5)
  local points={start,gradeFrom}
  -- The asymmetric quarry mouth needs more clearance. Keep the rockfall at
  -- its original floor height without extending the other landing needlessly.
  if lane.Name=="Road3" then table.insert(points,middle) end
  table.insert(points,gradeTo)
  table.insert(points,finish)
  for i=1,#points-1 do
   local a,b=points[i],points[i+1]
   local frame=CF.lookAt(a:Lerp(b,.5),b)
   local length=(b-a).Magnitude
   local surface=floor:Clone()
   surface.Size=V.new(floor.Size.X,floor.Size.Y,length+.08)
   surface.CFrame=frame*CF.new(0,-floor.Size.Y/2,0)
   surface.Parent=floor.Parent

   local track=path:Clone()
   track.Size=V.new(path.Size.X,path.Size.Y,length)
   track.CFrame=frame*CF.new(0,.05-path.Size.Y/2,0)
   track.CanCollide=false
   track.CanTouch=false
   track.CanQuery=false
   track.Parent=path.Parent
  end
  floor:Destroy()
  path:Destroy()
  lane:SetAttribute("GradeFrom",gradeFrom)
  lane:SetAttribute("GradeTo",gradeTo)
  changed=true
 end
 return changed
end

local function clip(poly,distance,keepSign)
 local result={}
 for i,a in poly do
  local b=poly[i%#poly+1]
  local da,db=distance(a),distance(b)
  if da*keepSign>=0 then table.insert(result,a) end
  if da*db<0 then table.insert(result,a:Lerp(b,da/(da-db))) end
 end
 return result
end

-- The room slabs, Willow wedges and upright circular floor each have a flat
-- or slightly sloped surface that can be clipped before rebuilding the solid.
local function surface(part,V,E)
 local frame,half=part.CFrame,part.Size/2
 local function at(x,y,z)return frame:PointToWorldSpace(V.new(x,y,z)) end
 if part:IsA("WedgePart") then
  local x=frame.RightVector.Y>0 and half.X or -half.X
  return {at(x,-half.Y,-half.Z),at(x,-half.Y,half.Z),at(x,half.Y,half.Z)},part.Size.X
 end
 if part.Shape==E.PartType.Cylinder then
  local points={}
  for i=0,95 do
   local angle=i*math.pi/48
   table.insert(points,at(half.X,half.Y*math.cos(angle),half.Z*math.sin(angle)))
  end
  return points,part.Size.X
 end
 return {at(-half.X,half.Y,-half.Z),at(-half.X,half.Y,half.Z),
  at(half.X,half.Y,half.Z),at(half.X,half.Y,-half.Z)},part.Size.Y
end

local function buildSurface(poly,source,thickness,CF,V,I,E)
 for i=2,#poly-1 do
  local a,b,c=poly[1],poly[i],poly[i+1]
  if (b-a).Magnitude>(c-b).Magnitude and (b-a).Magnitude>(c-a).Magnitude then
   a,c=c,a
  elseif (c-a).Magnitude>(c-b).Magnitude then
   a,b=b,a
  end
  local ab,ac,bc=b-a,c-a,c-b
  local cross=ac:Cross(ab)
  if cross.Magnitude<.001 then continue end
  local right,back=cross.Unit,bc.Unit
  local up=back:Cross(right)
  local height=math.abs(ab:Dot(up))
  local normal=right.Y>0 and right or -right
  for _,side in {{a:Lerp(b,.5),right,back,math.abs(ab:Dot(back))},
   {a:Lerp(c,.5),-right,-back,math.abs(ac:Dot(back))}} do
   if side[4]<.005 or height<.005 then continue end
   local wedge=I.new("WedgePart")
   wedge.Name=source.Name
   wedge.Size=V.new(thickness,height+.025,side[4]+.025)
   wedge.CFrame=CF.fromMatrix(side[1]-normal*thickness/2,side[2],up,side[3])
   wedge.Color=source.Color
   wedge.Material=source.Material
   wedge.Anchored=true
   wedge.CanCollide=source.CanCollide
   wedge.CanQuery=source.CanQuery
   wedge.CanTouch=source.CanTouch
   wedge.CastShadow=source.CastShadow
   wedge.TopSurface=E.SurfaceType.Smooth
   wedge.BottomSurface=E.SurfaceType.Smooth
   wedge.Parent=source.Parent
  end
 end
end

function PassageFloors.TrimRoomMouths(map,api)
 if map:GetAttribute("EarlyPassageMouthsTrimmed") then return end
 local CF=api and api.CFrame or CFrame
 local V=api and api.Vector3 or Vector3
 local I=api and api.Instance or Instance
 local E=api and api.Enum or Enum
 local rooms=map.ExplorationRooms
 local willow=rooms["Willow Clay Quarry"]
 local copper=rooms["Copper Cart Hollow"]
 local quarry=rooms["Limestone Arch Garden"]
 local zinc=rooms["Old Zinc Hoist"]
 local floorNames={["Quarry ground"]=true,["Hollow floor"]=true,["Crushed limestone floor"]=true,
  ["Worn quarry path"]=true,["Room floor"]=true}
 for _,connection in {{"Road2",copper,quarry},{"QuarryLink",willow,quarry},{"Road3",quarry,zinc}} do
  local lane=map.LaneRoutes[connection[1]]
  local from,to=lane:GetAttribute("From"),lane:GetAttribute("To")
  for _,mouth in {{connection[2],from,to},{connection[3],to,from}} do
   local room,port,opposite=table.unpack(mouth)
   local frame=CF.lookAt(port,V.new(opposite.X,port.Y,opposite.Z))
   -- Leave the floor overlapping the stone landing on the room side.
   local function ahead(p)return (p-port):Dot(frame.LookVector)+1.5 end
   local function across(p)return (p-port):Dot(frame.RightVector) end
   local function left(p)return across(p)+17.5 end
   local function right(p)return across(p)-17.5 end
   for _,part in room:GetDescendants() do
    if not floorNames[part.Name] or not part:IsA("BasePart") then continue end
    local poly,thickness=surface(part,V,E)
    local outside=clip(poly,ahead,1)
    if #clip(clip(outside,left,1),right,-1)<3 then continue end
    buildSurface(clip(poly,ahead,-1),part,thickness,CF,V,I,E)
    buildSurface(clip(outside,left,-1),part,thickness,CF,V,I,E)
    buildSurface(clip(outside,right,1),part,thickness,CF,V,I,E)
    part:Destroy()
   end
  end
 end
 map:SetAttribute("EarlyPassageMouthsTrimmed",true)
end

return PassageFloors
