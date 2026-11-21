local SourcePath=require('./SourcePath')
local fs=require("@lune/fs")
local r=require("@lune/roblox")
local args=require("@lune/process").args
local Floors=require("../src/PassageFloors")
local Scenery=require("../src/RoomScenery")
local place=r.deserializePlace(fs.readFile(args[1] or "MiningValley-Shop.rbxlx"))
local map=place:GetService("Workspace").MiningValley
if Floors.Upgrade(map,r) then Scenery.ConnectPassage(map,r) end
Floors.TrimRoomMouths(map,r)

local server=place:GetService("ServerScriptService")
if not server:FindFirstChild("PassageFloors") then
 local module=r.Instance.new("ModuleScript")
 module.Name="PassageFloors"
 module.Parent=server
end
for _,obj in place:GetDescendants() do
 if obj:IsA("LuaSourceContainer") then
  local suffix=obj:IsA("LocalScript") and ".client" or obj:IsA("Script") and ".server" or ""
  local path=SourcePath.Find(obj.Name..suffix..'.lua')
  if path then obj.Source=fs.readFile(path) end
 end
end
fs.writeFile(".tools/PassageFloorsBake.rbxlx",r.serializePlace(place,true))
