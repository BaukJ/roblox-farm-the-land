local TweenService = game:GetService("TweenService")
local player = game:GetService("Players").LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local shared=game.ReplicatedStorage:WaitForChild("Mining")
local Catalog=require(shared.FarmCatalog)
local Config=require(shared.Config)
local cans=Config.FarmWateringCans
local CropClock=require(shared.FarmCropClock)
local crops = workspace:WaitForChild("MiningValley"):WaitForChild("Crops")
local visuals = {}
local gold = Color3.fromHex("FFCC60")
local green = Color3.fromHex("6BC665")
local goldTrack = Color3.fromHex("6B5020")
local greenTrack = Color3.fromHex("315933")
local UPDATE_SECONDS = .2
local UPDATE_RADIUS = 192
local UPDATE_RADIUS_SQUARED = UPDATE_RADIUS * UPDATE_RADIUS

-- Fruit is always opaque: it starts too small to see and grows to full size while ripening.
local FRUIT_START = .03
local function placeFruit(view, fruitScale, modelScale)
	local anchor = view.Anchor
	if not anchor.Parent then return end
	local origin = anchor.CFrame
	local parts, frames = {}, {}
	for _, record in view.Fruit do
		local part = record.Part
		if part.Parent then
			local offset = record.Pivot + (record.Offset.Position - record.Pivot) * fruitScale
			part.Size = record.Size * math.max(fruitScale * modelScale, .001)
			table.insert(parts, part)
			table.insert(frames, origin * CFrame.new(offset * modelScale) * record.Offset.Rotation)
		end
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
end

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
	now=CropClock.CropTime(now,model:GetAttribute("WetAt"),cans[model:GetAttribute("WetSource") or "WateringCanUses"],
		model:GetAttribute("SantaSnowfallCursor"),model:GetAttribute("SantaSnowfallStartedAt"),
		model:GetAttribute("SantaSnowfallUntil"),Config.SantaSnowfall.GrowthMultiplier)
	local stage = now < grow and 0 or (now < ready and 1 or 2)
	local from, untilTime = stage == 0 and start or grow, stage == 0 and grow or ready
	local progress = math.clamp((now - from) / math.max(.01, untilTime - from), 0, 1)
	local scale = stage == 0 and math.floor((.18 + .82 * progress) * 12) / 12 or 1
	local fruitScale = stage == 0 and FRUIT_START or stage == 1 and FRUIT_START + (1 - FRUIT_START) * math.floor(progress * 40) / 40 or 1
	if view.Scale ~= scale then
		view.Scale = scale
		model:ScaleTo(scale)
		view.FruitScale = nil
	end
	if view.FruitScale ~= fruitScale then
		view.FruitScale = fruitScale
		placeFruit(view, fruitScale, scale)
	end
	view.Bar.Enabled = model:GetAttribute("Owner") == player.UserId
	view.Fill.Size = UDim2.new(math.max(progress, 2 / 53), 0, 1, 0)
	updatePulse(view, stage == 2 and view.Bar.Enabled)
	if stage ~= view.Stage then
		view.Stage = stage
		view.Track.BackgroundColor3 = stage == 0 and greenTrack or goldTrack
		view.Fill.BackgroundColor3 = stage == 0 and green or gold
	end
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
	track.BackgroundTransparency = .4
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
	fill.BackgroundTransparency = .35
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	-- Record each fruit at full size, relative to the anchor, before any local scaling.
	local origin = anchor.CFrame
	local fruits = {}
	for _, child in model:GetChildren() do
		if child.Name == "Fruit" and child:IsA("BasePart") then
			local pivot = child:GetAttribute("FruitPivot")
			table.insert(fruits, {
				Part = child, Size = child.Size, Offset = origin:ToObjectSpace(child.CFrame),
				Pivot = origin:PointToObjectSpace(typeof(pivot) == "Vector3" and pivot or child.Position),
			})
		end
	end
	local view = {Bar = bar, Track = track, Fill = fill, ReadyGlow = readyGlow, Fruit = fruits, Anchor = anchor, Stage = -1, Scale = -1}
	visuals[model] = view
	update(model, view, workspace:GetServerTimeNow())
	for _, record in fruits do record.Part.Transparency = 0 end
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

while task.wait(UPDATE_SECONDS) do
	local camera = workspace.CurrentCamera
	if not camera then continue end
	local position = camera.CFrame.Position
	local now = workspace:GetServerTimeNow()
	for model, view in visuals do
		local offset = view.Anchor.Position - position
		if offset:Dot(offset) <= UPDATE_RADIUS_SQUARED then
			update(model, view, now)
		end
	end
end
