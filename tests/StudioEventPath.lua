-- EDIT-only refresh and native floor/grass checks. No player or profile changes.
assert(not game:GetService('RunService'):IsRunning(),'Stop Play first.')
local history=game:GetService('ChangeHistoryService');history:SetWaypoint('Before event path trim')
local path=require(game.ServerScriptService.EventEntrance).Upgrade(workspace.MiningValley)
local map=workspace.MiningValley;local square=map.Scenery['Village square'];local edge=square.Position.X-square.Size.X/2
local trail=path['Worn seasonal path'];local foundation=path['Event trail foundation']
assert(math.abs(trail.Position.X+trail.Size.X/2-edge)<.001,'Trail must stop at square boundary')
assert(foundation.Position.Y+foundation.Size.Y/2<map.Scenery.Meadow.Position.Y+map.Scenery.Meadow.Size.Y/2-.1,'Foundation below grass')
local filter=RaycastParams.new();filter.FilterType=Enum.RaycastFilterType.Include;filter.FilterDescendantsInstances={map.Scenery.Meadow,foundation,square}
local samples=0
for x=-150,-44,2 do for _,z in {85,86.5,88,95,102,103.5,105} do
 local hit=workspace:Raycast(Vector3.new(x,5,z),Vector3.new(0,-10,0),filter)
 assert(hit and math.abs(hit.Position.Y)<.01,'Continuous meadow floor')
 if z<88 or z>102 then assert(hit.Instance==map.Scenery.Meadow,'Grass verge must be exposed') end
 samples+=1
end end
history:SetWaypoint('Trim event path and lower support')
print('PASS event path: square boundary, grass verges and '..samples..' native floor rays')
