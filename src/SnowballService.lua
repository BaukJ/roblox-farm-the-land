local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local Model=require(game.ReplicatedStorage.Mining.SnowballModel)
local Energy=require(script.Parent.SprintService)
local cycle=game.ReplicatedStorage.Mining.MiningCycle
local Snowballs={}
local roaming={}
local lastThrow=setmetatable({},{__mode='k'})
local Speed,Range=42,600

local function hopElf(elf,direction)
 if not elf.PrimaryPart or elf:GetAttribute('SnowballHopping') or not elf:IsDescendantOf(workspace) then return end
 local patrol=roaming[elf]
 if patrol then
  local now=workspace:GetServerTimeNow()
  if now-(elf:GetAttribute('ElfHopAt') or -math.huge)<patrol.Walk.HopTime then return end
  elf:SetAttribute('ElfHopDirection',direction)
  elf:SetAttribute('ElfHopAt',now)
  cycle:FireAllClients('ElfStartle',patrol.Target.Position)
  return
 end
 local home=elf:GetPivot()
 local setback=direction*2.3
 local elapsed=0
 elf:SetAttribute('SnowballHopping',true)
 cycle:FireAllClients('ElfStartle',home.Position)
 local hop
 hop=RunService.Heartbeat:Connect(function(dt)
  elapsed+=dt
  if elapsed>=.95 or not elf:IsDescendantOf(workspace) then
   hop:Disconnect()
   if elf.Parent then elf:PivotTo(home);elf:SetAttribute('SnowballHopping',nil) end
   return
  end
  local air=math.min(elapsed/.48,1)
  local retreat=math.clamp((elapsed-.57)/.38,0,1)
  local travel=(1-(1-air)^2)*(1-retreat^2*(3-2*retreat))
  elf:PivotTo(home+setback*travel+Vector3.yAxis*(6*air*(1-air)))
 end)
end

local function impact(hit,thrower,direction)
 cycle:FireAllClients('SnowballSplat',hit.Position,hit.Normal)
 local rig=hit.Instance:FindFirstAncestorOfClass('Model')
 if rig and rig:GetAttribute('ChristmasElf')==true then hopElf(rig,direction);return end
 local target=rig and Players:GetPlayerFromCharacter(rig)
 local humanoid=target and rig:FindFirstChildOfClass('Humanoid')
 local root=target and rig:FindFirstChild('HumanoidRootPart')
 if not root or not humanoid or humanoid.Health<=0 or target==thrower or not target:GetAttribute('ProfileReady') or target:GetAttribute('Teleporting') then return end
 Energy.SpendMining(target,2)
 if not root.Anchored and not humanoid.Sit then
  local horizontal=Vector3.new(direction.X,0,direction.Z)
  root:ApplyImpulse((horizontal*9+Vector3.new(0,2,0))*root.AssemblyMass)
 end
end

local function thrower(player)
 if not player:GetAttribute('ProfileReady') or player:GetAttribute('Teleporting') then return end
 local character=player.Character
 local humanoid=character and character:FindFirstChildOfClass('Humanoid')
 local root=character and character:FindFirstChild('HumanoidRootPart')
 local head=character and character:FindFirstChild('Head')
 local tool=character and character:FindFirstChildOfClass('Tool')
 local count=player:GetAttribute('Snowballs') or 0
 if not head or not root or root.Anchored or not humanoid or humanoid.Health<=0 or not tool or not tool:GetAttribute('SnowballTool') or count<1 then return end
 return character,tool,root,head,count
end

local function launch(player,character,root,head)
 local look=root.CFrame.LookVector
 local direction=Vector3.new(look.X,0,look.Z)
 if direction.Magnitude<.001 then return end
 direction=direction.Unit
 local origin=Vector3.new(root.Position.X,head.Position.Y-.35,root.Position.Z)
 local right=direction:Cross(Vector3.yAxis)
 local offset=right*1.05+direction*1.2
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={character}
 local obstruction=workspace:Raycast(origin,offset,params)
 cycle:FireAllClients('SnowballRelease',obstruction and origin or origin+offset)
 if obstruction then impact(obstruction,player,direction);return end
 local position=origin+offset
 local projectile=Instance.new('Model');projectile.Name='Thrown snowball'
 local core=Model.Add(projectile,CFrame.new(position),1.05,true);projectile.PrimaryPart=core
 local upper=Instance.new('Attachment');upper.Position=Vector3.new(0,.24,0);upper.Parent=core
 local lower=Instance.new('Attachment');lower.Position=Vector3.new(0,-.24,0);lower.Parent=core
 local trail=Instance.new('Trail');trail.Attachment0=upper;trail.Attachment1=lower;trail.FaceCamera=true
 trail.Lifetime=.12;trail.Color=ColorSequence.new(Color3.fromRGB(244,252,255),Color3.fromRGB(169,205,231))
 trail.Transparency=NumberSequence.new(.24,1);trail.WidthScale=NumberSequence.new(1,.15);trail.Parent=core
 projectile.Parent=workspace;params.FilterDescendantsInstances={character,projectile}
 local remaining=Range
 local connection
 connection=RunService.Heartbeat:Connect(function(dt)
  local distance=math.min(Speed*dt,remaining)
  local hit=workspace:Raycast(position,direction*distance,params)
  if hit or distance==remaining then
   connection:Disconnect();projectile:Destroy()
   if hit then impact(hit,player,direction) end
   return
  end
  position+=direction*distance;remaining-=distance
  projectile:PivotTo(CFrame.new(position))
 end)
end

function Snowballs.Throw(player)
 local character,tool=thrower(player)
 if not character then return end
 local now=os.clock()
 if now-(lastThrow[player] or -math.huge)<Model.ThrowDuration then return end
 lastThrow[player]=now
 if not Energy.CanMine(player,1) then return 'You need 1 energy to throw a snowball.' end
 cycle:FireAllClients('SnowballThrow',character,workspace:GetServerTimeNow())
 task.delay(Model.ReleaseDelay,function()
  local current,equipped,root,head,count=thrower(player)
  if current~=character or equipped~=tool or not Energy.CanMine(player,1) then return end
  Energy.SpendMining(player,1);player:SetAttribute('Snowballs',count-1)
  launch(player,current,root,head)
 end)
end

function Snowballs.WalkElves(world)
 local Walk=require(game.ReplicatedStorage.Mining.ChristmasElfWalk)
 local frame=world:GetAttribute('SeasonFrame')
 for _,elf in world:GetChildren() do
  if elf:GetAttribute('ChristmasElf') then
   local route=Walk.Route(elf,frame)
   local target=elf:FindFirstChild('Snowball target')
   if route and target then roaming[elf]={Route=route,Target=target,Walk=Walk} end
  end
 end
 local elapsed=0
 RunService.Heartbeat:Connect(function(dt)
  if not world:IsDescendantOf(workspace) then return end
  elapsed+=dt
  if elapsed<1/20 then return end
  elapsed%=1/20
  local now=workspace:GetServerTimeNow()
  for elf,record in roaming do
   local pose=Walk.Pose(record.Route,now,elf:GetAttribute('ElfHopAt'),elf:GetAttribute('ElfHopDirection'))
   record.Target.CFrame=pose*CFrame.new(0,3.35,0)
  end
 end)
end

return Snowballs
