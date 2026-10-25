-- Client command bar during Play. Geometry checks do not change player progress.
local map=workspace.MiningValley
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local errors={};local function check(ok,message) if not ok then table.insert(errors,message) end end
check(map:GetAttribute('LayoutVersion')==3,'Map version')
check(#map.ExplorationRooms:GetChildren()==11,'Eleven rooms')
check(#map.Shortcuts:GetChildren()==14,'Ten road gates and four independent shortcut ends')
check(#map.MinerSpots:GetChildren()==43,'40 mine spots and three workshop bays')
check(map:GetAttribute('MainTrailLength')>2200,'Longer route')
check(#map.ShortcutRoutes:GetChildren()==2,'Exactly two shortcuts')
for _,link in map.ShortcutRoutes:GetChildren() do
 check(link:GetAttribute('ShortcutDistance')<link:GetAttribute('MainDistance')*.55,'Shortcut does not save meaningful distance '..link.Name)
end
check(map.ShortcutRoutes.QuarryLink:GetAttribute('FromRoom')==1 and map.ShortcutRoutes.QuarryLink:GetAttribute('ToRoom')==3,'Early shortcut endpoints')
check(map.ShortcutRoutes.WarehouseLink:GetAttribute('FromRoom')==0 and map.ShortcutRoutes.WarehouseLink:GetAttribute('ToRoom')==7,'Warehouse shortcut endpoint')
local rooms=map.ExplorationRooms:GetChildren();table.sort(rooms,function(a,b)return a:GetAttribute('Index')<b:GetAttribute('Index') end)
for _,lane in ipairs(map.LaneRoutes:GetChildren()) do
 local a,b=lane:GetAttribute('From'),lane:GetAttribute('To')
 local delta=b-a
 check(math.abs(delta.Y)/Vector3.new(delta.X,0,delta.Z).Magnitude<(lane:GetAttribute('Kind')=='Shortcut' and .65 or .19),'Steep slope '..lane.Name)
 for _,offset in ipairs({-12,-6,0,6,12}) do
  local side=CFrame.lookAt(a,b).RightVector*offset
  local hit=workspace:Raycast(a+side+Vector3.new(0,4,0),delta,params)
  check(not hit,'Blocked lane '..lane.Name..': '..(hit and hit.Instance:GetFullName() or ''))
 end
 for step=0,60 do
  local p=a:Lerp(b,step/60)
    for _,offset in ipairs({-13,-7,0,7,13}) do
   local position=p+CFrame.lookAt(a,b).RightVector*offset
   local hit=workspace:Raycast(position+Vector3.new(0,3,0),Vector3.new(0,-7,0),params)
   check(hit~=nil,'Floor gap across width '..lane.Name..' at '..step..' / '..offset)
  end
  local hit=workspace:Raycast(p+Vector3.new(0,3,0),Vector3.new(0,-7,0),params)
  check(hit~=nil,'Floor gap '..lane.Name..' at '..step)
 end
end
local config=require(game.ReplicatedStorage.Mining.Config)
for _,room in rooms do
 local landmark=false
 for _,child in room:GetChildren() do if child:GetAttribute("RoomLandmark") then landmark=true end end
 check(landmark,"Missing themed landmark "..room.Name)
 local arrival=room:FindFirstChild("Area marker")
 check(arrival and not arrival:GetAttribute("FrontText"):match("^TO "),"Arrival sign should name the place")
 if room:GetAttribute("Index")<11 then check(room:FindFirstChild("Passage destination"),"Missing departure sign "..room.Name) end
end
for _,pad in map.MinerSpots:GetChildren() do
 local ore=pad:GetAttribute("OreType")
 if config.OrePadRooms[ore] then
  local room=rooms[config.OrePadRooms[ore]]
  check((pad.Position-room:GetAttribute("Center")).Magnitude<60,"Miner in wrong discovery room "..pad.Name)
 end
end
local clay=0
for _,wall in ipairs(map:GetChildren()) do
 if wall:IsA('BasePart') and wall:GetAttribute('OreType') then
  if wall:GetAttribute('OreType')=='Clay' then clay+=1 end
  for _,x in ipairs({-6,0,6}) do
   local from=wall.CFrame:PointToWorldSpace(Vector3.new(x,0,-10))
   local hit=workspace:Raycast(from,wall.CFrame.LookVector*-11,params)
   check(hit and hit.Instance==wall,'Hidden deposit '..wall.Name)
  end
 end
end
check(clay==3,'Three clay faces')
for _,pad in ipairs(map.MinerSpots:GetChildren()) do
 local wall=map:FindFirstChild(pad:GetAttribute('DepositName') or pad:GetAttribute('OreType')..'Wall'); if not wall then continue end;local tip=pad.CFrame:PointToWorldSpace(Vector3.new(0,2.32,-4.05));local p=wall.CFrame:PointToObjectSpace(tip)
 check(math.abs(p.Z+2)<.1 and math.abs(p.X)<9,'Miner contact '..pad.Name)
end
local final=map:GetAttribute('FinalChamberCenter')
check(final.Y< -100 and math.abs(final.X)<40 and math.abs(final.Z-100)<40,'Final chamber beneath village')
for _,gate in ipairs(map.Shortcuts:GetChildren()) do
 local collider=workspace:FindFirstChild('MyShortcutRocks') and workspace.MyShortcutRocks:FindFirstChild(gate.Name)
 check(not game:GetService('RunService'):IsRunning() or collider~=nil,'Missing local gate '..gate.Name)
end
for _,message in ipairs(errors) do warn(message) end
if #errors==0 then print('PASS EXPANDED MAP: 11 rooms, 14 gates, three clay faces, clear lanes, continuous floors, gentle slopes, exposed deposits, wall-contact miners and village foundations. Route '..math.floor(map:GetAttribute('MainTrailLength'))..' studs / '..math.floor(map:GetAttribute('MainTrailSeconds'))..' sec walking.') else warn('EXPANDED MAP ERRORS: '..#errors) end
