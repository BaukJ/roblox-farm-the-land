local SourcePath=require('./SourcePath')
-- Refresh only static room dressing, retaining the editable map and camera.
local fs=require('@lune/fs');local r=require('@lune/roblox')
local F=require('../src/RoomFinish')
local game=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'))
local server=game:GetService('ServerScriptService')
local module=server:FindFirstChild('RoomFinish') or r.Instance.new('ModuleScript');module.Name='RoomFinish';module.Parent=server
local map=game:GetService('Workspace').MiningValley
local before={};for _,p in map:GetDescendants() do if p:IsA('BasePart') and p.CanCollide then before[p]={p.CFrame,p.Size} end end
local art=F.Upgrade(map,r);local count=#art:GetDescendants()
for _,p in art:GetDescendants() do if p:IsA('BasePart') then assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery) end end
for p,values in before do if p.Parent then assert(p.CFrame==values[1] and p.Size==values[2] and p.CanCollide,'Changed collision geometry') end end
F.Upgrade(map,r);assert(#map.RoomFinish:GetDescendants()==count,'Upgrade must be idempotent')
for _,gate in map.Shortcuts:GetChildren() do if gate:GetAttribute('Kind')=='MainRoad' then
 local sign=gate:FindFirstChild('PassSign')
 if sign then sign.CFrame=r.CFrame.new(gate.CFrame:PointToWorldSpace(r.Vector3.new(0,4,4)))*sign.CFrame.Rotation end
end end
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end
end end
fs.writeFile('.tools/RoomFinishBake.rbxlx',r.serializePlace(game,true))
print('PASS room dressing: static flags, unchanged collision geometry, idempotence',count)
