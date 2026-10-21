local player = game.Players.LocalPlayer
local config = require(game.ReplicatedStorage.Mining.Config)
local owned = player:WaitForChild("OwnedPickaxes")
local cash = player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gui = Instance.new("ScreenGui")
gui.Name = "PickaxeShop"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local function text(class, parent, value, size, position)
	local item = Instance.new(class)
	item.Size, item.Position = size, position
	item.BackgroundColor3 = Color3.fromRGB(39, 49, 60)
	item.TextColor3 = Color3.new(1,1,1)
	item.Font = Enum.Font.GothamBold
	item.TextSize = 16
	item.TextWrapped = true
	item.Text = value
	item.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0,8)
	corner.Parent = item
	return item
end
local open = text("TextButton", gui, "SHOP", UDim2.fromOffset(116,44), UDim2.new(1,-132,1,-70))
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5,0.5)
panel.Position = UDim2.fromScale(0.5,0.5)
panel.Size = UDim2.new(0.86,0,0,350)
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(520,350)
limit.Parent = panel
panel.BackgroundColor3 = Color3.fromRGB(23,29,37)
panel.Visible = false
panel.Parent = gui
local title = text("TextLabel",panel,"PICKAXE SHOP",UDim2.new(1,-76,0,44),UDim2.fromOffset(12,10))
local close = text("TextButton",panel,"X",UDim2.fromOffset(40,40),UDim2.new(1,-52,0,12))
local status = text("TextLabel",panel,"",UDim2.new(1,-24,0,48),UDim2.fromOffset(12,290))
status.TextSize = 14
local buttons = {}
for index, id in ipairs(config.PickaxeOrder) do
	local pick = config.Pickaxes[id]
	local ores = ({Wooden="Clay",Copper="Clay + Copper",Iron="Clay + Copper + Coal"})[id]
	local row = text("TextLabel",panel,id .. " Pickaxe\n" .. ores .. " | " .. pick.Yield .. " ore per hit",UDim2.new(1,-160,0,66),UDim2.fromOffset(12,62+(index-1)*74))
	row.TextSize = 15
	local button = text("TextButton",panel,"",UDim2.fromOffset(124,66),UDim2.new(1,-136,0,62+(index-1)*74))
	buttons[id] = button
	button.Activated:Connect(function()
		game.ReplicatedStorage.Mining.ShopRequest:FireServer(id)
	end)
end
local function refresh()
	title.Text = "PICKAXE SHOP  |  $" .. cash.Value
	for id, button in pairs(buttons) do
		local equipped = player:GetAttribute("EquippedPickaxe") == id
		local has = owned:GetAttribute(id)
		button.Text = equipped and "Equipped" or has and "Equip" or ("Buy $" .. config.Pickaxes[id].Price)
		button.BackgroundColor3 = equipped and Color3.fromRGB(56,112,94) or Color3.fromRGB(57,76,95)
	end
end
open.Activated:Connect(function() panel.Visible = not panel.Visible; refresh() end)
close.Activated:Connect(function() panel.Visible = false end)
owned.AttributeChanged:Connect(refresh)
player:GetAttributeChangedSignal("EquippedPickaxe"):Connect(refresh)
cash.Changed:Connect(refresh)
game.ReplicatedStorage.Mining.Feedback.OnClientEvent:Connect(function(message) status.Text = message end)
status.Text = "Buy once, equip anytime. Purchases last for this play session."
refresh()
