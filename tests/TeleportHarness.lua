local function signal()
 local s={};function s:Connect(fn)self.Handler=fn end;function s:Fire(...)if self.Handler then self.Handler(...)end end;return s
end
local heartbeat=signal();local present=true;local player={Parent=true,Attributes={ProfileReady=true,TeleportCrystals=2},Character={}}
function player:GetAttribute(k)return self.Attributes[k]end;function player:SetAttribute(k,v)self.Attributes[k]=v end
local root={Position={X=10,Y=4,Z=20},Parent=true,Anchored=false};local h={Health=100}
function player.Character:FindFirstChild(name)return name=='HumanoidRootPart' and root end
function player.Character:FindFirstChildOfClass()return h end
function player.Character:PivotTo(frame)root.Position=frame end
local spawn={Position={X=0,Y=.3,Z=110}}
local Config={WorldName='NewGame',OrbHome='HomeSpawn'}
local map={FindFirstChild=function(_,name)return name==Config.OrbHome and spawn end}
local workspace={StreamingEnabled=true,FindFirstChild=function(_,name)return name==Config.WorldName and map end}
local Players={GetPlayers=function()return present and {player} or {} end,PlayerRemoving=signal()}
local feedback={FireClient=function()end}
local game={ReplicatedStorage={Mining={Feedback=feedback}},GetService=function(_,name)return name=='Players' and Players or {Heartbeat=heartbeat}end}
local tasks={};local task={spawn=function(fn,...)local args={...};table.insert(tasks,function()fn(unpack(args))end)end,wait=function()end}
local function flush()local queue=tasks;tasks={};for _,fn in queue do fn()end end
local Vector3={zero={}};local CFrame={new=function(p)return p end}
local capacity=30;local used=2;local Rules={BagUsed=function()return used end};local Progression={Capacity=function()return capacity end}
local equipped=true;local Drinks={Equipped=function()return equipped end,Deliver=function()end}
local saves=0;local Profiles={Save=function()saves+=1 end}
local safe=true;local captures=0;local Positions={Resolve=function()return safe and {X=0,Y=4,Z=110} or nil end,Forget=function()end,Capture=function()captures+=1 end}
local Pickups={};local Crystal={};local near=true;local Mining={Near=function()return near end}
local function require()return Mining end
local streams=0;function player:RequestStreamAroundAsync()streams+=1 end
local function run(Service)
 assert(Service.Use(player):find('opening'));assert(root.Anchored and player:GetAttribute('TeleportCrystals')==2,'Start holds player but does not consume early')
 assert(Service.Use(player):find('already'),'Duplicate request does not schedule another teleport')
 flush();flush()
 assert(player:GetAttribute('TeleportCrystals')==2 and player:GetAttribute('TeleportOrbTwoCharges')==1,'First trip spends one charge')
 Service.Use(player);flush();flush()
 assert(player:GetAttribute('TeleportCrystals')==2 and player:GetAttribute('TeleportOrbOneCharge')==1,'Second trip leaves one charge')
 Service.Use(player);flush();flush()
 assert(not root.Anchored and player:GetAttribute('TeleportCrystals')==1 and root.Position.Z==110 and streams==3 and captures==3,'One crystal moves once to fixed spawn and saves position')
 equipped=false;assert(Service.Use(player):find('Equip') and not root.Anchored);equipped=true
 Service.Use(player);h.Health=0;flush();assert(player:GetAttribute('TeleportCrystals')==1 and not root.Anchored,'Death cancels without consuming or leaving anchor')
 h.Health=100;Service.Use(player);player:SetAttribute('Teleporting',false);flush();assert(player:GetAttribute('TeleportCrystals')==1 and not root.Anchored,'Reset cancels pending teleport')
 safe=false;assert(Service.Use(player):find('blocked') and player:GetAttribute('TeleportCrystals')==1);safe=true
 Service.Use(player);safe=false;flush();assert(player:GetAttribute('TeleportCrystals')==1 and not root.Anchored,'New destination obstruction cancels safely');safe=true
 local pile={Parent=true,Attributes={TeleportCrystalPickup=true}}
 function pile:GetAttribute(k)return self.Attributes[k]end;function pile:SetAttribute(k,v)self.Attributes[k]=v end;function pile:Destroy()self.Parent=nil end
 capacity=used;assert(not Service.Collect(player,pile) and pile.Parent,'Full bag leaves pickup untouched')
 capacity=30;near=false;assert(not Service.Collect(player,pile));near=true
 assert(Service.Collect(player,pile) and player:GetAttribute('TeleportCrystals')==2);assert(not Service.Collect(player,pile),'Shared pickup claimed once')
 local spawned=0;Service.Spawn=function()spawned+=1 end;Service.Start()
 heartbeat:Fire(1799);assert(spawned==0);heartbeat:Fire(1);assert(spawned==1,'Crystal cadence is30 minutes')
 heartbeat:Fire(1200);present=false;heartbeat:Fire(1);present=true;heartbeat:Fire(1799);assert(spawned==1);heartbeat:Fire(1);assert(spawned==2,'Empty server resets cadence')
 print('PASS crystal equip/alive/duplicate guards, delayed consumption, fixed destination, streaming, cancel/death/reset, shared capacity-safe pickup and30-minute cadence')
end
