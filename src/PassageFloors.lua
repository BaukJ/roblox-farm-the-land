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

return PassageFloors
