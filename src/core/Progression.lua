local Config = require(script.Parent.Config)
local Progression = {}
-- Total XP is permanent. Levels are derived so corrupt/stale level fields cannot grant access.
function Progression.XPForLevel(level)
 level=math.clamp(level,1,Config.MaxPlayerLevel)
 if level==2 then return 32 end
 return math.max(0,math.floor(90*(level-1)^1.7)-68)
end
function Progression.PlayerLevel(player)
 local xp=player:GetAttribute("XP") or 0
 local low,high=1,Config.MaxPlayerLevel
 while low<high do
  local mid=math.ceil((low+high)/2)
  if xp>=Progression.XPForLevel(mid) then low=mid else high=mid-1 end
 end
 return low
end
function Progression.LegacyXPForLevel(level)
 return math.max(0,math.floor(100*(math.clamp(level,1,100)-1)^1.7)-50)
end
local levelAdvanced
function Progression.OnLevelAdvanced(callback)
 levelAdvanced=callback
end
function Progression.SetEarnedXP(player,xp)
 local previous=player:GetAttribute("Level") or Progression.PlayerLevel(player)
 player:SetAttribute("XP",xp)
 local level=Progression.PlayerLevel(player)
 player:SetAttribute("Level",level)
 if levelAdvanced and level>previous then
  local ok,message=pcall(levelAdvanced,player,previous,level)
  if not ok then warn("Level progression observer failed: "..tostring(message)) end
 end
end
function Progression.AddMiningXP(player,ore,pick)
 local d=Config.Ores[ore];if not d or ore=="Mud" then return end
 local multiplier=math.max(pick and pick.MiningXPMultiplier or 1,player:GetAttribute("DoubleXPOwned")==true and 2 or 1)
 Progression.SetEarnedXP(player,math.min(1e12,(player:GetAttribute("XP") or 0)+d.XP*multiplier))
end
function Progression.UpgradeRequiredLevel(player,id)
 local d=Config.Upgrades[id];local rank=math.min(d.MaxLevel,Progression.Level(player,id)+1)
 return Progression.UpgradeLevel(id,rank)
end
function Progression.UpgradeLevel(id,rank)
 local d=Config.Upgrades[id]
 if d.LevelGated==false then return 1 end
 local first=d.RequiredLevel or 1
 if d.UnlockLevels then return d.UnlockLevels[math.clamp(rank,1,d.MaxLevel)] end
 if d.MaxLevel==1 then return first end
 return math.floor(first+(Config.MaxPlayerLevel-first)*(rank-1)/(d.MaxLevel-1)+.5)
end
-- Shared by the celebration so announcements match shop and ore level gates.
function Progression.Unlocks(level)
 local out={}
 for _,id in ipairs(Config.PickaxeOrder) do local d=Config.Pickaxes[id];if d.RequiredLevel==level then table.insert(out,d.Name.." pickaxe") end end
 for _,id in ipairs(Config.OreOrder) do if Config.Ores[id].RequiredLevel==level then table.insert(out,id.." ore") end end
 for _,id in ipairs(Config.UpgradeOrder) do local d=Config.Upgrades[id]
  for rank=1,d.MaxLevel do if Progression.UpgradeLevel(id,rank)==level then table.insert(out,d.MaxLevel==1 and d.Name or d.Name.." rank "..rank) end end
 end
 if level==Config.Bread.RequiredLevel then table.insert(out,"Bread • double energy recovery for one minute") end
 if level==Config.MinersLevel then table.insert(out,"Miners workshop and placement") end
 for _,category in {Config.HeadOrder,Config.EngineOrder,Config.BasketOrder} do
  for _,id in ipairs(category) do local d=Config.Heads[id] or Config.Engines[id] or Config.Baskets[id]
   if d.RequiredLevel==level then table.insert(out,"Mining machine - "..d.Name) end
  end
 end
 return out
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
 local level=Progression.SecondBagStage(player)
 return typeof(level)=="number" and level>=0 and Config.Capacity+15*math.clamp(math.floor(level),0,Config.Upgrades.BagCapacity.MaxLevel) or 0
end
function Progression.SecondBagStage(player)
 local level=player:GetAttribute("SecondBagLevel") or -1
 if player:GetAttribute("SecondPouchOwned")==true then level=math.max(level,Progression.Level(player,"SecondPouchRank")) end
 return level
