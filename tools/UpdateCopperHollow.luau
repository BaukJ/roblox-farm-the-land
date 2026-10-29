local fs=require('@lune/fs');local r=require('@lune/roblox')
local H=require('../src/CopperHollow');local F=require('../src/RoomFinish')
local Remnants=require('../src/RockfallRemnants')
local input=require('@lune/process').args[1] or 'MiningValley-Shop.rbxlx'
local game=r.deserializePlace(fs.readFile(input))
local server=game:GetService('ServerScriptService')
local module=server:FindFirstChild('CopperHollow') or r.Instance.new('ModuleScript');module.Name='CopperHollow';module.Parent=server
local rubble=server:FindFirstChild('RockfallRemnants') or r.Instance.new('ModuleScript');rubble.Name='RockfallRemnants';rubble.Parent=server
local map=game:GetService('Workspace').MiningValley
local geometry=H.Upgrade(map,r);local count=#geometry:GetDescendants()
assert(H.Upgrade(map,r)==geometry and #geometry:GetDescendants()==count,'Repeated upgrade must be stable')
F.Upgrade(map,r)
Remnants.Upgrade(map,r)
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 if fs.isFile('src/'..name) then obj.Source=fs.readFile('src/'..name) end
end end
fs.writeFile('.tools/CopperHollowBake.rbxlx',r.serializePlace(game,true))
print('PASS asymmetric room/cave bake and idempotence; parts',count)
