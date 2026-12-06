local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(Shared.UI)
local Catalog=require(Shared.FarmCatalog)
local FarmRebirth=require(Shared.FarmRebirthRules)
local Config=require(Shared.Config)
local FarmShop=require(Shared.FarmShopView)
local Farmers=require(Shared.FarmerCatalog)
local player=game.Players.LocalPlayer
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gold=Color3.fromRGB(238,201,126)
local gui=Instance.new("ScreenGui")
gui.Name="Rebirth"
gui.DisplayOrder=105
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local hud=Instance.new("ScreenGui")
hud.Name="RebirthShortcut"
hud.DisplayOrder=19
hud.IgnoreGuiInset=true
hud.ResetOnSpawn=false
hud.Parent=gui.Parent
local entry=UI.Button(hud,"Rebirth",UDim2.fromOffset(60,46),nil,nil)
entry.Name="OpenRebirth"
entry.AnchorPoint=Vector2.new(1,0)
entry.BackgroundColor3=Color3.fromRGB(49,69,66)
entry.TextColor3=gold
entry.TextSize=12
local backdrop=Instance.new("TextButton",gui)
backdrop.Name="Backdrop"
backdrop.Text=""
backdrop.Modal=true
backdrop.Size=UDim2.fromScale(1,1)
backdrop.BackgroundColor3=Color3.new()
backdrop.BackgroundTransparency=.35
backdrop.Visible=false
local card=Instance.new("Frame",backdrop)
card.Name="RebirthCard"
card.AnchorPoint=Vector2.new(.5,.5)
card.Position=UDim2.fromScale(.5,.5)
card.Size=UDim2.fromOffset(620,480)
card.BackgroundColor3=Color3.fromRGB(26,43,48)
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local outline=Instance.new("UIStroke",card)
outline.Color=gold
outline.Transparency=.4
local list=UI.Scroll(card,UDim2.new(1,-32,1,-115),UDim2.fromOffset(16,102))
local title=UI.Text(card,"",UDim2.new(1,-68,0,38),UDim2.fromOffset(16,9),21)
title.Font=Enum.Font.GothamBold
title.TextColor3=gold
local page
local cropPopup
local function closeCropPopup()
	if cropPopup then cropPopup:Destroy();cropPopup=nil end
end
local tokens=UI.Text(card,"",UDim2.new(.6,-16,0,36),UDim2.new(.4,0,0,55),15)
tokens.Name="Tokens"
tokens.TextXAlignment=Enum.TextXAlignment.Right
tokens.TextColor3=gold
local back
local modalAttributes={"LocalTutorialActive","LocalShopActive","LocalMerchantActive","LocalSettingsActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalSantaActive","LocalDebugEnabled"}
local function blocked()
	for _,attribute in modalAttributes do
		if player:GetAttribute(attribute) then return true end
	end
	return false
end
local function updateEntry()
	entry.Visible=page==nil and not blocked()
end
local function close()
	closeCropPopup()
	page=nil
	backdrop.Visible=false
	player:SetAttribute("LocalGiftActive",false)
	updateEntry()
end
UI.Button(card,"×",UDim2.fromOffset(42,42),UDim2.new(1,-51,0,7),close).TextSize=28
local render
local function open(nextPage)
	closeCropPopup()
	page=nextPage
	backdrop.Visible=true
	player:SetAttribute("LocalGiftActive",true)
	list.CanvasPosition=Vector2.zero
	render()
end
back=UI.Button(card,"‹ Back",UDim2.new(.36,0,0,36),UDim2.fromOffset(16,55),function()
	open((page=="Rebirth Shop" or page=="Confirm Rebirth") and "Rebirth" or "Rebirth Shop")
end)
back.Name="Back"
local function row(caption,callback,height)
	local frame=UI.Row(list,height or 48)
	frame.LayoutOrder=#list:GetChildren()
	if callback then return UI.Button(frame,caption,UDim2.fromScale(1,1),nil,callback) end
	return UI.Text(frame,caption,UDim2.new(1,-16,1,0),UDim2.fromOffset(8,0),15)
end
local function farmerAvailable(rank)
	return (player:GetAttribute("Rebirths") or 0)>=1 and rank<Farmers.MaxRank
end
local function earnedProgress()
	local earned=player:GetAttribute("RebirthEarned") or 0
	local rules=Config.RebirthRules
	local award=FarmRebirth.Tokens(earned,rules)
	local minimum=rules.Minimum or Catalog.RebirthMinimum
	local start=rules.StartTokens or 1
	local step=rules.IncomeMultiplier or 1.1
	local previous=award>=start and minimum*step^(award-start) or 0
	local target=award<start and minimum or minimum*step^(award-start+1)
	return earned,math.max(1,target),math.clamp((earned-previous)/math.max(1,target-previous),0,1)
