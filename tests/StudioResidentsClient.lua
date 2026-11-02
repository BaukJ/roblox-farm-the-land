-- Client in disposable Studio Play. Camera and cosmetics only; no movement, rewards or saves.
assert(game:GetService('RunService'):IsStudio() and game:GetService('RunService'):IsClient())
local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable
camera.CFrame=CFrame.lookAt(Vector3.new(-95,16,-24),Vector3.new(-95,-1,-57))
local folder=workspace:WaitForChild('LocalQuarryResidents',10);assert(folder)
task.wait(1)
assert(#folder:GetChildren()==2,'Both residents must be visible on clear first-room routes')
local before={};for _,m in folder:GetChildren() do before[m.Name]=m.Head.CFrame end
task.wait(2)
local changed=false
for _,m in folder:GetChildren() do
 assert(m:GetAttribute('QuarryResident') and m:GetAttribute('Action'))
 assert(m:FindFirstChild('CosmeticOreDust') and not m:FindFirstChildOfClass('Humanoid'))
 local torso=m:FindFirstChild('Work shirt')
 local pickHead=m.PickaxeAppearance:FindFirstChild(m.Name=='Tomas' and 'RoughOakHead' or 'CopperShoulder')
 assert(math.abs(pickHead.CFrame.RightVector:Dot(torso.CFrame.RightVector))<.1,'Live pickaxe sharp axis remains sideways')
 for _,p in m:GetDescendants() do if p:IsA('BasePart') then assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery) end end
 if before[m.Name] and before[m.Name]~=m.Head.CFrame then changed=true end
end
assert(changed,'Native resident animation is frozen')
print('PASS live resident creation, visible models, animation, dust emitter, no Humanoid or gameplay collisions')
-- Stop Play to discard the camera preview. No real avatar/profile values changed.
