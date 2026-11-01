-- EDIT only: isolated rubble at the real ten gate frames; no player/save changes.
assert(game:GetService('RunService'):IsStudio() and not game:GetService('RunService'):IsRunning())
local map=workspace.MiningValley
local module=game.ReplicatedStorage.Mining.RockfallModel:Clone();module.Parent=game.ReplicatedStorage
local Rockfall=require(module)
local fixture=Instance.new('Folder');fixture.Name='RockfallPileChecks';fixture.Parent=workspace
local rubbleOnly=RaycastParams.new();rubbleOnly.FilterType=Enum.RaycastFilterType.Include;rubbleOnly.FilterDescendantsInstances={fixture};rubbleOnly.RespectCanCollide=true
local world=RaycastParams.new();world.FilterType=Enum.RaycastFilterType.Include;world.FilterDescendantsInstances={map};world.RespectCanCollide=true
local count=0
local ok,err=xpcall(function()
 for _,gate in map.Shortcuts:GetChildren() do if gate:GetAttribute('Kind')=='MainRoad' then
  local frame=gate.CFrame*CFrame.new(0,-18,0)
  local pile=Instance.new('Model');pile.Parent=fixture;Rockfall.Populate(pile,frame);Rockfall.Update(pile,5,true)
  -- Wider than the actual 6.85-stud cart: generous straight/offset/angled sweeps.
  for _,x in {-1,0,1} do for _,angle in {-.15,0,.15} do
   local start=frame*CFrame.new(x,3,-15)*CFrame.Angles(0,angle,0)
   assert(not workspace:Blockcast(start,Vector3.new(7,4,8),frame:VectorToWorldSpace(Vector3.new(0,0,30)),rubbleOnly),'Cart corridor obstructed: '..gate.Name)
  end end
  for _,side in {-1,1} do
   for _,z in {-6,-3,0,3,6} do
    local from=frame:PointToWorldSpace(Vector3.new(0,1.3,z))
    assert(workspace:Raycast(from,frame:VectorToWorldSpace(Vector3.new(side*13,0,0)),rubbleOnly),'Gap in solid side pile: '..gate.Name)
   end
  end
  for _,z in {-12,-6,0,6,12} do for _,x in {-3.5,0,3.5} do
   local at=frame:PointToWorldSpace(Vector3.new(x,0,z))
   local floor=workspace:Raycast(at+Vector3.new(0,10,0),Vector3.new(0,-25,0),world)
   assert(floor and floor.Normal.Y>.6,'Missing native central floor: '..gate.Name)
   assert(not workspace:Raycast(floor.Position+Vector3.new(0,.3,0),Vector3.new(0,5,0),world),'Central headroom: '..gate.Name)
  end end
  Rockfall.Update(pile,0,false)
  for _,v in pile:GetChildren() do if v:GetAttribute('ClearedRubble') then assert(v.Transparency==1 and not v.CanCollide and not v.CanQuery) end end
  pile:Destroy();count+=1
 end end
 assert(count==10,'Expected ten road gates')
 print('PASS ROCKFALL PILES: ten real gate frames, native floors/headroom, seven-stud cart sweeps with offset/yaw margin, solid side piles, hidden collision reset')
end,debug.traceback)
fixture:Destroy();module:Destroy();assert(ok,err)
