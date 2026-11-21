local SourcePath=require('./SourcePath')
local fs=require('@lune/fs');local r=require('@lune/roblox');local W=require('../src/ValleyWalls')
local game=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'));local server=game:GetService('ServerScriptService')
local module=server:FindFirstChild('ValleyWalls') or r.Instance.new('ModuleScript');module.Name='ValleyWalls';module.Parent=server
local map=game:GetService('Workspace').MiningValley
local before={};for _,p in map:GetDescendants() do if p:IsA('BasePart') and p.CanCollide then before[p]={p.CFrame,p.Size,p.CanQuery} end end
local art=W.Upgrade(map,r);local count=#art:GetChildren()
for _,p in art:GetChildren() do assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery) end
for p,v in before do assert(p.Parent and p.CFrame==v[1] and p.Size==v[2] and p.CanCollide and p.CanQuery==v[3],'Collision changed') end
art=W.Upgrade(map,r);assert(#art:GetChildren()==count,'Repeated upgrade duplicated geometry')
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end
end end
fs.writeFile('.tools/ValleyWallsBake.rbxlx',r.serializePlace(game,true))
print('PASS joined cliff surfaces, static flags, idempotence and unchanged collision',art:GetAttribute('WallCount'),art:GetAttribute('ReplacedCrowns'),count)
