local fs=require("@lune/fs")
local r=require("@lune/roblox")
local attrs={Snowballs=4,ProfileReady=true}
local workspace={MiningValley={}}
local root={Position=r.Vector3.zero}
local humanoid={Health=100}
local character={
 FindFirstChild=function() return root end,
 FindFirstChildOfClass=function() return humanoid end,
}
local player={Parent=true,Character=character}
function player:GetAttribute(key) return attrs[key] end
function player:SetAttribute(key,value) attrs[key]=value end
local face={Position=r.Vector3.new(0,1,-8),IsDescendantOf=function() return true end}
local mrs={FindFirstChild=function() return face end}
local lodge={FindFirstChild=function() return mrs end}
local winter={FindFirstChild=function() return lodge end}
local blocked=false
function workspace:Raycast()
 if blocked then return {Instance={IsDescendantOf=function() return false end}} end
end
local open=true
local latest
local remotes={EventClock="Clock",EventSchedule="Schedule",Feedback={}}
function remotes.Feedback:FireClient(_,_,cue,payload)
 assert(cue=="MrsClaus")
 latest=payload
end
local lockHook
local deps={
 Clock={Now=function() return 0 end},
 Schedule={State=function() return {Open=open} end},
 Profiles={GrantReward=function(_,grant)
  if lockHook then lockHook() end
  return grant()
 end}
}
local loop
local env={
 game={ReplicatedStorage={Mining=remotes},GetService=function() return {GetPlayers=function() return {player} end} end},
 script={Parent={ProfileStore="Profiles"}},
 require=function(key) return deps[key] end,
 RaycastParams={new=function() return {} end},Enum=r.Enum,workspace=workspace,
 task={spawn=function(fn) loop=coroutine.create(fn) end,wait=function() coroutine.yield();return true end}
}
local source=assert(loadstring(fs.readFile("src/SantaService.lua"),"=SantaService"))
setfenv(source,setmetatable(env,{__index=getfenv()}))
local service=source()
service.Start(nil,winter)
local function tick()
 local ok,reason=coroutine.resume(loop);assert(ok,reason)
end
tick();tick()
assert(latest.Phase=="CocoaGreeting")
service.Exchange(player,latest.Year)
assert(attrs.Snowballs==4 and attrs.HotChocolates==nil)
attrs.Snowballs=15;tick()
assert(latest.Phase=="CocoaOffer")
local token=latest.Year
service.Exchange(player,token+1)
blocked=true;service.Exchange(player,token);blocked=false
open=false;service.Exchange(player,token);open=true
assert(attrs.Snowballs==15 and attrs.HotChocolates==nil)
lockHook=function() attrs.Snowballs=4 end
service.Exchange(player,token)
assert(attrs.Snowballs==4 and attrs.HotChocolates==nil)
lockHook=nil;attrs.Snowballs=15
service.Exchange(player,token)
service.Exchange(player,token)
assert(latest.Phase=="Close" and attrs.Snowballs==10 and attrs.HotChocolates==1)
root.Position=r.Vector3.new(50,0,0);tick()
root.Position=r.Vector3.zero;tick()
assert(latest.Phase=="CocoaOffer" and latest.Year~=token)
service.Exchange(player,token);assert(attrs.Snowballs==10)
service.Exchange(player,latest.Year)
assert(attrs.Snowballs==5 and attrs.HotChocolates==2)
print("PASS Mrs. Claus greeting, exact exchange, season and line of sight, stale/duplicate Accept, stock recheck under save lock")
