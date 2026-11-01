-- EDIT only: disposable native shop/bin text-fit preview. No player or transaction changes.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local source=game.ReplicatedStorage.Mining.UI:Clone();source.Parent=game.ReplicatedStorage.Mining
local UI=require(source);source:Destroy()
local old=game.CoreGui:FindFirstChild("CompactShopPreview");if old then old:Destroy() end
local gui=Instance.new("ScreenGui");gui.Name="CompactShopPreview";gui.IgnoreGuiInset=true;gui.Parent=game.CoreGui
local labels={"Torch","Warehouse box (+100 warehouse space)","Second bag","Bread (faster energy recovery)","Energy drink (instant energy recovery)","Double Warehouse shelves (2x Warehouse storage)"}
local icons={"Torch","WarehouseCapacity","Bag","Bread","EnergyDrink","DoubleShelves"}
for index,width in {360,780} do
 local panel=Instance.new("Frame");panel.Name="Width"..width;panel.Size=UDim2.fromOffset(width,390);panel.Position=UDim2.fromOffset(4,4);panel.BackgroundColor3=UI.Colors.Panel;panel.Parent=gui
 panel.Visible=index==1
 local grid=Instance.new("Frame");grid.Size=UDim2.new(1,-24,0,0);grid.Position=UDim2.fromOffset(12,12);grid.BackgroundTransparency=1;grid.AutomaticSize=Enum.AutomaticSize.Y;grid.Parent=panel
 local columns=math.max(2,math.floor((width-36)/170));local layout=Instance.new("UIGridLayout");layout.CellSize=UDim2.new(1/columns,-10,0,100);layout.CellPadding=UDim2.fromOffset(10,10);layout.Parent=grid
 for i,label in labels do
  local card,text,cost=UI.ShopTile(grid,"Item"..i,icons[i]);text.Text=label;cost.Text="◉ 1.25k • Copper 9/9";card.LayoutOrder=i
 end
 task.wait(.1)
 for _,card in grid:GetChildren() do if card:IsA("TextButton") then
  for _,label in card:GetChildren() do if label:IsA("TextLabel") then assert(label.TextFits,width.." clipped: "..label.Text) end end
 end end
 local bin=Instance.new("Frame");bin.Name="BinPreview";bin.Size=UDim2.fromOffset(width,120);bin.Position=UDim2.fromOffset(0,220);bin.BackgroundTransparency=1;bin.Visible=false;bin.Parent=panel
 local binColumns=math.max(2,math.floor((width-24)/110));local binLayout=Instance.new("UIGridLayout");binLayout.CellSize=UDim2.new(1/binColumns,-6,0,110);binLayout.CellPadding=UDim2.fromOffset(5,5);binLayout.Parent=bin
 for i,kind in {"Torch","Bread","EnergyDrink"} do
  local card=UI.ItemTile(bin,"Bin"..i,kind.." ×3",kind)
  card.Caption.Size=UDim2.new(1,-6,.48,-18);card.Caption.TextSize=11
  UI.Text(card,"29:59 left",UDim2.new(1,-8,0,18),UDim2.new(0,4,1,-19),11)
 end
 task.wait(.1)
 for _,card in bin:GetChildren() do if card:IsA("TextButton") then for _,label in card:GetChildren() do if label:IsA("TextLabel") then assert(label.TextFits,width.." bin clipped: "..label.Text) end end end end
end
print("PASS compact shop native text fit at 360 and 780px; remove CoreGui.CompactShopPreview after review")
