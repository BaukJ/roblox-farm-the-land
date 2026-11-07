-- CLIENT, disposable preview only. No purchases; restore local display attributes and position.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert((p:GetAttribute("SaveStatus") or ""):lower():find("preview"))
local P=require(game.ReplicatedStorage.Mining.Progression)
local C=require(game.ReplicatedStorage.Mining.Config)
local root=p.Character.HumanoidRootPart;local origin=root.CFrame
local keys={"XP","Level","Run","Endurance","Recovery","ProfileReady","TutorialSeenStep","EnergyTipSeen","DailyTipSeen"}
local saved={};for _,k in keys do saved[k]=p:GetAttribute(k) end
task.spawn(function()
 local ok,message=xpcall(function()
  p:SetAttribute("ProfileReady",false);p:SetAttribute("XP",P.XPForLevel(100));p:SetAttribute("Level",100);p:SetAttribute("ProfileReady",true)
  p:SetAttribute("TutorialSeenStep",p:GetAttribute("TutorialStep"));p:SetAttribute("EnergyTipSeen",true);p:SetAttribute("DailyTipSeen",true)
  p:SetAttribute("Run",29);p:SetAttribute("Endurance",44);p:SetAttribute("Recovery",19)
  root.CFrame=workspace.MiningValley.TempleShop.CFrame*CFrame.new(0,3,-5);task.wait(.4)
  local panel=p.PlayerGui.GameInterface.MainPanel
  assert(panel.Visible and p:GetAttribute("LocalShopActive"),"Temple menu did not open")
  for _,id in {"Run","Endurance","Recovery"} do
   local row=panel:FindFirstChild("Upgrade_"..id,true);assert(row,"Missing temple upgrade")
   local all="";for _,label in row:GetDescendants() do if label:IsA("TextLabel") then all..=label.Text.." " end end
   assert(not all:lower():find("benches"),"Bench multiplier copy remains")
   assert(all:find(id=="Run" and "29/30" or id=="Endurance" and "44/45" or "19/20",1,true),"Wrong rank count")
  end
  p:SetAttribute("Run",30);p:SetAttribute("Endurance",45);p:SetAttribute("Recovery",20)
  assert(P.RunSpeed(p)==81 and P.MaxEnergy(p)==1000 and math.abs(P.Recovery(p)-.1*11^1.5)<1e-8)
  for level=2,100 do assert(#P.Unlocks(level)>0,"Empty player level "..level) end
  p:SetAttribute("Run",29);p:SetAttribute("Endurance",44);p:SetAttribute("Recovery",19)
  print("PASS TEMPLE:30/45/20 ranks,81 speed,1000 energy, unchanged maximum recovery, no bench copy, unlocks every level; no purchases")
  task.wait(10)
 end,debug.traceback)
 p:SetAttribute("ProfileReady",false)
 for _,k in keys do if k~="ProfileReady" then p:SetAttribute(k,saved[k]) end end
 root.CFrame=origin;p:SetAttribute("ProfileReady",saved.ProfileReady)
 assert(ok,message)
end)
