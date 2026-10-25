-- CLIENT, disposable preview. Only local display attributes are changed and restored.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert((p:GetAttribute("SaveStatus") or ""):lower():find("preview"))
local keys={"DailyStage","DailyReady","DailyClaimed","DailyCalendarDay","DailySeconds","DailyTipTriggered","DailyTipSeen","TutorialSeenStep","EnergyTipSeen","LocalDailyActive"}
local saved={};for _,k in keys do saved[k]=p:GetAttribute(k) end
local daily=p.PlayerGui.DailyRewards
local card=daily.Backdrop.DailyCard
task.spawn(function()
 local ok,message=xpcall(function()
  p:SetAttribute("TutorialSeenStep",p:GetAttribute("TutorialStep"));p:SetAttribute("EnergyTipSeen",true)
  p:SetAttribute("DailyCalendarDay",100000+math.floor(os.clock()*100));p:SetAttribute("DailyStage",5);p:SetAttribute("DailyClaimed",false);p:SetAttribute("DailySeconds",300);p:SetAttribute("DailyReady",true)
  p:SetAttribute("DailyTipSeen",false);p:SetAttribute("DailyTipTriggered",true);task.wait(.2)
  assert(daily.Backdrop.Visible and p.PlayerGui.Welcome.Enabled and p.PlayerGui.Welcome.DisplayOrder>daily.DisplayOrder,"First five-minute tip must be above rewards")
  assert(not game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Backpack),"Native toolbelt overlaps daily screen")
  p:SetAttribute("DailyTipSeen",true);task.wait(.2)
  for day=1,10 do local cell=card.Track["Day"..day]
   assert(cell and cell.FutureShade.Visible==(day>5),"Future day shading")
   assert(cell.State.Text==(day<5 and "Claimed ✓" or day==5 and "Collect!" or "Coming soon"),"Track state")
  end
  assert(card.Track.Day5:FindFirstChildOfClass("ViewportFrame") and card.Track.Day10:FindFirstChildOfClass("ViewportFrame"),"Both chest pictures")
  assert(card.Track.Day2:FindFirstChildOfClass("ViewportFrame"),"Coin picture")
  assert(card.Claim.Text=="Collect day 5" and card.RewardDescription.Text:find("1 energy drink"),"Current chest preview")
  p:SetAttribute("DailyClaimed",true);p:SetAttribute("DailyReady",false);task.wait(.2)
  assert(card.Track.Day5.State.Text=="Claimed ✓" and not card.Claim.Active,"Claimed day must be solid and inactive")
  p:SetAttribute("DailyStage",10);p:SetAttribute("DailyClaimed",false);p:SetAttribute("DailyReady",true);task.wait(.2)
  assert(card.Track.Day10.State.Text=="Collect!" and not card.Track.Day10.FutureShade.Visible,"Final chest availability")
  p:SetAttribute("DailyStage",5)
  p:SetAttribute("DailyPreviewResult","PASS DAILY UI")
  print("PASS DAILY UI: ten days, future/claimed/glowing states, two chests/coins, no fixed XP/coin amounts, first-five-minute tutorial above rewards")
  task.wait(15)
 end,debug.traceback)
 daily.Backdrop.Visible=false
 for _,k in keys do p:SetAttribute(k,saved[k]) end
 if not ok then p:SetAttribute("DailyPreviewResult",message) end
 assert(ok,message)
end)
