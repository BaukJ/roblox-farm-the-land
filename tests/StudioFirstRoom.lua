-- EDIT-only native floors, gentle slopes and unobstructed mining approaches.
assert(game:GetService('RunService'):IsStudio() and not game:GetService('RunService'):IsRunning())
local map=workspace.MiningValley;local room=map.ExplorationRooms['Willow Clay Quarry']
local model=room['First room workings'];local ground=model:GetAttribute('CoalGroundFrame')
local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Include;ray.FilterDescendantsInstances={map};ray.RespectCanCollide=true
local count=0
local groundParts={};for _,p in model:GetChildren() do if p.Name=='Quarry ground' then table.insert(groundParts,p) end end
local groundRay=RaycastParams.new();groundRay.FilterType=Enum.RaycastFilterType.Include;groundRay.FilterDescendantsInstances=groundParts;groundRay.RespectCanCollide=true
for x=-20,20,2 do for z=-28,4,2 do
 local at=ground:PointToWorldSpace(Vector3.new(x,0,z))
 local hit=workspace:Raycast(at+Vector3.new(0,10,0),Vector3.new(0,-20,0),groundRay)
 assert(hit,'Missing coal approach floor '..x..','..z)
 local desired=-1.5*math.clamp((18-math.abs(x))/6,0,1)*math.clamp((z+24)/16,0,1)
 assert(math.abs(hit.Position.Y-(at.Y+desired))<.25,'Coal floor height '..x..','..z..' got '..hit.Position.Y)
 assert(hit.Normal.Y>.94,'Coal slope too steep '..x..','..z..' '..tostring(hit.Normal)..' '..hit.Instance:GetFullName())
 count+=1
end end
for _,id in {'ClayWall','ClayOutcrop1_2','ClayOutcrop1_3','CopperWall','CoalWall'} do
 local wall=map[id]
 for x=-7,7,1 do
  local at=wall.CFrame:PointToWorldSpace(Vector3.new(x,0,-3))
  local floor=workspace:Raycast(at+Vector3.new(0,3,0),Vector3.new(0,-12,0),ray)
  assert(floor,'Missing floor '..id)
  local start=CFrame.new(floor.Position+Vector3.new(0,3.2,0))
  local hit=workspace:Blockcast(start,Vector3.new(1.8,5.5,1.8),wall.CFrame.LookVector*4,ray)
  assert(not hit,'Obstructed approach '..id..' x='..x..' '..(hit and hit.Instance:GetFullName() or ''))
 end
end
for _,id in {'Clay_1','Clay_2','Coal_1'} do
 local pad=map.MinerSpots[id];local hit=workspace:Raycast(pad.Position+Vector3.new(0,2,0),Vector3.new(0,-5,0),groundRay)
 assert(hit and math.abs(pad.Position.Y-pad.Size.Y/2-hit.Position.Y)<.12,'Floating miner pad '..id)
end
print('PASS FIRST_ROOM_NATIVE',count,'coal floor/slope rays, full-width approaches, all three miner floors')
-- Include opaque decorative art as well as colliders when checking visibility.
local query,visible={},{}
for _,p in map:GetDescendants() do if p:IsA('BasePart') and p.Transparency<.95 and (p.Position-room:GetAttribute('Center')).Magnitude<105 then query[p]=p.CanQuery;p.CanQuery=true;table.insert(visible,p) end end
local view=RaycastParams.new();view.FilterType=Enum.RaycastFilterType.Include;view.FilterDescendantsInstances=visible
local ok,err=pcall(function()
 for _,id in {'ClayWall','ClayOutcrop1_2','ClayOutcrop1_3','CopperWall','CoalWall'} do local w=map[id]
  local veins=require(game.ReplicatedStorage.Mining.DepositVisuals).Veins(w);assert(#veins==15)
  for _,v in veins do local hit=workspace:Raycast(v.Position+w.CFrame.LookVector*12,-w.CFrame.LookVector*12.1,view)
   assert(hit and hit.Instance==v,'Covered vein '..id..' '..(hit and hit.Instance:GetFullName() or 'missing'))
  end
 end
end)
for p,value in query do p.CanQuery=value end
assert(ok,err);print('PASS FIRST_ROOM_VISIBILITY all75 ore block centres visible')
