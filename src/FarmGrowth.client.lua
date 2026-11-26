local TweenService = game:GetService("TweenService")
local player = game:GetService("Players").LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local shared=game.ReplicatedStorage:WaitForChild("Mining")
local Catalog=require(shared.FarmCatalog)
local cans=require(shared.Config).FarmWateringCans
local crops = workspace:WaitForChild("MiningValley"):WaitForChild("Crops")
local visuals = {}
local gold = Color3.fromHex("FFCC60")
local green = Color3.fromHex("6BC665")
local goldTrack = Color3.fromHex("6B5020")
local greenTrack = Color3.fromHex("315933")

local pulseInfo = TweenInfo.new(.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local function stopPulse(view)
	if not view.Pulse then return end
	for _, tween in view.Pulse do tween:Cancel(); tween:Destroy() end
	view.Pulse = nil
end

local function updatePulse(view, ready)
	if not ready then
		stopPulse(view)
		view.ReadyGlow.Enabled = false
		return
	end
	if view.Pulse then return end
	view.ReadyGlow.Enabled = true
	view.ReadyGlow.Transparency = .64
	view.ReadyGlow.Thickness = 1.5
	view.Fill.BackgroundColor3 = gold
	view.Pulse = {
		TweenService:Create(view.ReadyGlow, pulseInfo, {Transparency = .12, Thickness = 3.5}),
		TweenService:Create(view.Fill, pulseInfo, {BackgroundColor3 = Color3.fromHex("FFEE9C")}),
	}
	for _, tween in view.Pulse do tween:Play() end
end

local function update(model, view, now)
	local start, grow, ready = model:GetAttribute("Started"), model:GetAttribute("GrowAt"), model:GetAttribute("ReadyAt")
	if not start or not grow or not ready then return end
	now=Catalog.CropTime(now,model:GetAttribute("WetAt"),cans[model:GetAttribute("WetSource") or "WateringCanUses"])
	local stage = now < grow and 0 or (now < ready and 1 or 2)
	local from, untilTime = stage == 0 and start or grow, stage == 0 and grow or ready
	local progress = math.clamp((now - from) / math.max(.01, untilTime - from), 0, 1)
	local scale = stage == 0 and math.floor((.18 + .82 * progress) * 12) / 12 or 1
	if view.Scale ~= scale then
		view.Scale = scale
		model:ScaleTo(scale)
	end
	view.Bar.Enabled = model:GetAttribute("Owner") == player.UserId
	view.Fill.Size = UDim2.new(math.max(progress, 2 / 53), 0, 1, 0)
	updatePulse(view, stage == 2 and view.Bar.Enabled)
	if stage ~= view.Stage then
		view.Stage = stage
		view.Track.BackgroundColor3 = stage == 0 and greenTrack or goldTrack
		view.Fill.BackgroundColor3 = stage == 0 and green or gold
	end
	local transparency = stage == 0 and 1 or (stage == 1 and 1 - progress * .65 or 0)
	for _, fruit in view.Fruit do fruit.LocalTransparencyModifier = transparency end
end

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
	bar.LightInfluence = 0
	bar.Enabled = false
	-- Keep the bar at full size when the crop model scales down to a seedling.
	bar.Parent = playerGui
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Size = UDim2.fromScale(1, 1)
	track.BorderSizePixel = 0
	track.Parent = bar
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local readyGlow = Instance.new("UIStroke")
	readyGlow.Name = "ReadyGlow"
	readyGlow.Thickness = 3
	readyGlow.Color = gold
	readyGlow.Transparency = .32
	readyGlow.Enabled = false
	readyGlow.Parent = track
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BorderSizePixel = 0
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	local fruits = {}
	for _, child in model:GetChildren() do
		if child.Name == "Fruit" then
			child.LocalTransparencyModifier=1
			child.Transparency=0
			table.insert(fruits,child)
		end
	end
	local view = {Bar = bar, Track = track, Fill = fill, ReadyGlow = readyGlow, Fruit = fruits, Stage = -1, Scale = -1}
	visuals[model] = view
	update(model, view, workspace:GetServerTimeNow())
end

crops.ChildAdded:Connect(add)
crops.ChildRemoved:Connect(function(model)
	local view = visuals[model]
	if view then
		stopPulse(view)
		view.Bar:Destroy()
	end
	visuals[model] = nil
end)
for _, model in crops:GetChildren() do task.spawn(add, model) end

while task.wait(.12) do
	local now = workspace:GetServerTimeNow()
	for model, view in visuals do update(model, view, now) end
end
