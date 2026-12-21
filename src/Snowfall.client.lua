-- Nearby world-space particles drift past the camera without collecting on the ground.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local Season=require(mining:WaitForChild("SnowSeason"))
local player=Players.LocalPlayer

local canopy=Instance.new("Part")
canopy.Name="Local snowfall"
canopy.Size=Vector3.new(66,22,66)
canopy.Anchored=true
canopy.CanCollide=false
canopy.CanTouch=false
canopy.CanQuery=false
canopy.CastShadow=false
canopy.Transparency=1

local flakes=Instance.new("ParticleEmitter")
flakes.Name="Drifting flakes"
flakes.Enabled=false
flakes.Texture="rbxasset://textures/particles/smoke_main.dds"
flakes.Color=ColorSequence.new(Color3.fromRGB(248,252,255))
flakes.EmissionDirection=Enum.NormalId.Bottom
flakes.SpreadAngle=Vector2.new(17,17)
flakes.Lifetime=NumberRange.new(3.8,6)
flakes.Rate=92
flakes.Speed=NumberRange.new(2.8,4.4)
flakes.Acceleration=Vector3.new(.48,-.45,.16)
flakes.Drag=.14
flakes.Rotation=NumberRange.new(-180,180)
flakes.RotSpeed=NumberRange.new(-18,18)
flakes.Size=NumberSequence.new({
 NumberSequenceKeypoint.new(0,.24,.08),
 NumberSequenceKeypoint.new(1,.24,.08),
})
flakes.Transparency=NumberSequence.new({
 NumberSequenceKeypoint.new(0,1),
 NumberSequenceKeypoint.new(.12,.16,.1),
 NumberSequenceKeypoint.new(.76,.25,.12),
 NumberSequenceKeypoint.new(1,1),
})
flakes.LightInfluence=.12
flakes.LockedToPart=false
flakes.Parent=canopy

local roofParams=RaycastParams.new()
roofParams.RespectCanCollide=true
local lastEye
local covered=true
local nextRoofCheck=0

local function clear()
 flakes.Enabled=false
 flakes:Clear()
end

RunService.Heartbeat:Connect(function()
 local camera=workspace.CurrentCamera
 local character=player.Character
 if mining:GetAttribute(Season.Attribute)~=true or not camera or not character or not character:FindFirstChild("HumanoidRootPart") then
  if canopy.Parent then
   clear()
   canopy.Parent=nil
  end
  lastEye=nil
  return
 end

 local eye=camera.CFrame.Position
 local jumped=not lastEye or (eye-lastEye).Magnitude>30
 local now=os.clock()
 if jumped or now>=nextRoofCheck then
  nextRoofCheck=now+.2
  roofParams.FilterDescendantsInstances={character}
  local underRoof=workspace:Raycast(eye,Vector3.new(0,60,0),roofParams)~=nil
  if jumped or (underRoof and not covered) then clear() end
  covered=underRoof
 end
 lastEye=eye

 canopy.CFrame=CFrame.new(eye+Vector3.new(-2,12,0))
 if not canopy.Parent then canopy.Parent=workspace end
 flakes.Enabled=not covered
end)
