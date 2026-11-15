-- Annual UTC dates. End dates are exclusive; later milestones may cross New Year.
local Schedule={Events={
 Christmas={Title='CHRISTMAS EVENT',World='Christmas valley',Path='Seasonal event path',Gate='Christmas gate',Visible={11,14},Opens={11,25},Closing={1,20},Ends={2,2}},
 Halloween={Title='HALLOWEEN EVENT',World='Halloween forest',Path='Seasonal event path',Gate='Halloween gate',Visible={10,1},Opens={10,15},Closing={11,1},Ends={11,10}},
}}
local function stamp(year,date)
 return DateTime.fromUniversalTime(year,date[1],date[2],0,0,0).UnixTimestamp
end
function Schedule.State(id,now)
 local event=assert(Schedule.Events[id],'Unknown event')
 local year=DateTime.fromUnixTimestamp(now):ToUniversalTime().Year
 local upcoming
 for first=year-1,year+1 do
  local dates={};local y=first;local previous
  for _,key in {'Visible','Opens','Closing','Ends'} do
   local date=stamp(y,event[key]);if previous and date<previous then y+=1;date=stamp(y,event[key]) end
   dates[key]=date;previous=date
  end
  if now>=dates.Visible and now<dates.Ends then
   return {Visible=true,Open=now>=dates.Opens,Countdown=now<dates.Opens and 'Starts in ' or now>=dates.Closing and 'Ends in ' or nil,
    Deadline=now<dates.Opens and dates.Opens or dates.Ends,NextChange=now<dates.Opens and dates.Opens or now<dates.Closing and dates.Closing or dates.Ends}
  end
  if dates.Visible>now and (not upcoming or dates.Visible<upcoming) then upcoming=dates.Visible end
 end
 return {Visible=false,Open=false,NextChange=upcoming}
end
function Schedule.Duration(seconds)
 local n=math.max(0,math.ceil(seconds))
 local function unit(value,name)return value..' '..name..(value==1 and '' or 's') end
 if n>=86400 then return unit(math.floor(n/86400),'day')..' '..unit(math.floor(n%86400/3600),'hour') end
 if n>=3600 then return unit(math.floor(n/3600),'hour')..' '..unit(math.floor(n%3600/60),'minute') end
 return unit(math.floor(n/60),'minute')..' '..unit(n%60,'second')
end
function Schedule.Caption(id,now)
 local state=Schedule.State(id,now)
 return state.Countdown and state.Countdown..Schedule.Duration(state.Deadline-now) or '',state
end
function Schedule.SnowMiningOpen(now)
 local date=DateTime.fromUnixTimestamp(now):ToUniversalTime()
 if date.Month==11 or date.Month==12 and date.Day<15 then return false end
 return Schedule.State('Christmas',now).Open
end
function Schedule.EntryMessage(id,now)
 local state=Schedule.State(id,now)
 if state.Visible and not state.Open then
  return 'The '..id.." event hasn't opened yet. "..Schedule.Caption(id,now)..'.'
 end
 return 'The '..id..' event is closed.'
end
Schedule.NoEventMessage='There is no special event on at the moment. Come back another day.'
function Schedule.Current(now)
 local selected,state
 for id in Schedule.Events do
  local candidate=Schedule.State(id,now)
  if candidate.Visible and (not selected or candidate.Open and not state.Open or candidate.Open==state.Open and id<selected) then selected=id;state=candidate end
 end
 return selected,state
end
function Schedule.Notice(now)
 local id,state=Schedule.Current(now)
 if not id then return '',Schedule.NoEventMessage end
 return id..' Event',Schedule.Caption(id,now)
end
return Schedule
