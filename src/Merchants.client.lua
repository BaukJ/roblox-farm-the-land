local Players=game:GetService("Players")
local Marketplace=game:GetService("MarketplaceService")
local RunService=game:GetService("RunService")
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
local treasure=Instance.new("Frame");treasure.Name="ChestOffer";treasure.Size=UDim2.new(1,-24,0,132);treasure.Position=UDim2.fromOffset(12,60);treasure.BackgroundColor3=UI.Colors.Row;treasure.Parent=panel
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=treasure
local chestIcon=UI.Preview(treasure,"GoldChest");chestIcon.Size=UDim2.fromOffset(132,124);chestIcon.Position=UDim2.fromOffset(0,4)
local amount=UI.Text(treasure,"",UDim2.new(1,-148,0,54),UDim2.fromOffset(140,24),28);amount.Font=Enum.Font.GothamBold;amount.TextColor3=Color3.fromRGB(255,211,111)
local promise=UI.Text(treasure,"Sold to the first buyer",UDim2.new(1,-148,0,38),UDim2.fromOffset(140,76),15)
local current;local prices={};local show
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
drink,drinkText,drinkPrice=UI.ShopTile(cards,"BuyPedlarDrink","EnergyDrink",Color3.fromRGB(58,165,136),purchase)
drink.LayoutOrder=2;drinkPrice.RichText=true
drinkText.Text="Energy drink\n4 uses. Full energy recovery."
local torch,torchText,torchPrice=UI.ShopTile(cards,"BuyPedlarTorch","Torch",Color3.fromRGB(237,162,69),function()
 if current and current.Kind=="Pedlar" then remotes.MerchantRequest:FireServer("BuyTorch",current.Encounter) end
end)
torch.LayoutOrder=3;torchPrice.RichText=true
torchText.Text="Torch\n5 min in hand\nUp to 25 min placed"
local buy=UI.Button(panel,"",UDim2.new(1,-24,0,54),UDim2.new(0,12,1,-68),purchase);buy.Name="BuyMerchantOffer"
local function layout()
 local viewport=gui.AbsoluteSize;if viewport.X<100 or viewport.Y<100 then return end
 local dwarf=current and current.Kind=="Dwarf"
 local width=dwarf and 550 or math.min(800,viewport.X-24)
 local columns=width>=560 and 3 or 1
 local rows=math.ceil(3/columns)
 local cardHeight=rows*120+(rows-1)*10
 local height=dwarf and 290 or 88+cardHeight+18
 panel.Size=UDim2.fromOffset(width,height)
 panel.Position=UDim2.new(.5,0,.5,dwarf and -45 or 0)
 panel.CloseMerchant.Position=dwarf and UDim2.new(1,-46,0,6) or UDim2.fromOffset(6,6)
 cards.Size=UDim2.new(1,-24,0,cardHeight)
 grid.CellSize=UDim2.fromOffset(math.floor((width-24-(columns-1)*10)/columns),120);grid.CellPadding=UDim2.fromOffset(10,10)
 grid.FillDirectionMaxCells=columns
 local scale=panel:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",panel)
 scale.Scale=math.min(1,(viewport.X-24)/width,(viewport.Y-110)/height)
end
local function priceFor(definition)
 local info=prices[definition.Id]
 if definition.Id>0 and info==nil then
  prices[definition.Id]=false
  task.spawn(function()
   local ok,result=pcall(Marketplace.GetProductInfoAsync,Marketplace,definition.Id,Enum.InfoType.Product)
   prices[definition.Id]=ok and result or {};if current then show() end
  end)
 end
 return info
end
show=function()
 if not current then return end
 local dwarf=current.Kind=="Dwarf";local definition=Config.Products[dwarf and "GoldChest" or "PedlarEnergyDrink"]
 cards.Visible=not dwarf;buy.Visible=dwarf;treasure.Visible=dwarf;message.Visible=not dwarf;amount.Text="◉ "..compact(current.Amount or 0).." gold coins"
 title.Text=dwarf and "BORIN • GOLD TRADER" or "PIP • TRAVELLING PEDLAR"
 message.Text="◉ "..compact(player.leaderstats.Cash.Value).."  •  Bag "..Rules.BagUsed(player).."/"..Progression.Capacity(player)
 local info=priceFor(definition)
 local preview=definition.Id==0 and RunService:IsStudio()
 current.CanBuy=(preview or info and info.IsForSale~=false and typeof(info.PriceInRobux)=="number") and not current.Reserved
 local caption
 if current.Reserved then caption=current.Buyer and "Finish your purchase to claim the chest" or "Another miner is claiming this chest"
 elseif preview then caption="Studio preview • no Robux charged"
 elseif definition.Id==0 then caption="Coming soon • \u{E002} "..definition.Price
 elseif info then caption=info.IsForSale~=false and info.PriceInRobux and "Buy for \u{E002} "..compact(info.PriceInRobux) or "Currently unavailable"
 else caption="Checking Roblox price…" end
 buy.Text=caption;buy.BackgroundColor3=current.CanBuy and UI.Colors.Accent or UI.Colors.Row
 if not dwarf then
  local coal=Supplies.Torch.Coal/2;local gold=Supplies.Torch.Price/2
  torchPrice.Text="<s>◉ "..Supplies.Torch.Price.." +"..Supplies.Torch.Coal.." Coal</s>\n"..UI.Requirement("◉ "..gold,player.leaderstats.Cash.Value<gold).." +"..UI.Requirement(coal.." Coal",player.Inventory.Coal.Value+player.Warehouse.Coal.Value<coal)
  local available=player.Inventory.Coal.Value+player.Warehouse.Coal.Value
  UI.Affordability(torch,torchPrice,player.leaderstats.Cash.Value>=gold and available>=coal and Rules.BagUsed(player)-math.min(coal,player.Inventory.Coal.Value)+1<=Progression.Capacity(player))
  breadPrice.Text="<s>◉ "..Supplies.Bread.Price.."</s>  "..UI.Requirement("◉ "..(Supplies.Bread.Price/2),player.leaderstats.Cash.Value<Supplies.Bread.Price/2)
  UI.Affordability(bread,breadPrice,player.leaderstats.Cash.Value>=Supplies.Bread.Price/2,Supplies.Bread.RequiredLevel,Progression.PlayerLevel(player))
  local regular=priceFor(Config.Products.EnergyDrink)
  drinkPrice.Text=info and info.PriceInRobux and regular and regular.PriceInRobux and "<s>\u{E002} "..compact(regular.PriceInRobux).."</s>  \u{E002} "..compact(info.PriceInRobux) or caption
  UI.Affordability(drink,drinkPrice,current.CanBuy==true)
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
player.AttributeChanged:Connect(function(name) if current and bagAttributes[name] then show() end end)
for _,folder in {player:WaitForChild("Inventory"),player:WaitForChild("Miners"),player:WaitForChild("Pickaxes")} do
 local function added(value)
  if value:IsA("ValueBase") then value.Changed:Connect(function() if current then show() end end) end
  if current then show() end
 end
 for _,value in folder:GetChildren() do added(value) end
 folder.ChildAdded:Connect(added);folder.ChildRemoved:Connect(function() if current then show() end end)
end
for _,value in {player:WaitForChild("Warehouse"):WaitForChild("Coal"),player:WaitForChild("leaderstats"):WaitForChild("Cash")} do
 value.Changed:Connect(function() if current then show() end end)
end
