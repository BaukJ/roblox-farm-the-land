-- Roblox owns rendering, Tab controls and mobile player-list navigation.
local StarterGui=game:GetService("StarterGui")
for _=1,30 do
 local player=game.Players.LocalPlayer
 local modal=false
 for _,key in {"LocalShopActive","LocalDailyActive","LocalGiftActive","LocalSettingsActive","LocalLevelActive"} do
  if player:GetAttribute(key) then modal=true end
 end
 if modal then break end -- Shop restores the native list after its modal closes.
 if pcall(StarterGui.SetCoreGuiEnabled,StarterGui,Enum.CoreGuiType.PlayerList,true) then break end
 task.wait(.2)
end
