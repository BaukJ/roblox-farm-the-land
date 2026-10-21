local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Mining.Config)
local Shop = require(script.Parent.ShopService)
local Mining = require(script.Parent.MiningService)
local Controller = require(script.Parent.MiningController)
local Pickups = require(script.Parent.Pickups)
local feedback = ReplicatedStorage.Mining.Feedback
local walls, sell, coinPile = require(script.Parent.World).Build()
Pickups.Bind(coinPile)

local function prompt(part, action, object, duration, callback)
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, -part.Size.Y / 2 + 2, 0)
	attachment.Parent = part
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText = action, object
	p.HoldDuration = duration
	p.MaxActivationDistance = 13
	p.RequiresLineOfSight = false
	p.Parent = attachment
	p.Triggered:Connect(function(player)
		if not player:FindFirstChild("Inventory") then return end
		local message = callback(player, part)
		if message then feedback:FireClient(player, message) end
	end)
end
ReplicatedStorage.Mining.MiningRequest.OnServerEvent:Connect(function(player, action, wall)
	if action == "Stop" then Controller.Stop(player)
	elseif action == "Start" then Controller.Start(player, wall) end
end)
prompt(sell, "Sell all ore", "Warehouse", 0.4, Mining.Sell)

local function setup(player)
	local inventory = Instance.new("Folder")
	inventory.Name = "Inventory"
	for name in pairs(Config.Ores) do
		local count = Instance.new("IntValue")
		count.Name = name
		count.Parent = inventory
	end
	inventory.Parent = player
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Parent = stats
	stats.Parent = player
	local owned = Instance.new("Folder")
	owned.Name = "OwnedPickaxes"
	owned:SetAttribute("Wooden", true)
	owned.Parent = player
	player:SetAttribute("EquippedPickaxe", "Wooden")
	for id in pairs(Config.Upgrades) do player:SetAttribute(id, 0) end
	player.CharacterAdded:Connect(function(character)
		Controller.Stop(player)
		character:WaitForChild("Humanoid")
		player:WaitForChild("Backpack")
		Shop.Give(player)
	end)
	if player.Character then Shop.Give(player) end
end
local shopCooldown = {}
ReplicatedStorage.Mining.ShopRequest.OnServerEvent:Connect(function(player, category, id)
	local now = os.clock()
	if now - (shopCooldown[player] or -math.huge) < 0.3 then return end
	shopCooldown[player] = now
	Controller.Stop(player)
	local message
	if category == "Pickaxes" then message = Shop.BuyOrEquip(player, id)
	elseif category == "Upgrades" then message = Shop.BuyUpgrade(player, id) end
	if message then feedback:FireClient(player, message) end
end)
Players.PlayerAdded:Connect(setup)
for _, player in ipairs(Players:GetPlayers()) do setup(player) end
Players.PlayerRemoving:Connect(function(player)
	Mining.Cleanup(player)
	Controller.Cleanup(player)
	shopCooldown[player] = nil
end)
