local fs=require('@lune/fs');local r=require('@lune/roblox')
local function load(path) return r.deserializePlace(fs.readFile(path)):GetService('Workspace').MiningValley end
local old=load(require('@lune/process').args[1] or '.tools/BeforeWell.rbxlx')
local map=load('MiningValley-Shop.rbxlx')
local function rounded(value) return (tostring(value):gsub('%-?%d+%.%d+',function(n) return string.format('%.3f',tonumber(n)) end)) end
local function signature(root)
 local result={};local list=root:GetDescendants();table.insert(list,root)
 for _,p in list do if p:IsA('BasePart') and p.Name:sub(1,5)~='Well ' then
  table.insert(result,p:GetFullName()..rounded(p.CFrame)..rounded(p.Size)..rounded(p.Color)..tostring(p.Material)..tostring(p.CanCollide))
 end end
 table.sort(result);return table.concat(result,'\n')
end
assert(signature(old)==signature(map),'Geometry outside the well changed')
local a=require('../src/VillageArchitecture');a.Upgrade(map,r);local before=signature(map)
a.Upgrade(map,r);assert(signature(map)==before,'Repeated architecture upgrade changed other geometry')
local count=#map.VillageArchitecture:GetChildren();a.Upgrade(map,r)
assert(#map.VillageArchitecture:GetChildren()==count,'Repeated well upgrade duplicated parts')
local counts={}
for _,p in map.VillageArchitecture:GetChildren() do
 if p.Name:sub(1,5)=='Well ' then
  counts[p.Name]=(counts[p.Name] or 0)+1;assert(p.Anchored and not p.CanTouch)
 end
end
assert(counts['Well dressed masonry']==48 and counts['Well broad coping stone']==16)
assert(counts['Well overlapping slate tile']==70 and counts['Well bucket oak stave']==12)
print('PASS well masonry/roof/bucket, repeat-safe upgrade and all non-well geometry preserved')
