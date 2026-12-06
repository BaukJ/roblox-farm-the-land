-- Refresh the separately Rojo-mapped landmark model from the current baked place.
local fs=require("@lune/fs")
local r=require("@lune/roblox")
local place=r.deserializePlace(fs.readFile("FarmTheLand.rbxlx"))
local map=place:GetService("Workspace").MiningValley
local landmarks=assert(map:FindFirstChild("Farm Landmarks"),"Farm Landmarks missing from baked place")
fs.writeFile("assets/FarmLandmarks.rbxm",r.serializeModel({landmarks}))
print("Refreshed the Rojo-mapped Farm Landmarks asset from the baked place.")
