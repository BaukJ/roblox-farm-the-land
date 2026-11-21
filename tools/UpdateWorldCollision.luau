local SourcePath=require('./SourcePath')
local fs=require('@lune/fs')
local r=require('@lune/roblox')
local collision=require('../src/WorldCollision')
local place=r.deserializePlace(fs.readFile(require('@lune/process').args[1] or 'MiningValley-Shop.rbxlx'))
collision.Apply(place:GetService('Workspace').MiningValley,r)
local module=r.Instance.new('ModuleScript')
module.Name='WorldCollision'
local server=place:GetService('ServerScriptService')
local old=server:FindFirstChild(module.Name)
if old then old:Destroy() end
module.Parent=server
for _,obj in place:GetDescendants() do
 if obj:IsA('LuaSourceContainer') then
  local suffix=obj:IsA('LocalScript') and '.client' or obj:IsA('Script') and '.server' or ''
  local path=SourcePath.Find(obj.Name..suffix..'.lua')
  if path then obj.Source=fs.readFile(path) end
 end
end
fs.writeFile('.tools/WorldCollisionBake.rbxlx',r.serializePlace(place,true))
