-- Client command bar in Play: restores position and the original local sprint attribute.
task.spawn(function()
 local p=game.Players.LocalPlayer; local c=p.Character; local h=c.Humanoid; local root=c.HumanoidRootPart
 local start=root.CFrame; local sprinting=p:GetAttribute("Sprinting")
 local controls=require(p.PlayerScripts.PlayerModule):GetControls(); controls:Disable()
 local connection
 local function walkingTrack()
  for _,track in ipairs(h.Animator:GetPlayingAnimationTracks()) do if track.Name=="ValleyWalking" then return track end end
 end
 local ok,err=xpcall(function()
  root.CFrame=CFrame.new(15,4,100)
  connection=game:GetService("RunService").RenderStepped:Connect(function() h:Move(Vector3.new(0,0,-1),false) end)
  p:SetAttribute("Sprinting",false); task.wait(.7)
  local track=walkingTrack(); assert(track and track.Priority==Enum.AnimationPriority.Movement and track.Speed<1,'Gentle walking track not active')
  assert(h.WalkSpeed==16,'Walking speed changed')
  connection:Disconnect(); connection=nil; h:Move(Vector3.zero); task.wait(.4)
  assert(not walkingTrack(),'Walking persists while idle')
  print('PASS walking-only animation, slower cadence, unchanged movement speed and idle transition')
 end,debug.traceback)
 if connection then connection:Disconnect() end
 h:Move(Vector3.zero); root.CFrame=start; root.AssemblyLinearVelocity=Vector3.zero; p:SetAttribute("Sprinting",sprinting); controls:Enable()
 if not ok then warn(err) end
end)
