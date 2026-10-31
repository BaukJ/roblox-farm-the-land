local fs=require('@lune/fs');local r=require('@lune/roblox');local Q=require('../src/LimestoneQuarry')
local map=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx')):GetService('Workspace').MiningValley
local input=require('@lune/process').args[1] or '.tools/BeforeLimestoneQuarry.rbxlx'
local old=r.deserializePlace(fs.readFile(input)):GetService('Workspace').MiningValley
local room=map.ExplorationRooms['Limestone Arch Garden'];local model=room['Limestone quarry']
assert(room:GetAttribute('QuarryVersion')==Q.Version and room:GetAttribute('FloorShape')=='Dog-leg limestone quarry')
assert(model['Quarry stone bench']:GetAttribute('EnergyRecoveryMultiplier')==2 and model['Quarry stone bench']:GetAttribute('BenchShopAccess')==false)
local function signature(root)local result={};local parts=root:GetDescendants();table.insert(parts,root);for _,p in parts do if p:IsA('BasePart') then table.insert(result,p.Name..'|'..tostring(p.CFrame)..'|'..tostring(p.Size)..'|'..tostring(p.CanCollide)) end end;table.sort(result);return table.concat(result,'\n') end
local before=signature(map);assert(Q.Upgrade(map,r)==model and before==signature(map),'Repeat changed geometry')
for _,other in old.ExplorationRooms:GetChildren() do if other:GetAttribute('Index')~=3 then assert(signature(other)==signature(map.ExplorationRooms[other.Name]),'Another room changed '..other.Name) end end
for _,pad in old.MinerSpots:GetChildren() do local p=map.MinerSpots[pad.Name];assert(p and p.CFrame==pad.CFrame and p:GetAttribute('WallContact')==pad:GetAttribute('WallContact'),'Saved miner pad changed') end
for _,gate in old.Shortcuts:GetChildren() do local p=map.Shortcuts[gate.Name];assert(p and p.CFrame==gate.CFrame and signature(p)==signature(gate),'Gate changed') end
for _,wall in old:GetChildren() do if wall:IsA('BasePart') and wall:GetAttribute('OreType') then assert(map[wall.Name].CFrame==wall.CFrame,'Deposit moved') end end
for _,p in model:GetDescendants() do if p:IsA('BasePart') then assert(p.Anchored and (not p.CanTouch or p:IsA("Seat")));if p.Name=='Crushed limestone floor' then assert(p.CanCollide and p.CFrame.UpVector.Y>.999) end end end
print('PASS quarry shape, bench2x, repeat, stable ore/pad/contact/gate IDs, unchanged other rooms')

if require('@lune/process').args[1] then
 for _,child in old:GetChildren() do if child.Name~='ExplorationRooms' then
  assert(map:FindFirstChild(child.Name) and signature(child)==signature(map[child.Name]),'Outside room3 changed '..child.Name)
 end end
 print('PASS wall repair preserves all geometry outside room3, including the current forest')
end
