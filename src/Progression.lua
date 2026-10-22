local Config = require(script.Parent.Config)
local Progression = {}
function Progression.Level(player, id)
	return player:GetAttribute(id) or 0
end
function Progression.Capacity(player)
	return Progression.RightBagCapacity(player)+Progression.SecondBagCapacity(player)
end
function Progression.RightBagCapacity(player)
 return Config.Capacity+15*Progression.Level(player,"BagCapacity")
end
function Progression.SecondBagCapacity(player)
 local level=player:GetAttribute("SecondBagLevel")
 return typeof(level)=="number" and level>=0 and Config.Capacity+15*math.clamp(math.floor(level),0,Config.Upgrades.BagCapacity.MaxLevel) or 0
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
