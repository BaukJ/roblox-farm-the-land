local SourcePath=require('./SourcePath')
local fs=require('@lune/fs');local r=require('@lune/roblox')
local input=require('@lune/process').args[1] or 'MiningValley-Shop.rbxlx'
local game=r.deserializePlace(fs.readFile(input));local map=game:GetService('Workspace').MiningValley
local a=require('../src/VillageArchitecture')
a.Upgrade(map,r)
local count=#map.VillageArchitecture:GetChildren()
a.Upgrade(map,r);assert(#map.VillageArchitecture:GetChildren()==count,'Well upgrade must repeat without duplicates')
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end
end end
fs.writeFile('.tools/WellBake.rbxlx',r.serializePlace(game,true));print('PASS well bake/repeat')
