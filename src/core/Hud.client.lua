local player=game.Players.LocalPlayer
local UI=require(game.ReplicatedStorage.Mining.UI)
local compact=require(game.ReplicatedStorage.Mining.NumberFormat).Compact
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
local numbers=require(game.ReplicatedStorage.Mining.NumberFormat)
local shownCash=cash.Value
local balanceAnimation=false
local gui=Instance.new("ScreenGui");gui.Name="MiningHUD";gui.DisplayOrder=40;gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.Parent=player:WaitForChild("PlayerGui")
local label=Instance.new("TextButton");label.Name="Cash";label.AutoButtonColor=true;label.AnchorPoint=Vector2.new(1,0);label.Position=UDim2.new(1,-12,0,3);label.Size=UDim2.new(.27,-66,0,25)
label.BackgroundColor3=Color3.fromRGB(23,30,39);label.BackgroundTransparency=.12;label.TextColor3=Color3.fromRGB(255,216,117);label.Font=Enum.Font.GothamBold;label.TextSize=14;label.Parent=gui
UI.BindGold(label)
local gemLabel=label:Clone();gemLabel.Name="Gems";gemLabel.TextColor3=UI.Colors.Gems;gemLabel.RichText=true;gemLabel.Parent=gui
UI.BindGold(gemLabel)
gemLabel.Activated:Connect(function()
 local interface=player.PlayerGui:FindFirstChild("GameInterface")
 local offers=interface and interface:FindFirstChild("OpenPurchaseOffers")
 if offers then offers:Fire("Gems") end
end)
label.Activated:Connect(function()
 local interface=player.PlayerGui:FindFirstChild("GameInterface")
 local offers=interface and interface:FindFirstChild("OpenPurchaseOffers")
 if offers then offers:Fire("Coins") end
end)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Farm=Config.Features.Crops and require(game.ReplicatedStorage.Mining.FarmCatalog)
local walletDigits=Config.WalletSignificantDigits or 3
local warehouse=player:WaitForChild("Warehouse")
local storageBar=Instance.new("Frame");storageBar.Name="WarehouseBar";storageBar.AnchorPoint=label.AnchorPoint;storageBar.Position=UDim2.new(1,-12,0,31);storageBar.Size=UDim2.new(.27,-66,0,18);storageBar.BackgroundColor3=Color3.fromRGB(23,30,39);storageBar.BorderSizePixel=0;storageBar.ClipsDescendants=true;storageBar.Parent=gui
Instance.new("UICorner",storageBar).CornerRadius=UDim.new(0,4)
local storageFill=Instance.new("Frame");storageFill.Name="Fill";storageFill.BorderSizePixel=0;storageFill.Parent=storageBar
Instance.new("UICorner",storageFill).CornerRadius=UDim.new(0,4)
local storageText=Instance.new("TextLabel");storageText.Name="Capacity";storageText.Size=UDim2.fromScale(1,1);storageText.BackgroundTransparency=1;storageText.Font=Enum.Font.GothamBold;storageText.TextSize=11;storageText.TextColor3=Color3.fromRGB(255,255,255);storageText.TextStrokeTransparency=.55;storageText.ZIndex=2;storageText.Parent=storageBar
local function refreshStorage()
 local used,capacity=Rules.Count(warehouse),Progression.WarehouseCapacity(player)
 local ratio=used/math.max(1,capacity)
 storageFill.Size=UDim2.fromScale(math.clamp(ratio,0,1),1)
 storageFill.BackgroundColor3=ratio>=1 and Color3.fromRGB(202,74,69) or ratio>.8 and Color3.fromRGB(222,147,55) or Color3.fromRGB(76,157,103)
 storageText.Text="Warehouse "..used.."/"..capacity
 storageBar.Visible=not Farm and not player:GetAttribute("LocalShopActive")
end
local function watchStorage(value)
 if value:IsA("IntValue") then value.Changed:Connect(refreshStorage) end
