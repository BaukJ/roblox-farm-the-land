-- Read-only native geometry checks; EDIT or server Play. No player changes.
local map=workspace.MiningValley;local room=map.ExplorationRooms['Limestone Arch Garden'];local c=room:GetAttribute('Center');local model=room['Limestone quarry'];local count=0
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local function floor(p)
 local hit=workspace:Raycast(p+Vector3.new(0,1,0),Vector3.new(0,-5,0),params)
 assert(hit and math.abs(hit.Position.Y-c.Y)<1,'Missing flat floor at '..tostring(p));count+=1
 local ceiling=workspace:Raycast(p+Vector3.new(0,1.1,0),Vector3.new(0,8,0),params);assert(not ceiling,'Blocked headroom at '..tostring(p)..' '..(ceiling and ceiling.Instance:GetFullName() or ''))
end
local f=model:GetAttribute('ArchFrame')
for z=-18,18,3 do for _,x in {-7,0,7} do floor(f:PointToWorldSpace(Vector3.new(x,0,z))) end end
for _,lane in map.LaneRoutes:GetChildren() do if lane.Name=='Road2' or lane.Name=='Road3' or lane.Name=='QuarryLink' then
 local a,b=lane:GetAttribute('From'),lane:GetAttribute('To');local endPoint=(a-c).Magnitude<(b-c).Magnitude and a or b
 local direction=Vector3.new(endPoint.X-c.X,0,endPoint.Z-c.Z).Unit;local side=Vector3.new(-direction.Z,0,direction.X)
 for t=30,42,3 do for _,x in {-8,0,8} do floor(c+direction*t+side*x) end end
end end
for _,deposit in map:GetChildren() do if deposit:IsA('BasePart') and deposit:GetAttribute('OreType') and (deposit.Position-c).Magnitude<60 then
 for _,x in {-7,0,7} do floor(deposit.CFrame:PointToWorldSpace(Vector3.new(x,-5.5,-9))) end
 local hit=workspace:Raycast(deposit.CFrame:PointToWorldSpace(Vector3.new(0,0,-10)),-deposit.CFrame.LookVector*12,params);assert(hit and hit.Instance==deposit,'Ore not exposed '..deposit.Name)
end end
floor(c+Vector3.new(20,0,16));floor(c+Vector3.new(28,0,24));
local seat=model['Quarry stone bench'];assert(seat:IsA('Seat') and seat:GetAttribute('EnergyRecoveryMultiplier')==2);local bench=model:GetAttribute('BenchFrame');floor(bench:PointToWorldSpace(Vector3.new(0,0,-5)))
print('PASS native quarry: '..count..' floor/headroom samples, all3 entrances, broad arch, ore faces and bench approach')
