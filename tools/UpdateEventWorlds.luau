local fs=require('@lune/fs');local r=require('@lune/roblox');local Entrance=require('../src/EventEntrance');local Gate=require('../src/EventGate');local Forest=require('../src/EventForest');local api=table.clone(r);api.Gate=Gate
local game=r.deserializePlace(fs.readFile('.tools/BeforeEventGate.rbxlx'));local server=game:GetService('ServerScriptService')
for _,name in {'EventEntrance','EventGate','EventForest','EventConfig','EventTravel'} do if not server:FindFirstChild(name) then local m=r.Instance.new('ModuleScript');m.Name=name;m.Parent=server end end
local map=game:GetService('Workspace').MiningValley;local model=Entrance.Upgrade(map,api);assert(Entrance.Upgrade(map,r)==model,'Village event upgrade duplicates');Forest.Integrate(map,api)
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua';if fs.isFile('src/'..name) then obj.Source=fs.readFile('src/'..name) end end end
fs.writeFile('.tools/EventVillageBake.rbxlx',r.serializePlace(game,true))
print('PASS integrated event village upgrade/repeat and bake')
