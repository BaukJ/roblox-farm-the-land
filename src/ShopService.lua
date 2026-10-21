local Config = require(game.ReplicatedStorage.Mining.Config)
local Shop = {}
local template = game.ServerStorage:WaitForChild("PickaxeTemplate")

function Shop.Give(player)
	local id = player:GetAttribute("EquippedPickaxe") or "Wooden"
	local definition = Config.Pickaxes[id]
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then return end
	for _, container in ipairs({backpack, player.Character}) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") and item:GetAttribute("PickaxeId") then item:Destroy() end
			end
		end
	end
	local tool = template:Clone()
	tool.Name = id .. " Pickaxe"
	tool:SetAttribute("PickaxeId", id)
	tool.PickHead.Color = definition.Color
	-- The head points forward in the template; keep the swing axes unchanged.
	tool.Grip = CFrame.identity
	tool.Parent = backpack
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then humanoid:EquipTool(tool) end
end

function Shop.BuyOrEquip(player, id)
	if typeof(id) ~= "string" or not Config.Pickaxes[id] then return "Unknown pickaxe." end
	local owned = player:FindFirstChild("OwnedPickaxes")
	local stats = player:FindFirstChild("leaderstats")
	if not owned or not stats then return "Shop is loading." end
	local definition = Config.Pickaxes[id]
	if not owned:GetAttribute(id) then
		if stats.Cash.Value < definition.Price then return "You need $" .. definition.Price .. " for the " .. id .. " Pickaxe." end
		stats.Cash.Value -= definition.Price
		owned:SetAttribute(id, true)
	end
	player:SetAttribute("EquippedPickaxe", id)
	Shop.Give(player)
	return id .. " Pickaxe equipped!"
end
return Shop
