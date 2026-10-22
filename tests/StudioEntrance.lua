-- Client command bar in Play. Covers the previously uncovered entrance shoulder.
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={workspace.MiningValley};params.RespectCanCollide=true
for x=0,45,3 do for z=-12,24,3 do
 local hit=workspace:Raycast(Vector3.new(x,8,z),Vector3.new(0,-20,0),params)
 assert(hit,'Entrance gap at '..x..','..z)
end end
print('PASS entrance shoulder: dense collision grid includes the previous holes at 15,5 through 30,15')