end
local function categoryAvailable(category,balance)
	if category=="Shops" then
		for _,attribute in {Catalog.GlobalSaleAttribute,Catalog.BuyStallAttribute} do
			local rank=player:GetAttribute(attribute) or 0
			if rank<Catalog.GlobalSaleMaxRank and balance>=Catalog.GlobalSaleCost(rank) then return true end
		end
		return false
	end
	if category=="Farmers" then
		local rank=player:GetAttribute("FarmerRank") or 0
		return farmerAvailable(rank) and balance>=Farmers.SlotCost(rank)
	end
	for _,crop in Catalog.Order[category] do
		for kind,prefix in Catalog.BonusAttributes do
			local rank=player:GetAttribute(prefix..crop.Id) or 0
			if rank<Catalog.BonusCap(crop,kind) and balance>=FarmRebirth.BonusCost(rank,kind,crop,Config.RebirthRules) then return true end
		end
	end
	return false
end
render=function()
	if not page then return end
	UI.Clear(list)
	local earned=player:GetAttribute("RebirthEarned") or 0
	local award=FarmRebirth.Tokens(earned,Config.RebirthRules)
	title.Text=page:upper()
	local balance=player:GetAttribute("RebirthTokens") or 0
	tokens.Text=Catalog.FormatCoins(balance).." Rebirth Tokens"
	back.Visible=page~="Rebirth"
	if page=="Rebirth" then
		local amount,target,fraction=earnedProgress()
		row("Earned this rebirth: ◉ "..Catalog.FormatCoins(amount).." / ◉ "..Catalog.FormatCoins(target),nil,38)
		local progress=UI.Row(list,18)
		progress.Name="RebirthProgress"
		progress.BackgroundColor3=Color3.fromRGB(58,61,62)
		progress.ClipsDescendants=true
		local fill=Instance.new("Frame")
		fill.Name="GoldFill"
		fill.Size=UDim2.fromScale(fraction,1)
		fill.BackgroundColor3=gold
		fill.BorderSizePixel=0
		fill.Parent=progress
		Instance.new("UICorner",progress).CornerRadius=UDim.new(0,8)
		Instance.new("UICorner",fill).CornerRadius=UDim.new(0,8)
		if award>0 then row("Rebirth for "..Catalog.FormatCoins(award).." tokens",function() open("Confirm Rebirth") end)
		else row("Reach ◉ 10m in earned coins to rebirth.") end
		row("Rebirth Shop",function() open("Rebirth Shop") end)
	elseif page=="Confirm Rebirth" then
		row("Start your farm over. Keep Gems, gem purchases, paid coins, crop bonuses and farmer slots.",nil,65)
		if award>0 then row("Rebirth for "..Catalog.FormatCoins(award).." tokens",function()
			Shared.ShopRequest:FireServer("FarmRebirth")
			open("Rebirth")
		end)
		local doubled=FarmRebirth.Award(earned,Config.RebirthRules,true)
		row("Double to "..Catalog.FormatCoins(doubled).." tokens  •  ◈ "..tostring(Config.RebirthRules.DoubleGemCost).." Gems",function()
			Shared.ShopRequest:FireServer("FarmRebirth",true)
			open("Rebirth")
		end)
		end
	elseif page=="Rebirth Shop" then
		local grid=Instance.new("Frame")
		grid.Name="UpgradeCategories"
		grid.Size=UDim2.new(1,-12,0,0)
		grid.AutomaticSize=Enum.AutomaticSize.Y
		grid.BackgroundTransparency=1
		grid.Parent=list
		local padding=Instance.new("UIPadding",grid)
		padding.PaddingLeft=UDim.new(0,6)
		padding.PaddingRight=UDim.new(0,6)
		padding.PaddingTop=UDim.new(0,6)
		padding.PaddingBottom=UDim.new(0,6)
		local layout=Instance.new("UIGridLayout",grid)
		layout.FillDirectionMaxCells=2
		layout.CellSize=UDim2.new(.5,-6,0,130)
		layout.CellPadding=UDim2.fromOffset(10,10)
		layout.SortOrder=Enum.SortOrder.LayoutOrder
		for index,category in {"Grains","Bushes","Saplings","Farmers","Shops"} do
			local button=UI.Button(grid,"",UDim2.new(),nil,function() open(category) end)
			button.Name=category
			button.LayoutOrder=index
			if category=="Shops" then
				local picture=UI.Text(button,"◉",UDim2.new(1,0,0,76),UDim2.fromOffset(0,5),48)
				picture.TextColor3=gold
			else
				local picture=UI.Preview(button,FarmShop.CategoryIcons[category])
				picture.Size=UDim2.fromOffset(76,76)
				picture.Position=UDim2.new(.5,-38,0,5)
			end
			local affordable=categoryAvailable(category,balance)
			FarmShop.HighlightUpgrade(button,affordable)
			UI.Text(button,category,UDim2.new(1,0,0,22),UDim2.fromOffset(0,82),16)
			if affordable then
				local status=UI.Text(button,"Upgrade available",UDim2.new(1,-4,0,19),UDim2.fromOffset(2,106),12)
				status.TextColor3=gold
			end
		end
	elseif page=="Shops" then
		for _,entry in {
			{"Sell stall bonus",Catalog.GlobalSaleAttribute,"+0.5% sale price","FarmGlobalSale","Maximum sell bonus"},
			{"Buy stall bonus",Catalog.BuyStallAttribute,"+0.5% buying power","FarmBuyStall","Maximum buy bonus"},
		} do
			local rank=player:GetAttribute(entry[2]) or 0
			row(entry[1]..": +"..Catalog.GlobalSalePercent(rank).."%")
			if rank<Catalog.GlobalSaleMaxRank then
				local cost=Catalog.GlobalSaleCost(rank)
				local button=row(entry[3].."  •  "..Catalog.FormatCoins(cost).." tokens",function()
					Shared.ShopRequest:FireServer(entry[4])
				end)
				FarmShop.HighlightUpgrade(button,balance>=cost)
				button.Interactable=balance>=cost
			else
				row(entry[5])
			end
		end
	elseif page=="Farmers" then
		local rank=player:GetAttribute("FarmerRank") or 0
		row((rank+1).." active farmer slots")
		if (player:GetAttribute("Rebirths") or 0)<1 then
			row("Rebirth once to unlock Farmers.")
		elseif rank>=Farmers.MaxRank then
			row("Maximum active farmer slots.")
		else
			local cost=Farmers.SlotCost(rank)
			local button=row("Add a farmer slot  •  "..Catalog.FormatCoins(cost).." tokens",function()
				Shared.ShopRequest:FireServer("FarmFarmerSlot")
			end)
			FarmShop.HighlightUpgrade(button,balance>=cost)
			button.Interactable=balance>=cost
		end
	else
		FarmShop.CropBonuses(list,player,page,function(crop)
			closeCropPopup()
			cropPopup=FarmShop.Details(gui,player,crop,nil,closeCropPopup,function(id,kind)
				Shared.ShopRequest:FireServer("FarmBonus",id,kind)
			end)
		end)
	end
