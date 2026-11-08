local fs=require('@lune/fs');local r=require('@lune/roblox')
local input=require('@lune/process').args[1] or 'MiningValley-Shop.rbxlx'
local game=r.deserializePlace(fs.readFile(input));local map=game:GetService('Workspace').MiningValley
local builder=require('../src/EventEntrance');local api=table.clone(r);api.Gate=require('../src/EventGate')
local path=builder.Upgrade(map,api);assert(builder.Upgrade(map,api)==path,'Path must be repeat-safe')
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 if fs.isFile('src/'..name) then obj.Source=fs.readFile('src/'..name) end
end end
fs.writeFile('.tools/EventPathBake.rbxlx',r.serializePlace(game,true))
print('PASS current-place event path generation/repeat and bake')
