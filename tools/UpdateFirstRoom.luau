local SourcePath=require('./SourcePath')
local fs=require('@lune/fs');local r=require('@lune/roblox');local B=require('../src/FirstRoom')
local game=r.deserializePlace(fs.readFile(require('@lune/process').args[1] or 'MiningValley-Shop.rbxlx'))
local map=game:GetService('Workspace').MiningValley
local model=B.Upgrade(map,r);assert(B.Upgrade(map,r)==model)
local server=game:GetService('ServerScriptService')
local module=server:FindFirstChild('FirstRoom') or r.Instance.new('ModuleScript');module.Name='FirstRoom';module.Parent=server
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end
end end
fs.writeFile('.tools/FirstRoomBake.rbxlx',r.serializePlace(game,true));print('PASS first room bake/repeat',#model:GetChildren())
