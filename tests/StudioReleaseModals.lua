-- CLIENT, disposable Studio preview. No server grants, purchases or reset.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert((p:GetAttribute("SaveStatus") or ""):find("preview"))
local keys={"XP","Level","ProfileReady","LocalShopActive","TutorialSeenStep"}
local old={};for _,key in keys do old[key]=p:GetAttribute(key) end
task.spawn(function()
 local ok,err=xpcall(function()
  p:SetAttribute("ProfileReady",false);p:SetAttribute("XP",0)
  p:SetAttribute("TutorialSeenStep",3);p:SetAttribute("ProfileReady",true)
  p:SetAttribute("LocalShopActive",true);p:SetAttribute("XP",50)
  task.wait(.3)
  assert(not p:GetAttribute("LocalLevelActive"),"Level popup opened behind shop")
  p:SetAttribute("LocalShopActive",false);task.wait(.5)
  assert(p:GetAttribute("LocalLevelActive"),"Queued level popup was lost")
  local card=p.PlayerGui.MiningHUD.LevelUpCelebration.MilestoneCard
  assert(card.Subtitle.TextFits,"First level text clipped")
  assert(not game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Backpack),"Belt overlaps level popup")
  print("PASS RELEASE MODALS: level waits behind shop, opens afterwards, text fits and belt hidden")
 end,debug.traceback)
 p.PlayerGui.MiningHUD.SkipLevelUpPopups:Fire(true);task.wait(.4)
 p:SetAttribute("ProfileReady",false)
 for _,key in keys do if key~="ProfileReady" then p:SetAttribute(key,old[key]) end end
 p:SetAttribute("ProfileReady",old.ProfileReady)
 assert(ok,err)
end)
