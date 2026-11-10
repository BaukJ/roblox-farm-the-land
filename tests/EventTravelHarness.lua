local attrs={ProfileReady=true};local forest=false;local studio=false;local saveOK=true;local teleportOK=true;local sightBlocked=false;local saved,teleported,messages=0,0,0;local source=200
local function signal()return {Connect=function(self,f)self.Callback=f end}end
local Vector={};Vector.__index=function(t,k)if k=='Magnitude' then return math.sqrt(t.X*t.X+t.Y*t.Y+t.Z*t.Z) end;return Vector[k] end
Vector.__add=function(a,b)return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},Vector)end;Vector.__sub=function(a,b)return setmetatable({X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z},Vector)end
Vector.__mul=function(a,b)return a end
local Vector3={new=function(x,y,z)return setmetatable({X=x,Y=y,Z=z},Vector)end};Vector3.zero=Vector3.new(0,0,0)
local root={Position=Vector3.new(0,3,-5),Parent=true,Anchored=false};local human={Health=100,FloorMaterial='Ground',Sit=false}
local character={FindFirstChild=function()return root end,FindFirstChildOfClass=function()return human end,PivotTo=function(self,frame)self.Arrival=frame end}
local player={Parent=true,Character=character,GetAttribute=function(_,k)return attrs[k] end,SetAttribute=function(_,k,v)attrs[k]=v end,GetJoinData=function()return {SourcePlaceId=source} end}
local gateFrame={Position=Vector3.zero,PointToObjectSpace=function(_,p)return p end}
local arrival={Position=Vector3.new(0,3,-19),LookVector=Vector3.new(0,0,1)}
local gate={GetAttribute=function(_,k)return k=='GateFrame' and gateFrame or arrival end}
local map={FindFirstChild=function(_,name)if name=='Halloween forest' then return nil end;return gate end,GetAttribute=function()return forest end}
local workspace={FindFirstChild=function()return map end,Raycast=function()return sightBlocked and {} or nil end}
local Enum={RaycastFilterType={Include=1},Material={Air='Air'}};local RaycastParams={new=function()return {}end}
local Config={Enabled=true,VillagePlaceId=100,ForestPlaceId=200,TriggerDistance=7,ArrivalGrace=6,MaxPlayerLevel=200}
local Profiles={Save=function()saved+=1;return saveOK end};local Positions={Resolve=function()return arrival.Position,0 end,Capture=function()end};local Controller={Stop=function()end}
local teleport={TeleportInitFailed=signal()};teleport.TeleportAsync=function(_,id,list,options)teleported+=1;teleport.Destination=id;assert(list[1]==player and options.Data.SeasonalGate);if not teleportOK then error('Unavailable') end end
local players={PlayerRemoving=signal(),GetPlayers=function()return {player} end};local run={Heartbeat=signal(),IsStudio=function()return studio end}
local game={ReplicatedStorage={Mining={Feedback={FireClient=function()messages+=1 end}}},GetService=function(_,k)return k=='Players' and players or k=='RunService' and run or teleport end}
local Instance={new=function()return {SetTeleportData=function(self,d)self.Data=d end}end};local task={spawn=function(f)f()end}
local CFrame={new=function(p)return p end,Angles=function()return Vector3.zero end}

local Drinks={Equipped=function()return true end}
local OrbRules={SpendOrb=function(p)
 local total=p:GetAttribute('TeleportCrystals') or 0;if total<1 then return false end
 local one=p:GetAttribute('TeleportOrbOneCharge') or 0;local two=p:GetAttribute('TeleportOrbTwoCharges') or 0
 if one>0 then p:SetAttribute('TeleportOrbOneCharge',one-1);p:SetAttribute('TeleportCrystals',total-1)
 elseif two>0 then p:SetAttribute('TeleportOrbTwoCharges',two-1);p:SetAttribute('TeleportOrbOneCharge',one+1)
 else p:SetAttribute('TeleportOrbTwoCharges',two+1) end;return true
end}
