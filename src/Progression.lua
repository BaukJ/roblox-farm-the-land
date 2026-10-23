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
	local d=Config.Upgrades[id]
	return math.floor(d.Price * (d.PriceGrowth or 2) ^ Progression.Level(player, id)+.5)
end
function Progression.UpgradeQuote(player,id)
 local d=Config.Upgrades[id];local level=Progression.Level(player,id)+1
 local ores={}
 if d.ProgressionCosts then
  local stages={1,3,5,7,9,11,13,15,18,21}
  ores[Config.OreOrder[stages[math.clamp(level,1,10)]]]=math.ceil(6*1.45^(level-1))
 end
 return {Cash=Progression.Price(player,id),Ores=ores}
end
function Progression.MaxEnergy(player) return Config.Energy.Max+25*Progression.Level(player,"Endurance") end
function Progression.Recovery(player) return Config.Energy.Regen*1.25^Progression.Level(player,"Recovery") end
function Progression.RunSpeed(player)
 local level=Progression.Level(player,"Run")
 return level>0 and 17+level or Config.Energy.WalkSpeed
end
return Progression
