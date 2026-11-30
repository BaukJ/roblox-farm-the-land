local Players=game:GetService("Players")
local player=Players.LocalPlayer
local remotes=game.ReplicatedStorage.Mining
local Config=require(remotes.CommerceConfig)
local Supplies=require(remotes.Config)
local UI=require(remotes.UI)
local Progression=require(remotes.Progression)
local Rules=require(remotes.Rules)
local compact=require(remotes.NumberFormat).Compact
local gui=Instance.new("ScreenGui");gui.Name="MerchantDialogue";gui.ResetOnSpawn=false;gui.DisplayOrder=65;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame");panel.Name="Dialogue";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.new(.5,0,.5,-45);panel.BackgroundTransparency=UI.ShopPanelTransparency;panel.BackgroundColor3=UI.Colors.Panel;panel.Visible=false;panel.Parent=gui
local title=UI.Text(panel,"",UDim2.new(1,-64,0,44),UDim2.fromOffset(12,6),20);title.Font=Enum.Font.GothamBold
local message=UI.Text(panel,"",UDim2.new(1,-24,0,30),UDim2.fromOffset(12,50),14)
local treasure=Instance.new("Frame");treasure.Name="ChestOffer";treasure.Size=UDim2.new(1,-24,0,132);treasure.Position=UDim2.fromOffset(12,88);treasure.BackgroundColor3=UI.Colors.Row;treasure.Parent=panel
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=treasure
local chestIcon=UI.Preview(treasure,"GoldChest");chestIcon.Size=UDim2.fromOffset(132,124);chestIcon.Position=UDim2.fromOffset(0,4)
local amount=UI.Text(treasure,"",UDim2.new(1,-148,0,54),UDim2.fromOffset(140,24),28);amount.Font=Enum.Font.GothamBold;amount.TextColor3=Color3.fromRGB(255,211,111)
local promise=UI.Text(treasure,"Sold to the first buyer",UDim2.new(1,-148,0,38),UDim2.fromOffset(140,76),15)
local current;local show
local function close()
 if current then remotes.MerchantRequest:FireServer("Close",current.Encounter) end
 current=nil;panel.Visible=false;player:SetAttribute("LocalMerchantActive",false);player:SetAttribute("LocalMerchantKind",nil)
end
UI.DismissOutside(panel,close)
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(close)
UI.Button(panel,"×",UDim2.fromOffset(40,40),UDim2.new(1,-46,0,6),close).Name="CloseMerchant"
local cards=Instance.new("Frame");cards.Name="Offers";cards.Size=UDim2.new(1,-24,0,120);cards.Position=UDim2.fromOffset(12,88);cards.BackgroundTransparency=1;cards.Parent=panel
local grid=Instance.new("UIGridLayout");grid.CellSize=UDim2.new(.5,-5,0,120);grid.CellPadding=UDim2.fromOffset(10,0);grid.SortOrder=Enum.SortOrder.LayoutOrder;grid.Parent=cards
local bread,breadText,breadPrice=UI.ShopTile(cards,"BuyPedlarBread","Bread",Color3.fromRGB(194,133,61),function()
 if current and current.Kind=="Pedlar" then remotes.MerchantRequest:FireServer("BuyBread",current.Encounter) end
end)
bread.LayoutOrder=1;breadPrice.RichText=true
breadText.Text="Bread\nRecover energy twice as fast for 1 minute."
local drinkText,drinkPrice;local drink
local function purchase()
 if current and current.CanBuy then
  current.CanBuy=false;remotes.MerchantRequest:FireServer("Buy",current.Encounter)
 end
