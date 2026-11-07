"""Exercise the real Luau schedule with independently generated UTC date fixtures."""
from datetime import datetime, timezone
from pathlib import Path
import subprocess
root = Path(__file__).resolve().parents[1]
def stamp(y, m, d):
    return int(datetime(y, m, d, tzinfo=timezone.utc).timestamp())
fixtures = []
for year in range(2024, 2041):
    for month, day in [(1,1),(1,10),(1,20),(2,2),(11,14),(10,1),(10,15),(11,1),(12,1),(11,10),(12,15)]:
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
 local year
 for _,r in rows do if r[2]==1 and r[3]==1 and r[4]<=n then year=math.max(year or 0,r[1]) end end
 return {ToUniversalTime=function()return {Year=year}end}
end
local Schedule=(function()
SOURCE
end)()
for year=2026,2037 do
 local function at(m,d)return DateTime.fromUniversalTime(year,m,d).UnixTimestamp end
 local function winter(m,d,y)return DateTime.fromUniversalTime(y or year,m,d).UnixTimestamp end
 assert(Schedule.Caption('Christmas',winter(11,14))=='Starts in 17 days 0 hours')
 assert(not Schedule.State('Christmas',winter(11,14)-1).Visible)
 assert(not Schedule.State('Christmas',winter(12,1)-1).Open)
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
assert(Schedule.Caption('Christmas',DateTime.fromUniversalTime(2036,11,14).UnixTimestamp)=='Starts in 17 days 0 hours')
assert(Schedule.State('Christmas',DateTime.fromUniversalTime(2036,12,1).UnixTimestamp).Open)
print('PASS 12 annual cycles, exact UTC boundaries, next-year recurrence, countdown units and overlapping New Year event')
""".replace('ROWS', rows).replace('SOURCE', (root / 'src/EventSchedule.lua').read_text(encoding='utf-8'))
service = (root / 'src/SeasonalService.lua').read_text(encoding='utf-8').replace('require(game.ReplicatedStorage.Mining.EventSchedule)', 'Schedule')
bundle += """
local clock=DateTime.fromUniversalTime(2026,10,1).UnixTimestamp-1
local attrs={};local forest={SetAttribute=function()end};local gate={SetAttribute=function()end}
local Vector3={new=function(x,y,z)return {X=x,Y=y,Z=z}end,zero={X=0,Y=0,Z=0}}
local CFrame={new=function(p)return {Position=p}end}
local frame=setmetatable({PointToObjectSpace=function(_,p)return p end},{__mul=function(_,p)return p end})
local winter={SetAttribute=function()end,GetAttribute=function()return frame end};local winterGate={SetAttribute=function()end}
local path={FindFirstChild=function(_,name)return name=='Christmas gate' and winterGate or gate end}
local root={Position={X=0,Y=3,Z=-10}};local winterEjections=0
local character={FindFirstChild=function()return root end,FindFirstChildOfClass=function()return {Health=100}end,PivotTo=function(_,at)winterEjections+=1;root.Position=at.Position end}
local player={Character=character,GetAttribute=function(_,key)return key=='ProfileReady' end}
local map={FindFirstChild=function(_,name)if name=='Halloween forest' then return forest elseif name=='Christmas valley' then return winter elseif name=='Seasonal event path' then return path end end,SetAttribute=function(_,k,v)attrs[k]=v end}
forest.Parent=map;gate.Parent=path
local workspace={MiningValley=map,GetServerTimeNow=function()return clock end,FindFirstChild=function()return map end}
local game={GetService=function()return {Heartbeat={Connect=function()end}} end,ServerStorage={},Players={GetPlayers=function()return {player} end}}
local spawns,ejections=0,0
local task={spawn=function()spawns+=1 end}
local script={Parent={EventTravel={}}}
local function require()return {ForestAccess=function()ejections+=1 end,Stop=function()end,Capture=function()end}end
local Seasons=(function()
SERVICE
end)()
Seasons.Start();assert(spawns==1 and ejections==1)
assert(forest.Parent==game.ServerStorage and gate.Parent==game.ServerStorage and not attrs.HalloweenVisible)
clock+=1;Seasons.Refresh();assert(forest.Parent==map and gate.Parent==path and attrs.HalloweenVisible and not attrs.HalloweenOpen)
clock=DateTime.fromUniversalTime(2026,10,15).UnixTimestamp;Seasons.Refresh();assert(Seasons.Open('Halloween') and attrs.HalloweenOpen)
clock=DateTime.fromUniversalTime(2026,11,10).UnixTimestamp;Seasons.Refresh();assert(not Seasons.Open('Halloween') and forest.Parent==game.ServerStorage and gate.Parent==game.ServerStorage)
assert(Seasons.Forest()==forest,'Retain hidden forest for saved-position access checks')
clock=DateTime.fromUniversalTime(2037,10,15).UnixTimestamp;Seasons.Refresh();assert(forest.Parent==map and gate.Parent==path and Seasons.Open('Halloween'))
root.Position={X=0,Y=3,Z=200};Seasons.Guard(player);assert(winterEjections==0,'Closed Christmas must not evict open Halloween visitors')
clock=DateTime.fromUniversalTime(2037,12,1).UnixTimestamp;Seasons.Refresh()
assert(winter.Parent==map and winterGate.Parent==path and Seasons.Open('Christmas'))
assert(Seasons.Forest()==nil,'Open Christmas must not use the hidden Halloween access guard')
Seasons.Guard(player);assert(winterEjections==0)
clock=DateTime.fromUniversalTime(2038,2,2).UnixTimestamp;Seasons.Refresh()
assert(winterEjections==1 and root.Position.Z==-8 and winter.Parent==game.ServerStorage and winterGate.Parent==game.ServerStorage,'Closing Christmas must return players before hiding the world')
assert(Seasons.Forest()==forest)
Seasons.Start();assert(spawns==1,'Only one recurring scheduler')
print('PASS actual seasonal service startup, hide/show, access, retained models and reopening after 11 years')
""".replace('SERVICE', service)
target = root / '.tools/EventScheduleTests.lua'
target.write_text(bundle, encoding='utf-8')
subprocess.run([str(root / '.tools/luau/luau.exe'), str(target)], check=True)
