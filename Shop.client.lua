local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local player=Players.LocalPlayer
local remotes=game.ReplicatedStorage.Mining
local Config=require(remotes.Config)
local CommerceConfig=require(remotes.CommerceConfig)
local Rules=require(remotes.Rules)
local Access=require(remotes.AccessRules)
local BinItems=require(remotes.BinItems)
local Progression=require(remotes.Progression)
local UI=require(remotes.UI)
local compact=require(remotes.NumberFormat).Compact
local BagModel=require(remotes.BagModel)
local farmMode=Config.Features.Crops==true
local FarmCatalog=farmMode and require(remotes.FarmCatalog)
local FarmView=farmMode and require(remotes.FarmShopView)
local farmBag=farmMode and player:WaitForChild("FarmBag")
local shopPage,saleCrop,itemPage,upgradePage
local upgradePages=Config.UpgradeStall and Config.UpgradeStall.Pages
local MinerPreview=require(remotes.MinerPreview)
local StarterGui=game:GetService("StarterGui")
local hiddenCore={}
local function menuCore(active)
 for _,kind in ipairs({Enum.CoreGuiType.Chat,Enum.CoreGuiType.PlayerList}) do
  if active and hiddenCore[kind]==nil then
   local ok,enabled=pcall(StarterGui.GetCoreGuiEnabled,StarterGui,kind)
   if ok then hiddenCore[kind]=enabled; pcall(StarterGui.SetCoreGuiEnabled,StarterGui,kind,false) end
  elseif not active and hiddenCore[kind]~=nil then
   local enabled=hiddenCore[kind]
   pcall(StarterGui.SetCoreGuiEnabled,StarterGui,kind,enabled); hiddenCore[kind]=nil
  end
 end
end
local bag=player:WaitForChild("Inventory")
local warehouse=player:WaitForChild("Warehouse")
local miners=player:WaitForChild("Miners")
local placements=player:WaitForChild("Placements")
local picks=player:WaitForChild("Pickaxes")
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gui=Instance.new("ScreenGui"); gui.Name="GameInterface"; gui.IgnoreGuiInset=true; gui.ResetOnSpawn=false; gui.DisplayOrder=20; gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame"); panel.Name="MainPanel"; panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.43)
panel.Size=UDim2.fromScale(.92,.72); panel.BackgroundTransparency=UI.ShopPanelTransparency;panel.BackgroundColor3=UI.Colors.Panel; panel.Visible=false; panel.Parent=gui
local limits=Instance.new("UISizeConstraint"); limits.MaxSize=Vector2.new(1400,1100); limits.Parent=panel
local title=UI.Text(panel,"",UDim2.new(1,-76,0,24),UDim2.fromOffset(12,4),20); title.Font=Enum.Font.GothamBold;title.Name="ShopHeading"
local balances=UI.Text(panel,"",UDim2.new(1,-76,0,18),UDim2.fromOffset(12,28),12);balances.Name="ShopBalances"
local body=UI.Scroll(panel,UDim2.new(1,-24,1,-134),UDim2.fromOffset(12,50))
local footer=Instance.new("Frame"); footer.Name="Footer"; footer.Size=UDim2.new(1,-24,0,72); footer.Position=UDim2.new(0,12,1,-80); footer.BackgroundTransparency=1; footer.Parent=panel
local toast=UI.Text(gui,"",UDim2.fromOffset(24,38),UDim2.new(.5,0,0,50),16)
toast.AnchorPoint=Vector2.new(.5,0)
toast.AutomaticSize=Enum.AutomaticSize.Y;toast.Name="Toast";toast.ZIndex=20;toast.Visible=false;toast.BackgroundColor3=UI.Colors.Panel;toast.BackgroundTransparency=.25
Instance.new("UICorner",toast).CornerRadius=UDim.new(0,10)
local toastPadding=Instance.new("UIPadding",toast);toastPadding.PaddingLeft=UDim.new(0,12);toastPadding.PaddingRight=UDim.new(0,12);toastPadding.PaddingTop=UDim.new(0,5);toastPadding.PaddingBottom=UDim.new(0,5)
local warningToast=toast:Clone();warningToast.Name="WarningToast";warningToast.BackgroundColor3=Color3.fromRGB(185,35,40);warningToast.BackgroundTransparency=0;warningToast.TextColor3=Color3.new(1,1,1);warningToast.ZIndex=21;warningToast.Parent=gui
local TextService=game:GetService("TextService")
local function fitNotification(label)
 local width=TextService:GetTextSize(label.ContentText,label.TextSize,label.Font,Vector2.new(100000,100000)).X
 local maxWidth=math.max(24,math.min(600,gui.AbsoluteSize.X-24))
 label.Size=UDim2.fromOffset(math.min(maxWidth,math.ceil(width)+24),toast.Size.Y.Offset)
end
for _,label in {toast,warningToast} do
 label:GetPropertyChangedSignal("ContentText"):Connect(function() fitNotification(label) end)
 label:GetPropertyChangedSignal("TextSize"):Connect(function() fitNotification(label) end)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitNotification(toast);fitNotification(warningToast) end)
local function positionWarning()
 warningToast.TextSize=toast.TextSize;fitNotification(warningToast)
 warningToast.Position=toast.Position+UDim2.fromOffset(0,toast.AbsoluteSize.Y+8)
end
toast:GetPropertyChangedSignal("AbsoluteSize"):Connect(positionWarning)
toast:GetPropertyChangedSignal("Position"):Connect(positionWarning)
toast:GetPropertyChangedSignal("TextSize"):Connect(positionWarning)
positionWarning()
local spotHint=UI.Text(gui,"",UDim2.fromOffset(260,50),UDim2.new(1,-275,.7,0),16)
local mode,nearShop,nearSpot,selectedSpot,picker,benchMode,activeBin
local dismissedShop,sellSource,transferSelection,binPage
local selection={}
for _,id in ipairs(Config.InventoryOreOrder) do selection[id]=0 end
local build={Head="H1",Engine="E1",Basket="B1",Frame="F1"}
local componentPopup
local minerPage,editingMiner,construction,confirmSell
local showToast
local pickaxeStats,cropDetails,farmersLocked
local refreshers={}
local render,open
local levelLock,lockTitle,lockMessage=UI.LevelLock(gui,function() benchMode=nil;dismissedShop=nearShop;open(nil) end)
local close=UI.Button(panel,"×",UDim2.fromOffset(40,40),UDim2.new(1,-46,0,4),function()
 benchMode=nil;dismissedShop=nearShop;open(nil)
end);close.Name="CloseShop";close.TextSize=24
local upgradeBase=Color3.fromRGB(49,69,66)
local warehouseUpgrades=UI.Button(panel,"Upgrades",UDim2.fromOffset(92,36),UDim2.new(1,-146,0,6),function()
 open(mode=="Warehouse" and "WarehouseUpgrades" or "Warehouse")
end)
warehouseUpgrades.Name="WarehouseUpgrades";warehouseUpgrades.Visible=false;warehouseUpgrades.TextSize=14
local upgradeGlow=Instance.new("UIStroke",warehouseUpgrades)
upgradeGlow.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
upgradeGlow.Color=Color3.fromRGB(238,201,126);upgradeGlow.Thickness=2;upgradeGlow.Enabled=false
UI.DismissOutside(panel,function()
 if pickaxeStats or cropDetails then return end
 benchMode=nil;dismissedShop=nearShop;open(nil)
end)
UI.Responsive(gui,function(small)
 panel.Position=UDim2.fromScale(.5,.5)
 panel.Size=UDim2.new(.96,0,1,-16)
 title.TextSize=small and 14 or 18
 toast.Size=UDim2.fromOffset(toast.Size.X.Offset,small and 34 or 44)
 toast.Position=UDim2.new(.5,0,0,UI.HUDLayout(gui.AbsoluteSize).ToastY);toast.TextSize=small and 16 or 20
 fitNotification(toast);positionWarning()
 if render then render() end
end)
local farmSellAction,activeFarmPrompt
local sellHeld=false
local sellStarted=0
local sellTotal=0
local sellUnits=0
local titles={Farmers="FARMERS",SharedBin="RUBBISH BIN",Pickaxes="PICKAXE SHOP",Upgrades="ITEM SHOP",Temple="TEMPLE",Sell="SELL ORE",Warehouse="WAREHOUSE",WarehouseUpgrades="WAREHOUSE",Miners="MINERS WORKSHOP",Inventory="BAG",Spot="MINER SPOT"}
local refresh
local function updateHeader()
 local inset=mode=='SharedBin' and gui.AbsoluteSize.X<600 and 144 or 12
 local warehousePage=mode=="Warehouse" or mode=="WarehouseUpgrades"
 warehouseUpgrades.Visible=warehousePage
 warehouseUpgrades.Text=mode=="WarehouseUpgrades" and "Storage" or "Upgrades"
 if warehousePage then
  local level=Progression.PlayerLevel(player)
  local spaceReady=Progression.Level(player,"WarehouseCapacity")<Config.Upgrades.WarehouseCapacity.MaxLevel
   and level>=Progression.UpgradeRequiredLevel(player,"WarehouseCapacity")
  local shelvesReady=not player:GetAttribute("DoubleShelvesOwned")
  local pulse=.5+.5*math.sin(os.clock()*4)
  local dropOffReady=Access.Allowed(level,"OreDropOff") and not player:GetAttribute("OreDropOffOwned")
  local glowing=mode=="Warehouse" and (spaceReady or shelvesReady or dropOffReady)
  upgradeGlow.Enabled=glowing==true
  upgradeGlow.Transparency=.1+.5*pulse
  warehouseUpgrades.BackgroundColor3=glowing and upgradeBase:Lerp(Color3.fromRGB(156,115,42),.55+.25*pulse) or upgradeBase
 end
 title.Position=UDim2.fromOffset(inset,4);title.Size=UDim2.new(1,-inset-(warehousePage and 140 or 64),0,24)
 balances.Position=UDim2.fromOffset(inset,28);balances.Size=UDim2.new(1,-inset-(warehousePage and 140 or 64),0,18)
 if mode then
  local wallet=UI.WalletText(farmMode and FarmCatalog.FormatCoins(cash.Value) or compact(cash.Value),compact(player:GetAttribute("Gems") or 0))
  title.Text=farmMode and (mode=="Pickaxes" and "BUY" or mode=="Temple" and "UPGRADES" or mode=="Items" and (itemPage=="WateringCans" and "WATERING CANS" or itemPage=="Food" and "FOOD" or itemPage=="Clearing" and "CLEARING" or "ITEMS") or mode=="Sell" and "SELL" or mode=="Jingles" and "JINGLES' SHOP") or titles[mode] or mode
  if mode=="Temple" and upgradePage then title.Text=upgradePages[upgradePage].Title:upper() end
  if farmMode and mode=="Jingles" then wallet=FarmView.CandyCanes(player:GetAttribute("CandyCanes") or 0) end
  balances.Text=wallet.."  •  Bag "..compact(Rules.BagUsed(player)).."/"..compact(Progression.Capacity(player))
 end
end
local refreshQueued=false
refresh=function()
 if not mode or refreshQueued then return end
 refreshQueued=true
 task.defer(function()
  refreshQueued=false
  if not mode then return end
  updateHeader()
  for _,fn in ipairs(refreshers) do fn() end
 end)
end
local function request(category,id,key) remotes.ShopRequest:FireServer(category,id,key) end
local function labelRow(text,height)
 local row=UI.Row(body,height or 52); UI.Text(row,text,UDim2.new(1,-12,1,0),UDim2.fromOffset(6,0)); return row
end
local function emptyFooter() for _,v in ipairs(footer:GetChildren()) do v:Destroy() end end
local function watch(fn) table.insert(refreshers,fn); fn() end
local function quoteText(quote,separator,shortFrame)
 local costs={UI.Requirement("◉ "..compact(quote.Cash),cash.Value<quote.Cash)}
 for _,ore in ipairs(Config.InventoryOreOrder) do
  local n=quote.Ores[ore] or 0
  local available=bag[ore].Value+warehouse[ore].Value
  if n>0 then table.insert(costs,UI.Requirement(ore.." "..compact(math.min(n,available)).."/"..compact(n),available<n)) end
 end
 local frames=quote.DoubleFrames or 0
 if frames>0 then
  local available=player:GetAttribute("DoubleFrames") or 0
  table.insert(costs,UI.Requirement(frames.." double frame"..(frames==1 and "" or "s")..(shortFrame and "" or " ("..available.." available)"),available<frames))
 end
 return table.concat(costs,separator or " • ")
end
local function gemPrice(definition)
 return UI.GemText(compact(definition.GemPrice),(player:GetAttribute("Gems") or 0)<definition.GemPrice)
end
local function doubleFramePrice()
 return gemPrice(CommerceConfig.Products.DoubleFrame)
end
local function minerCost(q) return quoteText(q," + ",true) end
local function affordable(quote,ignoreLevel)
 if not ignoreLevel and Progression.PlayerLevel(player)<(quote.RequiredLevel or 1) then return false end
 if cash.Value<quote.Cash or (player:GetAttribute("DoubleFrames") or 0)<(quote.DoubleFrames or 0) then return false end
 for ore,n in pairs(quote.Ores) do if bag[ore].Value+warehouse[ore].Value<n then return false end end
 return true
end
local function tileGrid(height)
 return UI.ShopGrid(body,height)
end
local function positionTileArt(picture,centered)
 picture.AnchorPoint=centered and Vector2.new(.5,0) or Vector2.zero
 picture.Position=centered and UDim2.new(.5,0,0,4) or UDim2.fromOffset(2,10)
 picture.Size=centered and UDim2.new(1,-20,0,70) or UDim2.fromOffset(48,62)
