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
local meadow=map:FindFirstChild("Meadow",true)
local apron=map:FindFirstChild("Entrance ground apron",true)
local connection=map:FindFirstChild("Village trail connection",true)
check(meadow and apron and connection,"Missing entrance floor")
if meadow and apron and connection then
 local edge=meadow.Position.Z-meadow.Size.Z/2
 check(apron.Position.Z+apron.Size.Z/2<=edge+.001,"Rock apron overlaps meadow at the same height")
 check(connection.Position.Z+connection.Size.Z/2<=edge+.001,"Village trail bridge overlaps meadow at the same height")
 local seam=RaycastParams.new();seam.FilterType=Enum.RaycastFilterType.Include;seam.FilterDescendantsInstances={meadow,apron,connection};seam.RespectCanCollide=true
 for _,x in {-13,-5,0,5,13,25,55} do for _,z in {9.5,10,10.5,20,30} do
  local hit=workspace:Raycast(Vector3.new(x,3,z),Vector3.new(0,-7,0),seam)
  check(hit and math.abs(hit.Position.Y)<.15,"Entrance seam floor gap")
 end end
 local landings=0
 for _,part in map:GetDescendants() do
  if part:IsA("BasePart") and part.Name=="Passage landing" and math.abs(part.Position.Y+3)<.3 then
   landings+=1;check(part.Position.Y+part.Size.Y/2< -.1,"Village landing competes with grass")
  end
 end
 check(landings==2,"Two village landing seams")
end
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
  local room
  for _,candidate in rooms do if math.abs(candidate:GetAttribute("Center").Y+5.5-wall.Position.Y)<.02 then room=candidate;break end end
  check(room~=nil,"Deposit without a room "..wall.Name)
  if room then
   local center=room:GetAttribute("Center")
   local reach=Vector3.new(wall.Position.X-center.X,0,wall.Position.Z-center.Z).Magnitude
   local proud=room:GetAttribute("Radius")-5-(reach-wall.Size.Z/2)
   check(proud>.4 and proud<3.01,"Deposit not seated into cliff "..wall.Name)
  end
  local veins=0
  for _,piece in map:GetDescendants() do
   if piece:IsA("BasePart") and piece.Name==wall:GetAttribute("OreType").." vein" then
    local offset=wall.CFrame:PointToObjectSpace(piece.Position)
    if math.abs(offset.X)<10 and math.abs(offset.Y)<7 and math.abs(offset.Z+2)<1 then
     veins+=1
     check(offset.Z-piece.Size.Z/2< -2 and offset.Z+piece.Size.Z/2> -2,"Ore chunk must emerge from rock "..wall.Name)
    end
   end
  end
  check(veins==15,"Missing embedded ore chunks "..wall.Name)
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
local shields={}
for _,part in map.MapBoundary:GetChildren() do
 if part:GetAttribute("AntiClimb") then
  table.insert(shields,part)
  check(part.Transparency==1 and part.CanCollide and not part.CanTouch,"Invalid cliff collision")
  check(part.Size.Y>=56 and part.CFrame.UpVector:Dot(Vector3.yAxis)>.99999,"Climbable cliff slope")
 end
end
local protected=0
for _,wall in map:GetDescendants() do
 if wall:IsA("BasePart") and (wall.Name=="Portal shoulder" or wall.Name=="Tunnel wall" or wall.Name=="Valley cliff" or wall.Name=="Quarry rock face" or wall.Name=="Cavern rock face") then
  protected+=1;local found=false
  for _,shield in shields do
   if (Vector3.new(shield.Position.X,0,shield.Position.Z)-Vector3.new(wall.Position.X,0,wall.Position.Z)).Magnitude<.01 then found=true;break end
  end
  check(found,"Unprotected cliff "..wall:GetFullName())
 end
end
check(#shields==protected and protected>300,"Every cliff needs a smooth collision shield")
if game:GetService("RunService"):IsRunning() and game:GetService("RunService"):IsClient() then
 local opened=game.Players.LocalPlayer.Shortcuts
 for _,gate in map.Shortcuts:GetChildren() do
  local seal=workspace.MyShortcutRocks:FindFirstChild(gate.Name.."Collision")
  check(seal and seal.Size.X>=32 and seal.Size.Y==(gate:GetAttribute("CollisionHeight") or 128) and seal.CFrame.UpVector.Y>.99999,"Missing upright gate seal "..gate.Name)
  if seal then check(seal.CanCollide~=(opened:GetAttribute(gate.Name)==true),"Gate collision does not follow personal unlock") end
 end
end
for _,message in ipairs(errors) do warn(message) end
if #errors==0 then print('PASS EXPANDED MAP: 11 rooms, 14 gates, three clay faces, clear lanes, continuous floors, gentle slopes, exposed deposits, wall-contact miners and village foundations. Route '..math.floor(map:GetAttribute('MainTrailLength'))..' studs / '..math.floor(map:GetAttribute('MainTrailSeconds'))..' sec walking.') else warn('EXPANDED MAP ERRORS: '..#errors) end

assert(#errors==0,"Expanded map collision audit failed")