end
drink,drinkText,drinkPrice=UI.ShopTile(cards,"BuyPedlarOffer",not Supplies.Features.Consumables and "TeleportCrystal" or "EnergyDrink",Color3.fromRGB(58,165,136),purchase)
drink.LayoutOrder=2;drinkPrice.RichText=true
drinkText.Text=not Supplies.Features.Consumables and "Teleport orb\n3 trips back to the market." or "Energy drink\n4 uses. Full energy recovery."
local torch,torchText,torchPrice=UI.ShopTile(cards,"BuyPedlarTorch","Torch",Color3.fromRGB(237,162,69),function()
 if current and current.Kind=="Pedlar" then remotes.MerchantRequest:FireServer("BuyTorch",current.Encounter) end
end)
torch.LayoutOrder=3;torchPrice.RichText=true
if not Supplies.Features.Consumables then torch.Visible=false;bread.Visible=false end
torchText.Text="Torch\n5 min in hand\nUp to 25 min placed"
local farmCards=Instance.new("ScrollingFrame")
farmCards.Name="WateringCans";farmCards.BackgroundTransparency=1;farmCards.BorderSizePixel=0
farmCards.Position=UDim2.fromOffset(12,88);farmCards.Size=UDim2.new(1,-24,1,-100)
farmCards.CanvasSize=UDim2.new();farmCards.AutomaticCanvasSize=Enum.AutomaticSize.Y
farmCards.ScrollBarThickness=5;farmCards.Visible=false;farmCards.Parent=panel
local farmGrid=Instance.new("UIGridLayout",farmCards)
farmGrid.CellPadding=UDim2.fromOffset(8,8);farmGrid.SortOrder=Enum.SortOrder.LayoutOrder
local farmRows={}
local farmEncounter
local farmCatalog=Supplies.Features.Crops and require(remotes.FarmCatalog)
local farmBag=Supplies.Features.Crops and player:WaitForChild("FarmBag")
local function farmOffers(gems)
 local trade=current.Trade
 if farmEncounter~=current.Encounter then
  farmEncounter=current.Encounter
  for _,entry in farmRows do entry.Row:Destroy() end
  table.clear(farmRows)
  local function add(key,isTrade,order)
   local can=Supplies.FarmWateringCans[key]
   local row,text,cost=UI.ShopTile(farmCards,isTrade and "CropTrade" or key,"WateringCan",nil,function()
    if current and current.Farm then remotes.MerchantRequest:FireServer(isTrade and "TradeCan" or "BuyCan",current.Encounter,key) end
   end,key)
   row.LayoutOrder=order
   local seconds=can.Duration
   local details=can.Uses.." uses • "..can.Multiplier.."× for "..(seconds%60==0 and seconds/60 .."m" or seconds.."s")
   text.Text=(isTrade and "Crop trade: " or "")..can.Name.."\n"..details
   cost.RichText=true
   table.insert(farmRows,{Row=row,Cost=cost,Can=can,Trade=isTrade})
  end
  if trade then add(trade.Can,true,0) end
  if current.HalfCan then add(current.HalfCan,false,1) end
  farmCards.CanvasPosition=Vector2.zero
 end
 local free=Progression.Capacity(player)-Rules.BagUsed(player)
 for _,entry in farmRows do
  local available
  if entry.Trade then
   local stock=farmBag:FindFirstChild("Produce:"..trade.Crop)
   local amount=stock and stock.Value or 0
   available=not trade.Claimed and amount>=trade.Count and free+trade.Count>=1
   entry.Cost.Text=trade.Claimed and "Traded this visit" or UI.Requirement(trade.Count.." "..farmCatalog.Crops[trade.Crop].Produce,amount<trade.Count)
  else
   local price=math.ceil(entry.Can.Gems/2)
   available=gems>=price and free>=1
   entry.Cost.Text=UI.GemText(tostring(price),gems<price).."  •  Half price"
  end
  UI.Affordability(entry.Row,entry.Cost,available)
 end
end
local buy=UI.Button(panel,"",UDim2.new(1,-24,0,54),UDim2.new(0,12,1,-68),purchase);buy.Name="BuyMerchantOffer"
local function layout()
 local viewport=gui.AbsoluteSize;if viewport.X<100 or viewport.Y<100 then return end
 local dwarf=current and current.Kind=="Dwarf"
 if current and current.Farm then
  local width=math.min(640,viewport.X-24)
  local height=math.min(520,viewport.Y-52)
  local columns=width>=500 and 2 or 1
  panel.Size=UDim2.fromOffset(width,height);panel.Position=UDim2.fromScale(.5,.5)
  panel.CloseMerchant.Position=UDim2.new(1,-46,0,6)
  farmGrid.CellSize=UDim2.fromOffset(math.floor((width-30-(columns-1)*8)/columns),80)
  farmGrid.FillDirectionMaxCells=columns
  local scale=panel:FindFirstChildOfClass("UIScale")
  if scale then scale.Scale=1 end
  return
 end
 local width=dwarf and 550 or math.min(800,viewport.X-24)
 local offers=Supplies.Features.Consumables and 3 or 1
 local columns=width>=560 and offers or 1
 local rows=math.ceil(offers/columns)
 local cardHeight=rows*120+(rows-1)*10
 local height=dwarf and 310 or 88+cardHeight+18
 panel.Size=UDim2.fromOffset(width,height)
 panel.Position=UDim2.new(.5,0,.5,dwarf and -45 or 0)
 panel.CloseMerchant.Position=dwarf and UDim2.new(1,-46,0,6) or UDim2.fromOffset(6,6)
 cards.Size=UDim2.new(1,-24,0,cardHeight)
 grid.CellSize=UDim2.fromOffset(math.floor((width-24-(columns-1)*10)/columns),120);grid.CellPadding=UDim2.fromOffset(10,10)
 grid.FillDirectionMaxCells=columns
 local scale=panel:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",panel)
 scale.Scale=math.min(1,(viewport.X-24)/width,(viewport.Y-110)/height)
