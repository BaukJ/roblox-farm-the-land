-- Account-authorized movement aid. The server controls permission and flight state.
local RunService=game:GetService("RunService")
local player=game.Players.LocalPlayer
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local controls=require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
local vertical=0
for _,entry in {{"FlyUp",1,.38},{"FlyDown",-1,.58}} do
 Actions:BindAction(entry[1],function(_,inputState)
  if inputState==Enum.UserInputState.Begin then vertical=entry[2] elseif inputState==Enum.UserInputState.End or inputState==Enum.UserInputState.Cancel then if vertical==entry[2] then vertical=0 end end
  return Enum.ContextActionResult.Sink
 end,true)
 Actions:SetTitle(entry[1],entry[2]==1 and "Up" or "Down")
 Actions:SetPosition(entry[1],UDim2.fromScale(.8,entry[3]))
end
local state;local revision=0;local focused=true
Input.WindowFocusReleased:Connect(function() focused=false end)
Input.WindowFocused:Connect(function() focused=true end)
local function stop()
 local s=state;state=nil;vertical=0
 for _,name in {"FlyUp","FlyDown"} do local b=Actions:GetButton(name);if b then b.Visible=false end end
 if not s then return end
 s.Added:Disconnect()
 s.Velocity:Destroy();s.Orientation:Destroy();s.Attachment:Destroy()
 for part,collidable in pairs(s.Collisions) do if part.Parent then part.CanCollide=collidable end end
 if s.Root.Parent then s.Root.AssemblyLinearVelocity=Vector3.zero;s.Root.AssemblyAngularVelocity=Vector3.zero end
 if s.Humanoid.Parent then
  s.Humanoid.PlatformStand=s.PlatformStand;s.Humanoid.AutoRotate=s.AutoRotate
  if s.Humanoid.Health>0 and not s.PlatformStand then s.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
 end
end
local function update()
 revision+=1;local ticket=revision;stop()
 if not player:GetAttribute("AdminEnabled") or player:GetAttribute("StudioFlying")~=true then return end
 local character=player.Character;if not character then return end
 task.spawn(function()
  local root=character:WaitForChild("HumanoidRootPart",5);local humanoid=character:WaitForChild("Humanoid",5)
  if ticket~=revision or character~=player.Character or not root or not humanoid or humanoid.Health<=0 or not player:GetAttribute("StudioFlying") then return end
  local collisions={}
  local function track(part) if part:IsA("BasePart") then collisions[part]=part.CanCollide;part.CanCollide=false end end
  for _,part in character:GetDescendants() do track(part) end
  local attachment=Instance.new("Attachment");attachment.Name="StudioFlyAttachment";attachment.Parent=root
  local velocity=Instance.new("LinearVelocity");velocity.Name="StudioFlyVelocity";velocity.Attachment0=attachment;velocity.MaxForce=1e9;velocity.RelativeTo=Enum.ActuatorRelativeTo.World;velocity.VectorVelocity=Vector3.zero;velocity.Parent=root
  local orientation=Instance.new("AlignOrientation");orientation.Name="StudioFlyOrientation";orientation.Attachment0=attachment;orientation.Mode=Enum.OrientationAlignmentMode.OneAttachment;orientation.MaxTorque=1e9;orientation.Responsiveness=25;orientation.Parent=root
  state={Character=character,Root=root,Humanoid=humanoid,Attachment=attachment,Velocity=velocity,Orientation=orientation,Collisions=collisions,AutoRotate=humanoid.AutoRotate,PlatformStand=humanoid.PlatformStand,Added=character.DescendantAdded:Connect(track)}
  humanoid.Sit=false;humanoid.PlatformStand=true;humanoid.AutoRotate=false
  for _,name in {"FlyUp","FlyDown"} do local b=Actions:GetButton(name);if b then b.Visible=true end end
 end)
end
player:GetAttributeChangedSignal("StudioFlying"):Connect(update)
player.CharacterAdded:Connect(update)
player.CharacterRemoving:Connect(function() revision+=1;stop() end)
local function down(key) return Input:IsKeyDown(key) and 1 or 0 end
RunService.PreSimulation:Connect(function()
 local s=state;if not s then return end
 if s.Character~=player.Character or s.Humanoid.Health<=0 then stop();return end
 for part in pairs(s.Collisions) do if part.Parent then part.CanCollide=false end end
 s.Humanoid.PlatformStand=true;s.Humanoid.AutoRotate=false
 local camera=workspace.CurrentCamera;local direction=Vector3.zero
 if camera and not Input:GetFocusedTextBox() and focused then
  local move=controls:GetMoveVector()
  direction=camera.CFrame.LookVector*(-move.Z)+camera.CFrame.RightVector*move.X
  direction+=Vector3.yAxis*(vertical+down(Enum.KeyCode.Space)-math.max(down(Enum.KeyCode.LeftControl),down(Enum.KeyCode.RightControl)))
 end
 local speed=(Input:IsKeyDown(Enum.KeyCode.LeftShift) or Input:IsKeyDown(Enum.KeyCode.RightShift)) and 220 or 100
 s.Velocity.VectorVelocity=direction.Magnitude>0 and direction.Unit*speed or Vector3.zero
 if camera then s.Orientation.CFrame=CFrame.lookAt(Vector3.zero,camera.CFrame.LookVector) end
end)
update()
