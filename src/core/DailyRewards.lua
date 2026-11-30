local Config=require(script.Parent.Config)
local Progression=require(script.Parent.Progression)
local CommerceRules=require(script.Parent.CommerceRules)
local Daily={Seconds=300,Days=10,FarmQuestChestCoins=120}
Daily.Track={
 {Kind="Gems",Gems=5},{Kind="XP",Gems=0},{Kind="Gems",Gems=10},{Kind="XP",Gems=0},{Kind="SmallChest",Gems=20},
 {Kind="Gems",Gems=5},{Kind="XP",Gems=0},{Kind="Gems",Gems=10},{Kind="XP",Gems=0},{Kind="Chest",Gems=20},
}
function Daily.Day(now) return math.floor(now/86400) end
function Daily.Stage(lastDay,streak,today)
 if lastDay==today then return math.clamp(streak,1,10),true end
 return lastDay==today-1 and streak%10+1 or 1,false
end
function Daily.ScaledAmounts(level,fraction)
 level=math.clamp(level,1,Config.MaxPlayerLevel)
 local span=Progression.XPForLevel(math.min(Config.MaxPlayerLevel,level+1))-Progression.XPForLevel(level)
 if level==Config.MaxPlayerLevel then span=Progression.XPForLevel(level)-Progression.XPForLevel(level-1) end
 return math.max(1,math.ceil(span*fraction)),math.max(1,math.ceil(CommerceRules.ChestGold(level)*fraction))
end
function Daily.Reward(level,stage)
 local day=Daily.Track[stage];if not day then return end
 local kind=day.Kind
 local chest=kind=="SmallChest" or kind=="Chest"
 local xp,coins=Daily.ScaledAmounts(level,stage==10 and .2 or .1)
 if Config.Features.CoinRewards then coins=stage==10 and 60 or 30 end
 return {Kind=kind,Gems=day.Gems,XP=kind~="Gems" and xp or 0,Coins=chest and coins or 0,
  Orbs=stage==10 and 3 or stage==5 and 1 or 0,Drinks=stage==10 and 3 or stage==5 and 1 or 0,Bread=stage==10 and 5 or stage==5 and 3 or 0}
end
return Daily
