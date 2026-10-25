-- CLIENT command bar, disposable Studio preview. Cosmetic fixtures are installed only for this test.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert((p:GetAttribute("SaveStatus") or ""):lower():find("preview"))
local names={"TutorialSeenStep","EnergyTipSeen","BreadUntil","ConsumedKind","ConsumedSequence","BreadTipTriggered","BreadTipSeen","DepositTipTriggered","DepositTipSeen","BreakTipTriggered","BreakTipSeen"}
local saved={};for _,name in names do saved[name]=p:GetAttribute(name) end
local camera=workspace.CurrentCamera;local cameraType,cameraFrame=camera.CameraType,camera.CFrame
local originalTool=p.Character:FindFirstChildOfClass("Tool")
local fixture
local function restore()
 if fixture then fixture:Destroy() end
 for _,name in names do p:SetAttribute(name,saved[name]) end
 camera.CameraType=cameraType;camera.CFrame=cameraFrame
 if originalTool and originalTool.Parent then p.Character.Humanoid:EquipTool(originalTool) end
end
task.spawn(function()
 local ok,message=xpcall(function()
  p:SetAttribute("TutorialSeenStep",p:GetAttribute("TutorialStep"));p:SetAttribute("EnergyTipSeen",true)
  for _,tip in {"Bread","Deposit","Break"} do p:SetAttribute(tip.."TipTriggered",false);p:SetAttribute(tip.."TipSeen",false) end
  if originalTool then originalTool.Parent=p.Backpack end
  camera.CameraType=Enum.CameraType.Scriptable
  local head=p.Character.Head
  camera.CFrame=CFrame.lookAt(head.Position+head.CFrame.LookVector*7+Vector3.new(0,1,0),head.Position-Vector3.new(0,1,0))
  local serial=p:GetAttribute("ConsumedSequence") or 0
  for _,kind in {"EnergyDrink","Bread"} do
   for _,tool in game.ReplicatedStorage.ConsumePreviewFixtures:GetChildren() do
    if tool:GetAttribute(kind=="Bread" and "BreadTool" or "EnergyDrinkTool") then fixture=tool:Clone() end
   end
   assert(fixture,"Missing cosmetic fixture");fixture.Parent=p.Character;task.wait(.15)
   p:SetAttribute("ConsumedKind",kind);serial+=1;p:SetAttribute("ConsumedSequence",serial)
   -- Destroying the last tool must not remove the eating/drinking graphic.
   fixture:Destroy();fixture=nil;task.wait(.65)
   local model=workspace:FindFirstChild(kind=="Bread" and "Eating bread" or "Drinking energy drink")
   assert(model and #model:GetChildren()>0,"Consumption visual missing")
   local prop=model:FindFirstChild("Handle");assert(prop and (prop.Position-head.Position).Magnitude<2,"Prop did not reach mouth")
   task.wait(.9);assert(not model.Parent,"Consumption visual leaked")
  end
  local gui=p.PlayerGui.Welcome
  for _,tip in {"Deposit","Break","Bread"} do
   p:SetAttribute(tip.."TipTriggered",true);task.wait(tip=="Bread" and 1.6 or .1)
   assert(gui.Enabled,"First-use popup missing: "..tip)
   p:SetAttribute(tip.."TipSeen",true);task.wait(.1);assert(not gui.Enabled,"Acknowledged tip repeated")
  end
  p:SetAttribute("BreadUntil",os.time()+45);task.wait(.15)
  local icon=p.PlayerGui.EnergyHUD.EnergyBar.ActiveBread
  assert(icon.Visible and (icon.TimeRemaining.Text=="0:45" or icon.TimeRemaining.Text=="0:44"),"Bread countdown missing")
  local initialTime=icon.TimeRemaining.Text
  task.wait(1.1);assert(icon.TimeRemaining.Text~=initialTime,"Bread countdown did not tick")
  p:SetAttribute("BreadUntil",os.time()-1);task.wait(.1);assert(not icon.Visible,"Expired bread icon remained")
  p:SetAttribute("BreadUntil",os.time()+45);p:SetAttribute("BreadTipSeen",false);task.wait(.1)
  print("PASS CONSUMABLES: both mouth motions, last-item graphic, cleanup, three one-time tips and ticking/expiry; visual preview then restoration")
  task.wait(20)
 end,debug.traceback)
 restore();assert(ok,message)
end)
