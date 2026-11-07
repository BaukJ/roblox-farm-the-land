local Config=require(script.Parent.Config)
local Daily=require(script.Parent.DailyRewards)
local Advent={Days=25}
Advent.Track={'Coins','XP','Bread','Orb','Pickaxe','Coins','Drink','XP','Bread','Coins','Orb','Pickaxe','XP','Drink','Coins','Bread','XP','Orb','Pickaxe','Coins','Drink','Bread','XP','Coins','Pickaxe'}
function Advent.Today(now)
 local date=DateTime.fromUnixTimestamp(now):ToUniversalTime()
 if date.Month==12 and date.Day>=1 and date.Day<=25 then return date.Year,date.Day end
end
function Advent.Claimed(year,mask,wantedYear,day)
 return year==wantedYear and bit32.band(mask or 0,bit32.lshift(1,day-1))~=0
end
function Advent.Mark(year,mask,wantedYear,day)
 return bit32.bor(year==wantedYear and mask or 0,bit32.lshift(1,day-1))
end
function Advent.Reward(level,day)
 local kind=Advent.Track[day];if not kind then return end
 local daily=Daily.Reward(level,1);local coins=Daily.Reward(level,2).Coins
 if kind=='Coins' then return {Kind=kind,Coins=coins,Spaces=0,Text='◉ '..coins} end
 if kind=='XP' then return {Kind=kind,XP=daily.XP,Spaces=0,Text='+'..daily.XP..' XP'} end
 if kind=='Pickaxe' then
  local best='Wooden'
  for _,id in Config.PickaxeOrder do if Config.Pickaxes[id].RequiredLevel<=level then best=id end end
  return {Kind=kind,Pickaxe=best,Spaces=1,Text=Config.Pickaxes[best].Name..' pickaxe'}
 end
 local amount=kind=='Bread' and 3 or 1
 local attribute=kind=='Bread' and 'Bread' or kind=='Orb' and 'TeleportCrystals' or 'EnergyDrinks'
 return {Kind=kind,Attribute=attribute,Amount=amount,Spaces=amount,Text=kind=='Bread' and '3 bread' or kind=='Orb' and 'a village teleport orb' or 'an energy drink'}
end
return Advent
