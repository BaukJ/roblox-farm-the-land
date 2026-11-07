local fs=require('@lune/fs');local r=require('@lune/roblox')
local village=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx')):GetService('Workspace').MiningValley
local baseline=require('@lune/process').args[1] or '.tools/BeforeEventGate.rbxlx'
local before=r.deserializePlace(fs.readFile(baseline)):GetService('Workspace').MiningValley
local function signature(root)local out={};for _,p in root:GetDescendants() do if p:IsA('BasePart') then table.insert(out,p.Name..'|'..tostring(p.CFrame)..'|'..tostring(p.Size)..'|'..tostring(p.CanCollide)) end end;table.sort(out);return table.concat(out,'\n')end
for _,room in before.ExplorationRooms:GetChildren() do assert(signature(room)==signature(village.ExplorationRooms[room.Name]),'Mining room changed') end
assert(signature(before.MinerSpots)==signature(village.MinerSpots) and signature(before.Shortcuts)==signature(village.Shortcuts),'Miners/gates changed')
local integrated=village['Halloween forest'];assert(integrated and not integrated:FindFirstChild('CampSpawn') and integrated:GetAttribute('ForestFrame').Position.X==-146 and integrated:GetAttribute('WalkThrough') and integrated.ForestTrader,'Same-place forest and trader baked');assert(not integrated:FindFirstChild('Halloween gate') and not village['Seasonal event path']:FindFirstChild('Event path boundary'),'One shared gate with no invisible wall')
print('PASS event world bake: unchanged mining rooms/pads/rockfalls, integrated forest/fixed gates/no extra spawn')
