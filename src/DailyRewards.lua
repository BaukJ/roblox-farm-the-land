local Config=require(script.Parent.Config)
local Progression=require(script.Parent.Progression)
local CommerceRules=require(script.Parent.CommerceRules)
local Daily={Seconds=300,Days=10,Gems=20}
Daily.Track={"XP","Coins","XP","Coins","SmallChest","XP","Coins","XP","Coins","Chest"}
function Daily.Day(now) return math.floor(now/86400) end
function Daily.Stage(lastDay,streak,today)
 if lastDay==today then return math.clamp(streak,1,10),true end
 return lastDay==today-1 and streak%10+1 or 1,false
end
function Daily.Reward(level,stage)
 level=math.clamp(level,1,Config.MaxPlayerLevel)
 local kind=Daily.Track[stage];if not kind then return end
 local fraction=stage==10 and .2 or .1
 local span=Progression.XPForLevel(math.min(Config.MaxPlayerLevel,level+1))-Progression.XPForLevel(level)
 if level==Config.MaxPlayerLevel then span=Progression.XPForLevel(level)-Progression.XPForLevel(level-1) end
 return {Kind=kind,Gems=Daily.Gems,XP=kind~="Coins" and math.max(1,math.ceil(span*fraction)) or 0,
  Coins=kind~="XP" and math.max(1,math.ceil(CommerceRules.ChestGold(level)*fraction)) or 0,
  Orbs=stage==10 and 3 or stage==5 and 1 or 0,Drinks=stage==10 and 3 or stage==5 and 1 or 0,Bread=stage==10 and 5 or stage==5 and 3 or 0}
end
return Daily
