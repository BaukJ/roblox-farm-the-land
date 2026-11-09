local now=0
local os={clock=function()return now end,time=function()return 2000000000 end}
local records,events,deferred,autosaves={},{},{},{}
local shutdown
local studio,failAnalytics=false,false
local failedWrites,writes,writeSeconds=0,0,0
local duringUpdate
local warn=function()end
local Enum={AnalyticsCustomFieldKeys={CustomField01={Name="CustomField01"}}}
local task={
 defer=function(fn,...) table.insert(deferred,{fn,table.pack(...)}) end,
 spawn=function(fn,...)
  local thread=coroutine.create(fn)
  assert(coroutine.resume(thread,...))
  if coroutine.status(thread)~="dead" then table.insert(autosaves,thread) end
 end,
 wait=function(seconds)
  if seconds==60 then return coroutine.yield() end
  now+=seconds
 end,
}
local function flush()
 for _,call in deferred do call[1](table.unpack(call[2],1,call[2].n)) end
 table.clear(deferred)
end
local services={
 HttpService=Http,
 RunService={IsStudio=function()return studio end},
 DataStoreService={GetDataStore=function()
  return {UpdateAsync=function(_,key,change)
   writes+=1
   if duringUpdate then duringUpdate() end
   local value=change(records[key])
   if failedWrites>0 then failedWrites-=1;error("simulated failed write") end
   if value then records[key]=value end
   now+=writeSeconds
   return value
  end}
 end},
 AnalyticsService={
  LogFunnelStepEvent=function(_,p,name,sessionId,step,label,fields)
   assert(name=="LevelProgression" and sessionId==nil and label=="Level "..step and step<=20)
   if failAnalytics then error("simulated analytics failure") end
   table.insert(events,{Player=p,Step=step,Fields=fields})
  end,
  LogCustomEvent=function(_,p,name,seconds,fields)
   assert(name=="PlayerLevelUp" and typeof(seconds)=="number")
   if failAnalytics then error("simulated analytics failure") end
   table.insert(events,{Player=p,Seconds=seconds,Level=fields.CustomField01})
  end,
 },
}
local game={GameId=1,GetService=function(_,name)return services[name] end,
 BindToClose=function(_,callback)shutdown=callback end}
