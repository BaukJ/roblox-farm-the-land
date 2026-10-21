local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Mining.Config)
local Shop = require(script.Parent.ShopService)
local Mining = require(script.Parent.MiningService)
local feedback = ReplicatedStorage.Mining.Feedback
local walls, sell = require(script.Parent.World).Build()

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
for _, wall in ipairs(walls) do
	prompt(wall, "Mine", wall:GetAttribute("OreType"), 0.7, Mining.Mine)
end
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
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("Humanoid")
		player:WaitForChild("Backpack")
		Shop.Give(player)
	end)
	if player.Character then Shop.Give(player) end
end
local shopCooldown = {}
ReplicatedStorage.Mining.ShopRequest.OnServerEvent:Connect(function(player, id)
	local now = os.clock()
	if now - (shopCooldown[player] or -math.huge) < 0.3 then return end
	shopCooldown[player] = now
	feedback:FireClient(player, Shop.BuyOrEquip(player, id))
end)
Players.PlayerAdded:Connect(setup)
for _, player in ipairs(Players:GetPlayers()) do setup(player) end
Players.PlayerRemoving:Connect(function(player)
	Mining.Cleanup(player)
	shopCooldown[player] = nil
end)
