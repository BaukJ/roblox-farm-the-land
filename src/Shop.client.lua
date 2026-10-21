local player = game.Players.LocalPlayer
local Config = require(game.ReplicatedStorage.Mining.Config)
local Progression = require(game.ReplicatedStorage.Mining.Progression)
local RunService = game:GetService("RunService")
local owned = player:WaitForChild("OwnedPickaxes")
local cash = player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "Shops", false
gui.Parent = player:WaitForChild("PlayerGui")
local function text(class,parent,value,size,position)
	local item = Instance.new(class)
	item.Size, item.Position = size,position
	item.BackgroundColor3, item.TextColor3 = Color3.fromRGB(39,49,60), Color3.new(1,1,1)
	item.Font, item.TextSize, item.TextWrapped = Enum.Font.GothamBold,16,true
	item.Text, item.Parent = value,parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0,8),item
	return item
end
local panel = Instance.new("Frame")
panel.Name = "ShopPanel"
panel.AnchorPoint, panel.Position = Vector2.new(0.5,0.5),UDim2.fromScale(0.5,0.5)
panel.Size = UDim2.new(0.86,0,0,375)
local limit = Instance.new("UISizeConstraint")
limit.MaxSize, limit.Parent = Vector2.new(550,375),panel
panel.BackgroundColor3, panel.Visible, panel.Parent = Color3.fromRGB(23,29,37),false,gui
local title = text("TextLabel",panel,"",UDim2.new(1,-24,0,44),UDim2.fromOffset(12,10))
local status = text("TextLabel",panel,"",UDim2.new(1,-24,0,70),UDim2.fromOffset(12,295))
status.TextSize = 14
local rows, buttons = {},{}
local active
for index=1,3 do
	rows[index] = text("TextLabel",panel,"",UDim2.new(1,-174,0,70),UDim2.fromOffset(12,62+(index-1)*76))
	rows[index].TextSize = 15
	buttons[index] = text("TextButton",panel,"",UDim2.fromOffset(138,70),UDim2.new(1,-150,0,62+(index-1)*76))
	buttons[index].Activated:Connect(function()
		if not active then return end
		local id = (active=="Pickaxes" and Config.PickaxeOrder or Config.UpgradeOrder)[index]
		game.ReplicatedStorage.Mining.ShopRequest:FireServer(active,id)
	end)
end
local function refresh()
	if not active then return end
	title.Text = (active=="Pickaxes" and "PICKAXE SHOP" or "UPGRADES SHOP") .. " | $" .. cash.Value
	for index=1,3 do
		local button = buttons[index]
		if active=="Pickaxes" then
			local id = Config.PickaxeOrder[index]
			local pick = Config.Pickaxes[id]
			local ores = ({Wooden="Clay",Copper="Clay + Copper",Iron="All three ores"})[id]
			rows[index].Text = id .. " Pickaxe\n" .. ores .. " | " .. pick.Yield .. " ore per hit"
			local equipped = player:GetAttribute("EquippedPickaxe")==id
			button.Text = equipped and "Equipped" or owned:GetAttribute(id) and "Equip" or "Buy $" .. pick.Price
			button.BackgroundColor3 = equipped and Color3.fromRGB(56,112,94) or Color3.fromRGB(57,76,95)
		else
			local id = Config.UpgradeOrder[index]
			local definition, level = Config.Upgrades[id],Progression.Level(player,id)
			rows[index].Text = definition.Name .. "  " .. level .. "/" .. definition.MaxLevel .. "\n" .. definition.Description
			button.Text = level>=definition.MaxLevel and "Max level" or "Buy $" .. Progression.Price(player,id)
			button.BackgroundColor3 = level>=definition.MaxLevel and Color3.fromRGB(56,112,94) or Color3.fromRGB(83,61,105)
		end
	end
end
local function near(root,part)
	local p,half = part.CFrame:PointToObjectSpace(root.Position),part.Size/2
	return (p-Vector3.new(math.clamp(p.X,-half.X,half.X),math.clamp(p.Y,-half.Y,half.Y),math.clamp(p.Z,-half.Z,half.Z))).Magnitude <= Config.ShopRange
end
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed+=dt
	if elapsed<0.1 then return end
	elapsed=0
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local map = workspace:FindFirstChild("MiningValley")
	local nextShop
	if root and humanoid and humanoid.Health>0 and map then
		for _,entry in ipairs({{"PickaxeShop","Pickaxes"},{"UpgradeShop","Upgrades"}}) do
			local counter = map:FindFirstChild(entry[1])
			if counter and near(root,counter) then nextShop=entry[2]; break end
		end
	end
	if nextShop~=active then
		active=nextShop
		panel.Visible=active~=nil
		player:SetAttribute("LocalShopActive",active~=nil)
		status.Text="Walk away to close • Purchases last for this play session."
		refresh()
	end
end)
owned.AttributeChanged:Connect(refresh)
player.AttributeChanged:Connect(refresh)
cash.Changed:Connect(refresh)
game.ReplicatedStorage.Mining.Feedback.OnClientEvent:Connect(function(message) status.Text=message end)