end
show=function()
 if not current then return end
 local dwarf=current.Kind=="Dwarf";local definition=Config.Products[dwarf and "GoldChest" or not Supplies.Features.Consumables and "PedlarTeleportCrystal" or "PedlarEnergyDrink"]
 cards.Visible=not dwarf and not current.Farm;farmCards.Visible=current.Farm==true
 buy.Visible=dwarf;treasure.Visible=dwarf;amount.Text="◉ "..compact(current.Amount or 0).." gold coins"
 title.Text=dwarf and "BORIN • GOLD TRADER" or "PIP • TRAVELLING PEDLAR"
 local gems=player:GetAttribute("Gems") or 0
 local short=gems<definition.GemPrice
 message.Text=UI.WalletText(compact(player.leaderstats.Cash.Value),compact(gems)).."  •  Bag "..Rules.BagUsed(player).."/"..Progression.Capacity(player)
 if current.Farm then farmOffers(gems);layout();return end
 current.CanBuy=not current.Reserved
 local caption=current.Reserved and "Another miner is claiming this chest" or "Buy for "..UI.GemText(compact(definition.GemPrice),short)
 buy.Text=caption;buy.BackgroundColor3=current.CanBuy and UI.Colors.Accent or UI.Colors.Row
 if not dwarf and Supplies.Features.Consumables then
  local coal=Supplies.Torch.Coal/2;local gold=Supplies.Torch.Price/2
  torchPrice.Text="<s>◉ "..Supplies.Torch.Price.." +"..Supplies.Torch.Coal.." Coal</s>\n"..UI.Requirement("◉ "..gold,player.leaderstats.Cash.Value<gold).." +"..UI.Requirement(coal.." Coal",player.Inventory.Coal.Value+player.Warehouse.Coal.Value<coal)
  local available=player.Inventory.Coal.Value+player.Warehouse.Coal.Value
  UI.Affordability(torch,torchPrice,player.leaderstats.Cash.Value>=gold and available>=coal and Rules.BagUsed(player)-math.min(coal,player.Inventory.Coal.Value)+1<=Progression.Capacity(player))
  breadPrice.Text="<s>◉ "..Supplies.Bread.Price.."</s>  "..UI.Requirement("◉ "..(Supplies.Bread.Price/2),player.leaderstats.Cash.Value<Supplies.Bread.Price/2)
  UI.Affordability(bread,breadPrice,player.leaderstats.Cash.Value>=Supplies.Bread.Price/2,Supplies.Bread.RequiredLevel,Progression.PlayerLevel(player))
  local regular=Config.Products.EnergyDrink
  drinkPrice.Text="<s>"..UI.GemText(compact(regular.GemPrice)).."</s>  "..UI.GemText(compact(definition.GemPrice),short)
  UI.Affordability(drink,drinkPrice,current.CanBuy==true)
 elseif not dwarf then
  drinkPrice.Text="<s>"..UI.GemText(compact(Config.Products.TeleportCrystal.GemPrice)).."</s>  "..UI.GemText(compact(definition.GemPrice),short)
  UI.Affordability(drink,drinkPrice,not short)
 end
 layout()
end
UI.Responsive(gui,function(small) title.TextSize=small and 16 or 20;layout() end)
remotes.MerchantDialogue.OnClientEvent:Connect(function(action,offer)
 if action=="Close" then
  if current and current.Encounter==offer.Encounter then current=nil;panel.Visible=false;player:SetAttribute("LocalMerchantActive",false);player:SetAttribute("LocalMerchantKind",nil) end
 elseif action=="Open" or action=="Update" then
  current=offer;panel.Visible=true;player:SetAttribute("LocalMerchantKind",offer.Kind);player:SetAttribute("LocalMerchantActive",true);show()
 end
end)
remotes.Feedback.OnClientEvent:Connect(function() if current then show() end end)
player.CharacterRemoving:Connect(close)
local bagAttributes={Torches=true,EnergyDrinks=true,Bread=true,TeleportCrystals=true,SpannerUses=true,BagCapacity=true,SecondPouchOwned=true,SecondBagLevel=true,SecondPouchRank=true}
player:GetAttributeChangedSignal("Gems"):Connect(function() if current then show() end end)
player.AttributeChanged:Connect(function(name) if current and bagAttributes[name] then show() end end)
for _,folder in {player:WaitForChild("Inventory"),player:WaitForChild("Miners"),player:WaitForChild("Pickaxes")} do
 local function added(value)
  if value:IsA("ValueBase") then value.Changed:Connect(function() if current then show() end end) end
  if current then show() end
 end
 for _,value in folder:GetChildren() do added(value) end
 folder.ChildAdded:Connect(added);folder.ChildRemoved:Connect(function() if current then show() end end)
end
if farmBag then
 for _,stock in farmBag:GetChildren() do stock.Changed:Connect(function() if current and current.Farm then show() end end) end
 for _,key in Supplies.FarmWateringOrder do
  player:GetAttributeChangedSignal(key):Connect(function() if current and current.Farm then show() end end)
 end
end
for _,value in {player:WaitForChild("Warehouse"):WaitForChild("Coal"),player:WaitForChild("leaderstats"):WaitForChild("Cash")} do
 value.Changed:Connect(function() if current then show() end end)
end
