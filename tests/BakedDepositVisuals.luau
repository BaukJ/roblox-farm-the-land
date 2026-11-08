-- Exercise the actual shipped geometry rather than a simplified sibling fixture.
local fs=require('@lune/fs');local r=require('@lune/roblox')
local Visuals=require('../src/DepositVisuals')
local map=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx')):GetService('Workspace').MiningValley
local deposits,veins=0,{}
for _,wall in map:GetChildren() do if wall:IsA('BasePart') and wall:GetAttribute('OreType') then
 local found=Visuals.Veins(wall)
 assert(#found==15,wall.Name..' must resolve all 15 actual veins; found '..#found)
 for _,part in found do
  assert(not veins[part],'One vein was assigned to two deposits')
  assert(part:IsDescendantOf(map.Scenery),'Baked veins must be found inside Scenery')
  veins[part]=true
 end
 deposits+=1
end end
assert(deposits>0)
print('PASS actual baked deposit graphics: '..deposits..' walls × 15 unique nested veins')
