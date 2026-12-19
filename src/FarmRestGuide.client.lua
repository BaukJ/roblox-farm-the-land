local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local gold = Color3.fromRGB(255, 213, 130)
local ink = Color3.fromRGB(29, 43, 35)
local leaf = Color3.fromRGB(52, 74, 54)
local cream = Color3.fromRGB(248, 239, 220)

local gui = Instance.new("ScreenGui")
gui.Name = "FarmRestGuide"
gui.ResetOnSpawn = false
gui.DisplayOrder = 18
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local canvas = Instance.new("Frame")
canvas.Name = "Canvas"
canvas.Size = UDim2.fromScale(1, 1)
canvas.BackgroundTransparency = 1
canvas.Parent = gui

local function frame(parent, name, size, position, color, radius)
	local object = Instance.new("Frame")
	object.Name = name
	object.Size = size
	object.Position = position
	object.BackgroundColor3 = color
	object.BorderSizePixel = 0
	object.Parent = parent
	if radius then Instance.new("UICorner", object).CornerRadius = UDim.new(0, radius) end
	return object
end

local function label(parent, name, text, size, position, font, textSize, color)
	local object = Instance.new("TextLabel")
	object.Name = name
	object.Text = text
	object.Size = size
	object.Position = position
	object.Font = font
	object.TextSize = textSize
	object.TextColor3 = color
	object.BackgroundTransparency = 1
	object.TextXAlignment = Enum.TextXAlignment.Left
	object.Parent = parent
	return object
end

local marker = frame(canvas, "BenchPointer", UDim2.fromOffset(109, 30), UDim2.fromOffset(0, 0), ink, 15)
marker.AnchorPoint = Vector2.new(.5, .5)
local markerRim = Instance.new("UIStroke", marker)
markerRim.Color = gold
markerRim.Thickness = 1.5
local arrow = frame(marker, "Direction", UDim2.fromOffset(14, 14), UDim2.fromOffset(15, 15), ink)
arrow.AnchorPoint = Vector2.new(.5, .5)
arrow.BackgroundTransparency = 1
local left = frame(arrow, "Left", UDim2.fromOffset(9, 3), UDim2.fromOffset(0, 6), gold, 2)
left.Rotation = 45
local right = frame(arrow, "Right", UDim2.fromOffset(9, 3), UDim2.fromOffset(5, 6), gold, 2)
right.Rotation = -45
label(marker, "Destination", "Rest bench", UDim2.new(1, -27, 1, 0), UDim2.fromOffset(26, 0), Enum.Font.GothamBold, 13, cream)

local card = frame(canvas, "LowEnergy", UDim2.new(1, -24, 0, 92), UDim2.new(.5, 0, 0, 12), ink, 17)
card.AnchorPoint = Vector2.new(.5, 0)
local limit = Instance.new("UISizeConstraint", card)
limit.MaxSize = Vector2.new(382, 92)
local rim = Instance.new("UIStroke", card)
rim.Color = Color3.fromRGB(177, 151, 96)
rim.Thickness = 1.5
local gradient = Instance.new("UIGradient", card)
gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(186, 209, 194))
gradient.Rotation = 20

local icon = frame(card, "Battery", UDim2.fromOffset(42, 42), UDim2.fromOffset(13, 14), leaf, 12)
local battery = frame(icon, "Outline", UDim2.fromOffset(21, 13), UDim2.fromOffset(9, 14), leaf, 3)
battery.BackgroundTransparency = 1
local batteryRim = Instance.new("UIStroke", battery)
batteryRim.Color = gold
batteryRim.Thickness = 2
frame(icon, "Terminal", UDim2.fromOffset(3, 7), UDim2.fromOffset(32, 17), gold, 2)
frame(battery, "Remaining", UDim2.fromOffset(4, 7), UDim2.fromOffset(3, 3), gold, 2)

label(card, "Title", "Low energy", UDim2.new(1, -114, 0, 24), UDim2.fromOffset(65, 12), Enum.Font.GothamBold, 20, gold)
local message = label(card, "Body", "Take a seat on a bench to recover faster.", UDim2.new(1, -114, 0, 42), UDim2.fromOffset(65, 37), Enum.Font.GothamMedium, 15, cream)
message.TextWrapped = true
message.TextYAlignment = Enum.TextYAlignment.Top

local dismiss = Instance.new("TextButton")
dismiss.Name = "Dismiss"
dismiss.AnchorPoint = Vector2.new(1, 0)
dismiss.Position = UDim2.new(1, -7, 0, 7)
dismiss.Size = UDim2.fromOffset(44, 44)
dismiss.BackgroundColor3 = leaf
dismiss.BorderSizePixel = 0
dismiss.Font = Enum.Font.GothamMedium
dismiss.Text = "×"
dismiss.TextSize = 24
dismiss.TextColor3 = cream
dismiss.Parent = card
Instance.new("UICorner", dismiss).CornerRadius = UDim.new(0, 11)

local target, shownAt
local opened, dismissed = false, false
dismiss.Activated:Connect(function()
	dismissed = true
	gui.Enabled = false
end)

local function syncTarget()
	target = player:GetAttribute("FarmRestTarget")
	if typeof(target) ~= "Vector3" or dismissed or player:GetAttribute("FarmTutorialGoal")=="Energy" then
		gui.Enabled = false
		return
	end
	if not opened then
		opened = true
		shownAt = os.clock()
		card.Position = UDim2.new(.5, 0, 0, -12)
		local animation = TweenService:Create(card, TweenInfo.new(.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Position = UDim2.new(.5, 0, 0, 12),
		})
		animation.Completed:Once(function() animation:Destroy() end)
		animation:Play()
	end
	gui.Enabled = true
end

RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	if not gui.Enabled or not camera then return end
	card.Visible = os.clock() - shownAt < 12
	local size = canvas.AbsoluteSize
	if size.X < 140 or size.Y < 175 then marker.Visible = false; return end
	marker.Visible = true
	local worldPoint = target + Vector3.new(0, 4, 0)
	local projected = camera:WorldToViewportPoint(worldPoint)
	local screen = Vector2.new(projected.X, projected.Y) - canvas.AbsolutePosition
	local top = card.Visible and 124 or 28
	local halfWidth = 66
	local bottom = size.Y - 67
	local onScreen = projected.Z > 0 and screen.X >= halfWidth and screen.X <= size.X - halfWidth
		and screen.Y >= top and screen.Y <= bottom
	local point = screen
	local rotation = 0
	if not onScreen then
		local localPoint = camera.CFrame:PointToObjectSpace(worldPoint)
		local direction = Vector2.new(localPoint.X, -localPoint.Y)
		if localPoint.Z > 0 then direction = Vector2.new(localPoint.X, math.abs(localPoint.Z) + math.abs(localPoint.Y)) end
		if direction.Magnitude < .01 then direction = Vector2.yAxis end
		local center = Vector2.new(size.X / 2, (top + bottom) / 2)
		local reach = math.min((size.X / 2 - halfWidth) / math.abs(direction.X), ((bottom - top) / 2) / math.abs(direction.Y))
		point = center + direction * reach
		rotation = math.deg(math.atan2(-direction.X, direction.Y))
	end
	marker.Position = UDim2.fromOffset(point.X, point.Y)
	arrow.Rotation = rotation
end)

player:GetAttributeChangedSignal("FarmRestTarget"):Connect(syncTarget)
player:GetAttributeChangedSignal("FarmTutorialGoal"):Connect(syncTarget)
syncTarget()