end
local function tile(grid,name,icon,color,callback,variant,customArt)
 local row,text,cost=UI.ShopTile(grid,name,icon,color,callback,variant)
 if customArt then FarmView.UpgradeArt(row,customArt) end
 local itemShop=farmMode and mode=="Items" or not farmMode and mode=="Upgrades"
 if itemShop or farmMode and mode=="Temple" then
  local picture=row:FindFirstChildWhichIsA("ViewportFrame")
  if picture then positionTileArt(picture,true) end
  text.Position=UDim2.new(0,4,0,76)
  text.Size=UDim2.new(1,-8,0,44)
  text.TextSize=13
  text.TextXAlignment=Enum.TextXAlignment.Center
  text.TextYAlignment=Enum.TextYAlignment.Center
  text.TextScaled=true
  local limit=Instance.new("UITextSizeConstraint",text)
  limit.MinTextSize=10
  limit.MaxTextSize=13
  cost.Position=UDim2.new(0,4,1,-26)
  cost.Size=UDim2.new(1,-8,0,22)
  cost.TextXAlignment=Enum.TextXAlignment.Center
 end
 return row,text,cost
end
local function closeCropDetails()
 if not cropDetails then return end
 cropDetails:Destroy()
 cropDetails=nil
 panel.Interactable=true
end
local function showCropDetails(crop,fromShop,equipmentKey)
 if cropDetails then return end
 panel.Interactable=false
 local buy=fromShop and function()
  if crop then request("FarmSeed",crop.Id)
  elseif Config.FarmClearingTools[equipmentKey] then request("BuyFarmClearingTool",equipmentKey)
  else request("BuyWateringCan",equipmentKey) end
 end or nil
 cropDetails=FarmView.Details(gui,player,crop,buy,closeCropDetails,nil,equipmentKey)
end
local function showItemInfo(crop,key)
 showCropDetails(crop,false,key)
end
local function showShopItemInfo(crop,key)
 showCropDetails(crop,true,key)
end
local function closePickaxeStats()
 if not pickaxeStats then return end
 pickaxeStats:Destroy()
 pickaxeStats=nil
 panel.Interactable=true
end
local function showPickaxeStats(id,spec,remaining,wholeMiner)
 if pickaxeStats then return end
 local pick=spec and Config.Heads[spec.Head] or Config.Pickaxes[id]
 local shade=Instance.new("Frame")
 shade.Name="PickaxeStats";shade.Size=UDim2.fromScale(1,1);shade.Active=true
 shade.BackgroundColor3=Color3.new();shade.BackgroundTransparency=.35;shade.ZIndex=50;shade.Parent=gui
 pickaxeStats=shade
 panel.Interactable=false

 local card=UI.Row(shade,0)
 card.Name="Card";card.Active=true;card.AnchorPoint=Vector2.new(.5,.5)
 local inBag=mode=="Inventory"
 card.Position=UDim2.new(.5,0,.5,inBag and -47 or 0)
 card.Size=UDim2.new(1,-24,1,inBag and -110 or -24)
 card.BackgroundColor3=UI.Colors.Panel;card.ZIndex=51
 local limits=Instance.new("UISizeConstraint",card);limits.MaxSize=Vector2.new(420,610)
 local closeStats=UI.Button(card,"×",UDim2.fromOffset(36,36),UDim2.new(1,-56,0,6),closePickaxeStats)
 closeStats.Name="CloseStats";closeStats.TextSize=23

 local scroll=UI.Scroll(card,UDim2.new(1,-24,1,-20),UDim2.fromOffset(12,12))
 scroll.Name="StatsScroll";scroll.Active=true;scroll.ScrollingDirection=Enum.ScrollingDirection.Y
 local layout=scroll:FindFirstChildOfClass("UIListLayout")
 layout.Padding=UDim.new(0,4);layout.HorizontalAlignment=Enum.HorizontalAlignment.Center
 local icon=spec and UI.Row(scroll,68) or UI.Preview(scroll,"Pickaxe",pick.Color,id)
 if spec then
  local component;if not wholeMiner then component="Head" end
  MinerPreview.Thumbnail(icon,spec,component)
 end
 icon.Name="PickaxeIcon";icon.Size=UDim2.fromOffset(78,68);icon.LayoutOrder=1
 local name=UI.Text(scroll,(wholeMiner and "Miner • "..pick.Name or pick.Name..(spec and "" or " pickaxe")),UDim2.new(1,-12,0,36),nil,18)
 name.Name="PickaxeName";name.LayoutOrder=2;name.Font=Enum.Font.GothamBold
 local strength=UI.Text(scroll,"Strength  "..pick.Strength,UDim2.new(1,-12,0,20),nil,14)
 strength.LayoutOrder=3
 local energy=UI.Text(scroll,"Durability  "..(remaining and (compact(remaining).." / ") or "")..compact(pick.Durability),UDim2.new(1,-12,0,20),nil,14)
 if wholeMiner then
  local storage=UI.Text(scroll,"Storage  "..compact(Config.Baskets[spec.Basket].Capacity).." ore",UDim2.new(1,-12,0,20),nil,14);storage.LayoutOrder=7
 end
 energy.LayoutOrder=4
 if not spec then
  local cost=UI.Text(scroll,"Energy per swing  "..pick.EnergyCost,UDim2.new(1,-12,0,20),nil,14);cost.LayoutOrder=5
  if pick.MiningXPMultiplier then
   local bonus=UI.Text(scroll,"2× XP from mining",UDim2.new(1,-12,0,20),nil,14)
   bonus.LayoutOrder=7;bonus.Font=Enum.Font.GothamBold;bonus.TextColor3=pick.Color
  end
 end
 local speed=UI.Text(scroll,"",UDim2.new(1,-12,0,42),nil,14)
 speed.Name="MiningSpeed";speed.LayoutOrder=6
 local function updateSpeed()
  local base=spec and Config.Engines.E1.Interval or pick.MiningDuration
  local active=spec and Config.Engines[spec.Engine].Interval/Rules.HeadCount(spec) or Progression.Duration(player,id)
  speed.Text=string.format("Mining speed\nBase %.2f s   •   Active %.2f s",base,active)
 end
 updateSpeed()
 local connection=player:GetAttributeChangedSignal("MiningSpeed"):Connect(updateSpeed)
 shade.Destroying:Once(function() connection:Disconnect() end)

 local function oreRow(ore,amount,order,heading)
  local row=UI.Row(scroll,28)
  row.LayoutOrder=order
  local label=UI.Text(row,ore,UDim2.new(.68,-10,1,0),UDim2.fromOffset(10,0),14)
  label.TextXAlignment=Enum.TextXAlignment.Left
  local quantity=UI.Text(row,amount,UDim2.fromScale(.32,1),UDim2.fromScale(.68,0),14)
  if heading then
   label.Font=Enum.Font.GothamBold;quantity.Font=Enum.Font.GothamBold
   label.TextColor3=UI.Colors.Gold;quantity.TextColor3=UI.Colors.Gold
  end
 end
 oreRow("Ore","Amount per hit",8,true)
 for index=#Config.OreOrder,1,-1 do
  local ore=Config.OreOrder[index]
  local amount=Rules.Yield(pick.Strength,ore)
  if amount>0 then
   local label=pick.MiningXPMultiplier and ore.." · Lv "..Config.Ores[ore].RequiredLevel or ore
   oreRow(label,tostring(amount),9+#Config.OreOrder-index)
  end
 end
 for _,object in card:GetDescendants() do if object:IsA("GuiObject") then object.ZIndex=52 end end
 closeStats.ZIndex=53
end
local function pickaxeInfo(card,id,spec,remaining,wholeMiner)
 local button=UI.Button(card,"i",UDim2.fromOffset(30,30),UDim2.new(1,-34,0,4),function() showPickaxeStats(id,spec,remaining,wholeMiner) end)
 button.Name="PickaxeInfo";button.ZIndex=card.ZIndex+7;button.TextSize=18
 button.BackgroundColor3=Color3.fromRGB(53,82,104)
 button:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0)
