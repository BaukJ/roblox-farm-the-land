local Config = require(script.Parent.Config)
local Progression = {}
-- Total XP is permanent. Levels are derived so corrupt/stale level fields cannot grant access.
function Progression.XPForLevel(level) return 20*(math.clamp(level,1,Config.MaxPlayerLevel)-1)^2 end
function Progression.PlayerLevel(player)
 local xp=player:GetAttribute("XP") or 0
 return math.clamp(math.floor(math.sqrt(math.max(0,xp)/20))+1,1,Config.MaxPlayerLevel)
end
function Progression.AddMiningXP(player,ore)
 local d=Config.Ores[ore];if not d or ore=="Mud" then return end
 player:SetAttribute("XP",math.min(1e12,(player:GetAttribute("XP") or 0)+d.Strength))
 player:SetAttribute("Level",Progression.PlayerLevel(player))
end
function Progression.UpgradeRequiredLevel(player,id)
 local d=Config.Upgrades[id];local rank=math.min(d.MaxLevel,Progression.Level(player,id)+1)
 return math.min(Config.MaxPlayerLevel,(d.RequiredLevel or 1)+({0,2,4,7,10,13,16,19,22,26})[rank])
end
function Progression.BuildRequiredLevel(key)
 local h,e,b,f
 if typeof(key)=="string" then h,e,b,f=key:match("^(H%d+)|(E%d+)|(B%d+)|(F%d+)$") end
 if not h and typeof(key)=="string" then h,e,b=key:match("^(H%d+)|(E%d+)|(B%d+)$");f="F1" end
 if not h or not Config.Heads[h] or not Config.Engines[e] or not Config.Baskets[b] or not Config.Frames[f] then return Config.MaxPlayerLevel+1 end
 return math.max(Config.MinersLevel,Config.Heads[h].RequiredLevel or 1,Config.Engines[e].RequiredLevel or 1,Config.Baskets[b].RequiredLevel or 1)
end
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
  if level==10 then ores.Diamond=64
  elseif id=="WarehouseCapacity" then
   local stages={1,3,5,7,9,11,13,15,18}
   ores[Config.OreOrder[stages[level]]]=math.ceil(6*1.3^(level-1))
  end
 end
 return {Cash=Progression.Price(player,id),Ores=ores,RequiredLevel=Progression.UpgradeRequiredLevel(player,id)}
end
function Progression.MaxEnergy(player) return Config.Energy.Max+25*Progression.Level(player,"Endurance") end
function Progression.Recovery(player) return Config.Energy.Regen*(1+Progression.Level(player,"Recovery"))^1.5 end
function Progression.RunSpeed(player)
 local level=Progression.Level(player,"Run")
 return level>0 and 17+level or Config.Energy.WalkSpeed
end
return Progression
