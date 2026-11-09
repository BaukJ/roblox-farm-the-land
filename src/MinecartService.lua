local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Physics=game:GetService("PhysicsService")
local Cart=require(game.ReplicatedStorage.Mining.MinecartRules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Profiles=require(script.Parent.ProfileStore)
local Service={}
local states={};local records;local collisionProbe
local bodyHeight=2.3
local bodySize=Vector3.new(6.9,3.4,7.6)
local validationSize=Vector3.new(5.7,1.8,6.4)
local sweepSize=Vector3.new(3.6,1.5,4)
local cartGroup="Minecarts"
local burstDistance=6
local burstTurn=.65
local cargoCenter=Vector3.new(0,2,0)
local function geometry()
 local map=workspace:FindFirstChild("MiningValley");local rooms=map and map:FindFirstChild("ExplorationRooms")
 local room=rooms and rooms:FindFirstChild("Copper Cart Hollow");return map,room and room:FindFirstChild("Hollow expansion")
end
local function alive(player)
 local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local root=c and c:FindFirstChild("HumanoidRootPart")
 return h and h.Health>0 and root and h,root
end
function Service.NearDorin(player)
 local _,g=geometry();local dorin=g and g:FindFirstChild("Dorin");local head=dorin and dorin:FindFirstChild("Head")
 local h,root=alive(player)
 return h~=nil and h~=false and head~=nil and (root.Position-head.Position).Magnitude<=11
end
local function params(map)
 local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Include;p.FilterDescendantsInstances={map};p.RespectCanCollide=true;return p
end
local function overlaps(frame,size,map)
 if not collisionProbe then
  collisionProbe=Instance.new("Part")
  collisionProbe.Name="Minecart clearance probe";collisionProbe.Anchored=true
  collisionProbe.Transparency=1;collisionProbe.CanCollide=false;collisionProbe.CanTouch=false;collisionProbe.CanQuery=false
  collisionProbe.Parent=workspace
 end
 local filter=OverlapParams.new()
 filter.FilterType=Enum.RaycastFilterType.Include;filter.FilterDescendantsInstances={map}
 filter.RespectCanCollide=true;filter.MaxParts=1
 collisionProbe.Size=size;collisionProbe.CFrame=frame
 return #workspace:GetPartsInPart(collisionProbe,filter)>0
end
local function yawOf(frame)
 local look=frame.LookVector
 return math.atan2(-look.X,-look.Z)
end
local function horizontal(vector)
 return Vector3.new(vector.X,0,vector.Z)
end
-- Placement checks apply to restored carts and Dorin's spawn.
function Service.Resolve(point,yaw)
 local map=geometry();if not map then return end
 if not Cart.Position({X=point.X,Y=point.Y,Z=point.Z,Yaw=yaw}) then return end
 local filter=params(map)
 local hit=workspace:Raycast(point+Vector3.new(0,8,0),Vector3.new(0,-20,0),filter)
 if not hit or hit.Normal.Y<.6 then return end
 local frame=CFrame.new(point.X,hit.Position.Y,point.Z)*CFrame.Angles(0,yaw,0)
 for _,x in {-2.6,0,2.6} do for _,z in {-3,3} do
  local at=frame:PointToWorldSpace(Vector3.new(x,0,z))
  local floor=workspace:Raycast(at+Vector3.new(0,4,0),Vector3.new(0,-9,0),filter)
  if not floor or floor.Normal.Y<.6 or math.abs(floor.Position.Y-hit.Position.Y)>2.5 then return end
 end end
 local pitch=math.asin(math.clamp(-hit.Normal:Dot(frame.LookVector),-.53,.53))
 frame*=CFrame.Angles(pitch,0,0)
 if overlaps(frame*CFrame.new(0,bodyHeight+.08,0),bodySize-Vector3.new(.08,.16,.08),map) then return end
 return frame
end
local function writePosition(player,frame)
 player:SetAttribute("MinecartX",frame.X);player:SetAttribute("MinecartY",frame.Y);player:SetAttribute("MinecartZ",frame.Z)
 player:SetAttribute("MinecartYaw",yawOf(frame))
end
local function recordFolder()
 if not records or not records.Parent then
  records=workspace:FindFirstChild("Minecarts") or Instance.new("Folder");records.Name="Minecarts";records.Parent=workspace
  if not Physics:IsCollisionGroupRegistered(cartGroup) then Physics:RegisterCollisionGroup(cartGroup) end
  Physics:CollisionGroupSetCollidable(cartGroup,cartGroup,false)
 end
 return records
end
local function collisionPart(name,size,frame,parent)
 local part=Instance.new("Part")
 part.Name=name;part.Size=size;part.CFrame=frame;part.Transparency=1
 part.Anchored=true;part.CanTouch=false;part.CollisionGroup=cartGroup
 part.CustomPhysicalProperties=PhysicalProperties.new(.6,.05,0,80,100)
 part.Parent=parent
 return part
end
local function createBody(record,frame)
 local body=collisionPart("Body",bodySize,frame*CFrame.new(0,bodyHeight,0),record)
 body.RootPriority=127
 body.PivotOffset=CFrame.new(0,-bodyHeight,0)
 local contactParts={body}
 -- Rounded axle contacts let the chassis ride over joins without catching its bottom corners.
 for _,z in {-2.25,2.25} do
  local runner=collisionPart("AxleContact",Vector3.new(6.65,1.8,1.8),
   frame*CFrame.new(0,.9,z),record)
  runner.Shape=Enum.PartType.Cylinder
  runner.Massless=true
  local weld=Instance.new("WeldConstraint")
  weld.Part0=body;weld.Part1=runner;weld.Parent=runner
  runner.Anchored=false
  table.insert(contactParts,runner)
 end
 return body,contactParts
end
local function crossedPassage(player,map,from,to)
 local barriers=map:FindFirstChild("Shortcuts")
 local opened=player:FindFirstChild("Shortcuts")
 if not barriers then return false end
 for _,gate in barriers:GetChildren() do
  if not gate:IsA("BasePart") or (opened and opened:GetAttribute(gate.Name)==true) then continue end
  local a=gate.CFrame:PointToObjectSpace(from)
  local b=gate.CFrame:PointToObjectSpace(to)
  if a.Z*b.Z<=0 and a.Z~=b.Z then
   local crossing=a:Lerp(b,a.Z/(a.Z-b.Z))
   local main=gate:GetAttribute("Kind")=="MainRoad"
   local height=main and (gate:GetAttribute("CollisionHeight") or 128) or gate.Size.Y
   local base=main and -26 or -height/2
   if math.abs(crossing.X)<16 and crossing.Y>=base and crossing.Y<=base+height then return true end
  end
 end
 return false
end
local function validate(player,s)
 local body=s.Body
 local frame=body.CFrame
 local groundFrame=body:GetPivot()
 local position=groundFrame.Position
 local yaw=yawOf(frame)
 local velocity=body.AssemblyLinearVelocity
 local angularSpeed=body.AssemblyAngularVelocity.Magnitude
 local map=geometry()
 local now=os.clock()
 local dt=math.clamp(now-s.SampleTime,0,.5)
 local speed=math.max(Progression.WalkSpeed(player),Progression.RunSpeed(player))
 local delta=frame.Position-s.Sample.Position
 local distance=horizontal(delta).Magnitude
 local allowance=s.TravelBudget+(speed+1.5)*dt
 local yawDelta=yaw-yawOf(s.Sample)
 local turn=math.abs(math.atan2(math.sin(yawDelta),math.cos(yawDelta)))
 local turnAllowance=s.TurnBudget+2.5*dt
 if not map or not Cart.Position({X=position.X,Y=position.Y,Z=position.Z,Yaw=yaw})
  or not (frame.UpVector.Y>.65 and horizontal(velocity).Magnitude<=speed+10 and math.abs(velocity.Y)<100 and angularSpeed<8)
  or distance>allowance or turn>turnAllowance or math.abs(delta.Y)>3+distance*.8
  or crossedPassage(player,map,s.Sample.Position,frame.Position) then return false end

 local filter=params(map)
 -- Check the inner chassis. Leave room for surface contact, small solver overlaps and ramps.
 local sweep=CFrame.new(s.Sample.Position)*s.Sample:Lerp(frame,.5).Rotation
 local obstacle=delta.Magnitude>.03 and workspace:Blockcast(sweep,sweepSize,delta,filter)
 if overlaps(frame,validationSize,map) or (obstacle and obstacle.Normal.Y<.55) then return false end
 local floor=workspace:Raycast(frame.Position,Vector3.new(0,-6,0),filter)
 local supported=floor and floor.Normal.Y>.6 and math.abs(position.Y-floor.Position.Y)<1.6
 if supported then
  s.Safe=frame
  s.Frame=groundFrame
  s.LastSupport=now
  if now>=s.NextPositionWrite then
   writePosition(player,s.Frame)
   s.NextPositionWrite=now+.25
  end
 elseif now-s.LastSupport>1.25 and (position.Y>s.Frame.Y+3 or (position-s.Frame.Position).Magnitude>8) then
  -- Give crests and obstructions time to settle while rejecting sustained unsupported travel.
  return false
 end
 s.Sample=frame;s.SampleTime=now;s.TravelBudget=math.min(burstDistance,allowance-distance)
 s.TurnBudget=math.min(burstTurn,turnAllowance-turn)
 return true,supported
end
function Service.Release(player,rejected)
 local s=states[player]
 if not s or not s.Pushing then return end
 local body=s.Body
 if body:IsDescendantOf(workspace) then
  local accepted,supported
  if not rejected and s.Root.Parent and (s.Root.Position-body.Position).Magnitude<=22 then
   accepted,supported=validate(player,s)
  end
  if not body.Anchored then body:SetNetworkOwner(nil) end
  body.Anchored=true
  body.AssemblyLinearVelocity=Vector3.zero;body.AssemblyAngularVelocity=Vector3.zero
  if not accepted or not supported then body.CFrame=s.Safe end
 end
 writePosition(player,s.Frame)
 s.Pushing=false
 s.Added:Disconnect();s.Mount:Destroy();s.RootAttachment:Destroy();s.Center:Destroy()
 if s.Humanoid.Parent then
  s.Humanoid.AutoRotate=s.AutoRotate
  s.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping,s.CanJump)
 end
 s.Humanoid=nil;s.Root=nil
 s.Record:SetAttribute("Mounted",false)
 player:SetAttribute("PushingMinecart",false)
