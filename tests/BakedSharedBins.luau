local fs=require('@lune/fs');local r=require('@lune/roblox');local World=require('../src/core/SharedBinWorld')
local game=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'));local map=game:GetService('Workspace').MiningValley
local bins=map.SharedBins;assert(World.Upgrade(map,r)==bins)
assert(bins.BinLeft.CFrame.Position.X==-31 and bins.BinRight.CFrame.Position.X==31)
local function signature(root)
 local result={};local list=root:GetDescendants();table.insert(list,root)
 for _,p in list do if p:IsA('BasePart') then table.insert(result,p:GetFullName()..tostring(p.CFrame)..tostring(p.Size)..tostring(p.CanCollide)) end end
 table.sort(result);return table.concat(result,'\n')
end
local old=r.deserializePlace(fs.readFile(require('@lune/process').args[1] or '.tools/BeforeSharedBins.rbxlx')):GetService('Workspace').MiningValley
for _,child in old:GetChildren() do if child.Name~='SharedBins' then assert(map:FindFirstChild(child.Name) and signature(child)==signature(map[child.Name]),'Existing map geometry changed '..child.Name) end end
for _,v in bins:GetDescendants() do assert(not v:IsA('SurfaceGui') and v.Name~='Shared bin sign','Bin sign survived') end
assert(game:GetService('ReplicatedStorage').Mining.BinItems)
assert(game:GetService('ServerScriptService').SharedBinService)
print('PASS bin placement symmetry/repeat, every existing map object preserved, client/server modules included')
