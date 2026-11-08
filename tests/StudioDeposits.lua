-- Disposable Client Play LocalScript. Local scenery/attributes/camera only;
-- no mining requests, grants, player movement or profile mutations.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
assert(Run:IsStudio() and Run:IsClient())
local player=Players.LocalPlayer
while player:GetAttribute("ProfileReady")~=true do task.wait(.1) end
task.wait(2)
local root=player.Character:WaitForChild("HumanoidRootPart")
local shared=game.ReplicatedStorage.Mining
local Effects=require(shared.MiningEffects)
local Visuals=require(shared.DepositVisuals)
local map=workspace.MiningValley
local authored=map:WaitForChild("ClayWall",15);assert(authored,"Actual Clay deposit must be streamed for review")
local authoredVeins=Visuals.Veins(authored);assert(#authoredVeins==15,"Must bind the actual baked Scenery veins")
local wall=authored:Clone();wall.Name="DepositReview"
wall.CFrame=CFrame.lookAt(root.Position+Vector3.new(24,2,8),root.Position+Vector3.new(0,2,0));wall:SetAttribute("OreType","Clay");wall:SetAttribute("OreRemaining",300)
for i=1,15 do wall:SetAttribute("OreBlock"..i,20) end
wall.Parent=map
local parts={wall}
local scenery=map:FindFirstChild("Scenery")
if not scenery then scenery=Instance.new("Folder");scenery.Name="Scenery";scenery.Parent=map;table.insert(parts,scenery) end
local reviewScenery=Instance.new("Folder");reviewScenery.Name="DepositReviewVeins";reviewScenery.Parent=scenery;table.insert(parts,reviewScenery)
for _,source in authoredVeins do
 local part=source:Clone()
 part.CFrame=wall.CFrame*authored.CFrame:ToObjectSpace(source.CFrame);part.Parent=reviewScenery
end
local camera=workspace.CurrentCamera;local prior={camera.CameraType,camera.CFrame,camera.Focus}
local frame=CFrame.lookAt(wall.Position+wall.CFrame.LookVector*22+wall.CFrame.RightVector*8+Vector3.new(0,4,0),wall.Position-Vector3.new(0,1,0))
local screens={}
Run:BindToRenderStep("DepositReviewCamera",Enum.RenderPriority.Last.Value,function()
 local current=workspace.CurrentCamera;current.CameraType=Enum.CameraType.Scriptable;current.CFrame=frame
 for _,gui in player.PlayerGui:GetChildren() do if gui:IsA("ScreenGui") then if screens[gui]==nil then screens[gui]=gui.Enabled end;gui.Enabled=false end end
end)
local function cleanup()
 Effects.Clear();Run:UnbindFromRenderStep("DepositReviewCamera")
 for _,part in parts do part:Destroy() end
 camera.CameraType=prior[1];camera.CFrame=prior[2];camera.Focus=prior[3]
 for gui,enabled in screens do if gui.Parent then gui.Enabled=enabled end end
end
local ok,err=pcall(function()
 task.wait(.5)
 local veins=Visuals.Veins(wall);assert(#veins==15)
 local base=veins[1].Size;local collider=wall.CFrame
 wall:SetAttribute("OreBlock1",19);task.wait(.3)
 assert(veins[1].Size.X<base.X and veins[1].Size.X>base.X*.9,"Partial ore must shrink")
 wall:SetAttribute("OreBlock1",1);task.wait(.3)
 assert(math.abs(veins[1].Size.X/base.X-(1/20)^(1/3))<.01,"Remaining ore must control volume")
 Effects.Hit(wall,5);wall:SetAttribute("OreBlock1",0);wall:SetAttribute("OreBlock2",16);wall:SetAttribute("OreRemaining",276)
 task.wait(.12)
 local art=workspace:FindFirstChild("LocalMiningEffects")
 local clones=0
 if art then for _,part in art:GetChildren() do
  if part.Name=="Shaking ore face" then clones+=1;assert(not part.CanCollide and not part.CanQuery) end
 end end
 assert(clones==16,"Shake must include the wall and all 15 nested veins")
 task.wait(.25)
 assert(veins[1].Transparency==1 and veins[2].Transparency==0 and veins[2].Size.X<base.X,"Cross-block shrink/disappearance")
 assert(wall.CFrame==collider and wall.CanCollide,"Wall collision remains fixed")
 for i=1,15 do wall:SetAttribute("OreBlock"..i,0) end;wall:SetAttribute("OreRemaining",0);task.wait(.3)
 for _,part in veins do assert(part.Transparency==1,"Empty wall hides all ore") end
 wall:SetAttribute("OreBlock3",20);wall:SetAttribute("OreRemaining",20);task.wait(.3)
 assert(veins[3].Transparency==0 and (veins[3].Size-base).Magnitude<.01 and veins[2].Transparency==1,"Only regenerated block returns")
 print("PASS Deposit visuals: partial shrink, cross-block disappearance, independent return, fixed collision, impact compatibility; viewport",workspace.CurrentCamera.ViewportSize)
 for i=1,90 do
  local index=math.floor((i-1)/5)%15+1
  wall:SetAttribute("OreBlock"..index,20-(i%5)*5)
  if i%5==0 then wall:SetAttribute("OreBlock"..index,0) end
  if i%15==0 then for j=1,15 do wall:SetAttribute("OreBlock"..j,20) end end
  Effects.Hit(wall,5);task.wait(.65)
 end
end)
cleanup();assert(ok,err);print("Deposit review restored")
