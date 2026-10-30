local fs=require('@lune/fs');local r=require('@lune/roblox')
local village=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx')):GetService('Workspace').MiningValley
local forestGame=r.deserializePlace(fs.readFile('MiningValley-Halloween.rbxlx'));local forest=forestGame:GetService('Workspace').MiningValley
local before=r.deserializePlace(fs.readFile('.tools/BeforeEventGate.rbxlx')):GetService('Workspace').MiningValley
local function signature(root)local out={};for _,p in root:GetDescendants() do if p:IsA('BasePart') then table.insert(out,p.Name..'|'..tostring(p.CFrame)..'|'..tostring(p.Size)..'|'..tostring(p.CanCollide)) end end;table.sort(out);return table.concat(out,'\n')end
for _,room in before.ExplorationRooms:GetChildren() do assert(signature(room)==signature(village.ExplorationRooms[room.Name]),'Mining room changed') end
assert(signature(before.MinerSpots)==signature(village.MinerSpots) and signature(before.Shortcuts)==signature(village.Shortcuts),'Miners/gates changed')
local integrated=village['Halloween forest'];assert(integrated and not integrated:FindFirstChild('CampSpawn') and integrated:GetAttribute('ForestFrame').Position.X==-146 and integrated:GetAttribute('WalkThrough') and integrated.ForestTrader,'Same-place forest and trader baked');assert(not integrated:FindFirstChild('Halloween gate') and not village['Seasonal event path']:FindFirstChild('Event path boundary'),'One shared gate with no invisible wall')
assert(forest:GetAttribute('EventWorld') and forest['Halloween gate'] and forest.CampSpawn)
assert(forestGame:GetService('Lighting').Ambient.R>.2 and forestGame:GetService('Lighting').OutdoorAmbient.B>.35,'Forest must remain readable')
assert(#forest.Scenery:GetChildren()>1000 and #forest.MinerSpots:GetChildren()==0)
local clients=forestGame:GetService('StarterPlayer').StarterPlayerScripts;assert(clients.Shop and clients.ToolBar and clients.CaveLighting and clients.EventGateFX and not clients:FindFirstChild('Miners') and not clients:FindFirstChild('Welcome') and not clients:FindFirstChild('Minecart'),'Forest client selection')
print('PASS event world bake: unchanged mining rooms/pads/rockfalls, integrated forest/fixed gates/no extra spawn, plus legacy standalone compatibility')
