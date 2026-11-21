local SourcePath=require('./SourcePath')
local fs=require('@lune/fs');local r=require('@lune/roblox')
local Flowers=require('../src/core/FlowerScenery')
local game=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'))
local server=game:GetService('ServerScriptService')
local module=server:FindFirstChild('FlowerScenery') or r.Instance.new('ModuleScript');module.Name='FlowerScenery';module.Parent=server
local map=game:GetService('Workspace').MiningValley
local before={};for _,p in map:GetDescendants() do if p:IsA('BasePart') and p.CanCollide and p.Name~='Wildflowers' then before[p]={p.CFrame,p.Size} end end
local garden=Flowers.Upgrade(map,r);assert(#garden:GetChildren()==104,'Expected32 bed and72 meadow flowers')
local count=#garden:GetDescendants();Flowers.Upgrade(map,r);assert(#garden:GetDescendants()==count,'Repeated upgrade duplicated flowers')
for _,plant in garden:GetChildren() do
 assert(#plant:GetChildren()==9,'Stem, two leaves, five petals and pollen disc')
 for _,p in plant:GetChildren() do assert(p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch) end
end
for p,values in before do assert(p.Parent and p.CFrame==values[1] and p.Size==values[2] and p.CanCollide,'Changed existing collision') end
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end
end end
fs.writeFile('.tools/FlowersBake.rbxlx',r.serializePlace(game,true))
print('PASS104 static rooted flowers, idempotence and unchanged surrounding collision',count)