end
function Progression.SecondPouchQuote(player)
 local d=Config.Upgrades.BagCapacity;local rank=math.max(0,Progression.SecondBagStage(player))
 return {GemPrice=d.GemRankPrices and (d.GemRankPrices[rank+1] or d.GemRankPrices[#d.GemRankPrices]) or d.GemRankStep and math.floor(d.GemRankBasePrice+d.GemRankStep*rank+.5) or math.floor((d.GemRankBasePrice or d.Price)*(d.PriceGrowth or 2)^rank+.5),RequiredLevel=Progression.UpgradeLevel("BagCapacity",rank+1)}
end
function Progression.WarehouseCapacity(player)
	return (Config.WarehouseCapacity + 100 * Progression.Level(player, "WarehouseCapacity"))*(player:GetAttribute("DoubleShelvesOwned")==true and 2 or 1)
end
function Progression.MiningSpeedBonus(rank)
 local upgrade=Config.Upgrades.MiningSpeed
 rank=math.clamp(rank,0,upgrade.MaxLevel)
 local bonus=0
 for band,increment in ipairs(upgrade.BonusBands) do
  bonus+=math.clamp(rank-(band-1)*10,0,10)*increment
 end
 return bonus
end
function Progression.Duration(player,id)
 local pick=Config.Pickaxes[id or player:GetAttribute("EquippedPickaxe")] or Config.Pickaxes.Wooden
 local bonus=Progression.MiningSpeedBonus(Progression.Level(player,"MiningSpeed"))
 return math.max(Config.MinMiningDuration,pick.MiningDuration/(1+bonus/100))
end
function Progression.Price(player, id)
	local d=Config.Upgrades[id]
	return math.floor(d.Price * (d.PriceGrowth or 2) ^ Progression.Level(player, id)+.5)
end
function Progression.UpgradeQuote(player,id)
 local d=Config.Upgrades[id];local level=math.min(d.MaxLevel,Progression.Level(player,id)+1)
 local ores={}
 if d.ProgressionCosts then
  if level==d.MaxLevel then ores.Diamond=id=="WarehouseCapacity" and 128 or 64
  elseif id=="WarehouseCapacity" then
   local stages={1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19}
   ores[Config.OreOrder[stages[level]]]=2*math.ceil(6*1.15^(level-1))
  end
 end
 return {Cash=Progression.Price(player,id),Ores=ores,RequiredLevel=Progression.UpgradeRequiredLevel(player,id)}
end
function Progression.CrownSpeed(player)
 local rank=player:GetAttribute("WealthCrown")
 return rank==1 and 1.3 or rank==2 and 1.2 or rank==3 and 1.1 or 1
end
function Progression.CrownRunSpeed(player)
 local rank=player:GetAttribute("WealthCrown")
 return rank==1 and 1.3 or rank==2 and 1.2 or rank==3 and 1.1 or 1
end
function Progression.BaseEnergy(player)
	local endurance=Config.Upgrades.Endurance
	return Config.Energy.Max+endurance.EnergyPerRank*math.clamp(Progression.Level(player,"Endurance"),0,endurance.MaxLevel)
end
function Progression.TravelMultiplier(player)
 local boosted=player:GetAttribute("SuperBoostUntil")
 local boost=typeof(boosted)=="number" and boosted>workspace:GetServerTimeNow() and Config.SuperBoost.SpeedMultiplier or 1
 return (player:GetAttribute("PushingMinecart")==true and .5 or 1)*boost
end
local function normalWalkSpeed(player) return Config.Energy.WalkSpeed*Progression.CrownSpeed(player)*Progression.TravelMultiplier(player) end
function Progression.WalkSpeed(player)
 if Config.SprintOnlyAttribute and player:GetAttribute(Config.SprintOnlyAttribute)==true then return 0 end
 return normalWalkSpeed(player)
end
function Progression.MaxEnergy(player)
 local rank=player:GetAttribute("WealthCrown")
 local bonus=Progression.CrownSpeed(player)
 return math.floor(Progression.BaseEnergy(player)*bonus*10+.5)/10
end
function Progression.Recovery(player) return Config.Energy.Regen*(1+math.clamp(Progression.Level(player,"Recovery"),0,20)/2)^1.5*Progression.CrownSpeed(player) end
function Progression.RunSpeed(player)
 local level=Progression.Level(player,"Run")
 local curve=Config.RunSpeedCurve or {First=18,Last=81}
 local maximum=Config.Upgrades.Run.MaxLevel
 local speed=(level>0 and curve.First+(curve.Last-curve.First)*(math.clamp(level,1,maximum)-1)/math.max(1,maximum-1) or Config.Energy.WalkSpeed)*Progression.CrownRunSpeed(player)*Progression.TravelMultiplier(player)
 if Config.Features.RunSpeedLimit then speed=math.max(normalWalkSpeed(player),speed*(math.clamp(player:GetAttribute("RunSpeedLimit") or 100,25,100)/100)) end
 return speed
end
return Progression
