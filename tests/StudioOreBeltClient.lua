-- CLIENT disposable Play only. Cosmetic values; Stop discards all changes. No server requests.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
local interface=p.PlayerGui:WaitForChild("GameInterface")
p:SetAttribute("TutorialSeenStep",100)
p:SetAttribute("BagTipSeen",true);p:SetAttribute("BagTipTriggered",true)
for key in p:GetAttributes() do if key:match("TipTriggered$") then p:SetAttribute(key:gsub("Triggered$","Seen"),true) end end
for _,key in {"LocalTutorialActive","LocalGiftActive","LocalLevelActive","LocalDailyActive","LocalSettingsActive","LocalMerchantActive"} do p:SetAttribute(key,false) end
for _,name in {"Welcome","LevelUp"} do local gui=p.PlayerGui:FindFirstChild(name);if gui then gui.Enabled=false end end
p.Inventory.Clay.Value=40;p:SetAttribute("SpannerUses",19)
p:SetAttribute("ToolbeltSlots","Ore:Clay,SpannerUses,,,,,,,,")
task.wait(.3)
local bar=p.PlayerGui.Toolbelt.Bar
assert(bar.Items.Slot1.Caption.Text=="Clay ×40")
assert(bar.Items.Slot2.Caption.Text=="Wrench ×2")
assert(bar.Items.Slot1.Visible and bar.Items.Slot2.Visible)
assert(bar.Items.Slot1.Caption.TextFits and bar.Items.Slot2.Caption.TextFits)
p.Inventory.Clay.Value=17;p:SetAttribute("SpannerUses",18);task.wait(.2)
assert(bar.Items.Slot1.Caption.Text=="Clay ×17","Carried ore counter is stale")
assert(bar.BagButton.AbsolutePosition.X+bar.BagButton.AbsoluteSize.X<bar.Items.AbsolutePosition.X)
if not p:GetAttribute("LocalBagOpen") then interface.ToggleBag:Fire() end
task.wait(.3)
local panel=interface.MainPanel
assert(panel:FindFirstChild("ClayStack",true):GetAttribute("BeltKey")=="Ore:Clay")
assert(panel:FindFirstChild("Spanners",true):GetAttribute("BeltKey")=="SpannerUses")
assert(bar.BagButton.Visible and bar.BagButton.Caption.Text:find("Close Bag",1,true))
local ten;for _,button in bar.Items:GetChildren() do if button:GetAttribute("BeltSlot")==10 then ten=button end end
assert(ten and ten.Visible,"Ten editing targets must remain visible")
print("PASS LIVE ORE/WRENCH BELT: changing carried counts, captions, fixed Bag and draggable bag cards",bar.AbsoluteSize)
