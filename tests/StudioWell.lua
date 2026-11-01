-- EDIT native clearance checks; no player/profile mutation.
assert(game:GetService('RunService'):IsStudio() and not game:GetService('RunService'):IsRunning())
local map=workspace.MiningValley
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local count=0
for i=0,31 do
 local angle=i*math.pi/16
 local p=Vector3.new(math.sin(angle)*8,4,100+math.cos(angle)*8)
 local hit=workspace:Raycast(p,Vector3.new(0,-8,0),params)
 assert(hit and math.abs(hit.Position.Y-.18)<.1,'Well approach floor '..i)
 assert(not workspace:Raycast(hit.Position+Vector3.new(0,.2,0),Vector3.new(0,7,0),params),'Well approach headroom '..i)
 count+=1
end
local wall=workspace:Raycast(Vector3.new(0,1.5,108),Vector3.new(0,0,-6),params)
assert(wall and wall.Instance.Name=='Well dressed masonry','Well wall must remain solid')
for _,p in map.VillageArchitecture:GetChildren() do
 if p.Name:sub(1,5)=='Well ' then assert(p.Anchored and not p.CanTouch) end
end
print('PASS native well: '..count..' floor/headroom probes, solid wall and anchored touch-free art')
