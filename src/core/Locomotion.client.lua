-- Gentle walking and running cycles, with cadence proportional to actual travel speed.
-- This changes animation only; the server still controls movement and energy.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local Config=require(game.ReplicatedStorage.Mining.Config)
local current
local function attach(character)
 local humanoid=character:WaitForChild("Humanoid",10)
 local animate=character:WaitForChild("Animate",10)
 if not humanoid or not animate then return end
 local animator=humanoid:WaitForChild("Animator",10)
 local walk=animate:WaitForChild("walk",10)
 local source=walk and walk:FindFirstChildWhichIsA("Animation")
 if not animator or not source or character~=player.Character then return end
 local animation=Instance.new("Animation")
 animation.Name="ValleyWalking"; animation.AnimationId=source.AnimationId
 local track=animator:LoadAnimation(animation)
 animation:Destroy()
 track.Looped=true; track.Priority=Enum.AnimationPriority.Movement
  local run=animate:WaitForChild("run",10)
 local runSource=run and run:FindFirstChildWhichIsA("Animation")
 local runAnimation=Instance.new("Animation")
 runAnimation.Name="ValleyRunning"; runAnimation.AnimationId=runSource and runSource.AnimationId or source.AnimationId
 local runTrack=animator:LoadAnimation(runAnimation); runAnimation:Destroy()
 runTrack.Looped=true; runTrack.Priority=Enum.AnimationPriority.Movement
 if current then current.Track:Stop(0); current.Track:Destroy(); current.RunTrack:Stop(0); current.RunTrack:Destroy() end
 current={Character=character,Humanoid=humanoid,Track=track,RunTrack=runTrack}
end
player.CharacterAdded:Connect(function(character) task.spawn(attach,character) end)
player.CharacterRemoving:Connect(function(character)
 if current and current.Character==character then
  current.Track:Stop(0); current.Track:Destroy(); current.RunTrack:Stop(0); current.RunTrack:Destroy(); current=nil
 end
end)
if player.Character then task.spawn(attach,player.Character) end
RunService.PreAnimation:Connect(function()
 local state=current; if not state then return end
 local h=state.Humanoid
 local root=state.Character:FindFirstChild("HumanoidRootPart")
 local velocity=root and root.AssemblyLinearVelocity or Vector3.zero
 local speed=Vector3.new(velocity.X,0,velocity.Z).Magnitude
 local pose=h:GetState()
 local moving=h.Health>0 and not h.Sit
  and (pose==Enum.HumanoidStateType.Running or pose==Enum.HumanoidStateType.RunningNoPhysics)
  and h.MoveDirection.Magnitude>.05 and speed>.5
 local running=player:GetAttribute("Sprinting")==true
 local active=running and state.RunTrack or state.Track
 local inactive=running and state.Track or state.RunTrack
 if inactive.IsPlaying then inactive:Stop(.18) end
 if moving then
  -- Slow the run cycle as well, instead of scaling it to a hurried sprint.
  local baseSpeed=running and Config.Energy.RunSpeed or Config.Energy.WalkSpeed
  local cadence=(running and .9 or .85)*math.clamp(speed/baseSpeed,.1,2)
  if not active.IsPlaying then active:Play(.18,1,cadence) end
  active:AdjustSpeed(cadence)
 elseif active.IsPlaying then active:Stop(.18) end
end)
-- The default Running sound is a fast loop; use the same speed-relative cadence as the legs.
RunService.PreRender:Connect(function()
 local character=player.Character;local root=character and character:FindFirstChild("HumanoidRootPart")
 local sound=root and root:FindFirstChild("Running")
 if not sound or not (sound:IsA("Sound") or sound:IsA("AudioPlayer")) then return end
 local v=root.AssemblyLinearVelocity;local speed=Vector3.new(v.X,0,v.Z).Magnitude
 local running=player:GetAttribute("Sprinting")==true
 sound.PlaybackSpeed=2*(running and .9 or .85)*math.clamp(speed/(running and Config.Energy.RunSpeed or Config.Energy.WalkSpeed),.1,2)
end)