end
function Service.Pause(player,paused)
 player:SetAttribute("MinecartPaused",paused)
 if paused then Service.Release(player) end
end
function Service.Cleanup(player)
 local s=states[player]
 if s then Service.Release(player);s.Record:Destroy() end
 states[player]=nil;player:SetAttribute("PushingMinecart",false);player:SetAttribute("MinecartInRange",false)
end
function Service.Ensure(player)
 if states[player] then return states[player] end
 if not player:GetAttribute("MinecartOwned") or not player:GetAttribute("ProfileReady") then return end
 local _,g=geometry();local spawn=g and g:GetAttribute("MinecartSpawnFrame");if not spawn then return end
 local saved=Cart.Capture(player).Position;local frame
 if saved then frame=Service.Resolve(Vector3.new(saved.X,saved.Y,saved.Z),saved.Yaw) end
 if not frame then
  local look=spawn.LookVector;frame=Service.Resolve(spawn.Position,math.atan2(-look.X,-look.Z))
 end
 if not frame then return end
 local parent=recordFolder()
 local record=Instance.new("Model")
 record.Name=tostring(player.UserId);record.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 record:SetAttribute("OwnerId",player.UserId);record:SetAttribute("OwnerName",player.Name)
 local body,contactParts=createBody(record,frame)
 record.PrimaryPart=body;record.Parent=parent
 local s={Frame=frame,Record=record,Body=body,ContactParts=contactParts,Pushing=false}
 states[player]=s;writePosition(player,frame);return s