end
for _,value in warehouse:GetChildren() do watchStorage(value) end
warehouse.ChildAdded:Connect(function(value) watchStorage(value);refreshStorage() end)
warehouse.ChildRemoved:Connect(refreshStorage)
for _,name in {"WarehouseCapacity","DoubleShelvesOwned","LocalShopActive","ProfileReady"} do player:GetAttributeChangedSignal(name):Connect(refreshStorage) end
refreshStorage()
-- Candy canes sit under the coin balance and open a Gem exchange when tapped.
local candyLabel=Instance.new("TextButton");candyLabel.Name="CandyCanes";candyLabel.AutoButtonColor=true;candyLabel.AnchorPoint=Vector2.new(1,0);candyLabel.BackgroundColor3=Color3.fromRGB(23,30,39);candyLabel.BackgroundTransparency=.12
candyLabel.TextColor3=Color3.fromRGB(255,206,214);candyLabel.Font=Enum.Font.GothamBold;candyLabel.TextScaled=true;candyLabel.TextXAlignment=Enum.TextXAlignment.Right;candyLabel.Visible=false;candyLabel.Parent=gui
Instance.new("UICorner",candyLabel).CornerRadius=UDim.new(0,4)
do local limit=Instance.new("UITextSizeConstraint",candyLabel);limit.MinTextSize=8;limit.MaxTextSize=14 end
local candyPadding=Instance.new("UIPadding",candyLabel);candyPadding.PaddingLeft=UDim.new(0,26);candyPadding.PaddingRight=UDim.new(0,8)
local candyIcon=UI.Preview(candyLabel,"CandyCane");candyIcon.Name="CandyCaneIcon";candyIcon.Size=UDim2.fromOffset(22,22);candyIcon.Position=UDim2.new(0,-24,.5,-11)
local boostLabel=candyLabel:Clone();boostLabel.Name="SuperBoostTimer";boostLabel.TextColor3=Color3.fromRGB(255,226,150);boostLabel.Parent=gui
boostLabel.CandyCaneIcon:Destroy();boostLabel.UIPadding.PaddingLeft=UDim.new(0,8)
candyLabel.Activated:Connect(function()
 local interface=player.PlayerGui:FindFirstChild("GameInterface")
 local offers=interface and interface:FindFirstChild("OpenPurchaseOffers")
 if offers then offers:Fire("CandyCanes") end
end)
local function refreshCandy()
 local canes=player:GetAttribute("CandyCanes") or 0
 candyLabel.Text=compact(canes,walletDigits)
	 candyLabel.Visible=Farm~=nil and not player:GetAttribute("LocalShopActive")
 local left=(player:GetAttribute("SuperBoostUntil") or 0)-workspace:GetServerTimeNow()
 boostLabel.Visible=Farm~=nil and left>0 and not player:GetAttribute("LocalShopActive")
 if left>0 then boostLabel.Text=string.format("Super-boost %d:%02d",math.floor(left/60),math.floor(left%60)) end
end
for _,name in {"CandyCanes","SuperBoostUntil","LocalShopActive"} do player:GetAttributeChangedSignal(name):Connect(refreshCandy) end
task.spawn(function() while true do task.wait(.5);refreshCandy() end end)
local xpBar=Instance.new("Frame");xpBar.Name="XPBar";xpBar.AnchorPoint=Vector2.new(.5,0);xpBar.Position=UDim2.new(.52,0,0,31);xpBar.Size=UDim2.new(.38,0,0,14);xpBar.BackgroundColor3=Color3.fromRGB(31,39,53);xpBar.BorderSizePixel=0;xpBar.Parent=gui
local fill=Instance.new("Frame");fill.Name="Fill";fill.BackgroundColor3=Color3.fromRGB(94,147,203);fill.BorderSizePixel=0;fill.Parent=xpBar
local levelText=Instance.new("TextLabel");levelText.Size=UDim2.fromScale(1,1);levelText.BackgroundTransparency=1;levelText.TextColor3=Color3.new(1,1,1);levelText.Font=Enum.Font.GothamBold;levelText.TextSize=10;levelText.Parent=xpBar
UI.Responsive(gui,function(_,viewport)
 if viewport.X<100 or viewport.Y<100 then return end
 local layout=UI.HUDLayout(viewport)
 local wallet=layout.CashSize
 label.Position=layout.CashPosition;label.Size=UDim2.new(wallet.X.Scale/2,(wallet.X.Offset-4)/2,0,25)
 gemLabel.Size=label.Size
 gemLabel.Position=layout.CashPosition-UDim2.new(label.Size.X.Scale,label.Size.X.Offset+4,0,0)
 for _,balance in {label,gemLabel} do
  balance.TextScaled=true
  local limit=balance:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint",balance)
  limit.MinTextSize=8;limit.MaxTextSize=14
 end
 storageBar.Position=layout.WarehousePosition;storageBar.Size=UDim2.new(layout.CashSize.X.Scale,layout.CashSize.X.Offset,0,18)
 candyLabel.Position=layout.WarehousePosition;candyLabel.Size=UDim2.new(label.Size.X.Scale,label.Size.X.Offset,0,25)
 boostLabel.Position=layout.WarehousePosition+UDim2.fromOffset(0,29);boostLabel.Size=UDim2.new(label.Size.X.Scale*2,label.Size.X.Offset*2+4,0,22)
 xpBar.AnchorPoint=Vector2.zero;xpBar.Position=layout.XPPosition;xpBar.Size=layout.XPSize
end)
local function refresh()
 local level=Progression.PlayerLevel(player);local xp=player:GetAttribute("XP") or 0
 local current=Progression.XPForLevel(level);local nextXP=Progression.XPForLevel(math.min(Config.MaxPlayerLevel,level+1))
 fill.Size=UDim2.fromScale(level==Config.MaxPlayerLevel and 1 or math.clamp((xp-current)/math.max(1,nextXP-current),0,1),1)
 levelText.Text="LEVEL "..level..(level==Config.MaxPlayerLevel and " • MAX" or " • "..compact(xp-current).." / "..compact(nextXP-current).." XP")
 xpBar.Visible=not Farm and not player:GetAttribute("LocalShopActive")
 label.Text="◉ "..(Farm and compact(shownCash,walletDigits) or (balanceAnimation and numbers.Exact(math.floor(shownCash)) or compact(shownCash)));label.Visible=not player:GetAttribute("LocalShopActive")
 gemLabel.Visible=label.Visible
 gemLabel.Text=UI.GemText(compact(player:GetAttribute("Gems") or 0,walletDigits))
