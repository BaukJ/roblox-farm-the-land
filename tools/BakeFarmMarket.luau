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
-- Keep the static windmills clear of the widest farm plots as the hill grows.
for _,name in {"Windmill","Windmill Opposite"} do
	local windmill=landmarks[name]
	local position=windmill:FindFirstChildWhichIsA("BasePart",true).CFrame.Position
	local axis=r.Vector3.new(position.X,0,position.Z).Unit
	local hillMax=-math.huge
	for _,farm in map.Farms:GetChildren() do
		for _,tile in farm:GetChildren() do
			if tile:IsA("BasePart") and string.sub(tile.Name,1,5)=="Plot " then
				local cf,size=tile.CFrame,tile.Size
				for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
					local corner=cf.Position+cf.XVector*(sx*size.X/2)+cf.YVector*(sy*size.Y/2)+cf.ZVector*(sz*size.Z/2)
					hillMax=math.max(hillMax,corner:Dot(axis))
				end end end
			end
		end
	end
	local millMin=math.huge
	for _,part in windmill:GetDescendants() do
		if part:IsA("BasePart") then
			local cf,size=part.CFrame,part.Size
			for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
				local corner=cf.Position+cf.XVector*(sx*size.X/2)+cf.YVector*(sy*size.Y/2)+cf.ZVector*(sz*size.Z/2)
				millMin=math.min(millMin,corner:Dot(axis))
			end end end
		end
	end
	local offset=math.max(0,hillMax+64-millMin)
	if offset>0 then
		local translation=r.CFrame.new(axis*offset)
		for _,part in windmill:GetDescendants() do
			if part:IsA("BasePart") then part.CFrame=translation*part.CFrame end
		end
		local rotor=windmill:FindFirstChild("Fan") and windmill.Fan:FindFirstChild("Rotor")
		local rest=rotor and rotor:GetAttribute("RestPivot")
		if rest then rotor:SetAttribute("RestPivot",translation*rest) end
	end
end
local lighting = r.Instance.new("Lighting")
lighting.ClockTime = 14
lighting.Brightness = 2
lighting.OutdoorAmbient = r.Color3.fromRGB(158,155,143)
fs.writeFile(".tools/FarmMarketWorld.xml",r.serializeModel({workspace,lighting},true))
print("Baked the octagonal market and eight farms.")
