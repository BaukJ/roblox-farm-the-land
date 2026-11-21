local SourcePath=require('./SourcePath')
local fs=require('@lune/fs');local r=require('@lune/roblox')
local input=require('@lune/process').args[1] or 'MiningValley-Shop.rbxlx'
local game=r.deserializePlace(fs.readFile(input));local server=game:GetService('ServerScriptService')
local world=require('../src/core/SharedBinWorld');local model=world.Upgrade(game:GetService('Workspace').MiningValley,r)
assert(world.Upgrade(game:GetService('Workspace').MiningValley,r)==model,'Bin geometry not repeat-safe')
local module=server:FindFirstChild('SharedBinWorld') or r.Instance.new('ModuleScript');module.Name='SharedBinWorld';module.Parent=server
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end
end end
fs.writeFile('.tools/SharedBinsBake.rbxlx',r.serializePlace(game,true));print('PASS shared bin geometry bake/repeat')
