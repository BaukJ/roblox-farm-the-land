local Config = require(script.Parent.Config)
local Progression = {}
function Progression.Level(player, id)
	return player:GetAttribute(id) or 0
end
function Progression.Capacity(player)
	return Config.Capacity + 15 * Progression.Level(player, "BagCapacity")
end
function Progression.WarehouseCapacity(player)
	return Config.WarehouseCapacity + 100 * Progression.Level(player, "WarehouseCapacity")
end
function Progression.Duration(player)
	local id = player:GetAttribute("EquippedPickaxe") or "Wooden"
	local pick = Config.Pickaxes[id]
	return Config.MiningDuration / ((pick and pick.Speed or 1) * 1.2 ^ Progression.Level(player, "MiningSpeed"))
end
function Progression.Price(player, id)
	return Config.Upgrades[id].Price * 2 ^ Progression.Level(player, id)
end
return Progression