end
local function drawPickaxes()
 local grid=tileGrid(100)
 for index,id in ipairs(Config.ShopPickaxeOrder) do
  local d=Config.Pickaxes[id]
  local product=d.MiningXPMultiplier and CommerceConfig.Products[id]
  local quote={Cash=d.Price,Ores=d.Costs,RequiredLevel=d.RequiredLevel}
  local row,text,cost=tile(grid,"Pickaxe_"..id,"Pickaxe",d.Color,function() request(product and "SpecialPickaxe" or "Pickaxes",id) end,id)
  row.LayoutOrder=index
  pickaxeInfo(row,id)
  text.Position=UDim2.fromOffset(54,34);text.Size=UDim2.new(1,-58,0,42);text.TextSize=11
  cost.Position=UDim2.fromOffset(54,76);cost.Size=UDim2.new(1,-58,0,22)
  if product then
   local rim=Instance.new("UIStroke");rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
   rim.Color=d.Color;rim.Transparency=.38;rim.Thickness=1.5;rim.Parent=row
  end
  watch(function()
   text.RichText=true
   text.Text=d.Name.." pickaxe\n<font color=\"#9FC9DC\">Mines up to "..Config.OreOrder[math.min(#Config.OreOrder,d.Tier)].."</font>"
   local level=Progression.PlayerLevel(player)
   if product then
    local pending=player:GetAttribute("PendingPickaxe_"..id) or 0
    cost.Text=pending>0 and "Collect ("..pending..")" or gemPrice(product)
    UI.LevelGate(row,d.RequiredLevel,level)
    row.BackgroundColor3=Color3.fromRGB(28,34,49):Lerp(d.Color,.13)
    text.TextColor3=d.Color;cost.TextColor3=d.Color
   else
    cost.Text=quoteText(quote)
    UI.Affordability(row,cost,affordable(quote,true),quote.RequiredLevel,level)
   end
  end)
 end
 UI.Text(footer,"Tap a pickaxe to buy. You can use ores from your bag or warehouse. Each tool uses one bag space.",UDim2.fromScale(1,1))
end
local function drawUpgrades(page)
 local mode=page or mode
 local warehousePage=mode=="WarehouseUpgrades"
 local split=mode=="Temple" and upgradePages
 if split then
  local function navigate(nextPage)
   upgradePage=nextPage;body.CanvasPosition=Vector2.zero;render()
  end
  if not upgradePage then
   if farmMode then
    FarmView.UpgradeCategories(body,split,navigate)
    return
   end
   local grid=tileGrid(146)
   for index,entry in ipairs(upgradePages) do
    local row,label,cost=tile(grid,"UpgradeCategory_"..entry.Id,entry.Icon,Color3.fromRGB(62,119,102),function() navigate(index) end)
    row.LayoutOrder=index;label.Text=entry.Title;cost.Text=""
   end
   return
  end
  local back=UI.Button(body,"‹ Upgrade categories",UDim2.new(1,-12,0,36),nil,function() navigate(nil) end)
  back.Name="BackToUpgradeCategories";back.LayoutOrder=-100
  UI.Text(footer,split[upgradePage].Footer,UDim2.fromScale(1,1))
 end
 if farmMode and mode=="Items" and not itemPage then
  FarmView.ItemCategories(body,function(pageId)
   itemPage=pageId;body.CanvasPosition=Vector2.zero;render()
  end)
  return
 end
 if farmMode and mode=="Items" then
  local back=UI.Button(body,"‹ Items",UDim2.new(1,-12,0,36),nil,function()
   itemPage=nil;body.CanvasPosition=Vector2.zero;render()
  end)
  back.Name="BackToItemCategories";back.LayoutOrder=-100
 end
 local itemShop=farmMode and mode=="Items" or not farmMode and mode=="Upgrades"
 local grid=tileGrid((itemShop or farmMode and mode=="Temple") and 152 or mode=="Temple" and 120 or 100)
 if farmMode and mode=="Items" and itemPage=="Clearing" then
  for index,key in Config.FarmClearingToolOrder do
   local tool=Config.FarmClearingTools[key]
   local row,label,cost=tile(grid,"Buy"..tool.Kind,tool.Icon,nil,function() request("BuyFarmClearingTool",key) end,tool.Kind)
   label.Text=tool.Name
   row.LayoutOrder=-201+index
   FarmView.BindItemInfo(row,key,showShopItemInfo)
   watch(function()
    local short=(player:GetAttribute("Gems") or 0)<tool.Gems
    cost.Text=UI.GemText(tostring(tool.Gems),short)
    UI.Affordability(row,cost,not short and Rules.BagUsed(player)<Progression.Capacity(player))
   end)
  end
 end
 if farmMode and mode=="Items" and itemPage=="WateringCans" then
  for index,key in Config.FarmWateringOrder do
   local can=Config.FarmWateringCans[key]
   local row,label,cost=tile(grid,"Buy"..key,"WateringCan",nil,function() request("BuyWateringCan",key) end,key)
   label.Text=can.Name
   row.LayoutOrder=-201+index
   FarmView.BindItemInfo(row,key,showShopItemInfo)
   watch(function()
    local short=(player:GetAttribute("Gems") or 0)<can.Gems
    cost.Text=UI.GemText(tostring(can.Gems),short)
    UI.Affordability(row,cost,not short)
   end)
  end
 end
 if farmMode and mode=="Items" and itemPage=="Food" then
  -- Bread, energy drinks and rebirth-gated cake are sold at this stall.
  if Config.Features.Energy and Config.Features.Consumables then
   local row,text,cost=tile(grid,"BuyBread","Bread",Color3.fromRGB(194,133,61),function() request("Bread") end)
   row.LayoutOrder=-150
   text.Text="Bread (1.5x faster energy recovery)"
   FarmView.BindItemInfo(row,"Bread",showItemInfo)
   watch(function()
    cost.Text=quoteText({Cash=Config.Bread.Price,Ores={}})
    UI.Affordability(row,cost,cash.Value>=Config.Bread.Price and Rules.BagUsed(player)<Progression.Capacity(player))
   end)
   local drink,caption,price=tile(grid,"BuyEnergyDrink","EnergyDrink",Color3.fromRGB(58,165,136),function() request("EnergyDrink") end)
   drink.LayoutOrder=-149
   caption.Text="Energy drink (4 full energy refills)"
   FarmView.BindItemInfo(drink,"EnergyDrinks",showItemInfo)
   local definition=CommerceConfig.Products.EnergyDrink
   watch(function()
    local short=(player:GetAttribute("Gems") or 0)<definition.GemPrice
    price.Text=UI.GemText(tostring(definition.GemPrice),short)
    UI.Affordability(drink,price,not short and Rules.BagUsed(player)<Progression.Capacity(player))
   end)
   if Config.Features.EnergyFudge then
    local fudge=Config.EnergyFudge
    local row,text,cost=tile(grid,"BuyEnergyFudge","EnergyFudge",nil,function() request("EnergyFudge") end)
    row.LayoutOrder=-147
    text.Text="Energy Fudge\n+"..fudge.Restore.." energy"
    FarmView.BindItemInfo(row,"EnergyFudge",showItemInfo)
    watch(function()
     local short=(player:GetAttribute("Gems") or 0)<fudge.GemPrice
     cost.Text=UI.GemText(tostring(fudge.GemPrice),short)
     UI.Affordability(row,cost,not short and Rules.BagUsed(player)<Progression.Capacity(player))
    end)
   end
   local cakeDefinition=Config.FarmCake
   if Config.Features.Cake and cakeDefinition then
    local cake,cakeText,cakePrice=tile(grid,"BuyCake","Cake",Color3.fromRGB(212,116,83),function() request("Cake") end)
    cake.LayoutOrder=-148
    cakeText.Text="Cake (2x faster energy recovery)"
    FarmView.BindItemInfo(cake,"Cake",showItemInfo)
    watch(function()
     local rebirthLocked=(player:GetAttribute("Rebirths") or 0)<cakeDefinition.RequiredRebirths
     local short=cash.Value<cakeDefinition.Price
     cakeText.Text=rebirthLocked and "Cake • Requires 3 rebirths" or "Cake (2x faster energy recovery)"
     cake.Interactable=not rebirthLocked;cake.AutoButtonColor=not rebirthLocked
     cake.BackgroundTransparency=rebirthLocked and .42 or 0
     cakePrice.Text=quoteText({Cash=cakeDefinition.Price,Ores={}})
     UI.Affordability(cake,cakePrice,not rebirthLocked and not short and Rules.BagUsed(player)<Progression.Capacity(player))
    end)
   end
  end
 end
 if mode=="Upgrades" or mode=="Items" then
  local collectEntries={{"Bread","Bread","Bread"},{"EnergyDrinks","Energy drink","EnergyDrink"},{"TeleportCrystals","Village teleport orb","TeleportCrystal"}}
  if farmMode and mode=="Items" then
  collectEntries=itemPage=="Food" and {{"Bread","Bread","Bread"},{"EnergyDrinks","Energy drink","EnergyDrink"},{"Cake","Cake","Cake"}} or {}
  end
  for index,entry in collectEntries do
   local kind,label,icon=entry[1],entry[2],entry[3]
    local row,text,cost=tile(grid,"Collect_"..kind,icon,Color3.fromRGB(115,214,155),function() remotes.GameRequest:FireServer("CollectSupply",kind) end)
    row.LayoutOrder=-100+index;row.BackgroundColor3=Color3.fromRGB(43,86,67)
    watch(function()
     local pending=player:GetAttribute("Pending"..kind) or 0;row.Visible=pending>0
     text.Text=label.." ×"..pending.."\nAlready yours • waiting at the shop"
    end)
    cost.Text="Collect one";cost.TextColor3=Color3.fromRGB(169,240,182)
  end
 end
 for _,id in ipairs(Config.UpgradeOrder) do
  if mode~="Items" and (not split or not split[upgradePage].Permanent) and (id=="WarehouseCapacity")==warehousePage and (farmMode or (mode=="Temple")== (Config.PersonalUpgrades[id]==true)) then
  local d=Config.Upgrades[id];local isBag=id=="BagCapacity"
  local customArt=farmMode and (id=="Run" or id=="Endurance" or id=="Recovery") and id or nil
  local icon=isBag and "Bag" or id
  if customArt then icon=nil end
  local row,text,cost=tile(grid,"Upgrade_"..id,icon,Color3.fromRGB(213,178,90),function()
   if Progression.Level(player,id)<d.MaxLevel then request("Upgrades",id) end
  end,nil,customArt)
  local preview,shownLevel
  watch(function()
   local level=Progression.Level(player,id);local max=level>=d.MaxLevel
   local description=d.Description
   if id=="MiningSpeed" then
    local bonus=Progression.MiningSpeedBonus(level+1)
    description=string.format("+%d%% speed",bonus)
   end
   local requiredRebirths=d.RebirthUnlocks and d.RebirthUnlocks[math.min(level+1,d.MaxLevel)] or 0
   local rebirthLocked=(player:GetAttribute("Rebirths") or 0)<requiredRebirths
   text.Text=d.Name..(d.MaxLevel>1 and " "..level.."/"..d.MaxLevel or "").."\n"..description..(d.Requires and Progression.Level(player,d.Requires)==0 and "\nBuy "..Config.Upgrades[d.Requires].Name.." first." or "")
   if isBag then
    text.Text="Right hip bag "..level.."/"..d.MaxLevel.."\n"..compact(Progression.RightBagCapacity(player)).." spaces"
    local nextLevel=math.min(level+1,d.MaxLevel)
    if shownLevel~=nextLevel then
     if preview then preview:Destroy() end
     preview=BagModel.Preview(row,nextLevel)
     positionTileArt(preview,farmMode)
     shownLevel=nextLevel
    end
   end
   if id=="WarehouseCapacity" then text.Text="Warehouse box (+100 warehouse space)" end
   if rebirthLocked then text.Text..="\nRequires "..requiredRebirths.." rebirth"..(requiredRebirths==1 and "" or "s") end
   cost.Text=max and (d.MaxLevel==1 and "Owned" or "Max level") or quoteText(Progression.UpgradeQuote(player,id))
   local q=Progression.UpgradeQuote(player,id)
   UI.Affordability(row,cost,not max and not rebirthLocked and affordable(q,true),not max and q.RequiredLevel or 1,Progression.PlayerLevel(player))
   UI.Completed(row,cost,max)
   if rebirthLocked and not max then
    row.Interactable=false;row.Active=false;row.Selectable=false;row.AutoButtonColor=false
   end
  end)
 end
 end
 if mode=="Temple" and not farmMode then
  UI.Text(footer,"Offer coins and ores to deepen your mining gifts.",UDim2.fromScale(1,1));return
 end
 if not warehousePage and not farmMode then
 for _,kind in {"TeleportCrystal","TeleportCrystalPack"} do
  local definition=CommerceConfig.Products[kind]
  local row,text,cost=tile(grid,"Buy"..kind,kind,Color3.fromRGB(133,123,230),function() request(kind) end)
  watch(function()
   text.Text=definition.Name
   cost.Text=gemPrice(definition)
  end)
 end
 do
  if not farmMode then
  local torch,desc,price=tile(grid,"BuyTorch","Torch",Color3.fromRGB(237,162,69),function() request("Torch") end)
  desc.Text="Torch"
  watch(function()
   price.Text=quoteText({Cash=Config.Torch.Price,Ores={Coal=Config.Torch.Coal}})
   local coal=player.Inventory.Coal.Value+player.Warehouse.Coal.Value
   UI.Affordability(torch,price,cash.Value>=Config.Torch.Price and coal>=Config.Torch.Coal and Rules.BagUsed(player)-math.min(Config.Torch.Coal,player.Inventory.Coal.Value)+1<=Progression.Capacity(player),1,Progression.PlayerLevel(player))
  end)
  local row,text,cost=tile(grid,"BuyBread","Bread",Color3.fromRGB(194,133,61),function() request("Bread") end)
  text.Text="Bread (faster energy recovery)"
  watch(function()
   cost.Text=quoteText({Cash=Config.Bread.Price,Ores={}})
   UI.Affordability(row,cost,cash.Value>=Config.Bread.Price and Rules.BagUsed(player)<Progression.Capacity(player),Config.Bread.RequiredLevel,Progression.PlayerLevel(player))
  end)
  local drink,caption,price=tile(grid,"BuyEnergyDrink","EnergyDrink",Color3.fromRGB(58,165,136),function() request("EnergyDrink") end)
  caption.Text="Energy drink (4 full energy refills)"
  local definition=CommerceConfig.Products.EnergyDrink
  watch(function()
   price.Text=gemPrice(definition)
  end)
  end
 end
 end
 if mode=="Items" or split and not split[upgradePage].Permanent then return end
 for _,kind in ipairs(warehousePage and {"DoubleShelves"} or {"SecondPouch"}) do
  local definition=CommerceConfig.Passes[kind];local pouch=kind=="SecondPouch"
  local row,text,cost=tile(grid,kind.."Purchase",pouch and "Bag" or "DoubleShelves",Color3.fromRGB(213,178,90),function()
   request(pouch and "SecondBag" or "DoubleShelves")
  end)
  local preview,shownLevel
  watch(function()
   local owned=pouch and Progression.SecondBagStage(player)>=0 or not pouch and player:GetAttribute("DoubleShelvesOwned")==true
   local rank=math.max(0,Progression.SecondBagStage(player))
   text.Text=pouch and ("Second bag "..rank.."/10") or "Double Warehouse shelves (2x Warehouse storage)"
   if pouch then
    local level=math.min(10,rank+(owned and 1 or 0))
    if shownLevel~=level then
     if preview then preview:Destroy() end
     preview=BagModel.Preview(row,level)
     positionTileArt(preview,farmMode and mode=="Temple")
     shownLevel=level
    end
   end
   if owned then cost.Text=pouch and (rank>=10 and "Max rank" or gemPrice(Progression.SecondPouchQuote(player))) or "Owned"
   else cost.Text=gemPrice(definition) end
   row.BackgroundColor3=owned and Color3.fromRGB(49,51,56) or UI.Colors.Row
   if pouch and owned and rank<10 then local q=Progression.SecondPouchQuote(player);UI.Affordability(row,cost,(player:GetAttribute("Gems") or 0)>=q.GemPrice,q.RequiredLevel,Progression.PlayerLevel(player)) end
   UI.Completed(row,cost,owned and (not pouch or rank>=10))
  end)
 end
 if warehousePage then
  local quote={Cash=Access.OreDropOffPrice,Ores={},RequiredLevel=Access.Levels.OreDropOff}
  local row,text,cost=tile(grid,"OreDropOff","OreDropOff",Color3.fromRGB(115,214,155),function()
   if not player:GetAttribute("OreDropOffOwned") then request("OreDropOff") end
  end)
  text.Text="Ore drop-off\nAutomatically stores ore at the side entrance."
  watch(function()
   local owned=player:GetAttribute("OreDropOffOwned")==true
   cost.Text=owned and "Owned" or quoteText(quote)
   UI.Affordability(row,cost,not owned and affordable(quote,true),owned and 1 or quote.RequiredLevel,Progression.PlayerLevel(player))
   UI.Completed(row,cost,owned)
  end)
 elseif not split then
  UI.Text(footer,"Main bag upgrades cost coins. Second bag upgrades cost Gems.",UDim2.fromScale(1,1))
 end
end
local function drawSell()
 if not sellSource then
  local row=UI.Row(body,80);row.BackgroundTransparency=1
  for i,source in {"Bag","Warehouse"} do
   UI.Button(row,"Sell from "..source,UDim2.new(.5,-4,1,0),UDim2.new((i-1)*.5,(i-1)*4,0,0),function()
    sellSource=source;transferSelection=nil;render()
   end).Name="SellFrom"..source
  end
  UI.Text(footer,"Choose where to sell ores from.",UDim2.fromScale(1,1));return
 end
 local source=sellSource
 local storage=source=="Bag" and bag or warehouse
 local ore=transferSelection and transferSelection.Source=="Sell" and transferSelection.Ore
 local function sell(all)
  if mode~="Sell" then return end
  local basket={}
  for _,id in Config.InventoryOreOrder do
   basket[id]=ore and (id==ore and (all and storage[id].Value or math.clamp(selection[id],0,storage[id].Value)) or 0) or storage[id].Value
  end
  request("Sell",basket,source)
  transferSelection=nil
  if not ore then sellSource=nil end
  render()
 end
 local hint=UI.Text(footer,"",UDim2.new(1,0,0,22),nil,13)
 if ore then
  -- Replace the entire sale contents, including the bulk-sale footer.
  local row=UI.Row(body,174);row.Name="SaleQuantity";row.BackgroundTransparency=1
  local icon=UI.Preview(row,"Ore",Config.Ores[ore].Color);icon.Size=UDim2.fromOffset(90,80);icon.Position=UDim2.new(.5,-45,0,0)
  local heading=UI.Text(row,ore.." • "..source,UDim2.new(1,-16,0,32),UDim2.fromOffset(8,82),20);heading.Name="SaleOreHeading"
  local controls=Instance.new("Frame");controls.Name="QuantityControls";controls.Size=UDim2.new(1,-16,0,54);controls.Position=UDim2.fromOffset(8,118);controls.BackgroundTransparency=1;controls.Parent=row
  local amount=UI.Text(controls,"",UDim2.new(1,0,0,28));amount.Name="Quantity"
  local sellButton=UI.Button(footer,"",UDim2.new(.68,-6,0,44),UDim2.new(.32,6,0,26),function()sell(false)end);sellButton.Name="SellQuantity"
  UI.Button(footer,"Close",UDim2.new(.32,-6,0,44),UDim2.fromOffset(0,26),function()transferSelection=nil;render()end).Name="CloseSaleQuantity"
  local slider=UI.Slider(controls,function()return 0,storage[ore].Value,selection[ore]end,function(n)
   selection[ore]=n;sellUnits=n;sellTotal=n*Config.Ores[ore].Value;amount.Text=compact(n).." / "..compact(storage[ore].Value).." • ◉ "..compact(Config.Ores[ore].Value).." each"
   sellButton.Text="Sell "..compact(n).." "..ore.." • ◉ "..compact(n*Config.Ores[ore].Value)
   sellButton.BackgroundColor3=n>0 and UI.Colors.Accent or UI.Colors.Row
  end,function(n)selection[ore]=n end)
  controls:FindFirstChildOfClass("TextButton").Name="SaleSlider"
  watch(function()
   selection[ore]=math.clamp(selection[ore],0,storage[ore].Value);slider()
   sellUnits=selection[ore];sellTotal=sellUnits*Config.Ores[ore].Value
  end)
 else
  UI.Button(UI.Row(body,36),"← Sell menu • "..source,UDim2.fromScale(1,1),nil,function()sellSource=nil;render()end)
  local details={};local grid=tileGrid(156)
  for _,id in Config.InventoryOreOrder do
   if storage[id].Value>0 then
    local row=UI.Button(grid,"",UDim2.new(),nil,function()selection[id]=storage[id].Value;transferSelection={Ore=id,Source="Sell"};render()end);row.Name="SellOre_"..id
    local icon=UI.Preview(row,"Ore",Config.Ores[id].Color);icon.Size=UDim2.new(1,-12,0,78);icon.Position=UDim2.fromOffset(6,2);icon.CurrentCamera.FieldOfView=35
    details[id]=UI.Text(row,"",UDim2.new(1,-8,0,70),UDim2.fromOffset(4,82),12)
   end
  end
  if not next(details) then labelRow("No ores here to sell.",50) end
  local sellButton=UI.Button(footer,"Sell All",UDim2.new(1,0,0,44),UDim2.fromOffset(0,26),function()sell(true)end);sellButton.Name="SellButton"
  sellButton:SetAttribute("TutorialBagSale",source=="Bag")
  watch(function()
   sellTotal=0;sellUnits=0
   for _,id in Config.InventoryOreOrder do
    local n=storage[id].Value;local value=n*Config.Ores[id].Value;sellTotal+=value;sellUnits+=n
    if details[id] then details[id].Text=id.." • ◉ "..compact(Config.Ores[id].Value).." each\n"..compact(n).." • ◉ "..compact(value) end
   end
   sellButton.BackgroundColor3=sellUnits>0 and UI.Colors.Accent or UI.Colors.Row
  end)
 end
 watch(function()hint.Text=Input.TouchEnabled and (ore and "Choose a quantity or sell all of this ore." or "Sell all ores from "..source.." • ◉ "..compact(sellTotal)) or (ore and "Hold E to sell the chosen quantity" or "Hold E to sell all • ◉ "..compact(sellTotal))end)
 local connection=RunService.RenderStepped:Connect(function()
  if mode~="Sell" or not hint.Parent then return end
  if sellHeld then
   local elapsed=os.clock()-sellStarted
   hint.Text="Selling… "..math.min(100,math.floor(elapsed/.7*100)).."%"
   if elapsed>=.7 then sellHeld=false;if sellUnits>0 then sell(not ore)end;hint.Text="Release E, then hold again to sell" end
  end
 end)
 hint.Destroying:Connect(function()connection:Disconnect()end)
end
local function drawWarehouse()
 local stage=UI.Row(body,math.max(190,body.AbsoluteSize.Y));stage.Name="WarehouseStorage"
 stage.BackgroundTransparency=1
 local function section(name,storage,y)
  local frame=Instance.new("Frame");frame.Name=name.."Ores";frame.Size=UDim2.new(1,0,.5,-5);frame.Position=UDim2.fromScale(0,y);frame.BackgroundColor3=UI.Colors.Row;frame.Parent=stage
  local caption=UI.Text(frame,"",UDim2.new(1,0,0,24))
  watch(function() caption.Text=name.." • "..(name=="Bag" and Rules.BagUsed(player).."/"..Progression.Capacity(player) or Rules.Count(warehouse).."/"..Progression.WarehouseCapacity(player)) end)
  local grid=Instance.new("ScrollingFrame");grid.Name="OreGrid";grid.Size=UDim2.new(1,-8,1,-26);grid.Position=UDim2.fromOffset(4,24);grid.BackgroundTransparency=1;grid.BorderSizePixel=0;grid.ScrollBarThickness=5;grid.CanvasSize=UDim2.new();grid.AutomaticCanvasSize=Enum.AutomaticSize.Y;grid.Parent=frame
  local layout=Instance.new("UIGridLayout");local columns=math.max(3,math.floor((body.AbsoluteSize.X-15)/69));layout.CellSize=UDim2.fromOffset(64,64);layout.FillDirectionMaxCells=columns;layout.CellPadding=UDim2.fromOffset(5,5);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=grid
  local count=0
  for _,ore in Config.InventoryOreOrder do
   if storage[ore].Value>0 then
    count+=1
    local tile=UI.Button(grid,ore.."\n"..compact(storage[ore].Value),UDim2.fromOffset(64,64),nil,function() transferSelection={Ore=ore,Source=name};render() end)
    tile.Name=ore;tile.LayoutOrder=count;tile.TextSize=12;tile.BackgroundColor3=Config.Ores[ore].Color;tile.TextStrokeTransparency=.4
   end
  end
  for i=count+1,math.max(columns*2,count) do
   local empty=Instance.new("Frame");empty.LayoutOrder=i;empty.BackgroundColor3=Color3.fromRGB(55,65,74);empty.BorderSizePixel=0;empty.Parent=grid
  end
 end
 section("Warehouse",warehouse,0);section("Bag",bag,.5)
 local deposit=UI.Button(footer,"Deposit all",UDim2.fromScale(1,1),nil,function() remotes.GameRequest:FireServer("DepositAll") end)
 deposit.Name="DepositAll";deposit.BackgroundColor3=UI.Colors.Accent;deposit.ZIndex=2
 if not transferSelection then return end
 local choice=transferSelection;local ore=choice.Ore;local depositing=choice.Source=="Bag"
 local function maximum()
  return depositing and math.min(bag[ore].Value,math.max(0,Progression.WarehouseCapacity(player)-Rules.Count(warehouse))) or math.min(warehouse[ore].Value,math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)))
 end
 local amount=maximum()
 componentPopup=Instance.new("Frame");componentPopup.Name="TransferPopup";componentPopup.Size=UDim2.new(1,-32,0,204);componentPopup.AnchorPoint=Vector2.new(0,.5);componentPopup.Position=UDim2.new(0,16,.5,0);componentPopup.BackgroundTransparency=UI.ShopPanelTransparency;componentPopup.BackgroundColor3=UI.Colors.Panel;componentPopup.ZIndex=5;componentPopup.Parent=panel
 UI.Text(componentPopup,(depositing and "Deposit " or "Withdraw ")..ore,UDim2.new(1,0,0,38),nil,18)
 local controls=Instance.new("Frame");controls.Size=UDim2.new(1,0,0,96);controls.Position=UDim2.fromOffset(0,38);controls.BackgroundTransparency=1;controls.Parent=componentPopup
 local text=UI.Text(controls,"",UDim2.new(1,0,0,28))
 local update=UI.Slider(controls,function() return 0,maximum(),math.min(amount,maximum()) end,function(n) amount=n;text.Text=compact(n).." / "..compact(maximum()).." ores" end,function(n) amount=n end);watch(update)
 UI.Button(componentPopup,"Cancel",UDim2.new(.5,-12,0,44),UDim2.fromOffset(8,148),function() transferSelection=nil;render() end)
 UI.Button(componentPopup,depositing and "Deposit ores" or "Withdraw ores",UDim2.new(.5,-12,0,44),UDim2.new(.5,4,0,148),function()
  local n=math.clamp(amount,0,maximum());transferSelection=nil
  if n>0 then remotes.GameRequest:FireServer("Transfer",ore,depositing and n or -n) end
  render()
 end).Name="ConfirmTransfer"
 for _,v in ipairs(componentPopup:GetDescendants()) do if v:IsA("GuiObject") then v.ZIndex=6 end end
