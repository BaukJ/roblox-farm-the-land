local fs = require("@lune/fs")
local r = require("@lune/roblox")
local workspace = r.Instance.new("Workspace")
workspace.StreamingEnabled = true
workspace.StreamingMinRadius = 64
workspace.StreamingTargetRadius = 512
local map = r.Instance.new("Model")
map.Name = "MiningValley"
map.Parent = workspace
require("../src/FarmMarket").Build(map,require("../src/FarmPlots"),require("../src/core/SharedBinWorld"),r)
local landmarks = r.deserializeModel(fs.readFile("assets/FarmLandmarks.rbxm"))[1]
landmarks.Parent = map
local lighting = r.Instance.new("Lighting")
lighting.ClockTime = 14
lighting.Brightness = 2
lighting.OutdoorAmbient = r.Color3.fromRGB(158,155,143)
fs.writeFile(".tools/FarmMarketWorld.xml",r.serializeModel({workspace,lighting},true))
print("Baked the octagonal market and eight farms.")
