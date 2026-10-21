local player = game.Players.LocalPlayer
local inventory = player:WaitForChild("Inventory")
local cash = player:WaitForChild("leaderstats"):WaitForChild("Cash")
local config = require(game.ReplicatedStorage.Mining.Config)
local Progression = require(game.ReplicatedStorage.Mining.Progression)
local gui = Instance.new("ScreenGui")
gui.Name = "MiningHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.Size = UDim2.new(0.5, 0, 0, 125)
label.Position = UDim2.new(0, 16, 1, -155)
label.BackgroundColor3 = Color3.fromRGB(25, 30, 38)
label.BackgroundTransparency = 0.1
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.Gotham
label.TextSize = 17
label.TextWrapped = true
label.Parent = gui
local message = "Hold E at an ore wall • Visit the camp shops for upgrades"
local revision = 0
local function refresh()
	local total = inventory.Clay.Value + inventory.Copper.Value + inventory.Coal.Value
	label.Text = string.format("MINING VALLEY   |   $%d   |   Bag %d/%d\nClay %d  •  Copper %d  •  Coal %d\n%s", cash.Value, total, Progression.Capacity(player), inventory.Clay.Value, inventory.Copper.Value, inventory.Coal.Value, message)
end
for _, value in ipairs(inventory:GetChildren()) do value.Changed:Connect(refresh) end
cash.Changed:Connect(refresh)
player:GetAttributeChangedSignal("BagCapacity"):Connect(refresh)
game.ReplicatedStorage.Mining.Feedback.OnClientEvent:Connect(function(text)
	revision += 1
	local current = revision
	message = text
	refresh()
	task.delay(3, function()
		if revision == current then
			message = "Hold E to mine • Green sell shop at camp • Session progress only"
			refresh()
		end
	end)
end)
refresh()
