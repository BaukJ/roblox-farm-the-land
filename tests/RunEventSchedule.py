"""Exercise the real Luau schedule with independently generated UTC date fixtures."""
from datetime import datetime, timezone
from pathlib import Path
import subprocess
root = Path(__file__).resolve().parents[1]
def stamp(y, m, d):
    return int(datetime(y, m, d, tzinfo=timezone.utc).timestamp())
fixtures = []
for year in range(2024, 2041):
    for month, day in [(1,1),(1,10),(1,20),(2,1),(2,2),(11,14),(11,25),(10,1),(10,15),(11,1),(12,1),(11,10),(12,15),(12,25)]:
        fixtures.append((year, month, day, stamp(year, month, day)))
rows = ','.join('{%d,%d,%d,%d}' % row for row in fixtures)
bundle = """
local rows={ROWS}
local DateTime={}
function DateTime.fromUniversalTime(y,m,d)
 for _,r in rows do if r[1]==y and r[2]==m and r[3]==d then return {UnixTimestamp=r[4]} end end
 error('Missing date fixture')
end
function DateTime.fromUnixTimestamp(n)
 local date
 for _,r in rows do if r[4]<=n and (not date or r[4]>date[4]) then date=r end end
 return {ToUniversalTime=function()return {Year=date[1],Month=date[2],Day=date[3]+math.floor((n-date[4])/86400)}end}
end
local Schedule=(function()
SOURCE
end)()
for year=2026,2037 do
 local function at(m,d)return DateTime.fromUniversalTime(year,m,d).UnixTimestamp end
 local function winter(m,d,y)return DateTime.fromUniversalTime(y or year,m,d).UnixTimestamp end
 assert(Schedule.Caption('Christmas',winter(11,14))=='Starts in 11 days 0 hours')
 assert(Schedule.EntryMessage('Christmas',winter(11,14))=="The Christmas event hasn't opened yet. Starts in 11 days 0 hours.")
 assert(Schedule.EntryMessage('Halloween',at(10,1))=="The Halloween event hasn't opened yet. Starts in 14 days 0 hours.")
 assert(Schedule.EntryMessage('Christmas',winter(2,2,year+1))=='The Christmas event is closed.')
 assert(not Schedule.State('Christmas',winter(11,14)-1).Visible)
 assert(not Schedule.State('Christmas',winter(11,25)-1).Open)
 assert(Schedule.State('Christmas',winter(11,25)).Open)
 local christmasTitle,christmasCountdown=Schedule.Notice(winter(11,25))
 assert(christmasTitle=='Christmas Event' and christmasCountdown=='')
 assert(Schedule.State('Christmas',winter(12,1)-1).Open)
 assert(Schedule.State('Christmas',winter(12,1)).Open)
 assert(Schedule.Caption('Christmas',winter(1,20,year+1)-1)=='')
 assert(Schedule.Caption('Christmas',winter(1,20,year+1))=='Ends in 13 days 0 hours')
 assert(Schedule.State('Christmas',winter(2,2,year+1)-1).Open)
 assert(not Schedule.State('Christmas',winter(2,2,year+1)).Visible)
 for _,boundary in {{10,1,false,false,true,false},{10,15,true,false,true,true},{11,1,true,true,true,true},{11,10,true,true,false,false}} do
  local n=at(boundary[1],boundary[2]);local before=Schedule.State('Halloween',n-1);local after=Schedule.State('Halloween',n)
  assert(before.Visible==boundary[3] and before.Open==boundary[4],'Before boundary')
  assert(after.Visible==boundary[5] and after.Open==boundary[6],'At boundary')
 end
 local title,notice=Schedule.Notice(at(10,1));assert(title=='Halloween Event' and notice=='Starts in 14 days 0 hours')
 local empty,absent=Schedule.Notice(at(11,10));assert(empty=='' and absent==Schedule.NoEventMessage)
 assert(Schedule.Current(at(11,10))==nil)
 assert(Schedule.Caption('Halloween',at(10,1))=='Starts in 14 days 0 hours')
 assert(Schedule.Caption('Halloween',at(10,15)-61)=='Starts in 1 minute 1 second')
 assert(Schedule.Caption('Halloween',at(10,15))=='')
 assert(Schedule.Caption('Halloween',at(11,1))=='Ends in 9 days 0 hours')
 assert(Schedule.Caption('Halloween',at(11,10)-1)=='Ends in 0 minutes 1 second')
 assert(Schedule.State('Halloween',at(11,10)).NextChange==DateTime.fromUniversalTime(year+1,10,1).UnixTimestamp)
end
for _,pair in {{90061,'1 day 1 hour'},{86399,'23 hours 59 minutes'},{3600,'1 hour 0 minutes'},{3599,'59 minutes 59 seconds'},{59,'0 minutes 59 seconds'},{0,'0 minutes 0 seconds'},{-1,'0 minutes 0 seconds'}} do
 assert(Schedule.Duration(pair[1])==pair[2])
end
local jan=DateTime.fromUniversalTime(2037,1,20).UnixTimestamp
assert(Schedule.Caption('Christmas',jan)=='Ends in 13 days 0 hours')
assert(Schedule.State('Christmas',jan).Open)
assert(not Schedule.State('Halloween',jan).Visible)
assert(not Schedule.State('Christmas',DateTime.fromUniversalTime(2037,2,2).UnixTimestamp).Visible)
print('PASS 12 annual cycles, exact UTC boundaries, next-year recurrence, countdown units and overlapping New Year event')
""".replace('ROWS', rows).replace('SOURCE', (root / 'src/core/EventSchedule.lua').read_text(encoding='utf-8'))
service = (root / 'src/core/SeasonalService.lua').read_text(encoding='utf-8').replace('require(game.ReplicatedStorage.Mining.EventSchedule)', 'Schedule').replace('require(game.ReplicatedStorage.Mining.EventClock)', 'Clock').replace('require(script.Parent.EventEntranceStatus)', 'Entrance')
bundle += """
local clock=DateTime.fromUniversalTime(2026,10,1).UnixTimestamp-1
local attrs={};local forest={SetAttribute=function()end};local gate={SetAttribute=function()end}
local Vector3={new=function(x,y,z)return {X=x,Y=y,Z=z}end,zero={X=0,Y=0,Z=0}}
local CFrame={new=function(p)return {Position=p}end}
local frame=setmetatable({PointToObjectSpace=function(_,p)return p end},{__mul=function(_,p)return p end})
local winter={SetAttribute=function()end,GetAttribute=function(_,key)if key=="SeasonMinX" then return -95 elseif key=="SeasonMaxX" then return 180 elseif key=="SeasonFrame" then return frame end end};local winterGate={SetAttribute=function()end}
local path={FindFirstChild=function(_,name)return name=='Christmas gate' and winterGate or gate end}
local root={Position={X=0,Y=3,Z=-10}};local winterEjections=0
local character={FindFirstChild=function()return root end,FindFirstChildOfClass=function()return {Health=100}end,PivotTo=function(_,at)winterEjections+=1;root.Position=at.Position end}
local player={Character=character,GetAttribute=function(_,key)return key=='ProfileReady' end}
local map={FindFirstChild=function(_,name)if name=='Halloween forest' then return forest elseif name=='Christmas valley' then return winter elseif name=='Seasonal event path' then return path end end,SetAttribute=function(_,k,v)attrs[k]=v end}
forest.Parent=map;gate.Parent=path
local workspace={MiningValley=map,GetServerTimeNow=function()return clock end,FindFirstChild=function()return map end}
local connections=0;local heartbeat;local calendarAttrs={}
local feedbackCount=0
local mining={Feedback={FireClient=function()feedbackCount+=1 end},GetAttribute=function(_,key)return calendarAttrs[key]end,SetAttribute=function(_,key,value)calendarAttrs[key]=value end}
local game={ReplicatedStorage={Mining=mining},GetService=function()return {Heartbeat={Connect=function(_,callback)connections+=1;heartbeat=callback end}} end,ServerStorage={},Players={GetPlayers=function()return {player} end}}
local typeof=type
local Clock=(function()
CLOCKSOURCE
end)()
local mode
local Entrance={Upgrade=function()return {}end,Apply=function(_,value)mode=value end}
local ejections=0
local script={Parent={EventTravel={}}}
local function require()return {ForestAccess=function()ejections+=1 end,Stop=function()end,Capture=function()end}end
local Seasons=(function()
SERVICE
end)()
Seasons.Start();assert(connections==1 and ejections==1 and mode=='Works')
assert(forest.Parent==game.ServerStorage and gate.Parent==game.ServerStorage and not attrs.HalloweenVisible)
clock+=1;heartbeat(.2);assert(mode=='Halloween');assert(forest.Parent==map and gate.Parent==path and attrs.HalloweenVisible and not attrs.HalloweenOpen)
clock=DateTime.fromUniversalTime(2026,10,15).UnixTimestamp;Seasons.Refresh();assert(Seasons.Open('Halloween') and attrs.HalloweenOpen and mode=='Open')
clock=DateTime.fromUniversalTime(2026,11,10).UnixTimestamp;Seasons.Refresh();assert(not Seasons.Open('Halloween') and forest.Parent==game.ServerStorage and gate.Parent==game.ServerStorage)
assert(Seasons.Forest()==forest,'Retain hidden forest for saved-position access checks')
clock=DateTime.fromUniversalTime(2037,10,15).UnixTimestamp;Seasons.Refresh();assert(forest.Parent==map and gate.Parent==path and Seasons.Open('Halloween'))
root.Position={X=0,Y=3,Z=200};Seasons.Guard(player);assert(winterEjections==0,'Closed Christmas must not evict open Halloween visitors')
root.Position={X=0,Y=3,Z=-15}
clock=DateTime.fromUniversalTime(2037,11,25).UnixTimestamp-1;Seasons.Refresh()
assert(winter.Parent==map and winterGate.Parent==path and not Seasons.Open('Christmas') and mode=='Christmas')
clock+=1;heartbeat(.2)
assert(winter.Parent==map and winterGate.Parent==path and Seasons.Open('Christmas') and mode=='Open')
assert(Seasons.Forest()==nil,'Open Christmas must not use the hidden Halloween access guard')
root.Position={X=0,Y=3,Z=200};Seasons.Guard(player);assert(winterEjections==0)
clock=DateTime.fromUniversalTime(2038,2,2).UnixTimestamp;Seasons.Refresh()
assert(winterEjections==1 and root.Position.Z==-15 and winter.Parent==game.ServerStorage and winterGate.Parent==game.ServerStorage,'Closing Christmas must return players before hiding the world')
assert(Seasons.Forest()==forest)
assert(feedbackCount==1,'Rejected winter entry/closure must send feedback')
for i=1,2 do root.Position={X=0,Y=3,Z=20};Seasons.Guard(player) end
assert(feedbackCount==1,'Repeated closed entry must not spam feedback')
local rejected=winterEjections;root.Position={X=0,Y=3,Z=-7};Seasons.Guard(player);assert(winterEjections==rejected,'Approaching the physical barrier should warn without repositioning')
Seasons.Start();assert(connections==1,'Only one recurring scheduler')
clock=DateTime.fromUniversalTime(2026,11,1).UnixTimestamp;root.Position={X=0,Y=3,Z=-10};Seasons.SetDays(0)
assert(Seasons.Open('Halloween') and not Seasons.Open('Christmas'))
assert(Seasons.SetDays(13) and mode=='Christmas' and not Seasons.Open('Christmas'),'Pre-opening Christmas must select the snow bank')
assert(Seasons.SetDays(24) and Clock.Days()==24 and Clock.Now()==clock+24*86400)
assert(not attrs.HalloweenVisible and attrs.ChristmasOpen and winter.Parent==map,'Saving offset must refresh immediately and clear cached access')
local advanced=Clock.Now();clock+=123;assert(Clock.Now()-advanced==123 and Clock.Days()==24,'Offset must preserve advancing time')
root.Position={X=150,Y=3,Z=350};local beforeClosing=winterEjections
assert(Seasons.SetDays(-17) and attrs.HalloweenOpen and not attrs.ChristmasVisible,'Negative offsets must immediately restore Halloween')
assert(winterEjections==beforeClosing+1 and root.Position.Z==-15,'Switching directly into open Halloween must still evacuate the larger closing Christmas area')
for _,bad in {'23',1.5,0/0,math.huge,-math.huge,36526,-36526,false} do assert(not Seasons.SetDays(bad) and Clock.Days()==-17) end
assert(Seasons.SetDays(0) and attrs.HalloweenOpen and not attrs.ChristmasVisible and Clock.Now()==clock,'Reset must immediately return to real date')
assert(Seasons.SetDays(30));clock=DateTime.fromUniversalTime(2027,2,2).UnixTimestamp-30*86400;heartbeat(.2)
assert(not attrs.ChristmasVisible,'Scheduled boundary after override must use new calendar')
print('PASS positive/negative/zero date offsets, live seconds, invalid input, instant access/visibility refresh and rescheduled boundary')
print('PASS actual seasonal service startup, hide/show, access, retained models and reopening after 11 years')
""".replace('SERVICE', service).replace('CLOCKSOURCE', (root / 'src/core/EventClock.lua').read_text(encoding='utf-8'))
santa = (root / 'src/SantaService.lua').read_text(encoding='utf-8')
bundle += """
local Santa=(function()
 local script={Parent={}}
 local function require() return Schedule end
SANTA_SOURCE
end)()
clock=DateTime.fromUniversalTime(2026,11,1).UnixTimestamp
assert(Seasons.SetDays(24))
local phase,year=Santa.Offer(Clock.Now())
assert(phase=='Waiting' and year==2026,'November opening must not unlock Santa')
clock=DateTime.fromUniversalTime(2026,12,25).UnixTimestamp-1
assert(Seasons.SetDays(0))
assert(Santa.Offer(Clock.Now())=='Waiting','Gift must wait until midnight UTC')
clock+=1
assert(Santa.Offer(Clock.Now(),2025)=='Ready','Previous season claim must not block this season')
assert(Santa.Offer(Clock.Now(),2026)=='Claimed')
assert(Seasons.SetDays(-1))
assert(Santa.Offer(Clock.Now())=='Waiting','Rewinding the override must relock the gift')
clock=DateTime.fromUniversalTime(2027,1,1).UnixTimestamp
assert(Seasons.SetDays(0))
phase,year=Santa.Offer(Clock.Now())
assert(phase=='Ready' and year==2026,'January must retain the December claim year')
assert(Santa.Offer(Clock.Now(),2026)=='Claimed')
clock=DateTime.fromUniversalTime(2027,2,2).UnixTimestamp
assert(Santa.Offer(Clock.Now())==nil,'Santa must close with the valley')
print('PASS Santa gift unlock, override rewind, UTC midnight and New Year claim continuity')
""".replace('SANTA_SOURCE', santa)
target = root / '.tools/EventScheduleTests.lua'
target.write_text(bundle, encoding='utf-8')
subprocess.run([str(root / '.tools/luau/luau.exe'), str(target)], check=True)
