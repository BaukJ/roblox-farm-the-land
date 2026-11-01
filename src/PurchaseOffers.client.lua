-- Convenient offers; only Roblox receipts on the server award purchases.
local player=game.Players.LocalPlayer
local Marketplace=game:GetService("MarketplaceService")
local Input=game:GetService("UserInputService")
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local Config=require(mining.CommerceConfig)
local Offers=require(mining.CommerceRules)
local Progression=require(mining.Progression)
local Rules=require(mining.Rules)
local exact=require(mining.NumberFormat).Exact
local interface=player:WaitForChild("PlayerGui"):WaitForChild("GameInterface")
local event=Instance.new("BindableEvent");event.Name="OpenPurchaseOffers";event.Parent=interface
local gui=Instance.new("ScreenGui");gui.Name="PurchaseOffers";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=105;gui.Enabled=false;gui.Parent=player.PlayerGui
local shade=Instance.new("TextButton");shade.Name="Backdrop";shade.Text="";shade.AutoButtonColor=false;shade.Modal=true;shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Parent=gui
local panel=Instance.new("Frame");panel.Name="Card";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.BackgroundColor3=Color3.fromRGB(30,49,57);panel.Parent=shade
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,14)
local border=Instance.new("UIStroke");border.Color=Color3.fromRGB(192,155,79);border.Thickness=1.5;border.Parent=panel
local title=UI.Text(panel,"",UDim2.new(1,-72,0,28),UDim2.fromOffset(20,12),20);title.TextColor3=Color3.fromRGB(248,211,119)
local subtitle=UI.Text(panel,"",UDim2.new(1,-40,0,25),UDim2.fromOffset(20,43),13)
local rows=Instance.new("Frame");rows.Name="Offers";rows.BackgroundTransparency=1;rows.Position=UDim2.fromOffset(16,78);rows.Size=UDim2.new(1,-32,1,-122);rows.Parent=panel
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,10);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=rows
local foot=UI.Text(panel,"",UDim2.new(1,-32,0,27),UDim2.new(0,16,1,-36),12);foot.TextWrapped=true
local kind;local cards={};local prices={}
local function close()
 if not gui.Enabled then return end
 gui.Enabled=false;kind=nil;player:SetAttribute("LocalGiftActive",false)
end
UI.DismissOutside(panel,close)
UI.Button(panel,"×",UDim2.fromOffset(34,34),UDim2.new(1,-44,0,10),close)
local closeEvent=Instance.new("BindableEvent");closeEvent.Name="ClosePurchaseOffers";closeEvent.Parent=interface;closeEvent.Event:Connect(close)
local function toast(message)
 local t=interface:FindFirstChild("LocalToast");if t then t:Fire(message) end
end
local function refresh()
 if not gui.Enabled then return end
 for _,entry in cards do
  local definition=Config.Products[entry.Kind]
  if kind=="Coins" then
   local amount=math.max(player:GetAttribute(entry.Kind.."OfferFloor") or 0,Offers.ShopChestGold(Progression.PlayerLevel(player),entry.Kind))
   entry.Amount.Text="◉ "..exact(amount).." gold coins"
  else entry.Amount.Text=definition.Crystals..(definition.Crystals==1 and " orb • 3 charges" or " orbs • 3 charges each") end
  local info=prices[definition.Id]
  if info and info.IconImageAssetId and info.IconImageAssetId>0 then entry.Art.Image="rbxassetid://"..info.IconImageAssetId;entry.Art.Visible=true;entry.View.Visible=false end
  entry.Price.Text=info and info.IsForSale and info.PriceInRobux and "Buy • \u{E002} "..exact(info.PriceInRobux) or info==false and "Checking price…" or "Price unavailable"
 end
