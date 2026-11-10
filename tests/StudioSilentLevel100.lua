-- CLIENT, disposable Studio preview. Local-only XP/profile flags are restored; no admin requests.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert((p:GetAttribute("SaveStatus") or ""):lower():find("preview"))
local xp,ready=p:GetAttribute("XP"),p:GetAttribute("ProfileReady")
local hud=p.PlayerGui.MiningHUD
local shared=game.ReplicatedStorage.Mining
local progression=require(shared.Progression)
local maximum=require(shared.Config).MaxPlayerLevel
task.spawn(function()
 local ok,message=xpcall(function()
  p:SetAttribute("ProfileReady",false);p:SetAttribute("XP",0);p:SetAttribute("ProfileReady",true)
  p:SetAttribute("XP",progression.XPForLevel(2));task.wait(.1)
  assert(hud:FindFirstChild("LevelUpCelebration"),"Normal level-up should celebrate")
  hud.SkipLevelUpPopups:Fire();p:SetAttribute("XP",progression.XPForLevel(maximum));task.wait(.6)
  assert(not hud:FindFirstChild("LevelUpCelebration"),"Max level left a popup queue")
  p:SetAttribute("XP",0);p:SetAttribute("XP",progression.XPForLevel(2));task.wait(.1)
  assert(hud:FindFirstChild("LevelUpCelebration"),"Normal levelling stopped celebrating after shortcut")
  print("PASS silent max level: shortcut clears active and queued popups, then normal levelling celebrates")
 end,debug.traceback)
 hud.SkipLevelUpPopups:Fire();p:SetAttribute("ProfileReady",false);p:SetAttribute("XP",xp);p:SetAttribute("ProfileReady",ready)
 assert(ok,message)
end)
