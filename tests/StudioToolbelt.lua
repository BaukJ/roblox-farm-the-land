-- CLIENT read-only assertions. Open Bag before running in a disposable Studio preview.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert(p:GetAttribute("LocalBagOpen"),"Open Bag before this check")
local gui=p.PlayerGui.Toolbelt;local bar=gui.Bar;local bag=bar.BagButton
assert(gui.Enabled and bag.Visible and bag.Caption.Text:find("Close Bag"))
assert(not game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Backpack))
local panel=p.PlayerGui.GameInterface.MainPanel
assert(panel.AbsolutePosition.Y+panel.AbsoluteSize.Y<bag.AbsolutePosition.Y,"Bag panel covers toolbelt")
assert(bag.AbsolutePosition.X+bag.AbsoluteSize.X<bar.Items.AbsolutePosition.X,"Scrolling items overlap fixed Bag")
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local fraction=Rules.BagUsed(p)/Progression.Capacity(p)
local expected=fraction>=1 and Color3.fromRGB(218,70,68) or fraction>.8 and Color3.fromRGB(231,156,48) or Color3.fromRGB(74,180,108)
assert(bag.CapacityFill.BackgroundColor3==expected)
assert(math.abs(bag.CapacityFill.Size.Y.Scale-math.clamp(fraction,0,1))<.001)
for i=1,10 do local found;for _,button in bar.Items:GetChildren() do if button:GetAttribute("BeltSlot")==i then found=button end end;assert(found and found.Hotkey.Text==(i==10 and "0" or tostring(i))) end
for _,button in bar.Items:GetChildren() do
 if button:GetAttribute("BeltSlot") then
  local marker=button:FindFirstChild("EquippedMarker")
  assert(marker and marker:IsA("Frame"),"Equipped item has an inset perimeter")
  assert(marker.BackgroundTransparency==1 and marker.BorderSizePixel==0)
  assert(marker.Position==UDim2.fromOffset(2,2) and marker.Size==UDim2.new(1,-4,1,-4),"Perimeter stays inside the clipped scrolling tile")
  local stroke=marker:FindFirstChild("GoldStroke")
  assert(stroke and stroke:IsA("UIStroke") and stroke.ApplyStrokeMode==Enum.ApplyStrokeMode.Border)
  assert(stroke.Color==require(game.ReplicatedStorage.Mining.UI).Colors.Gold and stroke.Thickness==1.5,"Perimeter uses the thin gold outline")
 end
end
for _,entry in {{"Bread","EquipBread"},{"EnergyDrinks","EquipEnergyDrink"},{"TeleportCrystals","EquipTeleportCrystal"}} do
 if (p:GetAttribute(entry[1]) or 0)==0 then assert(not panel:FindFirstChild(entry[2],true),"Empty supply appears in bag") end
end
print("PASS TOOLBELT LAYOUT: fixed Bag, separate panel, ten hotkeys, capacity tint/fill, no empty supplies in Bag",gui.AbsoluteSize)