end
entry.Activated:Connect(function()
	if not page and not blocked() then open("Rebirth") end
end)
for _,attribute in modalAttributes do
	player:GetAttributeChangedSignal(attribute):Connect(updateEntry)
end
updateEntry()
UI.Responsive(hud,function(_,viewport)
	local layout=UI.HUDLayout(viewport)
	entry.Position,entry.Size=layout.ActionPosition,layout.ActionSize
	card.Size=UDim2.fromOffset(math.min(620,viewport.X-24),math.min(480,viewport.Y-35))
end)
player:GetAttributeChangedSignal("RebirthTokens"):Connect(function()
	if not page then return end
	tokens.Text=Catalog.FormatCoins(player:GetAttribute("RebirthTokens") or 0).." Rebirth Tokens"
	if page=="Rebirth Shop" or page=="Farmers" or page=="Shops" then render() end
end)
player:GetAttributeChangedSignal("FarmerRank"):Connect(function()
	if page=="Farmers" or page=="Rebirth Shop" then render() end
end)
for _,attribute in {Catalog.GlobalSaleAttribute,Catalog.BuyStallAttribute} do
	player:GetAttributeChangedSignal(attribute):Connect(function()
		if page=="Shops" or page=="Rebirth Shop" then render() end
	end)
end
cash.Changed:Connect(function() if page=="Rebirth" or page=="Confirm Rebirth" then render() end end)
player:GetAttributeChangedSignal("RebirthEarned"):Connect(function() if page=="Rebirth" or page=="Confirm Rebirth" then render() end end)
player.CharacterRemoving:Connect(close)