end
player:GetAttributeChangedSignal("XP"):Connect(refresh);cash.Changed:Connect(refresh);player:GetAttributeChangedSignal("Gems"):Connect(refresh);player:GetAttributeChangedSignal("LocalShopActive"):Connect(refresh);refresh()
local balanceEvent=Instance.new("BindableEvent");balanceEvent.Name="AnimateCoinBalance";balanceEvent.Parent=gui
local balanceGeneration=0
balanceEvent.Event:Connect(function(before,delay,duration)
 balanceGeneration+=1;local generation=balanceGeneration
 balanceAnimation=true;shownCash=before;refresh()
 if not duration then return end
 task.delay(delay,function()
  local started=os.clock();local connection
  connection=game:GetService("RunService").RenderStepped:Connect(function()
   if generation~=balanceGeneration then connection:Disconnect();return end
   local t=math.clamp((os.clock()-started)/duration,0,1)
   shownCash=before+(cash.Value-before)*(1-(1-t)^3);refresh()
   if t>=1 then connection:Disconnect();balanceAnimation=false;shownCash=cash.Value;refresh() end
  end)
 end)
end)
cash.Changed:Connect(function() if not balanceAnimation then shownCash=cash.Value;refresh() end end)

-- Local celebration, driven by replicated permanent XP. Profile loading never triggers it.
local Tween=game:GetService("TweenService")
local seenLevel=Progression.PlayerLevel(player)
local queue={};local celebrating=false
local skipToXP,dismissCelebration
local skipUntil=0
local skipPopups=Instance.new("BindableEvent");skipPopups.Name="SkipLevelUpPopups";skipPopups.Parent=gui
skipPopups.Event:Connect(function(skip)
 if skip==false then skipToXP=nil;return end
 skipToXP=Progression.XPForLevel(Config.MaxPlayerLevel)
 skipUntil=os.clock()+5
 table.clear(queue)
 if dismissCelebration then dismissCelebration() end
end)
local function celebrate()
 if not player:GetAttribute("ProfileReady") or celebrating or #queue==0 or player:GetAttribute("LocalDailyActive") or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalTutorialActive") then return end
 celebrating=true;player:SetAttribute("LocalLevelActive",true)
 local entry=table.remove(queue,1)
 local first=entry==2;local cardHeight=first and 410 or 380
 local layer=Instance.new("Frame");layer.Name="LevelUpCelebration";layer.Size=UDim2.fromScale(1,1);layer.BackgroundTransparency=1;layer.ZIndex=30;layer.Parent=gui
 local gold=Color3.fromRGB(238,201,126)
 local panel=Instance.new("Frame");panel.Name="MilestoneCard";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.fromOffset(420,cardHeight);panel.BackgroundColor3=Color3.new(1,1,1);panel.BorderSizePixel=0;panel.ZIndex=31;panel.Parent=layer
 Instance.new("UICorner",panel).CornerRadius=UDim.new(0,22)
 local gradient=Instance.new("UIGradient",panel);gradient.Color=ColorSequence.new(Color3.fromRGB(43,66,69),Color3.fromRGB(18,28,38));gradient.Rotation=75
 local stroke=Instance.new("UIStroke",panel);stroke.Color=gold;stroke.Transparency=.35;stroke.Thickness=1.5
 local scale=Instance.new("UIScale",panel)
 local function resize()
  local size=gui.AbsoluteSize;if size.X<1 or size.Y<1 then return end
  local short=size.Y<450
  if first then
   cardHeight=short and 340 or 410;panel.Size=UDim2.fromOffset(420,cardHeight)
   local badge=panel:FindFirstChild("LevelBadge");local title=panel:FindFirstChild("Title");local subtitle=panel:FindFirstChild("Subtitle");local button=panel:FindFirstChild("Continue")
   if badge then badge.Size=UDim2.fromOffset(short and 42 or 72,short and 42 or 72);badge.Position=UDim2.fromOffset(short and 189 or 174,short and 42 or 51);badge.Level.Size=UDim2.fromScale(1,1);badge.Level.TextSize=short and 24 or 34 end
   if title then title.Position=UDim2.fromOffset(24,short and 88 or 132) end
   if subtitle then subtitle.Position=UDim2.fromOffset(24,short and 125 or 170);subtitle.Size=UDim2.fromOffset(372,short and 142 or 166) end
   if button then button.Position=UDim2.fromOffset(24,short and 280 or 350) end
  end
  scale.Scale=math.min(1,(size.X-24)/420,(size.Y-(first and 100 or 32))/cardHeight)
  local unlocks=panel:FindFirstChild("Unlocks");local button=panel:FindFirstChild("Continue")
  if unlocks and button and not first then
   unlocks.Size=UDim2.fromOffset(372,short and 60 or 100)
   button.Position=UDim2.fromOffset(24,short and 278 or 321)
   for _,row in unlocks:GetChildren() do if row:IsA("Frame") then
    row.Size=UDim2.new(1,-7,0,short and 26 or 42)
    for _,label in row:GetChildren() do if label:IsA("TextLabel") then label.Size=UDim2.fromOffset(label.Size.X.Offset,short and 26 or 42) end end
   end end
  end
 end
 local resizeConnection=gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize);resize()
 local function text(parent,name,value,x,y,w,h,size,color)
  local label=Instance.new("TextLabel");label.Name=name;label.BackgroundTransparency=1;label.Position=UDim2.fromOffset(x,y);label.Size=UDim2.fromOffset(w,h);label.Font=Enum.Font.GothamMedium;label.Text=value;label.TextSize=size;label.TextColor3=color;label.ZIndex=33;label.Parent=parent;return label
 end
 text(panel,"Eyebrow","M I L E S T O N E   R E A C H E D",24,19,372,22,11,gold)
 local badge=Instance.new("Frame");badge.Name="LevelBadge";badge.Size=UDim2.fromOffset(72,72);badge.Position=UDim2.fromOffset(174,51);badge.BackgroundColor3=Color3.fromRGB(218,180,106);badge.ZIndex=32;badge.Parent=panel;Instance.new("UICorner",badge).CornerRadius=UDim.new(1,0)
 local number=text(badge,"Level",tostring(entry),0,0,72,72,34,Color3.fromRGB(32,45,48));number.Font=Enum.Font.GothamBold
 local title=text(panel,"Title",first and "First level up!" or "Level up!",24,132,372,35,27,Color3.fromRGB(245,240,225));title.Font=Enum.Font.GothamBold
 local unlocks=Progression.Unlocks(entry)
 local access=require(game.ReplicatedStorage.Mining.AccessRules)
 if entry==access.Levels.Warehouse then table.insert(unlocks,"Warehouse storage and upgrades") end
 if entry==access.Levels.OreDropOff then table.insert(unlocks,"Warehouse ore drop-off • automatic deposits") end
 local subtitle=text(panel,"Subtitle",#unlocks>0 and "New possibilities in the village" or "Another step into the valley",24,170,372,23,14,Color3.fromRGB(169,190,194))
 if first then
  subtitle.Text="Well done! Your hard work at the rock face has been rewarded! Wish you could click and hold to mine? Now you are level 2, visit the temple — the local priest may make that dream come true!\n\nEach level unlocks new items and abilities."
  subtitle.Size=UDim2.fromOffset(372,166);subtitle.TextSize=16;subtitle.TextWrapped=true;subtitle.TextYAlignment=Enum.TextYAlignment.Top
 end
 local scroll=Instance.new("ScrollingFrame");scroll.Visible=not first;scroll.Name="Unlocks";scroll.Size=UDim2.fromOffset(372,100);scroll.Position=UDim2.fromOffset(24,207);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=3;scroll.ScrollBarImageColor3=gold;scroll.CanvasSize=UDim2.new();scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.ZIndex=32;scroll.Parent=panel
 local list=Instance.new("UIListLayout",scroll);list.Padding=UDim.new(0,7);list.SortOrder=Enum.SortOrder.LayoutOrder
 for index,unlock in unlocks do
  local row=Instance.new("Frame");row.LayoutOrder=index;row.Size=UDim2.new(1,-7,0,42);row.BackgroundColor3=Color3.fromRGB(57,81,79);row.BackgroundTransparency=.25;row.BorderSizePixel=0;row.ZIndex=32;row.Parent=scroll;Instance.new("UICorner",row).CornerRadius=UDim.new(0,9)
  text(row,"Spark","+",9,0,24,42,17,gold)
  local label=text(row,"Unlock",unlock,42,0,310,42,14,Color3.fromRGB(233,240,230));label.TextWrapped=true;label.TextXAlignment=Enum.TextXAlignment.Left
 end
 local close=Instance.new("TextButton");close.Name="Continue";close.Size=UDim2.fromOffset(372,40);close.Position=UDim2.fromOffset(24,first and 401 or 321);close.BackgroundColor3=Color3.fromRGB(218,180,106);close.TextColor3=Color3.fromRGB(30,43,44);close.Text="Onward  →";close.Font=Enum.Font.GothamBold;close.TextSize=15;close.AutoButtonColor=true;close.ZIndex=33;close.Parent=panel;Instance.new("UICorner",close).CornerRadius=UDim.new(0,11)
 resize()
 panel.Position=UDim2.new(.5,0,.53,first and -26 or 0);Tween:Create(panel,TweenInfo.new(.4,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=UDim2.new(.5,0,.5,first and -26 or 0)}):Play()
 local sound=Instance.new("Sound");sound.SoundId="rbxasset://sounds/volume_slider.ogg";sound.Volume=.55;sound.Parent=gui;sound:Play();game:GetService("Debris"):AddItem(sound,3)
 for i=1,28 do
  local bit=Instance.new("Frame");bit.Size=UDim2.fromOffset(7,12);bit.Position=UDim2.fromScale(math.random(),-.05);bit.Rotation=math.random(360);bit.BackgroundColor3=(i%2==0 and gold or Color3.fromRGB(111,186,158));bit.BorderSizePixel=0;bit.ZIndex=35;bit.Parent=layer
  Tween:Create(bit,TweenInfo.new(2+math.random()*2,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromScale(math.random(),1.1),Rotation=math.random(-720,720),BackgroundTransparency=1}):Play()
 end
 local finished=false
 local function finish()
  if finished then return end;finished=true;resizeConnection:Disconnect()
  dismissCelebration=nil
  for _,object in layer:GetDescendants() do
   if object:IsA("GuiObject") then Tween:Create(object,TweenInfo.new(.3),{BackgroundTransparency=1}):Play() end
   if object:IsA("TextLabel") or object:IsA("TextButton") then Tween:Create(object,TweenInfo.new(.3),{TextTransparency=1}):Play() end
  end
  Tween:Create(stroke,TweenInfo.new(.3),{Transparency=1}):Play()
  task.delay(.3,function() layer:Destroy();celebrating=false;player:SetAttribute("LocalLevelActive",false);celebrate() end)
 end
 dismissCelebration=finish
 close.Activated:Connect(finish);if not first then task.delay(7,finish) end
end
for _,name in {"LocalDailyActive","LocalGiftActive","LocalShopActive","LocalMerchantActive","LocalTutorialActive","LocalSettingsActive"} do player:GetAttributeChangedSignal(name):Connect(celebrate) end
player:GetAttributeChangedSignal("XP"):Connect(function()
 local level=Progression.PlayerLevel(player)
 local silent=skipToXP~=nil and os.clock()<=skipUntil and player:GetAttribute("XP")==skipToXP
 if silent or os.clock()>skipUntil then skipToXP=nil end
 if player:GetAttribute("ProfileReady") and not silent then for n=seenLevel+1,level do table.insert(queue,n) end end
 seenLevel=level;celebrate()
end)
player:GetAttributeChangedSignal("ProfileReady"):Connect(function() seenLevel=Progression.PlayerLevel(player);if not player:GetAttribute("ProfileReady") then skipToXP=nil;table.clear(queue);if dismissCelebration then dismissCelebration() end end end)
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function() seenLevel=Progression.PlayerLevel(player);skipToXP=nil;table.clear(queue);if dismissCelebration then dismissCelebration() end end)
