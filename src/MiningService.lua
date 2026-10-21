-- All inventory and money changes happen on the server. No client amounts are trusted.
local Config = require(game.ReplicatedStorage.Mining.Config)
local Service = {}
local lastHit = {}

function Service.Count(player)
	local total = 0
	for name in pairs(Config.Ores) do total += player.Inventory[name].Value end
	return total
end

function Service.Near(player, part, range)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then return false end
	local p = part.CFrame:PointToObjectSpace(root.Position)
	local half = part.Size / 2
	local closest = Vector3.new(math.clamp(p.X, -half.X, half.X), math.clamp(p.Y, -half.Y, half.Y), math.clamp(p.Z, -half.Z, half.Z))
	return (p - closest).Magnitude <= range
end

function Service.Mine(player, wall)
	local oreName = wall:GetAttribute("OreType")
	local ore = Config.Ores[oreName]
	if not ore or not Service.Near(player, wall, Config.MiningRange) then return end
	local tool = player.Character:FindFirstChildOfClass("Tool")
	local pick = tool and Config.Pickaxes[tool:GetAttribute("PickaxeId")]
	if not pick then return "Equip your pickaxe (press 1)." end
	if pick.Tier < ore.Tier then return oreName .. " needs a tier " .. ore.Tier .. " pickaxe. Open the Shop!" end
	local now = os.clock()
	if now - (lastHit[player] or -math.huge) < Config.MiningCooldown then return end
	lastHit[player] = now
	local amount = math.min(pick.Yield, Config.Capacity - Service.Count(player))
	if amount <= 0 then return "Bag full! Return to the green SELL pad." end
	player.Inventory[oreName].Value += amount
	return "+" .. amount .. " " .. oreName
end

function Service.Sell(player, pad)
	if not Service.Near(player, pad, 12) then return end
	local total = 0
	for name, ore in pairs(Config.Ores) do
		local value = player.Inventory[name]
		total += value.Value * ore.Value
		value.Value = 0
	end
	player.leaderstats.Cash.Value += total
	return total > 0 and ("Sold ore for $" .. total) or "Your bag is empty. Mine some Clay!"
end

function Service.Cleanup(player) lastHit[player] = nil end
return Service
