-- Disposable LocalScript in StarterPlayerScripts, then Client Play. No rewards,
-- avatar movement, input, inventory or profile mutations. Stop Play to discard.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
assert(RunService:IsStudio() and RunService:IsClient())
local player=Players.LocalPlayer
while player:GetAttribute("ProfileReady")~=true do task.wait(.1) end
task.wait(2)
local root=(player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
local shared=game.ReplicatedStorage.Mining
local Effects=require(shared.MiningEffects)
local Audio=require(shared.Audio)
local Config=require(shared.Config)
local fixture=Instance.new("Folder");fixture.Name="MiningEffectsReview";fixture.Parent=workspace
local wall=Instance.new("Part");wall.Name="Review Clay";wall.Size=Vector3.new(18,11,4);wall.Anchored=true;wall.Material=Enum.Material.Rock;wall.Color=Color3.fromRGB(92,89,85);wall.CFrame=CFrame.lookAt(root.Position+Vector3.new(24,2,8),root.Position+Vector3.new(0,2,0));wall:SetAttribute("OreType","Clay");wall.Parent=fixture
for i=1,15 do
 local vein=Instance.new("Part");vein.Name="Clay vein";vein.Size=Vector3.new(1.6,1.3,.35);vein.Color=Config.Ores.Clay.Color;vein.Anchored=true;vein.CanCollide=false;vein.CFrame=wall.CFrame*CFrame.new(-6.8+(i%5)*3.2,-3.5+math.floor((i-1)/5)*3,-1.92)*CFrame.Angles(0,0,i*.63);vein.Parent=fixture
end
local base=wall.CFrame
local baseSize,baseColor,baseMaterial=wall.Size,wall.Color,wall.Material
local camera=workspace.CurrentCamera;local prior={camera.CameraType,camera.CFrame,camera.Focus}
camera.CameraType=Enum.CameraType.Scriptable;camera.CFrame=CFrame.lookAt(wall.Position+wall.CFrame.LookVector*22+wall.CFrame.RightVector*8+Vector3.new(0,4,0),wall.Position-Vector3.new(0,1,0))
local reviewFrame=camera.CFrame
local screens={}
for _,gui in player.PlayerGui:GetChildren() do if gui:IsA("ScreenGui") then screens[gui]=gui.Enabled;gui.Enabled=false end end
RunService:BindToRenderStep("MiningEffectsReviewCamera",Enum.RenderPriority.Last.Value,function()
 local current=workspace.CurrentCamera;current.CameraType=Enum.CameraType.Scriptable;current.CFrame=reviewFrame
 for _,gui in player.PlayerGui:GetChildren() do if gui:IsA("ScreenGui") then
  if screens[gui]==nil then screens[gui]=gui.Enabled end
  gui.Enabled=false
 end end
end)
local function count()
 local n=0;local folder=workspace:FindFirstChild("LocalMiningEffects")
 if folder then for _,part in folder:GetChildren() do
  if part.Name=="Clay fragment" then n+=1 end
  if part:IsA("BasePart") then assert(part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery,"Cosmetics must never block gameplay") end
 end end
 return n,folder
end
for _,amount in {1,10,11} do
 Effects.Hit(wall,amount)
 local n,folder=count();assert(n==amount,"Exact receipt fragment count")
 local clones=0;for _,part in folder:GetChildren() do if part.Name=="Shaking ore face" then clones+=1 end end
 assert(clones==16 and wall.LocalTransparencyModifier==1,"Face and all veins shake together")
 for _=1,5 do
  RunService.Heartbeat:Wait();assert(wall.CFrame==base and wall.CanCollide,"Real wall must remain still and solid")
  for _,art in folder:GetChildren() do if art.Name=="Shaking ore face" and art.Size==baseSize then
   local offset=base:ToObjectSpace(art.CFrame)
   local x,y,z=offset:ToOrientation()
   assert(math.abs(x)+math.abs(y)+math.abs(z)<.00001,"Shake must not rotate/retexture the wall")
   assert(math.abs(offset.Z)<.00001 and math.abs(offset.X)<=.066 and math.abs(offset.Y)<=.021,"Small face-plane translation only")
   assert(art.Color==baseColor and art.Material==baseMaterial and art.Transparency==wall.Transparency and art.CastShadow==wall.CastShadow,"Shake must preserve surface and lighting")
  end end
 end
 task.wait(.4);assert(wall.LocalTransparencyModifier==0,"Restore after shake")
 task.wait(1.5);assert(not workspace:FindFirstChild("LocalMiningEffects"),"Automatic cleanup")
end
for _,invalid in {0,-1,1.5,math.huge,0/0,999} do Effects.Hit(wall,invalid);assert(count()==0,"Reject invalid receipts") end
Effects.Hit(wall,10);Effects.Clear();assert(wall.LocalTransparencyModifier==0 and not workspace:FindFirstChild("LocalMiningEffects"),"Respawn/explicit cleanup")
Effects.Hit(wall,1);Effects.Hit(wall,10);assert(count()==11,"Overlapping hits retain every fragment")
Effects.Clear()
local sound=Audio.Play("OreScatter",wall);assert(sound and sound.IsPlaying,"Local scatter sound plays")
print("PASS MiningEffects: 1/10/11 pieces, all veins, fixed collider, invalid receipts, overlap, cleanup, sound playback; viewport",camera.ViewportSize)
-- Brief repeating gallery for desktop/phone visual review, then restore camera.
for i=1,60 do
 if not wall.Parent then break end
 Audio.Play("MiningHit",wall);Effects.Hit(wall,i%2==0 and 10 or 1);task.wait(1)
end
Effects.Clear();fixture:Destroy();RunService:UnbindFromRenderStep("MiningEffectsReviewCamera");camera.CameraType=prior[1];camera.CFrame=prior[2];camera.Focus=prior[3]
for gui,enabled in screens do if gui.Parent then gui.Enabled=enabled end end
print("MiningEffects gallery restored")
