-- Annual UTC window for falling snow and snow on structures. The end date is exclusive and may cross New Year.
-- Pass EventClock.Now() so the admin date offset applies.
local Season={Starts={11,25},Ends={2,2},Attribute='SnowSeason'}
local function key(date) return date[1]*100+date[2] end
function Season.Active(now)
 local date=DateTime.fromUnixTimestamp(math.floor(now)):ToUniversalTime()
 local today=date.Month*100+date.Day
 local first,last=key(Season.Starts),key(Season.Ends)
 if first<=last then return today>=first and today<last end
 return today>=first or today<last
end
return Season
