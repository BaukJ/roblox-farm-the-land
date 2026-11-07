-- Server-owned calendar offset. Durations and animation clocks keep real time.
local Clock={MaxDays=36525,Attribute='EventDayOffset'}
function Clock.ValidDays(days)
 return typeof(days)=='number' and days==days and math.abs(days)<=Clock.MaxDays and days%1==0
end
function Clock.Days()
 local days=game.ReplicatedStorage.Mining:GetAttribute(Clock.Attribute)
 return Clock.ValidDays(days) and days or 0
end
function Clock.Now()
 return workspace:GetServerTimeNow()+Clock.Days()*86400
end
return Clock