end
function Service.Buy(player)
 local ok,message=Cart.Buy(player,Service.NearDorin(player))
 if ok then Service.Ensure(player);task.spawn(Profiles.Save,player,false) end
 return message
end
local function canReach(root,frame)
 local origin=root.Position
 if (origin-frame:PointToWorldSpace(cargoCenter)).Magnitude>8 then return false end
 local map=geometry();if not map then return false end
 local filter=params(map)
 local at=frame:PointToObjectSpace(origin)
 local edge=Vector3.new(math.clamp(at.X,-2.4,2.4),cargoCenter.Y,math.clamp(at.Z,-3,3))
 for _,target in {edge,cargoCenter} do
  local delta=frame:PointToWorldSpace(target)-origin
  if delta.Magnitude<.01 or not workspace:Raycast(origin,delta,filter) then return true end
 end
 return false
end
-- Explicit mounting keeps walking near a parked cart free of movement side effects.
function Service.Mount(player)
 local s=Service.Ensure(player);local h,root=alive(player)
 if not s or s.Pushing or not h or h.Sit or h.FloorMaterial==Enum.Material.Air or player:GetAttribute("MinecartPaused") or player:GetAttribute("StudioFlying") or player:GetAttribute("Teleporting") then return end
 if not canReach(root,s.Frame) then return end

 local body=s.Body
 body.Anchored=false
 if not body:CanSetNetworkOwnership() then body.Anchored=true;return end
 local mount=Instance.new("Folder");mount.Name="PushRig"
 local center=Instance.new("Attachment");center.Parent=body
 center.Name="PushDrive"
 local drive=Instance.new("LinearVelocity")
 drive.Name="Drive";drive.Attachment0=center;drive.RelativeTo=Enum.ActuatorRelativeTo.World
 drive.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
 drive.ForceLimitsEnabled=true
 drive.PrimaryTangentAxis=Vector3.xAxis;drive.SecondaryTangentAxis=Vector3.zAxis
 drive.MaxForce=body.AssemblyMass*100
 drive.Parent=mount
 local tilt=Instance.new("AlignOrientation")
 tilt.Name="Tilt";tilt.Attachment0=center;tilt.Mode=Enum.OrientationAlignmentMode.OneAttachment
 tilt.CFrame=body.CFrame.Rotation;tilt.Responsiveness=13;tilt.MaxAngularVelocity=1.35
 tilt.MaxTorque=body.AssemblyMass*165;tilt.Parent=mount

 local rootAttachment=Instance.new("Attachment");rootAttachment.Name="MinecartFacing";rootAttachment.Parent=root
 local facing=Instance.new("AlignOrientation")
 facing.Name="Facing";facing.Attachment0=rootAttachment;facing.Mode=Enum.OrientationAlignmentMode.OneAttachment
 facing.CFrame=CFrame.Angles(0,yawOf(body.CFrame),0)
 facing.MaxTorque=root.AssemblyMass*150;facing.Responsiveness=16;facing.MaxAngularVelocity=6
 facing.Parent=mount
 local function ignoreCharacter(part)
  if not part:IsA("BasePart") then return end
  for _,contact in s.ContactParts do
   local pair=Instance.new("NoCollisionConstraint")
   pair.Part0=contact;pair.Part1=part;pair.Parent=mount
  end
 end
 for _,part in player.Character:GetDescendants() do ignoreCharacter(part) end
 s.Added=player.Character.DescendantAdded:Connect(ignoreCharacter)
 s.AutoRotate=h.AutoRotate;s.CanJump=h:GetStateEnabled(Enum.HumanoidStateType.Jumping)
 h.AutoRotate=false;h.Jump=false;h:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
 s.Humanoid=h;s.Root=root;s.Mount=mount;s.RootAttachment=rootAttachment;s.Center=center
 s.Sample=body.CFrame;s.Safe=s.Sample
 s.SampleTime=os.clock();s.LastSupport=s.SampleTime;s.TravelBudget=burstDistance
 s.NextPositionWrite=s.SampleTime;s.TurnBudget=burstTurn
 mount.Parent=s.Record
 body:SetNetworkOwner(player)
 s.Pushing=true
 s.Record:SetAttribute("Mounted",true)
 player:SetAttribute("PushingMinecart",true)
