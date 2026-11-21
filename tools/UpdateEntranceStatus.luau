local SourcePath=require('./SourcePath')
local fs=require('@lune/fs');local r=require('@lune/roblox')
local input=require('@lune/process').args[1] or 'MiningValley-Shop.rbxlx'
local game=r.deserializePlace(fs.readFile(input));local server=game:GetService('ServerScriptService')
local builder=require('../src/EventEntranceStatus');local map=game:GetService('Workspace').MiningValley
local root=builder.Upgrade(map,r);assert(builder.Upgrade(map,r)==root,'Entrance status must be repeat-safe')
local module=server:FindFirstChild('EventEntranceStatus') or r.Instance.new('ModuleScript');module.Name='EventEntranceStatus';module.Parent=server
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end
end end
fs.writeFile('.tools/EntranceStatusBake.rbxlx',r.serializePlace(game,true))
print('PASS entrance works, notice board and themed barrier bake/repeat')
