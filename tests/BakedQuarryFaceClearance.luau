-- Supplemental conservative box samples; native floor/raycast and visual checks remain required.
local fs=require('@lune/fs');local r=require('@lune/roblox');local m=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx')):GetService('Workspace').MiningValley
for _,name in {'LimestoneQuarryWest','LimestoneQuarryNorth'} do
 local wall=m[name];local blockers={}
 for _,x in {-7,0,7} do for _,z in {-9,-14,-20} do for _,y in {-3.5,.5} do
  local sample=wall.CFrame:PointToWorldSpace(r.Vector3.new(x,y,z))
  for _,p in m:GetDescendants() do if p:IsA('BasePart') and p.CanCollide then
   local at=p.CFrame:PointToObjectSpace(sample);local half=p.Size/2
   if math.abs(at.X)<half.X and math.abs(at.Y)<half.Y and math.abs(at.Z)<half.Z then blockers[p:GetFullName()]=true end
  end end
 end end end
 for p in blockers do print('BLOCKER',name,p) end
 assert(next(blockers)==nil,'Obstructed new face approach '..name)
 print('PASS supplemental baked head/body samples',name)
end
