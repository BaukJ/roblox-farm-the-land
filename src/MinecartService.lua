local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Cart=require(game.ReplicatedStorage.Mining.MinecartRules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Profiles=require(script.Parent.ProfileStore)
local Service={}
local states={};local records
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
-- The server samples the full cart footprint; no client sends a cart position.
function Service.Resolve(point,yaw,previous)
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
  if workspace:Raycast(at+Vector3.new(0,.5,0),Vector3.new(0,3.5,0),filter) then return end
 end end
 if previous then
  local from=previous.Position+Vector3.new(0,2,0);local delta=frame.Position-previous.Position
  for _,x in {-2.5,0,2.5} do if workspace:Raycast(from+previous.RightVector*x,delta,filter) then return end end
 end
 return frame
end
local function writeFrame(player,frame)
 local look=frame.LookVector
 player:SetAttribute("MinecartX",frame.X);player:SetAttribute("MinecartY",frame.Y);player:SetAttribute("MinecartZ",frame.Z)
 player:SetAttribute("MinecartYaw",math.atan2(-look.X,-look.Z))
end
local function recordFolder()
 if not records or not records.Parent then
  records=workspace:FindFirstChild("Minecarts") or Instance.new("Folder");records.Name="Minecarts";records.Parent=workspace
 end
 return records
end
function Service.Release(player,latch)
 local s=states[player];if s then s.Released=latch~=false;s.Pushing=false;s.Record:SetAttribute("Mounted",false) end
 player:SetAttribute("PushingMinecart",false)
end
function Service.Pause(player,paused)
 player:SetAttribute("MinecartPaused",paused)
 if paused then Service.Release(player,false) end
end
function Service.Cleanup(player)
 local s=states[player]
 if s then if s.Record then s.Record:Destroy() end;if s.Jump then s.Jump:Disconnect() end end
 states[player]=nil;player:SetAttribute("PushingMinecart",false);player:SetAttribute("MinecartInRange",false)
end
function Service.Ensure(player)
 if states[player] then return states[player] end
 if not player:GetAttribute("MinecartOwned") or not player:GetAttribute("ProfileReady") then return end
 local _,g=geometry();local spawn=g and g:GetAttribute("MinecartSpawnFrame");if not spawn then return end
 local saved=Cart.Capture(player).Position;local frame
 if saved then frame=Service.Resolve(Vector3.new(saved.X,saved.Y,saved.Z),saved.Yaw) end
 if not frame then
  local look=spawn.LookVector;frame=Service.Resolve(spawn.Position,math.atan2(-look.X,-look.Z)) or spawn
 end
 local record=Instance.new("Folder");record.Name=tostring(player.UserId);record:SetAttribute("OwnerId",player.UserId);record:SetAttribute("OwnerName",player.Name);record.Parent=recordFolder()
 local s={Frame=frame,Record=record,Released=false,Pushing=false};states[player]=s;writeFrame(player,frame);return s
end
function Service.Buy(player)
 local ok,message=Cart.Buy(player,Service.NearDorin(player))
 if ok then Service.Ensure(player);task.spawn(Profiles.Save,player,false) end
 return message
end
local function lineClear(root,frame)
 local map=geometry();return map and not workspace:Raycast(root.Position,frame.Position+Vector3.new(0,2,0)-root.Position,params(map))
end
-- Explicit mounting keeps walking near a parked cart free of movement side effects.
function Service.Mount(player)
 local s=Service.Ensure(player);local h,root=alive(player)
 if not s or not h or h.Sit or h.FloorMaterial==Enum.Material.Air or player:GetAttribute("MinecartPaused") or player:GetAttribute("StudioFlying") or player:GetAttribute("Teleporting") then return end
 if (root.Position-(s.Frame.Position+Vector3.new(0,2,0))).Magnitude>8 or not lineClear(root,s.Frame) then return end
 local look=root.CFrame.LookVector;local yaw=math.atan2(-look.X,-look.Z)
 local frame=Service.Resolve(root.Position+Vector3.new(look.X,0,look.Z).Unit*5,yaw,s.Frame)
 if not frame then return end
 s.Frame=frame;s.Pushing=true;s.Released=false
 s.Offset=CFrame.new(0,frame.Y-root.Position.Y,-5)
 s.Record:SetAttribute("MountOffset",s.Offset);s.Record:SetAttribute("Mounted",true)
 player:SetAttribute("PushingMinecart",true);writeFrame(player,frame)
end
function Service.Step(player,dt)
 if not player.Parent or not player:GetAttribute("ProfileReady") or not player:GetAttribute("MinecartOwned") then Service.Cleanup(player);return end
 local s=Service.Ensure(player);if not s then return end
 local h,root=alive(player)
 player:SetAttribute("MinecartInRange",false)
 if h~=s.Humanoid then
  if s.Jump then s.Jump:Disconnect() end;s.Humanoid=h
  if h then s.Jump=h.StateChanged:Connect(function(_,state)if state==Enum.HumanoidStateType.Jumping or state==Enum.HumanoidStateType.Dead then Service.Release(player) end end) end
 end
 if not h or h.Sit or player:GetAttribute("StudioFlying") or player:GetAttribute("Teleporting") or player:GetAttribute("MinecartPaused") then Service.Release(player,false)
 else
  local distance=(root.Position-(s.Frame.Position+Vector3.new(0,2,0))).Magnitude
  local grounded=h.FloorMaterial~=Enum.Material.Air and not h.Jump and h:GetState()~=Enum.HumanoidStateType.Freefall
  if s.Pushing and (distance>13 or not grounded) then Service.Release(player) end
  if s.Pushing then
   local look=root.CFrame.LookVector;local yaw=math.atan2(-look.X,-look.Z)
   local target=root.Position+Vector3.new(look.X,0,look.Z).Unit*5
   local movement=(target-s.Frame.Position);movement=Vector3.new(movement.X,0,movement.Z)
   -- Reject teleports/large turns; leave the cart at its last valid position.
   if movement.Magnitude>math.max(10,Progression.RunSpeed(player)*dt*2+2) then Service.Release(player)
   else
    local nextFrame=Service.Resolve(target,yaw,s.Frame)
    if nextFrame then s.Frame=nextFrame;writeFrame(player,s.Frame) else Service.Release(player) end
   end
  end
 end
 -- Loading is independent of menus, mount state and transient FloorMaterial.
 -- Full 3D reach and an unobstructed ray still prevent loading through floors/walls.
 local inRange=h and (root.Position-(s.Frame.Position+Vector3.new(0,2,0))).Magnitude<=8 and lineClear(root,s.Frame)
 player:SetAttribute("MinecartInRange",inRange==true)
 if inRange then Cart.LoadBag(player) end
 local map=geometry();local zone=map and map:FindFirstChild("WarehouseDelivery")
 if zone and player:GetAttribute("OreDropOffOwned")==true then
  local at=zone.CFrame:PointToObjectSpace(s.Frame.Position+Vector3.new(0,2,0));local half=zone.Size/2
  if math.abs(at.X)<=half.X+2 and math.abs(at.Y)<=half.Y+2 and math.abs(at.Z)<=half.Z+2 then
   Cart.Deposit(player,Progression.WarehouseCapacity(player))
  end
 end
 local cargo=player:FindFirstChild("MinecartOres");local count=Cart.Count(cargo);local ore="Bauxite";local largest=0
 if cargo then for key,value in cargo:GetAttributes() do if value>largest then largest=value;ore=key end end end
 s.Record:SetAttribute("Frame",s.Frame);s.Record:SetAttribute("Count",count);s.Record:SetAttribute("Ore",ore);player:SetAttribute("MinecartCount",count)
end
function Service.Start()
 recordFolder();local elapsed=0
 Run.Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.1 then return end;local step=math.min(elapsed,.5);elapsed=0
  for _,p in Players:GetPlayers() do Service.Step(p,step) end
 end)
end
return Service