end
function Service.Step(player)
 if not player.Parent or not player:GetAttribute("ProfileReady") or not player:GetAttribute("MinecartOwned") then Service.Cleanup(player);return end
 local s=Service.Ensure(player);if not s then return end
 if not s.Body:IsDescendantOf(workspace) then Service.Cleanup(player);return end
 local h,root=alive(player)
 local supported=true
 if s.Pushing then
  if player:GetAttribute("Teleporting") or player:GetAttribute("StudioFlying") then
   Service.Release(player,true)
  elseif h~=s.Humanoid or root~=s.Root or h.Sit or player:GetAttribute("MinecartPaused") then
   Service.Release(player)
  else
   local valid
   if (root.Position-s.Body.Position).Magnitude<=22 then valid,supported=validate(player,s) end
   if not valid then Service.Release(player,true);return end
  end
 end
 -- Loading is independent of menus, mount state and transient FloorMaterial.
 -- Full 3D reach and an unobstructed ray still prevent loading through floors/walls.
 local inRange=supported and h and canReach(root,s.Frame)
 player:SetAttribute("MinecartInRange",inRange==true)
 if inRange then Cart.LoadBag(player) end
 local map=geometry();local zone=map and map:FindFirstChild("WarehouseDelivery")
 if supported and zone and player:GetAttribute("OreDropOffOwned")==true then
  local at=zone.CFrame:PointToObjectSpace(s.Frame.Position+Vector3.new(0,2,0));local half=zone.Size/2
  if math.abs(at.X)<=half.X+2 and math.abs(at.Y)<=half.Y+2 and math.abs(at.Z)<=half.Z+2 then
   Cart.Deposit(player,Progression.WarehouseCapacity(player))
  end
 end
 local cargo=player:FindFirstChild("MinecartOres");local count=Cart.Count(cargo);local ore="Bauxite";local largest=0
 if cargo then for key,value in cargo:GetAttributes() do if value>largest then largest=value;ore=key end end end
 s.Record:SetAttribute("Count",count);s.Record:SetAttribute("Ore",ore);player:SetAttribute("MinecartCount",count)
end
function Service.Start()
 recordFolder();local elapsed=0
 Run.Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.05 then return end;elapsed=0
  for _,p in Players:GetPlayers() do Service.Step(p) end
 end)
end
return Service
