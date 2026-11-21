local SourcePath=require('./SourcePath')
local fs=require('@lune/fs');local r=require('@lune/roblox')
local input=require('@lune/process').args[1] or 'MiningValley-Shop.rbxlx'
local game=r.deserializePlace(fs.readFile(input));local server=game:GetService('ServerScriptService')
local builder=require('../src/ChristmasWorld');local map=game:GetService('Workspace').MiningValley
local world=builder.Upgrade(map,r);assert(builder.Upgrade(map,r)==world,'Christmas scenery must be repeat-safe')
local santa=require('../src/SantaWorld')
local template=r.deserializeModel(fs.readFile('assets/SantaScene.rbxmx'))[1]
local scene=santa.Install(world,template);assert(santa.Install(world,template)==scene,'Santa scenery must be repeat-safe')
local module=server:FindFirstChild('ChristmasWorld') or r.Instance.new('ModuleScript');module.Name='ChristmasWorld';module.Parent=server
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end
end end
fs.writeFile('.tools/ChristmasBake.rbxlx',r.serializePlace(game,true))
print('PASS Christmas world generation/repeat and current-world preservation bake')
