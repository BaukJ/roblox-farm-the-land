local attrs={ProfileReady=true,AutoMine=0,AutoMineEnabled=true}
local player={GetAttribute=function(_,id) return attrs[id] end,SetAttribute=function(_,id,v) attrs[id]=v end,FindFirstChild=function() return {} end}
local character={};local tool={Parent=character,GetAttribute=function() return "Wooden" end};character.FindFirstChildOfClass=function() return tool end;player.Character=character
local map={FindFirstChild=function() return {} end}
local now=0
local os={clock=function() return now end}
workspace={FindFirstChild=function() return map end,GetServerTimeNow=function() return now end}
local wall={Parent=map,IsA=function(_,class) return class=="BasePart" end,GetAttribute=function(_,id) return id=="OreType" and "Clay" or nil end}
local typeof=function(v) return v==wall and "Instance" or type(v) end
local hits,spent,wear,messages,starts=0,0,0,0,0
local valid=true;local job
local Config={Pickaxes={Wooden={Strength=2}},Ores={Clay={Strength=2}}}
local Progression={Level=function(_,id) return attrs[id] or 0 end,Duration=function() return .7 end}
local Mining={Check=function() return valid,"Blocked" end,Mine=function() hits+=1;return "+1 Clay",true end}
local Shortcuts={Check=Mining.Check}
local Energy={SpendMining=function() spent+=1 end}
local Items={Wear=function() wear+=1 end}
local lastAutomatic
local cycle={FireClient=function(_,_,action,deadline,duration,automatic) if action=="Start" then starts+=1;lastAutomatic=automatic end end}
local feedback={FireClient=function() messages+=1 end}
local RunService={Heartbeat={Wait=function() coroutine.yield() end}}
local task={spawn=function(fn) job=coroutine.create(fn);assert(coroutine.resume(job)) end}
local function tick(dt) now+=dt;if job and coroutine.status(job)~="dead" then local ok,err=coroutine.resume(job);assert(ok,err) end end
local function run(Controller,Settings)
 Controller.Start(player,wall,true);assert(not job and starts==0,"Forged automatic start")
 assert(not Settings.Set(player,"AutoRun",true) and not Settings.Set(player,"Cash",true) and not Settings.Set(player,"AutoMine","true"))
 attrs.AutoMine=1;attrs.AutoMineEnabled=false
 assert(Settings.Set(player,"AutoMine",true));Controller.Start(player,wall,true);assert(starts==1 and lastAutomatic==true,"Auto cycles must identify the persistent swing mode")
 tick(.7);assert(hits==1 and spent==1 and wear==1 and starts==2,"Auto-mine repeats without continuous mining")
 assert(Settings.Set(player,"AutoMine",false));tick(.7);assert(hits==1,"Turning off mid-cycle must cancel")
 now+=1;attrs.AutoMineEnabled=true;valid=false;local before=messages;Controller.Start(player,wall,true);assert(messages==before,"Idle auto-mine must not spam rejection messages")
 now+=1;valid=true;Controller.Start(player,wall,true);tool.Parent={};tick(.7);assert(hits==1,"Changing tools cancels automatic mining")
 tool.Parent=character;now+=1;Controller.Start(player,wall,true);valid=false;tick(.7);assert(hits==1,"Range/energy/bag rejection cancels before reward")
 valid=true;now+=1;Controller.Start(player,wall,true);Controller.Stop(player);tick(.7);assert(hits==1,"Remote stop cancels pending reward")
 attrs.AutoMine=0;attrs.AutoMineEnabled=false;now+=1;Controller.Start(player,wall);tick(.7);assert(hits==2 and lastAutomatic==false and coroutine.status(job)=="dead","Manual one-cycle mining remains unchanged")
 attrs.AutoRun=1;assert(not Settings.Set(player,"AutoRun",true),"Auto-run needs Run");attrs.Run=1;assert(Settings.Set(player,"AutoRun",true))
 attrs.ProfileReady=false;assert(not Settings.Set(player,"AutoRun",false),"Unloaded profiles cannot change saved settings")
 print("PASS actual auto-mining controller ownership, repeats, cancellation, validation and manual fallback; saved-setting authority")
end
