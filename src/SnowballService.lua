local Debris=game:GetService('Debris')
local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local Model=require(game.ReplicatedStorage.Mining.SnowballModel)
local Energy=require(script.Parent.SprintService)
local Snowballs={}
local lastThrow=setmetatable({},{__mode='k'})
local Speed,Range=100,600

local function splat(hit)
 local patch=Instance.new('Part');patch.Name='Snowball splat';patch.Shape=Enum.PartType.Ball
 patch.Size=Vector3.new(1.45,1.12,.08);patch.CFrame=CFrame.lookAt(hit.Position+hit.Normal*.045,hit.Position+hit.Normal)
 patch.Color=Color3.fromRGB(232,245,255);patch.Material=Enum.Material.Snow
 patch.Anchored=true;patch.CanCollide=false;patch.CanTouch=false;patch.CanQuery=false;patch.CastShadow=false;patch.Parent=workspace
 local spray=Instance.new('ParticleEmitter');spray.Texture='rbxasset://textures/particles/smoke_main.dds';spray.Rate=0
 spray.Lifetime=NumberRange.new(.2,.42);spray.Speed=NumberRange.new(5,13);spray.Drag=4
 spray.SpreadAngle=Vector2.new(65,65);spray.EmissionDirection=Enum.NormalId.Front
 spray.Color=ColorSequence.new(patch.Color);spray.Size=NumberSequence.new(.2,.55)
 spray.Transparency=NumberSequence.new(.1,1);spray.Parent=patch;spray:Emit(14)
 Debris:AddItem(patch,.65)
end

local function impact(hit,thrower,direction)
 splat(hit)
 local rig=hit.Instance:FindFirstAncestorOfClass('Model')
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

function Snowballs.Throw(player,direction)
 if not player:GetAttribute('ProfileReady') or player:GetAttribute('Teleporting') or typeof(direction)~='Vector3' then return end
 local magnitude=direction.Magnitude
 if magnitude~=magnitude or magnitude<.99 or magnitude>1.01 then return end
 direction=direction.Unit
 local character=player.Character
 local humanoid=character and character:FindFirstChildOfClass('Humanoid')
 local root=character and character:FindFirstChild('HumanoidRootPart')
 local head=character and character:FindFirstChild('Head')
 local tool=character and character:FindFirstChildOfClass('Tool')
 local count=player:GetAttribute('Snowballs') or 0
 if not head or not root or root.Anchored or not humanoid or humanoid.Health<=0 or not tool or not tool:GetAttribute('SnowballTool') or count<1 then return end
 local now=os.clock()
 if now-(lastThrow[player] or -math.huge)<.35 then return end
 lastThrow[player]=now
 if not Energy.CanMine(player,1) then return 'You need 1 energy to throw a snowball.' end
 Energy.SpendMining(player,1);player:SetAttribute('Snowballs',count-1)
 local position=head.Position
 local projectile=Instance.new('Model');projectile.Name='Thrown snowball'
 local core=Model.Add(projectile,CFrame.new(position),.92,true);projectile.PrimaryPart=core;projectile.Parent=workspace
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={character,projectile}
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

return Snowballs
