-- Two cosmetic residents, confined to the first quarry. Never touch the economy.
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local Rules=require(mining.ResidentRules)
local Art=require(mining.ResidentModel)
local Audio=require(mining.Audio)
local player=Players.LocalPlayer
local folder=Instance.new("Folder");folder.Name="LocalQuarryResidents";folder.Parent=workspace
local active={};local elapsed=0;local lastMap
local function clear()
 for _,s in active do s.Rig.Model:Destroy() end
 table.clear(active)
end
local function mapRoom()
 local map=workspace:FindFirstChild("MiningValley");local rooms=map and map:FindFirstChild("ExplorationRooms")
 return map,rooms and rooms:FindFirstChild("Willow Clay Quarry")
end
local function ground(map,point)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
 local hit=workspace:Raycast(point+Vector3.new(0,3,0),Vector3.new(0,-7,0),params)
 if hit and hit.Normal.Y>.75 and math.abs(hit.Position.Y-point.Y)<1.5 then return hit.Position,params end
end
local function nearbyPlayer(position)
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 return root and (root.Position-position).Magnitude<13 and root.Position or nil
end
local connection
connection=Run.RenderStepped:Connect(function(dt)
 elapsed+=dt;if elapsed<1/30 then return end;elapsed=0
 local map,room=mapRoom();local center=room and room:GetAttribute("Center")
 local camera=workspace.CurrentCamera
 if not center or not camera or (camera.CFrame.Position-center).Magnitude>185 then
  if #active>0 then clear() end;lastMap=nil;return
 end
 if map~=lastMap then clear();lastMap=map end
 if #active==0 then
  for _,definition in Rules.Residents do
   local rig=Art.Create(definition,folder)
   local dustPoint=Instance.new("Part");dustPoint.Name="CosmeticOreDust";dustPoint.Size=Vector3.one*.1;dustPoint.Transparency=1;dustPoint.Anchored=true;dustPoint.CanCollide=false;dustPoint.CanTouch=false;dustPoint.CanQuery=false;dustPoint.Parent=rig.Model
   local dust=Instance.new("ParticleEmitter");dust.Name="OreDust";dust.Texture="rbxasset://textures/particles/smoke_main.dds";dust.Rate=0;dust.Lifetime=NumberRange.new(.25,.45);dust.Speed=NumberRange.new(.5,1.1);dust.SpreadAngle=Vector2.new(40,40);dust.Acceleration=Vector3.new(0,-2,0)
   dust.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.17),NumberSequenceKeypoint.new(1,0)});dust.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.4),NumberSequenceKeypoint.new(1,1)});dust.Color=ColorSequence.new(definition.Pickaxe=="Wooden" and Color3.fromRGB(178,130,85) or Color3.fromRGB(193,131,76));dust.Parent=dustPoint
   table.insert(active,{Definition=definition,Rig=rig,DustPoint=dustPoint,Dust=dust,WaveAfter=0})
  end
 end
 local now=workspace:GetServerTimeNow()
 for _,s in active do
  local sample=Rules.Sample(s.Definition,now)
  local target=center+Vector3.new(sample.X,0,sample.Z)
  local at,params=ground(map,target)
  local valid=at and Rules.InRoom(sample.X,sample.Z)
  -- Streaming/geometry changes hide a resident instead of walking through a wall.
  if valid then
   local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Include;overlap.FilterDescendantsInstances={map};overlap.RespectCanCollide=true
   valid=#workspace:GetPartBoundsInBox(CFrame.new(at+Vector3.new(0,3.3,0)),Vector3.new(2.4,5.8,2),overlap)==0
   if valid and s.Position and (s.Position-at).Magnitude<5 then
    local delta=at-s.Position
    if delta.Magnitude>.01 and workspace:Blockcast(CFrame.new(s.Position+Vector3.new(0,3.3,0)),Vector3.new(2.4,5.8,2),delta,params) then valid=false end
   end
  end
  if valid then
   if s.Rig.Model.Parent~=folder then s.Rig.Model.Parent=folder end
   local facing=Vector3.new(center.X+sample.LookX,at.Y,center.Z+sample.LookZ)
   local desired=CFrame.lookAt(at,facing)
   -- Keep turns gradual, but never interpolate position across a missing floor.
   local rotation=s.Rotation and s.Rotation:Lerp(desired.Rotation,.15) or desired.Rotation
   s.Rotation=rotation;s.Position=at
   local action=sample.Action;local actionTime=sample.Time
   local visitor=nearbyPlayer(at)
   if visitor and sample.Speed==0 and action~="Mine" and now>s.WaveAfter then s.WaveUntil=now+2.2;s.WaveAfter=now+45 end
   if s.WaveUntil and now<s.WaveUntil and sample.Speed==0 then
    action="Wave";actionTime=now-(s.WaveUntil-2.2)
    if visitor then rotation=rotation:Lerp(CFrame.lookAt(at,Vector3.new(visitor.X,at.Y,visitor.Z)).Rotation,.15);s.Rotation=rotation end
   end
   Art.Pose(s.Rig,CFrame.new(at)*rotation,Rules.Pose(action,actionTime,sample.Speed,s.Definition.Phase))
   if action=="Mine" then
    local strike=math.floor((sample.Time-1.15)/2.7)
    if strike>=0 and strike~=s.LastStrike and s.LastAction=="Mine" then
     local wall=Vector3.new(center.X+sample.LookX,at.Y+3.4,center.Z+sample.LookZ)
     s.DustPoint.CFrame=CFrame.new(wall+(at-Vector3.new(wall.X,at.Y,wall.Z)).Unit*2.05)
     s.Dust:Emit(3)
     local sound=Audio.Play("MiningHit",s.Rig.Head);sound.Volume=.065;sound.RollOffMaxDistance=18;sound.RollOffMinDistance=3
    end
    s.LastStrike=strike
   else s.LastStrike=nil end
   s.LastAction=action
   s.Rig.Model:SetAttribute("Action",action)
  else s.Rig.Model.Parent=nil;s.Position=nil;s.Rotation=nil end
 end
end)
script.Destroying:Connect(function() connection:Disconnect();clear();folder:Destroy() end)
