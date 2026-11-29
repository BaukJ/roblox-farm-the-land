local SourcePath=require('./SourcePath')
-- Refresh only display machines, preserving the editable world and camera.
local fs=require('@lune/fs');local r=require('@lune/roblox')
local M=require('../src/core/MinerModel');local W=require('../src/WorkshopScenery')
local load=assert(loadstring(require('./SourcePath').ConfigText()));setfenv(load,setmetatable({Color3=r.Color3},{__index=getfenv()}));local config=load()
local game=r.deserializePlace(fs.readFile('FarmTheLand.rbxlx'))
local map=game:GetService('Workspace').MiningValley
local exhibits=W.Upgrade(map,r,config,M)
for _,p in exhibits:GetDescendants() do if p:IsA('BasePart') then assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery) end end
for _,obj in game:GetDescendants() do if obj:IsA('LuaSourceContainer') then
 local name=obj.Name..(obj.ClassName=='LocalScript' and '.client' or obj.ClassName=='Script' and '.server' or '')..'.lua'
 local source=SourcePath.Find(name);if source then obj.Source=fs.readFile(source) end
end end
fs.writeFile('.tools/MinerWorkshopBake.rbxlx',r.serializePlace(game,true))
print('PASS refreshed static workshop exhibits without changing floors, routes, camera or streaming',#exhibits:GetDescendants())