end
local function drawSharedBin()
 local stage=UI.Row(body,156);stage.Name='SharedBinStorage';stage.BackgroundTransparency=1
 local contents=remotes:FindFirstChild('SharedBinContents')
 local rows={}
 if contents then for _,entry in contents:GetChildren() do local row=entry:GetAttributes();row.Key=entry.Name;if row.Bin==activeBin then table.insert(rows,row) end end end
 local shared=binPage~='Bag'
	local hiddenCount=0
 if shared then
		local accessible={}
		for _,record in BinItems.Stacks(rows) do
			local description=BinItems.Describe(record,player)
			local hiddenByLevel=description and Progression.PlayerLevel(player)<description.Level
			local hiddenByRebirth=description and description.RebirthPrice and (player:GetAttribute('RebirthEarned') or 0)<description.RebirthPrice
			if description and (hiddenByLevel or hiddenByRebirth) then
				hiddenCount+=record.Count or 1
			else
				table.insert(accessible,record)
			end
		end
		rows=accessible
 else
  rows=BinItems.Bag(player)
 end
 UI.Text(stage,shared and 'Items in this bin' or 'Your bag',UDim2.new(1,0,0,28),nil,15)
	local columns=math.max(2,math.floor((body.AbsoluteSize.X-24)/110))
	local gridHeight=math.max(40,math.ceil(#rows/columns)*115-5)
	local hiddenHeight=hiddenCount>0 and 32 or 0
	stage.Size=UDim2.new(1,-12,0,32+gridHeight+hiddenHeight)
	local grid=Instance.new('Frame');grid.Name='ItemGrid';grid.Size=UDim2.new(1,0,0,gridHeight);grid.Position=UDim2.fromOffset(0,32);grid.BackgroundTransparency=1;grid.Parent=stage
	local layout=Instance.new('UIGridLayout');layout.CellSize=UDim2.new(1/columns,-5,0,110);layout.CellPadding=UDim2.fromOffset(5,5);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=grid
	if #rows==0 and hiddenCount==0 then UI.Text(stage,shared and 'The bin is empty.' or 'Your bag has nothing to put in the bin.',UDim2.new(1,0,0,40),UDim2.fromOffset(0,32),14) end
	if hiddenCount>0 then
		local hidden=UI.Text(stage,'There are '..hiddenCount..' items in this bin you can\'t see.',UDim2.new(1,-8,0,28),UDim2.new(0,4,0,32+gridHeight),13)
		hidden.Name='HiddenBinItems'
	end
 for index,record in rows do
  local d=BinItems.Describe(record,player)
  if d then
   local caption=d.Name
   if not shared or record.Count>1 then caption..=' ×'..record.Count end
   local condition=shared and BinItems.Condition(record) or ''
   if condition~='' then caption..='\n'..condition end
   local card=UI.ItemTile(grid,record.Key,caption,d.Icon,d.Color,function()
			if shared and (Progression.PlayerLevel(player)<d.Level or d.RebirthPrice and (player:GetAttribute('RebirthEarned') or 0)<d.RebirthPrice) then return end
    transferSelection={Key=record.Key,Source=shared and 'Shared' or 'Bag',Maximum=record.Count or 1,Name=d.Name};render()
   end,d.Spec)
   card.LayoutOrder=index
   if farmMode and not transferSelection then FarmView.BindItemInfo(card,record.Type or record.Kind,showItemInfo) end
   if shared then
    card.Caption.Size=UDim2.new(1,-6,.48,-18);card.Caption.TextSize=11
    local expiry=UI.Text(card,'',UDim2.new(1,-8,0,18),UDim2.new(0,4,1,-19),11);expiry.TextColor3=UI.Colors.Gold;expiry.ZIndex=4
    watch(function() local seconds=math.max(0,math.ceil(record.ExpiresAt-workspace:GetServerTimeNow()));expiry.Text=string.format('%d:%02d left',math.floor(seconds/60),seconds%60) end)
   end
  end
 end
 UI.Button(footer,shared and 'Place items in bin' or 'Back',UDim2.fromScale(1,1),nil,function()
  binPage=shared and 'Bag' or nil;transferSelection=nil;body.CanvasPosition=Vector2.zero;render()
 end).Name=shared and 'PlaceItems' or 'BinBack'
 if not transferSelection then return end
 local choice=transferSelection;local depositing=choice.Source=='Bag';local amount=choice.Maximum
 componentPopup=Instance.new('Frame');componentPopup.Name='BinTransferPopup';componentPopup.Size=UDim2.new(1,-32,0,204);componentPopup.AnchorPoint=Vector2.new(0,.5);componentPopup.Position=UDim2.new(0,16,.5,0);componentPopup.BackgroundTransparency=UI.ShopPanelTransparency;componentPopup.BackgroundColor3=UI.Colors.Panel;componentPopup.ZIndex=5;componentPopup.Parent=panel
 UI.Text(componentPopup,(depositing and 'Put in bin: ' or 'Take: ')..choice.Name,UDim2.new(1,-16,0,40),UDim2.fromOffset(8,0),16)
 local controls=Instance.new('Frame');controls.Size=UDim2.new(1,0,0,96);controls.Position=UDim2.fromOffset(0,40);controls.BackgroundTransparency=1;controls.Parent=componentPopup
 local label=UI.Text(controls,'',UDim2.new(1,0,0,28))
 UI.Button(componentPopup,'Cancel',UDim2.new(.5,-12,0,44),UDim2.fromOffset(8,148),function()transferSelection=nil;render()end)
 local confirm=UI.Button(componentPopup,depositing and 'Put in rubbish bin' or (choice.Maximum>1 and 'Take items' or 'Take item'),UDim2.new(.5,-12,0,44),UDim2.new(.5,4,0,148),function()
  if amount==0 then return end
  remotes.GameRequest:FireServer('SharedBin',depositing and 'Deposit' or 'Take',choice.Key,amount);transferSelection=nil;render()
 end);confirm.Name='ConfirmBinTransfer'
 local update=UI.Slider(controls,function()return 0,choice.Maximum,amount end,function(n)
  amount=n;label.Text=n..(n==1 and ' item' or ' items')
  confirm.Interactable=n>0;confirm.BackgroundTransparency=n>0 and 0 or .5
 end,function(n)amount=n end);watch(update)
 for _,v in componentPopup:GetDescendants() do if v:IsA('GuiObject') then v.ZIndex=6 end end
end
local function drawInventory()
 local pending=player:GetAttribute("PendingTeleportCrystals") or 0
 pending+=(player:GetAttribute("PendingBread") or 0)+(player:GetAttribute("PendingEnergyDrinks") or 0)
 if pending>0 then labelRow(pending.." supplies are at the item shop for pickup. Your bag was full.",44) end
 local grid=Instance.new("Frame");grid.Size=UDim2.new(1,-12,0,0);grid.AutomaticSize=Enum.AutomaticSize.Y;grid.BackgroundTransparency=1;grid.Parent=body
 local layout=Instance.new("UIGridLayout");local columns=math.max(2,math.floor((body.AbsoluteSize.X-12)/129))
 layout.CellSize=UDim2.fromOffset(math.floor((body.AbsoluteSize.X-12-(columns-1)*9)/columns),112);layout.CellPadding=UDim2.fromOffset(9,9);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=grid
 local count=0
 local function item(name,caption,icon,color,key,callback,spec,order)
  count+=1
  local card=UI.ItemTile(grid,name,caption,icon,color,function()
   if os.clock()<(player:GetAttribute("LocalBeltSuppressClickUntil") or 0) then return end
   if callback then callback() end
  end,spec)
  card.LayoutOrder=order or count
  if key then
   card:SetAttribute("BeltKey",key)
   if farmMode then FarmView.BindItemInfo(card,key,showItemInfo) end
  end
  return card
 end
 for index,entry in {{"Torches","Torch","Torch","EquipTorch"},{"TeleportCrystals","Village teleport orb","TeleportCrystal","EquipTeleportCrystal"},{"Bread","Bread","Bread","EquipBread"},{"EnergyDrinks","Energy drink","EnergyDrink","EquipEnergyDrink"},{"Cake","Cake","Cake","EquipCake"},{"Snowballs","Snowball","Snowball","EquipSnowball"},{"HotChocolates","Hot chocolate","HotChocolate","EquipHotChocolate"},{"SuperBoosts","Super-boost","SuperBoost","EquipSuperBoost"},{"EnergyFudge","Energy Fudge","EnergyFudge","EquipEnergyFudge"}} do
  local key,label,icon,action=entry[1],entry[2],entry[3],entry[4]
  if key=="EnergyFudge" and not Config.Features.EnergyFudge then continue end
  local farmSupply=key=="TeleportCrystals" or key=="SuperBoosts" or key=="Bread" or key=="EnergyDrinks" or key=="HotChocolates" or key=="Cake" or key=="EnergyFudge"
  if farmMode and not farmSupply or not farmMode and key=="SuperBoosts" then continue end;local n=player:GetAttribute(key) or 0
  if farmMode and key=="TeleportCrystals" then label="Teleport orb" end
  if n>0 then
   local card=item(action,label.." ×"..n.."\nClick to equip",icon,nil,key,function() request(action) end,nil,-4+index)
   if key=="Torches" then
    UI.Durability(card,Rules.TorchFraction(player))
    local connection=RunService.Heartbeat:Connect(function() if card.Parent then UI.Durability(card,Rules.TorchFraction(player)) end end)
    card.Destroying:Connect(function() connection:Disconnect() end)
   end
   if key=="HotChocolates" then UI.Durability(card,Rules.CocoaSips(player)/2) end
   if key=="EnergyDrinks" then UI.Durability(card,Rules.DrinkCharges(player)/4) end
   if key=="Cake" then UI.Durability(card,Rules.CakeCharges(player)/3) end
   if key=="TeleportCrystals" then UI.Durability(card,Rules.OrbCharges(player)/3) end
  end
 end
 if farmMode then
  for _,key in Config.FarmClearingToolOrder do
   local tool=Config.FarmClearingTools[key]
   local uses=player:GetAttribute(key) or 0
   if uses>0 then
    local remaining=(uses-1)%tool.Uses+1
    local card=item(key,tool.Name.." ×"..math.ceil(uses/tool.Uses).."\n"..remaining.."/"..tool.Uses.." uses",tool.Icon,nil,key,function()
     request("FarmEquip",key,"Select");dismissedShop=nearShop;open(nil)
    end,tool.Kind)
    UI.Durability(card,remaining/tool.Uses)
   end
  end
  for _,key in Config.FarmWateringBagOrder do
   local can=Config.FarmWateringCans[key]
   local uses=player:GetAttribute(key) or 0
   if uses>0 then
    local remaining=(uses-1)%can.Uses+1
    local caption=can.Name.." ×"..math.ceil(uses/can.Uses).."\n"..remaining.."/"..can.Uses.." uses"
    local card=item(key,caption,"WateringCan",nil,key,function()
     request("FarmEquip",key,"Select");dismissedShop=nearShop;open(nil)
    end,key)
    UI.Durability(card,remaining/can.Uses)
   end
  end
  for _,category in FarmCatalog.Categories do
   for _,crop in FarmCatalog.Order[category] do
    for _,kind in {"Seed","Produce"} do
     local key=kind..":"..crop.Id
     local n=farmBag[key].Value
     if n>0 then
      local card=item(key,(kind=="Seed" and crop.Name or crop.Produce).." ×"..n,"Farm"..kind,Color3.fromHex(crop.Color),key,FarmCatalog.Plantable(key) and function()
       request("FarmEquip",key,"Select");dismissedShop=nearShop;open(nil)
      end or nil,crop.Category=="Grains" and not crop.Candy and crop.Category or crop.Id)
     end
    end
   end
  end
  if count==0 then grid:Destroy();labelRow("Your Bag is empty.",70) end
  UI.Text(footer,Input.TouchEnabled and "Hold an item, then drag it to a shortcut." or "Drag items to the toolbelt. B closes the Bag.",UDim2.fromScale(1,1),nil,13)
  return
 end
 local legs=player:GetAttribute("SpiderLegs") or 0
 if legs>0 then item("SpiderLegs","Spider legs ×"..legs,"SpiderLeg") end
 local spannerUses=player:GetAttribute("SpannerUses") or 0
 if spannerUses>0 then
  local card=item("Spanners","Wrench ×"..math.ceil(spannerUses/Config.Spanner.Uses),"Spanner",nil,"SpannerUses",function() request("EquipSpanner") end)
  UI.Durability(card,((spannerUses-1)%Config.Spanner.Uses+1)/Config.Spanner.Uses)
 end
 for _,id in Config.InventoryOreOrder do
  if bag[id].Value>0 then item(id.."Stack",id.." ×"..bag[id].Value,"Ore",Config.Ores[id].Color,"Ore:"..id) end
 end
 for _,stack in miners:GetChildren() do
  local spec=Rules.Build(stack:GetAttribute("Build"))
  if spec and not stack:GetAttribute("Building") then
   local card=item(stack.Name,"Miner\n"..Config.Heads[spec.Head].Name,"Miner",nil,nil,nil,spec,1000+count)
   pickaxeInfo(card,nil,spec,stack:GetAttribute("HeadDurability") or Config.Heads[spec.Head].Durability,true)
   UI.Durability(card,(stack:GetAttribute("HeadDurability") or Config.Heads[spec.Head].Durability)/Config.Heads[spec.Head].Durability)
  end
 end
 for _,kind in Config.CarriedPickaxeOrder do
  local d=Config.Pickaxes[kind];local stack=Rules.PickaxeStack(player,kind)
  if stack.Count>0 then
   local key="PickaxeStack:"..kind
   local card=item(key,d.Name.." pickaxe ×"..stack.Count,"Pickaxe",d.Color,key,function() request("EquipPickaxe",key) end,kind,100+d.Strength)
   UI.Durability(card,stack.Remaining/stack.Max)
   pickaxeInfo(card,kind,nil,stack.Remaining)
  end
 end
 if count==0 then grid:Destroy();labelRow("Your bag is empty. Mine ore or build a miner.",70) end
 UI.Text(footer,Input.TouchEnabled and "Hold an item or ore, then drag it to a shortcut. Drag shortcuts out to remove." or "Drag items and ores to the toolbelt. Drag shortcuts out to remove. B closes the bag.",UDim2.fromScale(1,1),nil,13)
end
local function componentColor(kind,id)
 if kind=="Head" then return Config.Ores[Config.OreOrder[math.min(#Config.OreOrder,Config.Heads[id].Tier)]].Color end
 return kind=="Engine" and Color3.fromRGB(76,127,157) or Color3.fromRGB(160,115,65)
end
local function drawConstruction()
 local stage=UI.Row(body,math.max(130,body.AbsoluteSize.Y));stage.Name="ConstructionStage"
 local view=MinerPreview.Thumbnail(stage,Rules.Build(construction.Key));MinerPreview.Reveal(view,0)
 local label=UI.Text(footer,"Preparing miner…",UDim2.new(1,0,0,32),UDim2.new(),17)
 local track=Instance.new("Frame");track.Name="BuildProgress";track.Size=UDim2.new(1,0,0,14);track.Position=UDim2.fromOffset(0,43);track.BackgroundColor3=UI.Colors.Row;track.Parent=footer
 local fill=Instance.new("Frame");fill.Size=UDim2.new();fill.BackgroundColor3=UI.Colors.Accent;fill.BorderSizePixel=0;fill.Parent=track
 local own=construction
 local connection=RunService.RenderStepped:Connect(function()
  if construction~=own or not view.Parent then return end
  local fraction=own.Deadline and math.clamp(1-(own.Deadline-workspace:GetServerTimeNow())/3,0,1) or 0
  MinerPreview.Reveal(view,fraction);fill.Size=UDim2.fromScale(fraction,1)
  label.Text=own.Deadline and "Building miner… "..math.floor(fraction*100).."%" or "Preparing miner…"
  if fraction>=1 and own.Complete then
   construction=nil;minerPage=nil;editingMiner=nil
   if mode=="Miners" then render() end
   if showToast then showToast("Your new miner is in your bag.") end
  end
 end)
 stage.Destroying:Connect(function() connection:Disconnect() end)
end
local function startConstruction(key)
 if construction then return end
 construction={Key=key};picker=nil;render();request("Miners",key)
end
local function drawMinerShop()
 if construction then drawConstruction();return end
 if not minerPage then
  local narrow=gui.AbsoluteSize.X<600
  local actions=UI.Row(body,narrow and 158 or 84)
  actions.BackgroundTransparency=1
  local new=UI.Button(actions,"NEW MINER",narrow and UDim2.new(1,0,0,60) or UDim2.new(.5,-4,1,0),nil,function() minerPage="Build";editingMiner=nil;build={Head="H1",Engine="E1",Basket="B1",Frame="F1"};render() end)
  new.Name="NewMiner"
  local spanner=UI.Button(actions,"",narrow and UDim2.new(1,0,0,90) or UDim2.new(.5,-4,1,0),narrow and UDim2.fromOffset(0,68) or UDim2.new(.5,4,0,0),function() request("Spanner") end);spanner.Name="BuySpanner"
  local icon=UI.Preview(spanner,"Spanner");icon.Size=UDim2.fromOffset(62,62)
  local caption=UI.Text(spanner,"",UDim2.new(1,-72,1,0),UDim2.fromOffset(68,0),13)
  watch(function()
   local q={Cash=Config.Spanner.Price,Ores=Config.Spanner.Costs,RequiredLevel=Config.Spanner.RequiredLevel}
   caption.Text="BUY WRENCH\n"..minerCost(q)
   UI.Affordability(spanner,caption,affordable(q),q.RequiredLevel,Progression.PlayerLevel(player))
  end)
  local supply=UI.Row(body,narrow and 90 or 68);supply.Name="DoubleFrameOffer"
  local paid=UI.Button(supply,"",UDim2.fromScale(1,1),nil,function() request("DoubleFrame") end);paid.Name="BuyDoubleFrame"
  local frameThumb=Instance.new("Frame");frameThumb.Size=UDim2.fromOffset(80,60);frameThumb.BackgroundTransparency=1;frameThumb.Parent=paid
  MinerPreview.Thumbnail(frameThumb,{Head="H1",Engine="E1",Basket="B1",Frame="F2"},"Frame")
  local paidText=UI.Text(paid,"",UDim2.new(1,-90,1,0),UDim2.fromOffset(86,0),13)
  watch(function() paidText.Text="DOUBLE FRAME • "..doubleFramePrice().." each\nTwo matching heads • mines twice as fast • "..(player:GetAttribute("DoubleFrames") or 0).." frames available" end)
  labelRow("EDIT A MINER IN YOUR BAG",34)
  local count=0
  for _,item in ipairs(miners:GetChildren()) do
   local spec=Rules.Build(item:GetAttribute("Build"))
   if spec and not item:GetAttribute("Building") then
    count+=1
    local health=item:GetAttribute("HeadDurability") or Config.Heads[spec.Head].Durability
    local button=UI.Button(UI.Row(body,86),Config.Heads[spec.Head].Name.." • "..Config.Engines[spec.Engine].Name.."\n"..Config.Baskets[spec.Basket].Name.." • "..Config.Frames[spec.Frame].Name.."\nDrill "..math.floor(health/Config.Heads[spec.Head].Durability*100).."%",UDim2.fromScale(1,1),nil,function() editingMiner=item.Name;minerPage="Build";build={Head=spec.Head,Engine=spec.Engine,Basket=spec.Basket,Frame=spec.Frame};render() end)
    local caption=button.Text;button.Text="";local thumb=Instance.new("Frame");thumb.Size=UDim2.fromOffset(112,82);thumb.Position=UDim2.fromOffset(2,2);thumb.BackgroundTransparency=1;thumb.Parent=button;MinerPreview.Thumbnail(thumb,spec);UI.Text(button,caption,UDim2.new(1,-126,1,0),UDim2.fromOffset(120,0),13)
    button.Name="EditMiner_"..item.Name
    pickaxeInfo(button,nil,spec,health,true)
   end
  end
  if count==0 then labelRow("No miners in your bag. Build one, or retrieve an installed miner to edit it.",66) end
  return
 end
 local maps={Head=Config.Heads,Engine=Config.Engines,Basket=Config.Baskets,Frame=Config.Frames}
 local orders={Head=Config.HeadOrder,Engine=Config.EngineOrder,Basket=Config.BasketOrder,Frame=Config.FrameOrder}
 UI.Button(UI.Row(body,38),editingMiner and "← Miner menu • EDIT MINER" or "← Miner menu • NEW MINER",UDim2.fromScale(1,1),nil,function() minerPage=nil;editingMiner=nil;picker=nil;render() end)
 if editingMiner then
  local item=miners:FindFirstChild(editingMiner)
  local sell=UI.Button(UI.Row(body,42),(confirmSell==editingMiner and "CONFIRM SALE" or "SELL MINER").." • ◉ "..compact(item and Rules.Resale(item) or 0).." • no ore or gem refund",UDim2.fromScale(1,1),nil,function() if confirmSell~=editingMiner then confirmSell=editingMiner;render();return end;request("SellMiner",editingMiner);confirmSell=nil;minerPage=nil;editingMiner=nil;picker=nil;render() end);sell.Name="SellMiner"
 end
 local stageHeight=editingMiner and 94 or 46
 local stage=UI.Row(body,math.max(150,body.AbsoluteSize.Y-stageHeight)); stage.Name="MinerBuildStage"
 local resize=body:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() stage.Size=UDim2.new(1,-12,0,math.max(150,body.AbsoluteSize.Y-stageHeight)) end)
 stage.Destroying:Connect(function() resize:Disconnect() end)
 MinerPreview.Create(stage,build,function(category) if maps[category] then picker=category;render() end end)
 local headSpec=table.clone(build)
 pickaxeInfo(stage,nil,headSpec)
 local function key() return build.Head.."|"..build.Engine.."|"..build.Basket.."|"..build.Frame end
 local function quote()
  local item=editingMiner and miners:FindFirstChild(editingMiner)
  if editingMiner then if item then return Rules.EditQuote(item:GetAttribute("Build"),key()) end else return Rules.Quote(key()),true end
 end
 local buy=UI.Button(footer,"",UDim2.fromScale(1,1),nil,function()
  local q,changed=quote();if not q or not changed then return end
  if editingMiner then request("EditMiner",editingMiner,key()) else startConstruction(key()) end
 end);buy.Name="BuildMiner"
 local action=UI.Text(buy,"",UDim2.new(.3,-8,1,0),UDim2.fromOffset(6,0),16)
 local cost=UI.Text(buy,"",UDim2.new(.7,-12,1,0),UDim2.new(.3,4,0,0),13);cost.Name="Cost"
 watch(function()
  local q,changed=quote()
  action.Text=editingMiner and not changed and "No changes" or editingMiner and "Apply changes" or "Build miner"
  if not q then cost.Text="Miner no longer in your bag.";buy.Active=false;return end
  cost.Text=minerCost(q);buy.Active=changed==true
  UI.Affordability(buy,cost,affordable(q,true) and changed==true,q.RequiredLevel,Progression.PlayerLevel(player))
  if not changed then cost.TextColor3=UI.Colors.Text end
 end)
 if picker then
  local category=picker
  componentPopup=Instance.new("Frame"); componentPopup.Name="MinerComponentPopup"; componentPopup.Size=UDim2.new(1,-20,1,-62); componentPopup.Position=UDim2.fromOffset(10,52)
  componentPopup.BackgroundTransparency=UI.ShopPanelTransparency;componentPopup.BackgroundColor3=UI.Colors.Panel; componentPopup.ZIndex=40; componentPopup.Parent=panel
  UI.Text(componentPopup,"CHOOSE "..string.upper(category),UDim2.new(1,-120,0,38),UDim2.fromOffset(8,0),18)
  UI.Button(componentPopup,"Close",UDim2.fromOffset(95,34),UDim2.new(1,-103,0,3),function() picker=nil;render() end)
  local options=UI.Scroll(componentPopup,UDim2.new(1,-12,1,-48),UDim2.fromOffset(6,42))
  for _,id in ipairs(orders[category]) do
   local definition=maps[category][id]
   local row=UI.ClickRow(options,gui.AbsoluteSize.X<550 and 190 or 132,function() if Progression.PlayerLevel(player)>=(definition.RequiredLevel or 1) then build[category]=id;picker=nil;render() end end);row.Name="Choose"..id
   local detail=category=="Head" and ("Mines through "..Config.OreOrder[math.min(#Config.OreOrder,definition.Tier)]) or category=="Engine" and (id=="E1" and "Steady mining speed" or math.floor((Config.Engines.E1.Interval/definition.Interval-1)*100+.5).."% faster than the starter engine") or category=="Basket" and (compact(definition.Capacity).." ore capacity") or definition.Description
   local thumb=Instance.new("Frame");thumb.Name="PartPicture";thumb.Size=UDim2.new(.24,-4,1,-12);thumb.Position=UDim2.fromOffset(4,6);thumb.BackgroundTransparency=1;thumb.Parent=row
   local picture={Head=build.Head,Engine=build.Engine,Basket=build.Basket,Frame=build.Frame};picture[category]=id;MinerPreview.Thumbnail(thumb,picture,category)
   if category=="Head" then pickaxeInfo(row,nil,picture) end
   UI.Text(row,definition.Name..(build[category]==id and " • Selected" or "").."\n"..detail,UDim2.new(.38,-8,1,0),UDim2.new(.24,4,0,0),13)
   local cost=UI.Text(row,"",UDim2.new(.38,-12,1,0),UDim2.new(.62,4,0,0),13);cost.Name="Cost"
   watch(function()
    local multiplier=category=="Head" and (Config.Frames[build.Frame].Heads or 1) or 1
    local ores={};for ore,n in definition.Costs do ores[ore]=n*multiplier end
    local q={Cash=definition.Price*multiplier,Ores=ores,RequiredLevel=definition.RequiredLevel};cost.Text=minerCost(q)
    if category=="Frame" and id=="F2" then cost.Text=doubleFramePrice().." per frame\n"..(player:GetAttribute("DoubleFrames") or 0).." available • buy at workshop" elseif multiplier==2 then cost.Text="TWO DRILL HEADS\n"..cost.Text end
    UI.Affordability(row,cost,affordable(q,true),q.RequiredLevel,Progression.PlayerLevel(player))
   end)
  end
  for _,v in ipairs(componentPopup:GetDescendants()) do if v:IsA("GuiObject") then v.ZIndex=v.Name=="PickaxeInfo" and 43 or 41 end end
 end
end
local function drawSpot()
 local spotId=selectedSpot;local record=placements:FindFirstChild(spotId)
 local top=UI.Row(body,114);top.Name="CurrentMinerRow"
 local current=UI.Button(top,"",UDim2.new(record and .66 or 1,-4,1,0),UDim2.new(),function() remotes.GameRequest:FireServer("Place",spotId,"") end);current.Name="InstalledMiner"
 local text=UI.Text(current,"EMPTY SPOT\nChoose a miner below.",UDim2.new(1,-120,1,0),UDim2.fromOffset(116,0),12)
 if record then
  local spec=Rules.Build(record:GetAttribute("Build"))
  if spec then
   local thumb=Instance.new("Frame");thumb.Size=UDim2.fromOffset(110,108);thumb.BackgroundTransparency=1;thumb.Parent=current;MinerPreview.Thumbnail(thumb,spec)
   text.Text="INSTALLED\n"..Config.Heads[spec.Head].Name.."\n"..Config.Engines[spec.Engine].Name.."\nClick to return to bag"
  end
  local repair=UI.Button(top,"",UDim2.new(.34,-4,1,0),UDim2.new(.66,4,0,0),function() remotes.GameRequest:FireServer("RepairMiner",spotId) end);repair.Name="RepairMiner"
  watch(function()
   local build=Rules.Build(record:GetAttribute("Build"));if not build then return end
   local available={};for ore in pairs(Config.Heads[build.Head].Costs) do available[ore]=bag[ore].Value+warehouse[ore].Value end
   local q=Rules.Repair(build.Head,record:GetAttribute("HeadDurability") or Config.Heads[build.Head].Durability,available,Rules.HeadCount(build))
   local costs={};for _,ore in ipairs(Config.InventoryOreOrder) do if (q.Costs[ore] or 0)>0 then table.insert(costs,compact(q.Costs[ore]).." "..ore) end end
   repair.Text="DRILL "..math.floor(q.Remaining/q.Max*100).."%\n"..(q.Gain>0 and (player:GetAttribute("SpannerUses") or 0)>=1 and "Repair to "..math.floor((q.Remaining+q.Gain)/q.Max*100).."%\n"..table.concat(costs," + ").." + 1 wrench use" or q.Remaining==q.Max and "Fully repaired" or (player:GetAttribute("SpannerUses") or 0)<1 and "Buy a wrench" or "Needs repair ores")
   UI.Affordability(repair,repair,q.Gain>0 and (player:GetAttribute("SpannerUses") or 0)>=1);if q.Remaining==q.Max then repair.TextColor3=UI.Colors.Text end
  end)
 end
 labelRow("MINERS IN YOUR BAG • Click one to place or swap",34)
 local available=0
 for _,item in ipairs(miners:GetChildren()) do
  local spec=Rules.Build(item:GetAttribute("Build"))
  if spec and not item:GetAttribute("Building") then
   available+=1
   local row=UI.ClickRow(body,94,function() remotes.GameRequest:FireServer("Place",spotId,item.Name) end);row.Name="BagMiner_"..item.Name
   local thumb=Instance.new("Frame");thumb.Size=UDim2.fromOffset(110,90);thumb.Position=UDim2.fromOffset(2,2);thumb.BackgroundTransparency=1;thumb.Parent=row;MinerPreview.Thumbnail(thumb,spec)
   UI.Text(row,Config.Heads[spec.Head].Name.." • "..Config.Engines[spec.Engine].Name.."\n"..Config.Baskets[spec.Basket].Name.." • "..Config.Frames[spec.Frame].Name.."\nDrill "..math.floor((item:GetAttribute("HeadDurability") or Config.Heads[spec.Head].Durability)/Config.Heads[spec.Head].Durability*100).."%",UDim2.new(1,-126,1,0),UDim2.fromOffset(120,0),13)
  end
 end
 if available==0 then labelRow("No miners in your bag. Build one at the miners shop.",54) end
 UI.Button(footer,"Close [F] • Walk up to installed miners to collect",UDim2.fromScale(1,1),nil,function() open(nil) end)
end
local renderRevision=0
render=function()
 renderRevision+=1
 levelLock.Visible=false
 if farmersLocked then farmersLocked.Visible=false end
 farmSellAction=nil; refreshers={}; if componentPopup then componentPopup:Destroy();componentPopup=nil end; UI.Clear(body); emptyFooter(); sellHeld=false
 -- Keep outer card glows inside the scrolling viewport, including its first row.
 local padding=Instance.new("UIPadding");padding.Name="ShopContentMargin"
 padding.PaddingTop=UDim.new(0,10);padding.PaddingBottom=UDim.new(0,10)
 padding.PaddingLeft=UDim.new(0,10);padding.PaddingRight=UDim.new(0,10);padding.Parent=body
 toast.Position=UDim2.new(.5,0,0,UI.HUDLayout(gui.AbsoluteSize).ToastY)
 menuCore(mode~=nil or player:GetAttribute("LocalDailyActive")==true or player:GetAttribute("LocalSantaActive") or player:GetAttribute("LocalGiftActive")==true or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalLevelActive")==true)
 if not mode then panel.Visible=false; return end
 if farmMode and mode=="Farmers" and (player:GetAttribute("Rebirths") or 0)<1 then
  panel.Visible=false
  if not farmersLocked then
   farmersLocked=FarmView.FarmersLocked(gui,function() dismissedShop=nearShop;open(nil) end)
  end
  farmersLocked.Visible=true
  return
 end
 local locked=mode=="HalloweenLocked" and "Halloween" or mode=="Miners" and "Miners" or (mode=="Warehouse" or mode=="WarehouseUpgrades") and "Warehouse"
 if locked and not Access.Allowed(Progression.PlayerLevel(player),locked) then
  panel.Visible=false;levelLock.Visible=true;lockTitle.Text="LEVEL "..Access.Levels[locked].." REQUIRED";lockMessage.Text=Access.Message(locked);return
 end
 if mode=="HalloweenLocked" then panel.Visible=false;return end
 local farmCategoryMenu=farmMode and (mode=="Pickaxes" and not shopPage or mode=="Items" and not itemPage
  or mode=="Temple" and upgradePages and not upgradePage)
 limits.MaxSize=farmCategoryMenu and Vector2.new(824,278) or Vector2.new(1400,1100)
 panel.Size=UDim2.new(.96,0,1,mode=="Inventory" and -110 or -16)
 panel.Position=UDim2.new(.5,0,.5,mode=="Inventory" and -47 or 0)
 panel.Visible=true
 local minerMenu=mode=="Miners" and not minerPage and not construction and Progression.PlayerLevel(player)>=Config.MinersLevel
 footer.Visible=mode~="Farmers" and not minerMenu
  and (not farmMode or mode~="Items" or itemPage~=nil)
  and (not farmMode or mode~="Pickaxes" or shopPage~=nil)
  and (mode~="Temple" or not upgradePages or upgradePage~=nil)
 local footerHeight=(mode=="Warehouse" or mode=="SharedBin" or mode=="Temple" and upgradePages) and 44 or 72
 footer.Size=UDim2.new(1,-24,0,footerHeight)
 footer.Position=UDim2.new(0,12,1,-footerHeight-8)
 body.Size=UDim2.new(1,-24,1,footer.Visible and -footerHeight-62 or -54)
 updateHeader()
 if farmMode and mode=="Pickaxes" then
  local function navigate(page) shopPage=page;body.CanvasPosition=Vector2.zero;render() end
  FarmView.Shop({Body=body,Grid=tileGrid,Send=request,Watch=watch,Player=player,Navigate=navigate,
   Info=showShopItemInfo},shopPage)
 elseif farmMode and mode=="Farmers" then
  FarmView.Farmers(body,player,request,watch)
 elseif farmMode and mode=="Jingles" then
  FarmView.Jingles({Body=body,Grid=tileGrid,Send=request,Watch=watch,Player=player,
   Info=showItemInfo})
  UI.Text(footer,"Tap an item to buy it with candy canes.",UDim2.fromScale(1,1),nil,14)
 elseif farmMode and mode=="Sell" then
  farmSellAction=FarmView.Sell({Body=body,Footer=footer,Grid=tileGrid,Send=request,Player=player,Touch=Input.PreferredInput==Enum.PreferredInput.Touch,Info=showItemInfo,
   Navigate=function(id) saleCrop=id;body.CanvasPosition=Vector2.zero;render() end,
   Close=function() dismissedShop=nearShop;open(nil) end},saleCrop)
 elseif mode=="Pickaxes" then drawPickaxes() elseif mode=="Upgrades" or mode=="Temple" or mode=="WarehouseUpgrades" or mode=="Items" then drawUpgrades() elseif mode=="Sell" then drawSell()
 elseif mode=="SharedBin" then drawSharedBin() elseif mode=="Warehouse" then drawWarehouse() elseif mode=="Miners" then drawMinerShop() elseif mode=="Inventory" then drawInventory() elseif mode=="Spot" then drawSpot() end
 if footer.Visible and not footer:FindFirstChildWhichIsA("GuiObject") then
  footer.Visible=false
  body.Size=UDim2.new(1,-24,1,-54)
 end
end
local function renderPreservingScroll()
 local position=body.CanvasPosition
 render()
 local revision=renderRevision
 task.defer(function()
  RunService.Heartbeat:Wait()
  if revision~=renderRevision or not panel.Visible then return end
  local maximum=body.AbsoluteCanvasSize-body.AbsoluteSize
  body.CanvasPosition=Vector2.new(math.clamp(position.X,0,math.max(0,maximum.X)),
   math.clamp(position.Y,0,math.max(0,maximum.Y)))
 end)
end
open=function(nextMode)
 if nextMode and Config.SprintOnlyAttribute and player:GetAttribute(Config.SprintOnlyAttribute) then return end
 if nextMode and (player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalDailyActive") or player:GetAttribute("LocalSantaActive") or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalLevelActive") or player:GetAttribute("LocalTutorialActive")) then return end
 if nextMode==mode then return end
 if activeFarmPrompt then
  local previous=activeFarmPrompt
  activeFarmPrompt=nil
  task.delay(.15,function()
   if previous.Parent and activeFarmPrompt~=previous then previous.Enabled=true end
  end)
 end
 closePickaxeStats()
 closeCropDetails()
 shopPage,saleCrop,itemPage,upgradePage=nil,nil,nil,nil
 mode=nextMode;confirmSell=nil; picker=nil;minerPage=nil;editingMiner=nil;transferSelection=nil;sellSource=nil;binPage=nil
 if mode=='SharedBin' then body.CanvasPosition=Vector2.zero end
 player:SetAttribute("LocalMenuMode",mode)
 player:SetAttribute("LocalBagOpen",mode=="Inventory")
 player:SetAttribute("LocalShopActive",mode~=nil)
 local tip=({SharedBin="RubbishBin",Miners="Workshop",Warehouse="Warehouse",Temple="Temple",Inventory="Bag"})[mode]
 if tip and (not farmMode or mode=="SharedBin") and (not Access.Levels[mode] or Access.Allowed(Progression.PlayerLevel(player),mode)) and not player:GetAttribute(tip.."TipTriggered") then remotes.GameRequest:FireServer("VisitTutorial",tip) end
 if mode=="Sell" then for _,id in ipairs(Config.InventoryOreOrder) do selection[id]=bag[id].Value end end
 render()
end
local function toggleInventory() if mode=="Inventory" then dismissedShop=nearShop;open(nil) else open("Inventory") end end
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function() open(nil);nearShop=nil;nearSpot=nil;selectedSpot=nil;dismissedShop=nil;benchMode=nil;activeBin=nil end)
local toggleBag=Instance.new("BindableEvent");toggleBag.Name="ToggleBag";toggleBag.Parent=gui
toggleBag.Event:Connect(toggleInventory)
local equipBelt=Instance.new("BindableEvent");equipBelt.Name="EquipBeltItem";equipBelt.Parent=gui
local openJingles=Instance.new("BindableEvent");openJingles.Name="OpenJinglesShop";openJingles.Parent=gui
equipBelt.Event:Connect(function(key)
 if typeof(key)~="string" then return end
 if farmMode and Config.FarmClearingTools[key] then
  request("FarmEquip",key)
  if mode=="Inventory" then dismissedShop=nearShop;open(nil) end
  return
 end
 if farmMode and Config.FarmWateringCans[key] then
  request("FarmEquip",key)
  if mode=="Inventory" then dismissedShop=nearShop;open(nil) end
  return
 end
 if farmMode then
  local crop=FarmCatalog.Item(key)
  if crop then
   if FarmCatalog.Plantable(key) and farmBag[key].Value>0 then
    request("FarmEquip",key)
    if mode=="Inventory" then dismissedShop=nearShop;open(nil) end
   end
   return
  end
 end
 local id=key:match("^PickaxeStack:(.+)$")
 if id then request("EquipPickaxe",key)
 elseif key=="SpannerUses" then request("EquipSpanner")
 elseif key=="Torches" then request("EquipTorch")
 elseif key=="Bread" then request("EquipBread")
 elseif key=="HotChocolates" then request("EquipHotChocolate")
 elseif key=="Snowballs" then request("EquipSnowball")
 elseif key=="SuperBoosts" then request("EquipSuperBoost")
 elseif key=="EnergyDrinks" then request("EquipEnergyDrink")
 elseif key=="Cake" then request("EquipCake")
 elseif key=="EnergyFudge" then request("EquipEnergyFudge")
 elseif key=="TeleportCrystals" then request("EquipTeleportCrystal") end
end)
Actions:BindActionAtPriority("OpenInventory",function(_,state)
 if state==Enum.UserInputState.Begin and not Input:GetFocusedTextBox() then toggleInventory(); return Enum.ContextActionResult.Sink end
 return Enum.ContextActionResult.Pass
end,false,3000,Enum.KeyCode.B)
Actions:BindActionAtPriority("HoldToSell",function(_,state)
 if mode~="Sell" or Input:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
 if farmMode then
  if state==Enum.UserInputState.Begin and farmSellAction and not saleCrop then farmSellAction() end
  return Enum.ContextActionResult.Sink
 end
 if not sellSource then return Enum.ContextActionResult.Pass end
 if state==Enum.UserInputState.Begin then sellHeld=true; sellStarted=os.clock()
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then sellHeld=false end
 return Enum.ContextActionResult.Sink
end,false,3000,Enum.KeyCode.E,Enum.KeyCode.ButtonX)
Actions:BindAction("ManageMiner",function(_,state)
 if state==Enum.UserInputState.Begin and not player:GetAttribute("LocalTutorialActive") and Progression.PlayerLevel(player)>=Config.MinersLevel and nearSpot and not Input:GetFocusedTextBox() and not player:GetAttribute("LocalMerchantActive") then
  selectedSpot=nearSpot.Name; if mode=="Spot" then open(nil) else open("Spot") end; return Enum.ContextActionResult.Sink
 end
 return Enum.ContextActionResult.Pass
end,true,Enum.KeyCode.F,Enum.KeyCode.ButtonY)
Actions:SetTitle("ManageMiner","Miners")
Actions:SetPosition("ManageMiner",UDim2.fromScale(.55,.65))
UI.TouchAction(Actions,"ManageMiner",144,134,false)
Input.WindowFocusReleased:Connect(function() sellHeld=false end)
local function distance(root,part)
 -- A shop marker that is not a part must not break the per-tick scan that opens every shop.
 if not part:IsA("BasePart") then return math.huge end
 local p,h=part.CFrame:PointToObjectSpace(root.Position),part.Size/2
 return (p-Vector3.new(math.clamp(p.X,-h.X,h.X),math.clamp(p.Y,-h.Y,h.Y),math.clamp(p.Z,-h.Z,h.Z))).Magnitude
end
local VillageClick=require(remotes.VillageClick)
local restingAtBench=function(humanoid,map)return VillageClick.Resting(player,map)end
local farmInteraction,farmInteractionPad,farmPadInside
local farmShopModes={PickaxeShop="Pickaxes",SellShop="Sell",TempleShop="Temple",FarmItemsShop="Items",FarmersShop="Farmers"}
local farmPadStalls={"PickaxeShop","SellShop","TempleShop","FarmItemsShop","FarmersShop"}
-- Jingles' dialogue opens his shop; it stays open while the player is within reach of him.
openJingles.Event:Connect(function(anchor)
 if not farmMode or typeof(anchor)~="Instance" or not anchor:IsA("BasePart") or mode then return end
 dismissedShop=nil
 open("Jingles")
 if mode=="Jingles" then farmInteraction,farmInteractionPad,nearShop=anchor,nil,"Jingles" end
end)
if farmMode then
 game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt,who)
  if who~=player or mode or not player:GetAttribute("ProfileReady") then return end
  local map=workspace:FindFirstChild(Config.WorldName)
  if not map then return end
  local target=prompt.Parent
  if not target then return end
  if target:IsA("Attachment") then target=target.Parent end
  if not target then return end
  local nextMode
  local bin
  if prompt.Name=="OpenFarmStall" and target.Parent==map:FindFirstChild("SharedBins") and target:GetAttribute("SharedBin") then
   nextMode="SharedBin";bin=target.Name
  end
  if not nextMode then return end
  activeBin=bin
  dismissedShop=nil
  open(nextMode)
  if mode==nextMode then
   activeFarmPrompt=prompt
   prompt.Enabled=false
   farmInteraction=target
   farmInteractionPad=nil
   nearShop=nextMode
  else
   activeBin=nil
  end
 end)
else
 VillageClick.Connect(player,function(key)
  local modes={TempleShop="Temple",PickaxeShop="Pickaxes",UpgradeShop="Upgrades",SellShop="Sell",WarehouseShop="Warehouse"}
  if modes[key] then benchMode=modes[key];dismissedShop=nil;open(benchMode) end
 end)
end

local elapsed=0
local bagWasFull=false
local warehouseWasFull=false
local binTutorialRetry=0
RunService.Heartbeat:Connect(function(dt)
 elapsed+=dt; if elapsed<.1 then return end; elapsed=0
 local character=player.Character; local root=character and character:FindFirstChild("HumanoidRootPart")
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local map=workspace:FindFirstChild(Config.WorldName)
 local nextShop,nextSpot,nextBin
 local resting=map and player:GetAttribute("ProfileReady") and restingAtBench(humanoid,map)
 if not resting then benchMode=nil end
 if root and humanoid and humanoid.Health>0 and map and player:GetAttribute("ProfileReady") then
  if farmMode then
   local pad,stall
   for _,id in farmPadStalls do
    local candidate=map:FindFirstChild(id.."Pad")
    if candidate then
     local position=candidate.CFrame:PointToObjectSpace(root.Position)
     if math.abs(position.X)<=candidate.Size.X/2 and math.abs(position.Z)<=candidate.Size.Z/2 and math.abs(position.Y)<5 then
      pad,stall=candidate,map:FindFirstChild(id)
      break
     end
    end
   end
   if farmInteractionPad and farmInteractionPad~=pad then
    if mode==nearShop then open(nil) end
    farmInteraction,farmInteractionPad=nil,nil
   end
   if pad~=farmPadInside then
    farmPadInside=pad
    if stall and not mode and distance(root,stall)<=Config.ShopRange then
     local nextMode=farmShopModes[stall.Name]
     open(nextMode)
     if mode==nextMode then
      farmInteraction,farmInteractionPad=stall,pad
      nearShop=nextMode
      dismissedShop=nil
     end
    end
   end
   local jingles=mode=="Jingles"
   if mode and farmInteraction and farmInteraction:IsDescendantOf(jingles and workspace or map) and distance(root,farmInteraction)<=(jingles and Config.JinglesRange or Config.ShopRange) then
    nextShop=nearShop
    if mode=="SharedBin" then nextBin=farmInteraction.Name end
   else
    farmInteraction,farmInteractionPad=nil,nil
   end
  elseif resting then nextShop=benchMode else
  local bins=map:FindFirstChild('SharedBins')
  if bins then for _,name in Config.BinNames do local p=bins:FindFirstChild(name);if p and distance(root,p)<=Config.ShopRange then nextShop='SharedBin';nextBin=name;break end end end
  if not nextShop then
  for _,entry in ipairs({{"PickaxeShop","Pickaxes"},{"UpgradeShop","Upgrades"},{"TempleShop","Temple"},{"SellShop","Sell"},{"WarehouseShop","Warehouse"},{"MinersShop","Miners"}}) do
   local part=map:FindFirstChild(entry[1]); if part and distance(root,part)<=Config.ShopRange then nextShop=entry[2]; break end
  end
  local forest=map:FindFirstChild("Halloween forest");local frame=forest and forest:GetAttribute("ForestFrame")
  if frame and not Access.Allowed(Progression.PlayerLevel(player),"Halloween") then
   local at=frame:PointToObjectSpace(root.Position)
   if math.abs(at.X)<=12 and at.Z>=-16 and at.Z<=8 and math.abs(at.Y)<10 then nextShop="HalloweenLocked" end
  end
  end
  end
  local best=Config.SpotRange
  local spots=map:FindFirstChild("MinerSpots")
  if spots and Progression.PlayerLevel(player)>=Config.MinersLevel then
  for _,spot in ipairs(spots:GetChildren()) do local d=distance(root,spot); if d<=best then best=d; nextSpot=spot end end
  end
 end
 if nextBin~=activeBin then
  activeBin=nextBin;transferSelection=nil;binPage=nil
  if mode=='SharedBin' and nextShop=='SharedBin' then body.CanvasPosition=Vector2.zero;render() end
 end
 if nextShop~=nearShop then
  if nextShop~=dismissedShop then dismissedShop=nil end
  nearShop=nextShop
  if nextShop and nextShop~=dismissedShop then open(nextShop) elseif mode~="Inventory" and mode~="Spot" then open(nil) end
 end
 if not farmMode and nextShop and nextShop~=dismissedShop and mode==nil then open(nextShop) end
 nearSpot=nextSpot
 if mode=="Spot" and (not nearSpot or nearSpot.Name~=selectedSpot) then open(nil) end
 UI.TouchAction(Actions,"ManageMiner",144,134,nearSpot~=nil and nearShop==nil and mode==nil and not player:GetAttribute("LocalMerchantActive"))
 local controlHint=""
 if nearShop==nil and mode==nil then
  if not Input.TouchEnabled and nearSpot then
   controlHint="[F] Manage "..(nearSpot:GetAttribute("RepairOnly") and "repair bay" or nearSpot:GetAttribute("OreType").." miner")
  end
  if player:GetAttribute("LocalKeyboardMineHint") then
   controlHint="Hold E to mine"..(controlHint~="" and "\n"..controlHint or "")
  end
 end
 spotHint.Text=controlHint
 if not root or not humanoid or humanoid.Health<=0 then open(nil) end
 if player:GetAttribute("ProfileReady") then
  local full=Rules.BagUsed(player)>=Progression.Capacity(player)
  if full and not bagWasFull then showToast("Bag full") end
  bagWasFull=full
  local storageFull=Rules.Count(warehouse)>=Progression.WarehouseCapacity(player)
  if storageFull and not warehouseWasFull then showToast("Warehouse full") end
  warehouseWasFull=storageFull
 else
  bagWasFull=false;warehouseWasFull=false
 end
 if mode=='SharedBin' and not player:GetAttribute('RubbishBinTipTriggered') and os.clock()-binTutorialRetry>.75 then
  binTutorialRetry=os.clock();remotes.GameRequest:FireServer('VisitTutorial','RubbishBin')
 end
 -- Shop details are already refreshed by their value and attribute signals.
 -- Keep the periodic work only for the warehouse upgrade button's pulse.
 if mode=="Warehouse" or mode=="WarehouseUpgrades" then updateHeader() end
end)
local queuedRevision
local function scheduleRender()
 local revision=renderRevision
 if queuedRevision==revision then return end
 queuedRevision=revision
 task.defer(function()
  if revision==renderRevision then renderPreservingScroll() end
 end)
end
task.spawn(function()
 local contents=remotes:WaitForChild('SharedBinContents',15)
 if not contents then return end
 local function updated()
  if mode=='SharedBin' and binPage~='Bag' then scheduleRender() end
 end
 contents:GetAttributeChangedSignal('Revision'):Connect(updated)
 local function added(row)row.AttributeChanged:Connect(updated);updated()end
 for _,row in contents:GetChildren() do row.AttributeChanged:Connect(updated) end
 contents.ChildAdded:Connect(added);contents.ChildRemoved:Connect(updated)
end)
local function changed(structural)
 if structural and (mode=="SharedBin" or mode=="Sell" or mode=="Warehouse" or mode=="Inventory" or mode=="Spot" or mode=="Miners" and not minerPage) then
  scheduleRender()
 else refresh() end
end
for _,folder in ipairs({bag,warehouse,miners,farmBag}) do
 for _,v in ipairs(folder:GetChildren()) do if v:IsA("IntValue") then v.Changed:Connect(function() changed(true) end) else v.AttributeChanged:Connect(function() changed(true) end) end end
 folder.ChildAdded:Connect(function(v) if v:IsA("IntValue") then v.Changed:Connect(function() changed(true) end) else v.AttributeChanged:Connect(function() changed(true) end) end; changed(true) end)
 folder.ChildRemoved:Connect(function() changed(true) end)
end
placements.ChildAdded:Connect(function() changed(true) end); placements.ChildRemoved:Connect(function() changed(true) end)
picks.ChildAdded:Connect(function() changed(true) end); picks.ChildRemoved:Connect(function() changed(true) end)
for _,item in ipairs(picks:GetChildren()) do item.AttributeChanged:Connect(function() changed(true) end) end
picks.ChildAdded:Connect(function(item) item.AttributeChanged:Connect(function() changed(true) end) end)
player.AttributeChanged:Connect(refresh)
if farmMode then
 for _,key in Config.FarmClearingToolOrder do
  player:GetAttributeChangedSignal(key):Connect(function() changed(true) end)
 end
 for _,key in Config.FarmWateringBagOrder do
  player:GetAttributeChangedSignal(key):Connect(function() changed(true) end)
 end
 player:GetAttributeChangedSignal("SuperBoosts"):Connect(function() changed(true) end)
end
player:GetAttributeChangedSignal("TeleportCrystals"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("TeleportOrbOneCharge"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("TeleportOrbTwoCharges"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("PendingTeleportCrystals"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("SpiderLegs"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("SpannerUses"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("Torches"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("Bread"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("Snowballs"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("EnergyDrinks"):Connect(function() changed(true) end)
for _,key in {"Cake","CakeOneUse","CakeTwoUses"} do player:GetAttributeChangedSignal(key):Connect(function() changed(true) end) end
if Config.Features.EnergyFudge then player:GetAttributeChangedSignal("EnergyFudge"):Connect(function() changed(true) end) end
for _,key in {"DrinkOneUse","DrinkTwoUses","DrinkThreeUses","HotChocolates","CocoaOneSip"} do player:GetAttributeChangedSignal(key):Connect(function() changed(true) end) end
player:GetAttributeChangedSignal("PendingEnergyDrinks"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("PendingBread"):Connect(function() changed(true) end)
player:GetAttributeChangedSignal("LocalMerchantActive"):Connect(function()
 if player:GetAttribute("LocalMerchantActive") then dismissedShop=nearShop;open(nil) end
end)
for _,name in {"LocalDailyActive","LocalSantaActive","LocalGiftActive","LocalLevelActive","LocalSettingsActive"} do player:GetAttributeChangedSignal(name):Connect(function() menuCore(mode~=nil or player:GetAttribute("LocalDailyActive")==true or player:GetAttribute("LocalSantaActive") or player:GetAttribute("LocalGiftActive")==true or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalLevelActive")==true) end) end
for _,id in Config.ShopPickaxeOrder do
 if Config.Pickaxes[id].MiningXPMultiplier then player:GetAttributeChangedSignal("PendingPickaxe_"..id):Connect(refresh) end
end
player:GetAttributeChangedSignal("Rebirths"):Connect(function()
 if not farmMode then return end
 if mode=="Farmers" or mode=="Pickaxes" or mode=="Upgrades" or mode=="Items" then render() end
end)
player:GetAttributeChangedSignal("FarmerRank"):Connect(function() if farmMode and mode=="Farmers" then render() end end)
if farmMode then
 player:GetAttributeChangedSignal("AdminEnabled"):Connect(function() if mode=="Farmers" then render() end end)
end
local lastLevel=Progression.PlayerLevel(player)
player:GetAttributeChangedSignal("XP"):Connect(function()
 local level=Progression.PlayerLevel(player)
 if level~=lastLevel and (mode=="Miners" or mode=="Pickaxes" and not farmMode or mode=="HalloweenLocked" or mode=="SharedBin") then scheduleRender() end
 lastLevel=level
end)
player:GetAttributeChangedSignal("FarmersHired"):Connect(function() if farmMode and mode=="Farmers" then refresh() end end)
player:GetAttributeChangedSignal("RebirthEarned"):Connect(function()
 -- Farmer sales raise RebirthEarned. Crop tiles do not depend on it, so leave
 -- the grain shop in place; shared-bin unlocks do depend on it and must refresh.
 if farmMode and mode=="SharedBin" then renderPreservingScroll() end
end)
player:GetAttributeChangedSignal("BuyStallRank"):Connect(function() if farmMode and mode=="SharedBin" then render() end end)
cash.Changed:Connect(refresh)
player:GetAttributeChangedSignal("Gems"):Connect(refresh)
local toastRevision=0
local toastTween
local oreNote,oreTotal,oreExpires=nil,0,0
local warningRevision=0
local warningTween
showToast=function(message,style)
 local warning=message=="Not enough space in bag" or message=="Not enough space" or message=="Warehouse full" or message:match("^Bag full") or message:match("^You need %d")
 if warning then
  if message:match("^Bag full") then message="Bag full" end
  if warningTween then warningTween:Cancel() end
  warningRevision+=1;local revision=warningRevision
  warningToast.Text=message;warningToast.TextTransparency=0;warningToast.BackgroundTransparency=0;warningToast.Visible=true
  task.delay(math.clamp(#message/22,2.5,6),function()
   if warningRevision~=revision then return end
   warningTween=game:GetService("TweenService"):Create(warningToast,TweenInfo.new(.25),{TextTransparency=1,BackgroundTransparency=1});warningTween:Play()
   task.delay(.25,function() if warningRevision==revision then warningToast.Visible=false end end)
  end)
  return
 end
 if message=="Miner upgraded." and mode=="Miners" then minerPage=nil;editingMiner=nil;picker=nil;render() end
 local amount,ore=message:match("^%+(%d+) ([%a]+)")
 if amount and (Config.Ores[ore] or ore=="Snowball") then
  oreTotal=(oreNote==ore and os.clock()<oreExpires and oreTotal or 0)+tonumber(amount)
  oreNote=ore;oreExpires=os.clock()+1.1
  message="+"..oreTotal.." "..ore
 else oreNote=nil;oreTotal=0;oreExpires=0 end
 if toastTween then toastTween:Cancel() end
 toastRevision+=1; local revision=toastRevision; toast.Text=message; toast.TextTransparency=0
 local tutorialNotice=style=="gold"
 toast.BackgroundColor3=tutorialNotice and Color3.fromRGB(91,69,29) or UI.Colors.Panel
 toast.TextColor3=tutorialNotice and UI.Colors.Gold or UI.Colors.Text
 toast.BackgroundTransparency=tutorialNotice and .08 or .25;toast.Visible=true
 local mining=message:match("^%+%d+ ")~=nil
 task.delay(mining and .85 or math.clamp(#message/22,2.5,6),function()
  if toastRevision~=revision then return end
  toastTween=game:GetService("TweenService"):Create(toast,TweenInfo.new(.25),{TextTransparency=1,BackgroundTransparency=1}); toastTween:Play()
  task.delay(.25,function() if toastRevision==revision then toast.Visible=false end end)
 end)
end
local localToast=Instance.new("BindableEvent");localToast.Name="LocalToast";localToast.Parent=gui;localToast.Event:Connect(function(message,style) showToast(message,style) end)
remotes.Feedback.OnClientEvent:Connect(function(message,cue,payload)
	if cue=="FarmFirstFarmerHired" then return end
 if cue=="FarmTutorialSeedBought" and mode=="Pickaxes" then open(nil) end
 if cue=="LevelLocked" and payload=="Halloween" then open("HalloweenLocked");return end
 if cue=="Jingles" or cue=="SantaGift" or cue=="AdventGift" or cue=="DailyGift" or cue=="QuestGift" or cue=="CoinPurchase" or cue=="ChestPickup" and typeof(payload)=="table" and payload.Kind=="LostBag" then return end
 if cue=="TutorialPickaxeBought" and mode=="Pickaxes" then benchMode=nil;dismissedShop=nearShop;open(nil) end
 if cue=="TutorialSaleCompleted" and mode=="Sell" then benchMode=nil;dismissedShop=nearShop;open(nil) end
 if (cue=="TutorialContinuousMiningBought" or cue=="TutorialRunBought") and mode=="Temple" then benchMode=nil;dismissedShop=nearShop;open(nil) end
 if cue=="TutorialBreadBought" and mode=="Items" then benchMode=nil;dismissedShop=nearShop;open(nil) end
 if construction and not construction.Deadline then construction=nil;if mode=="Miners" then render() end end
 if cue=="GemsAwarded" then message=message.."  •  "..UI.GemText(compact(payload),false,true) end
 showToast(message)
end)
remotes:WaitForChild("MinerBuildStatus").OnClientEvent:Connect(function(phase,id,key,deadline)
 if phase=="Start" then
  construction={Id=id,Key=key,Deadline=deadline};picker=nil
  if mode=="Miners" then render() end
 elseif phase=="Rejected" then construction=nil;if mode=="Miners" then render() end
 elseif phase=="Complete" then
  if construction and construction.Id==id and mode=="Miners" then construction.Complete=true
  else construction=nil;minerPage=nil;showToast("Your new miner is in your bag.") end
 end
end)
