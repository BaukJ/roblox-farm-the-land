local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Mining")
local UI = require(Shared.UI)
local player = game:GetService("Players").LocalPlayer
local crops = workspace:WaitForChild("MiningValley"):WaitForChild("Crops")
local visuals = {}
local gold = Color3.fromHex("FFCC60")
local green = Color3.fromHex("6BC665")

local function add(model)
	local anchor = model:WaitForChild("Anchor", 5)
	if not anchor or not model.Parent then return end
	local bar = Instance.new("BillboardGui")
	bar.Name = "Growth"
	bar.Adornee = anchor
	bar.StudsOffsetWorldSpace = Vector3.yAxis * .38
	bar.Size = UDim2.fromOffset(53, 7)
	bar.MaxDistance = 39
	bar.AlwaysOnTop = true
	bar.Parent = anchor
	local track = Instance.new("Frame")
	track.Size = UDim2.fromScale(1, 1)
	track.BackgroundColor3 = UI.Colors.Panel
	track.BorderSizePixel = 0
	track.Parent = bar
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BorderSizePixel = 0
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	local fruits = {}
	for _, child in model:GetChildren() do
		if child.Name == "Fruit" then table.insert(fruits, child) end
	end
	visuals[model] = {Bar = bar, Fill = fill, Fruit = fruits, Stage = -1, Scale = -1}
end

crops.ChildAdded:Connect(add)
crops.ChildRemoved:Connect(function(model) visuals[model] = nil end)
for _, model in crops:GetChildren() do task.spawn(add, model) end

while task.wait(.12) do
	local now = workspace:GetServerTimeNow()
	for model, view in visuals do
		local start, grow, ready = model:GetAttribute("Started"), model:GetAttribute("GrowAt"), model:GetAttribute("ReadyAt")
		if not start or not grow or not ready then continue end
		local stage = now < grow and 0 or (now < ready and 1 or 2)
		local from, untilTime = stage == 0 and start or grow, stage == 0 and grow or ready
		local progress = math.clamp((now - from) / math.max(.01, untilTime - from), 0, 1)
		local scale = stage == 0 and math.floor((.18 + .82 * progress) * 12) / 12 or 1
		if view.Scale ~= scale then
			view.Scale = scale
			model:ScaleTo(scale)
		end
		view.Bar.Enabled = model:GetAttribute("Owner") == player.UserId
		view.Fill.Size = UDim2.fromScale(progress, 1)
		view.Fill.BackgroundColor3 = stage == 0 and green or gold
		if stage == 1 then
			for _, fruit in view.Fruit do fruit.LocalTransparencyModifier = 1 - progress * .65 end
		end
		if stage ~= view.Stage then
			view.Stage = stage
			for _, fruit in view.Fruit do
				fruit.LocalTransparencyModifier = stage < 2 and 1 or 0
				fruit.Material = stage == 2 and Enum.Material.Neon or Enum.Material.SmoothPlastic
				fruit.Color = stage == 2 and model:GetAttribute("Tint"):Lerp(gold, .55) or model:GetAttribute("Tint")
			end
		end
	end
end
