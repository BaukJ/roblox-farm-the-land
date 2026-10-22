-- Keep normal travel visibly walking instead of the default walk/run blend.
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
 if current then current.Track:Stop(0); current.Track:Destroy() end
 current={Character=character,Humanoid=humanoid,Track=track}
end
player.CharacterAdded:Connect(function(character) task.spawn(attach,character) end)
player.CharacterRemoving:Connect(function(character)
 if current and current.Character==character then
  current.Track:Stop(0); current.Track:Destroy(); current=nil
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
 local walking=h.Health>0 and not h.Sit and not player:GetAttribute("Sprinting")
  and (pose==Enum.HumanoidStateType.Running or pose==Enum.HumanoidStateType.RunningNoPhysics)
  and h.MoveDirection.Magnitude>.05 and speed>.5
 if walking then
  -- Movement priority replaces the default Core-priority run blend.
  local cadence=.85*math.clamp(speed/Config.Energy.WalkSpeed,.25,1.1)
  if not state.Track.IsPlaying then state.Track:Play(.18,1,cadence) end
  state.Track:AdjustSpeed(cadence)
 elseif state.Track.IsPlaying then state.Track:Stop(.18) end
end)
