-- Run in CLIENT command bar during a disposable Studio Play preview.
-- Cosmetic attributes only; no server grants, resets, purchases or cloud writes.
local p=game.Players.LocalPlayer
assert(game:GetService("RunService"):IsStudio() and p,"Studio client only")
local tips={Workshop="Miners",MinerBuilt="Miners",MinerPlaced="Spot",MinerCare="Spot",Spanner="Miners",Warehouse="Warehouse",Temple="Temple",Bag="Inventory"}
local saved={};local keys={"TutorialSeenStep","EnergyTipSeen","LocalShopActive","LocalMenuMode","LocalDailyActive","LocalGiftActive","DailyTipTriggered","DailyTipSeen","LocalMerchantActive","LocalMerchantKind","PedlarTipTriggered","PedlarTipSeen"}
for tip in tips do table.insert(keys,tip.."TipTriggered");table.insert(keys,tip.."TipSeen") end
for _,key in keys do saved[key]=p:GetAttribute(key) end
local welcome=p.PlayerGui:WaitForChild("Welcome")
_G.TutorialPreviewRestore=function() for _,key in keys do p:SetAttribute(key,saved[key]) end end
local ok,err=xpcall(function()
 p:SetAttribute("LocalMerchantActive",false);p:SetAttribute("PedlarTipTriggered",false);p:SetAttribute("TutorialSeenStep",3);p:SetAttribute("EnergyTipSeen",true);p:SetAttribute("DailyTipSeen",true)
 for tip in tips do p:SetAttribute(tip.."TipTriggered",false);p:SetAttribute(tip.."TipSeen",false) end
 for tip,menu in tips do
  p:SetAttribute("LocalMenuMode",menu);p:SetAttribute("LocalShopActive",true);p:SetAttribute(tip.."TipTriggered",true);task.wait(.15)
  assert(welcome.Enabled,"Menu tutorial hidden: "..tip)
  local card=welcome.Backdrop.WelcomeCard
  for _,label in card:GetChildren() do if label:IsA("TextLabel") and #label.Text>70 then assert(label.TextFits,"Clipped tutorial: "..tip) end end
  p:SetAttribute("LocalGiftActive",true);task.wait();assert(not welcome.Enabled,"Tutorial overlaps gift")
  p:SetAttribute("LocalGiftActive",false);p:SetAttribute(tip.."TipSeen",true);task.wait();assert(not welcome.Enabled,"Seen tutorial repeated: "..tip)
  p:SetAttribute(tip.."TipTriggered",false)
 end
 p:SetAttribute("LocalShopActive",false);p:SetAttribute("WorkshopTipTriggered",true);p:SetAttribute("WorkshopTipSeen",false);p:SetAttribute("DailyTipTriggered",true);p:SetAttribute("DailyTipSeen",false);p:SetAttribute("LocalDailyActive",true);task.wait(.15)
 assert(welcome.Enabled,"Daily congratulations must appear above daily rewards")
 p:SetAttribute("LocalDailyActive",false);p:SetAttribute("DailyTipSeen",true);p:SetAttribute("WorkshopTipSeen",true)
 p:SetAttribute("LocalShopActive",false);p:SetAttribute("TutorialSeenStep",-1)
 p:SetAttribute("PedlarTipSeen",false);p:SetAttribute("PedlarTipTriggered",true);p:SetAttribute("LocalMerchantKind","Dwarf");p:SetAttribute("LocalMerchantActive",true);task.wait(.15)
 assert(not welcome.Enabled,"Pedlar introduction must not cover dwarf dialogue")
 p:SetAttribute("LocalMerchantKind","Pedlar");task.wait(.15);assert(welcome.Enabled,"Pedlar introduction must appear over its first screen, ahead of starter tips")
 for _,label in welcome.Backdrop.WelcomeCard:GetChildren() do if label:IsA("TextLabel") and #label.Text>70 then assert(label.TextFits,"Pedlar introduction clipped") end end
 p:SetAttribute("LocalGiftActive",true);task.wait();assert(not welcome.Enabled)
 p:SetAttribute("LocalGiftActive",false);p:SetAttribute("PedlarTipSeen",true);task.wait();assert(not welcome.Enabled,"Seen pedlar introduction repeated")
 p:SetAttribute("LocalMerchantActive",false);p:SetAttribute("LocalMerchantActive",true);task.wait();assert(not welcome.Enabled,"Reopened pedlar repeats introduction")
 print("PASS TUTORIAL UI: eight menu cards, pedlar overlay/priority, seen suppression, gift exclusion and daily exception")
end,debug.traceback)
_G.TutorialPreviewRestore()
if not ok then error(err) end
-- Leave one cosmetic card visible for visual inspection; restore with _G.TutorialPreviewRestore().
p:SetAttribute("TutorialSeenStep",3);p:SetAttribute("EnergyTipSeen",true);p:SetAttribute("DailyTipSeen",true)
p:SetAttribute("WorkshopTipSeen",false);p:SetAttribute("WorkshopTipTriggered",true);p:SetAttribute("LocalMenuMode","Miners");p:SetAttribute("LocalShopActive",true)
