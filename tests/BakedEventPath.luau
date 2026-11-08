local fs=require('@lune/fs');local r=require('@lune/roblox')
local args=require('@lune/process').args
assert(args[1],'Supply the pre-change current place for preservation checks')
local function map(file)return r.deserializePlace(fs.readFile(file)):GetService('Workspace').MiningValley end
local before=map(args[1]);local after=map('MiningValley-Shop.rbxlx')
local function signature(root)
 local rows={};for _,p in root:GetDescendants() do if p:IsA('BasePart') then
  table.insert(rows,p:GetFullName()..'|'..tostring(p.CFrame)..'|'..tostring(p.Size)..'|'..tostring(p.Color)..'|'..tostring(p.Material)..'|'..tostring(p.Transparency)..'|'..tostring(p.CanCollide)..'|'..tostring(p.CanQuery))
 end end;table.sort(rows);return table.concat(rows,'\n')
end
for _,child in before:GetChildren() do if child.Name~='Seasonal event path' then
 assert(after:FindFirstChild(child.Name) and signature(child)==signature(after[child.Name]),'Unrelated geometry changed: '..child.Name)
end end
assert(signature(before['Seasonal event path']['Halloween gate'])==signature(after['Seasonal event path']['Halloween gate']),'Gate changed')
local path=after['Seasonal event path'];local trail=path['Worn seasonal path'];local square=after.Scenery['Village square']
assert(math.abs(trail.CFrame.Position.X+trail.Size.X/2-(square.CFrame.Position.X-square.Size.X/2))<.001,'Path boundary')
local support=path['Event trail foundation'];local meadow=after.Scenery.Meadow
assert(support.CFrame.Position.Y+support.Size.Y/2<meadow.CFrame.Position.Y+meadow.Size.Y/2-.1,'No coplanar grass/support')
print('PASS path boundary, separated grass/support, unchanged gate and all other map geometry')