end
local function open(selection)
 if selection~="Coins" and selection~="Orbs" or gui.Enabled or not player:GetAttribute("ProfileReady") then return end
 if player:GetAttribute("LocalBagOpen") then interface.ToggleBag:Fire();task.defer(open,selection);return end
 for _,flag in {"LocalShopActive","LocalMerchantActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalTutorialActive","LocalSettingsActive","LocalDebugEnabled","Teleporting"} do if player:GetAttribute(flag) then return end end
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if not humanoid or humanoid.Health<=0 then return end
 if selection=="Orbs" and Rules.BagUsed(player)>=Progression.Capacity(player) then toast("Your bag is full. Make room for a village teleport orb.");return end
 kind=selection;cards={}
 for _,child in rows:GetChildren() do if child~=layout then child:Destroy() end end
 title.Text=kind=="Coins" and "CHESTS OF GOLD" or "VILLAGE TELEPORT ORBS"
 subtitle.Text=kind=="Coins" and "A little treasure for your mining empire." or "A little magic to carry you home."
 foot.Text=kind=="Coins" and "Gold goes straight into your coin balance." or "Added to your bag. Any orbs that won't fit await pickup at the item shop."
 for i,id in ipairs(kind=="Coins" and {"SmallCoinChest","LargeCoinChest"} or {"TeleportCrystal","TeleportCrystalPack"}) do
  local definition=Config.Products[id]
  local row=UI.Button(rows,"",UDim2.new(1,0,.5,-5),nil,function()
   if kind=="Orbs" and Rules.BagUsed(player)>=Progression.Capacity(player) then toast("Your bag is full. Make room for a village teleport orb.");return end
   local info=prices[definition.Id]
   if not info or not info.IsForSale or not info.PriceInRobux then toast("The price is still loading. Please try again.");return end
   close();mining.ShopRequest:FireServer(id)
  end)
  row.Name=id;row.LayoutOrder=i;row.BackgroundColor3=Color3.fromRGB(43,64,68)
  local view=UI.Preview(row,kind=="Coins" and "GoldChest" or "TeleportCrystal",Color3.fromRGB(227,183,75));view.Size=UDim2.new(0,76,1,-12);view.Position=UDim2.fromOffset(5,6);view.Active=false
  if kind=="Orbs" then view.CurrentCamera.FieldOfView=28 end
  local art=Instance.new("ImageLabel");art.Name="ProductArtwork";art.BackgroundTransparency=1;art.Size=view.Size;art.Position=view.Position;art.ScaleType=Enum.ScaleType.Fit;art.Visible=false;art.Parent=row
  local name=UI.Text(row,kind=="Orbs" and "Village teleport orb" or definition.Name,UDim2.new(1,-103,0,24),UDim2.fromOffset(92,5),14);name.TextXAlignment=Enum.TextXAlignment.Left
  local amount=UI.Text(row,"",UDim2.new(1,-103,0,28),UDim2.fromOffset(92,30),17);amount.TextXAlignment=Enum.TextXAlignment.Left;amount.TextColor3=Color3.fromRGB(255,215,112)
  amount.TextWrapped=false;amount.TextScaled=true
  local textLimit=Instance.new("UITextSizeConstraint");textLimit.MinTextSize=12;textLimit.MaxTextSize=17;textLimit.Parent=amount
  local price=UI.Text(row,"",UDim2.new(1,-103,0,22),UDim2.new(0,92,1,-26),14);price.TextXAlignment=Enum.TextXAlignment.Left
  table.insert(cards,{Kind=id,Amount=amount,Price=price,Art=art,View=view})
  if prices[definition.Id]==nil then
   prices[definition.Id]=false
   task.spawn(function()
    local ok,result=pcall(Marketplace.GetProductInfoAsync,Marketplace,definition.Id,Enum.InfoType.Product)
    prices[definition.Id]=ok and result or {};refresh()
   end)
  end
 end
 gui.Enabled=true;player:SetAttribute("LocalGiftActive",true);refresh()
end
event.Event:Connect(open)
UI.Responsive(gui,function(_,viewport)
 panel.Size=UDim2.fromOffset(math.min(580,viewport.X-28),math.min(370,viewport.Y-62))
 title.TextSize=viewport.X<400 and 16 or 20
end)
Input.InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.Escape then close() end end)
for _,attribute in {"XP","SmallCoinChestOfferFloor","LargeCoinChestOfferFloor"} do player:GetAttributeChangedSignal(attribute):Connect(refresh) end
player:GetAttributeChangedSignal("ProfileReady"):Connect(function() if not player:GetAttribute("ProfileReady") then close() end end)
player.CharacterRemoving:Connect(close)
