-- EDIT only. Disposable native desktop/phone art; no profile or purchases.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local source=game.ReplicatedStorage.Mining.UI:Clone();source.Parent=game.ReplicatedStorage.Mining
local UI=require(source)
local gui=Instance.new("ScreenGui");gui.Name="TutorialGlowReview";gui.IgnoreGuiInset=true;gui.Parent=game.CoreGui
for column,width in {240,170} do
 local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(width+24,500);panel.Position=UDim2.fromOffset(12+(column-1)*280,8);panel.BackgroundColor3=UI.Colors.Panel;panel.Parent=gui
 UI.Text(panel,column==1 and "Desktop" or "Phone",UDim2.new(1,0,0,24))
 for index,entry in {{"Pickaxe_Wooden","Pickaxe","Wooden"},{"Upgrade_ContinuousMining","ContinuousMining"},{"Upgrade_Run","Run"},{"BuyBread","Bread"}} do
  local card,text,cost=UI.ShopTile(panel,entry[1],entry[2],nil,nil,entry[3]);card.Size=UDim2.fromOffset(width,90);card.Position=UDim2.fromOffset(12,30+(index-1)*98)
  text.Text=({"Wooden pickaxe","Continuous Mining","Run","Bread"})[index];cost.Text="◉ 20"
  UI.TutorialGlow(card,true)
  local glow=card.TutorialGlow;assert(glow.Visible and not glow.Active)
  assert(#glow:GetChildren()==3)
  for _,rim in glow:GetChildren() do assert(rim.UIStroke.Color==Color3.fromRGB(39,211,235)) end
  UI.TutorialGlow(card,false);assert(not glow.Visible)
  UI.TutorialGlow(card,true);assert(card.TutorialGlow==glow)
 end
 local sale=UI.Button(panel,"Sell All",UDim2.fromOffset(width,44),UDim2.fromOffset(12,430))
 UI.TutorialGlow(sale,true)
 local mine=UI.Button(panel,"Mine",UDim2.fromOffset(56,56),UDim2.fromOffset(width+36,410));mine:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
 UI.TutorialGlow(mine,true)
end
print("PASS tutorial glow native creation, colour, cleanup/reuse and desktop/phone sizes; remove CoreGui.TutorialGlowReview after review")

source:Destroy()
