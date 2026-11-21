local SourcePath=require('./SourcePath')
local fs=require('@lune/fs');local r=require('@lune/roblox');local Q=require('../src/LimestoneQuarry');local F=require('../src/RoomFinish')
local input=require('@lune/process').args[1] or 'MiningValley-Shop.rbxlx'
local game=r.deserializePlace(fs.readFile(input));local server=game:GetService('ServerScriptService')
local module=server:FindFirstChild('LimestoneQuarry') or r.Instance.new('ModuleScript');module.Name='LimestoneQuarry';module.Parent=server
local map=game:GetService('Workspace').MiningValley;local geometry=Q.Upgrade(map,r);local count=#geometry:GetDescendants();assert(Q.Upgrade(map,r)==geometry and #geometry:GetDescendants()==count)
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua';local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end end end
fs.writeFile('.tools/LimestoneQuarryBake.rbxlx',r.serializePlace(game,true));print('PASS quarry bake/repeat; parts',count)
