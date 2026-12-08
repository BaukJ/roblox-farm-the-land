local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(Shared.UI)
local Catalog=require(Shared.FarmCatalog)
local FarmRebirth=require(Shared.FarmRebirthRules)
local Config=require(Shared.Config)
local FarmShop=require(Shared.FarmShopView)
local Farmers=require(Shared.FarmerCatalog)
local NumberFormat=require(Shared.NumberFormat)
local player=game.Players.LocalPlayer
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
entry.TextWrapped=true
entry.ClipsDescendants=false
local TweenService=game:GetService("TweenService")
local ringSegments={}
local ringTargets={}
local ringTweens={}
local ringTweenIds={}
local ringTweenInfo=TweenInfo.new(.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local function roundedRectPoint(distance,width,height,radius)
	local lengths={width/2-radius,math.pi*radius/2,height-2*radius,math.pi*radius/2,width-2*radius,math.pi*radius/2,height-2*radius,math.pi*radius/2,width/2-radius}
	for index,length in lengths do
		if distance<=length then
			if index==1 then return distance,-height/2 end
			if index==2 then local angle=-math.pi/2+distance/radius;return width/2-radius+math.cos(angle)*radius,-height/2+radius+math.sin(angle)*radius end
			if index==3 then return width/2,-height/2+radius+distance end
			if index==4 then local angle=distance/radius;return width/2-radius+math.cos(angle)*radius,height/2-radius+math.sin(angle)*radius end
			if index==5 then return width/2-radius-distance,height/2 end
			if index==6 then local angle=math.pi/2+distance/radius;return -width/2+radius+math.cos(angle)*radius,height/2-radius+math.sin(angle)*radius end
			if index==7 then return -width/2,height/2-radius-distance end
			if index==8 then local angle=math.pi+distance/radius;return -width/2+radius+math.cos(angle)*radius,-height/2+radius+math.sin(angle)*radius end
			return -width/2+radius+distance,-height/2
		end
		distance-=length
	end
	return 0,-height/2
end
local function layoutRebirthRing(progress)
	local outerWidth,outerHeight=entry.AbsoluteSize.X,entry.AbsoluteSize.Y
	if outerWidth<=0 or outerHeight<=0 then return end
	local inset=1.5
	local width,height=outerWidth-inset*2,outerHeight-inset*2
	local radius=math.min(8,height/2,width/2)
	local count=#ringSegments
	local perimeter=2*(width+height-4*radius)+2*math.pi*radius
	local clamped=math.clamp(progress,0,1)
	local filled=clamped>0 and math.max(1,math.floor(clamped*count+.5)) or 0
	for index,segment in ringSegments do
		local start=(index-1)*perimeter/count
		local finish=index*perimeter/count
		local x1,y1=roundedRectPoint(start,width,height,radius)
		local x2,y2=roundedRectPoint(finish,width,height,radius)
		local dx,dy=x2-x1,y2-y1
		segment.Position=UDim2.fromOffset(outerWidth/2+(x1+x2)/2,outerHeight/2+(y1+y2)/2)
		segment.Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+.5,2.4)
		segment.Rotation=math.deg(math.atan2(dy,dx))
		local goal=index<=filled and .03 or 1
		if ringTargets[index]==nil and goal==1 then
			ringTargets[index]=goal
			segment.Visible=false
		elseif ringTargets[index]~=goal then
			ringTargets[index]=goal
			ringTweenIds[index]=(ringTweenIds[index] or 0)+1
			local tweenId=ringTweenIds[index]
			if ringTweens[index] then ringTweens[index]:Cancel() end
			segment.Visible=true
			ringTweens[index]=TweenService:Create(segment,ringTweenInfo,{BackgroundTransparency=goal})
			ringTweens[index]:Play()
			ringTweens[index].Completed:Once(function()
				if segment.Parent and ringTweenIds[index]==tweenId then segment.Visible=index<=filled end
			end)
		end
	end
end
for index=1,72 do
	local segment=Instance.new("Frame")
	segment.Name="ProgressBorder"
	segment.AnchorPoint=Vector2.new(.5,.5)
	segment.BackgroundColor3=gold
	segment.BackgroundTransparency=1
	segment.BorderSizePixel=0
	segment.ZIndex=entry.ZIndex+1
	segment.Active=false
	segment.Visible=false
	segment.Parent=entry
	table.insert(ringSegments,segment)
end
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
local listPadding=Instance.new("UIPadding",list)
listPadding.PaddingLeft=UDim.new(0,8)
listPadding.PaddingRight=UDim.new(0,8)
listPadding.PaddingTop=UDim.new(0,8)
listPadding.PaddingBottom=UDim.new(0,8)
local title=UI.Text(card,"",UDim2.new(1,-68,0,38),UDim2.fromOffset(16,9),21)
title.Font=Enum.Font.GothamBold
title.TextColor3=gold
local page
local cropPopup
local pendingDouble=false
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
local earnedProgress
local rebirthCategoryUnlocks={Shops=5,Upgrades=10}
local function categoryUnlocked(category)
	local required=rebirthCategoryUnlocks[category]
	return not required or (player:GetAttribute("Rebirths") or 0)>=required
end
local function updateEntry()
	entry.Visible=page==nil and not blocked()
	local earned=player:GetAttribute("RebirthEarned") or 0
	local award=FarmRebirth.Tokens(earned,Config.RebirthRules)
	local _,_,progress=earnedProgress()
	if award>0 then
		entry.Text="Rebirth\n"..NumberFormat.Compact(award,3)
	else
		entry.Text="Rebirth"
	end
	layoutRebirthRing(progress)
end
local function close()
	closeCropPopup()
	page=nil
	pendingDouble=false
	backdrop.Visible=false
	player:SetAttribute("LocalGiftActive",false)
	updateEntry()
end
UI.Button(card,"×",UDim2.fromOffset(42,42),UDim2.new(1,-51,0,7),close).TextSize=28
local render
local function open(nextPage)
	if not categoryUnlocked(nextPage) then return end
	closeCropPopup()
	page=nextPage
	backdrop.Visible=true
	player:SetAttribute("LocalGiftActive",true)
	list.CanvasPosition=Vector2.zero
	render()
end
back=UI.Button(card,"‹ Back",UDim2.new(.36,0,0,36),UDim2.fromOffset(16,55),function()
	if page=="Confirm Rebirth" then pendingDouble=false end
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
earnedProgress=function()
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
	if category=="Upgrades" then
		local tuning=Config.RebirthStartingCoins
		local rank=player:GetAttribute("RebirthStartingCoinsRank") or 0
		local maxRank=math.floor((tuning.Max-tuning.Base)/tuning.Increment)
		if rank<maxRank and balance>=tuning.FirstCost*2^rank then return true end
		local speed=Config.FarmGlobalCropSpeed
		for _,attribute in {"GlobalGrowSpeedRank","GlobalHarvestSpeedRank"} do
			local speedRank=player:GetAttribute(attribute) or 0
			if speedRank<speed.MaxRank and balance>=math.ceil(speed.FirstCost*speed.CostGrowth^speedRank) then return true end
		end
		return false
	end
	if category=="Shops" then
		for _,attribute in {Catalog.GlobalSaleAttribute,Catalog.BuyStallAttribute} do
			local rank=player:GetAttribute(attribute) or 0
			if rank<Catalog.GlobalSaleMaxRank and balance>=Catalog.GlobalSaleCost(rank) then return true end
		end
		return false
	end
	if category=="Farmers" then
		local rank=player:GetAttribute("FarmerRank") or 0
		local salaryRank=player:GetAttribute("FarmerSalaryRank") or 0
		return (player:GetAttribute("Rebirths") or 0)>=1 and salaryRank<Farmers.MaxSalaryRank and balance>=Farmers.SalaryReductionCost(salaryRank)
			or farmerAvailable(rank) and balance>=Farmers.SlotCost(rank)
	end
	for _,crop in Catalog.Order[category] do
		for kind,prefix in Catalog.BonusAttributes do
			local rank=player:GetAttribute(prefix..crop.Id) or 0
			if rank<Catalog.BonusCap(crop,kind) and balance>=FarmRebirth.BonusCost(rank,kind,crop,Config.RebirthRules) then return true end
		end
		for _,kind in {"GrowTime","HarvestTime"} do
			local rank=player:GetAttribute(kind.."Bonus_"..crop.Id) or 0
			if rank<10 and balance>=FarmRebirth.BonusCost(rank,"Yield",crop,Config.RebirthRules) then return true end
		end
	end
	return false
end
local function upgradeCard(grid,name,icon,heading,detail,affordable,activate,order)
	local button=UI.Button(grid,"",UDim2.new(),nil,activate)
	button.Name=name
	button.LayoutOrder=order
	if icon=="FarmFarmer" or icon=="FarmSeedSack" then
		local preview=UI.Preview(button,icon)
		preview.Size=UDim2.fromOffset(66,60)
		preview.Position=UDim2.new(.5,-33,0,3)
	else
		local badge=UI.Text(button,icon,UDim2.fromOffset(66,60),UDim2.new(.5,-33,0,3),42)
		badge.Name="UpgradeIcon"
		badge.TextColor3=icon=="◉" and Color3.fromHex("F4C65D") or Color3.fromHex("B7CBDD")
	end
	local nameLabel=UI.Text(button,heading,UDim2.new(1,-8,0,22),UDim2.fromOffset(4,65),15)
	nameLabel.Font=Enum.Font.GothamBold
	local detailLabel=UI.Text(button,detail,UDim2.new(1,-10,0,49),UDim2.fromOffset(5,89),12)
	detailLabel.TextColor3=Color3.fromHex("D7BE96")
	FarmShop.HighlightUpgrade(button,affordable)
	button.Interactable=affordable
	button.AutoButtonColor=affordable
	return button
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
		local choices=Instance.new("Frame",list)
		choices.Name="RebirthChoices"
		choices.Size=UDim2.new(1,-12,0,72)
		choices.BackgroundTransparency=1
		choices.LayoutOrder=#list:GetChildren()
		local normal=UI.Button(choices,"",UDim2.new(.5,-5,1,0),UDim2.new(),function()
			pendingDouble=false
			open("Confirm Rebirth")
		end)
		normal.Name="NormalRebirth"
		normal.Text=award>0 and "Rebirth\n+"..NumberFormat.Compact(award,3).." tokens" or "Rebirth\nEarn 10m first"
		local normalReady=award>0
		FarmShop.HighlightUpgrade(normal,normalReady)
		normal.Interactable=normalReady
		normal.AutoButtonColor=normalReady
		local super=UI.Button(choices,"",UDim2.new(.5,-5,1,0),UDim2.new(.5,5,0,0),function()
			pendingDouble=true
			open("Confirm Rebirth")
		end)
		super.Name="SuperRebirth"
		super.RichText=true
		super.Text="Super Rebirth "..UI.GemText(tostring(Config.RebirthRules.DoubleGemCost)).."\n+"..NumberFormat.Compact(FarmRebirth.Award(earned,Config.RebirthRules,true),3).." tokens"
		super.TextSize=15
		local superReady=award>0 and (player:GetAttribute("Gems") or 0)>=Config.RebirthRules.DoubleGemCost
		FarmShop.HighlightUpgrade(super,superReady)
		super.Interactable=superReady
		super.AutoButtonColor=superReady
		row("Rebirth Shop",function() open("Rebirth Shop") end)
	elseif page=="Confirm Rebirth" then
		local rebirthAward=FarmRebirth.Award(earned,Config.RebirthRules,pendingDouble)
		local gemCost=pendingDouble and Config.RebirthRules.DoubleGemCost or 0
		local starting=Config.RebirthStartingCoins
		local startingAmount=math.min(starting.Max,starting.Base+(player:GetAttribute("RebirthStartingCoinsRank") or 0)*starting.Increment)
		row("You will receive "..NumberFormat.Compact(rebirthAward,3).." Rebirth Tokens.",nil,38)
		if gemCost>0 then row("This uses "..UI.GemText(tostring(gemCost)).." Gems.",nil,34) end
		row("Your next farm starts with ◉ "..Catalog.FormatCoins(startingAmount)..".",nil,34)
		row("Plots and energy upgrades reset. Gems, purchases, crop bonuses and farmer upgrades stay.",nil,56)
		local canConfirm=award>0 and (not pendingDouble or (player:GetAttribute("Gems") or 0)>=gemCost)
		local confirm=row(pendingDouble and "Confirm Super Rebirth" or "Confirm Rebirth",function()
			Shared.ShopRequest:FireServer("FarmRebirth",pendingDouble)
			close()
		end,48)
		FarmShop.HighlightUpgrade(confirm,canConfirm)
		confirm.Interactable=canConfirm
		confirm.AutoButtonColor=canConfirm
	elseif page=="Rebirth Shop" then
		local grid=UI.ShopGrid(list,130)
		grid.Name="UpgradeCategories"
		for index,category in {"Grains","Bushes","Saplings","Farmers","Shops","Upgrades"} do
			local unlocked=categoryUnlocked(category)
			local button=UI.Button(grid,"",UDim2.new(),nil,function() open(category) end)
			button.Name=category
			button.LayoutOrder=index
			button.Interactable=unlocked
			button.AutoButtonColor=unlocked
			if category=="Shops" or category=="Upgrades" then
				local picture=UI.Text(button,"◉",UDim2.new(1,0,0,76),UDim2.fromOffset(0,5),48)
				picture.TextColor3=category=="Shops" and gold or Color3.fromHex("83BD8E")
				if category=="Upgrades" then picture.Text="↑" end
			else
				local picture=UI.Preview(button,FarmShop.CategoryIcons[category])
				picture.Size=UDim2.fromOffset(76,76)
				picture.Position=UDim2.new(.5,-38,0,5)
			end
			local affordable=unlocked and categoryAvailable(category,balance)
			FarmShop.HighlightUpgrade(button,affordable)
			UI.Text(button,category,UDim2.new(1,0,0,22),UDim2.fromOffset(0,82),16)
			if not unlocked then
				local status=UI.Text(button,"Unlocks at "..rebirthCategoryUnlocks[category].." rebirths",UDim2.new(1,-4,0,19),UDim2.fromOffset(2,106),12)
				status.TextColor3=Color3.fromHex("B9C0C2")
			elseif affordable then
				local status=UI.Text(button,"Upgrade available",UDim2.new(1,-4,0,19),UDim2.fromOffset(2,106),12)
				status.TextColor3=gold
			end
		end
	elseif page=="Shops" then
		local grid=UI.ShopGrid(list,146)
		for index,entry in {
			{"Sell stall bonus",Catalog.GlobalSaleAttribute,"+0.5% sale price","FarmGlobalSale","◉"},
			{"Buy stall bonus",Catalog.BuyStallAttribute,"+0.5% buying power","FarmBuyStall","⇧"},
		} do
			local rank=player:GetAttribute(entry[2]) or 0
			local cost=rank<Catalog.GlobalSaleMaxRank and Catalog.GlobalSaleCost(rank) or nil
			local current=Catalog.GlobalSalePercent(rank)
			local nextValue=rank<Catalog.GlobalSaleMaxRank and (current+.5).."%" or "Max"
			local detail="Current: +"..current.."%\nNext: +"..nextValue..(cost and (" • "..cost.." tokens") or "")
			upgradeCard(grid,"ShopUpgrade_"..entry[2],entry[5],entry[1],detail,cost~=nil and balance>=cost,function()
				Shared.ShopRequest:FireServer(entry[4])
			end,index)
		end
	elseif page=="Farmers" then
		local grid=UI.ShopGrid(list,146)
		local rebirths=(player:GetAttribute("Rebirths") or 0)>=1
		local rank=player:GetAttribute("FarmerRank") or 0
		local slotCost=rank<Farmers.MaxRank and Farmers.SlotCost(rank) or nil
		local slotDetail=not rebirths and "Rebirth once to unlock" or rank>=Farmers.MaxRank and "Maximum slots" or ((rank+1).." slots • next "..slotCost.." tokens")
		upgradeCard(grid,"FarmerSlots","FarmFarmer","Farmer slots",slotDetail,rebirths and slotCost~=nil and balance>=slotCost,function()
			Shared.ShopRequest:FireServer("FarmFarmerSlot")
		end,1)
		local salaryRank=player:GetAttribute("FarmerSalaryRank") or 0
		local salaryCost=salaryRank<Farmers.MaxSalaryRank and Farmers.SalaryReductionCost(salaryRank) or nil
		local salaryDetail=not rebirths and "Rebirth once to unlock" or salaryRank>=Farmers.MaxSalaryRank and "Maximum: half salary" or ((salaryRank*5).."% reduction • next "..((salaryRank+1)*5).."% • "..salaryCost.." tokens")
		upgradeCard(grid,"FarmerSalary","◉","Salary reduction",salaryDetail,rebirths and salaryCost~=nil and balance>=salaryCost,function()
			Shared.ShopRequest:FireServer("FarmFarmerSalary")
		end,2)
	elseif page=="Upgrades" then
		local grid=UI.ShopGrid(list,146)
		local tuning=Config.RebirthStartingCoins
		local rank=player:GetAttribute("RebirthStartingCoinsRank") or 0
		local maxRank=math.floor((tuning.Max-tuning.Base)/tuning.Increment)
		local current=math.min(tuning.Max,tuning.Base+rank*tuning.Increment)
		local cost=rank<maxRank and tuning.FirstCost*2^rank or nil
		local detail=cost and ("After rebirth: ◉ "..current.." → ◉ "..(current+tuning.Increment).."\n"..cost.." token"..(cost==1 and "" or "s")) or ("Maximum: ◉ "..current)
		upgradeCard(grid,"StartingCoins","◉","Starting coins",detail,cost~=nil and balance>=cost,function()
			Shared.ShopRequest:FireServer("FarmStartingCoins")
		end,1)
		local speed=Config.FarmGlobalCropSpeed
		for index,kind in {{"Grow","GlobalGrowSpeedRank","Grow speed"},{"Harvest","GlobalHarvestSpeedRank","Harvest speed"}} do
			local speedKind=kind[1]
			local rank=player:GetAttribute(kind[2]) or 0
			local cost=rank<speed.MaxRank and math.ceil(speed.FirstCost*speed.CostGrowth^rank) or nil
			local detail=cost and ("Current: +"..rank.."% speed\nNext: +"..(rank+1).."% • "..Catalog.FormatCoins(cost).." token"..(cost==1 and "" or "s")) or ("Maximum: +"..speed.MaxRank.."% speed")
			upgradeCard(grid,kind[2],"⌛",kind[3],detail,cost~=nil and balance>=cost,function()
				Shared.ShopRequest:FireServer("FarmGlobalCropSpeed",speedKind)
			end,index+1)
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
	local _,_,progress=earnedProgress()
	layoutRebirthRing(progress)
	card.Size=UDim2.fromOffset(math.min(620,viewport.X-24),math.min(480,viewport.Y-35))
end)
player:GetAttributeChangedSignal("RebirthTokens"):Connect(function()
	if not page then return end
	tokens.Text=Catalog.FormatCoins(player:GetAttribute("RebirthTokens") or 0).." Rebirth Tokens"
	render()
end)
for _,attribute in {"FarmerRank","FarmerSalaryRank","RebirthStartingCoinsRank","GlobalGrowSpeedRank","GlobalHarvestSpeedRank","Rebirths"} do
	player:GetAttributeChangedSignal(attribute):Connect(function()
		if page then render() end
	end)
end
for _,attribute in {Catalog.GlobalSaleAttribute,Catalog.BuyStallAttribute} do
	player:GetAttributeChangedSignal(attribute):Connect(function()
		if page=="Shops" or page=="Rebirth Shop" then render() end
	end)
end
player:GetAttributeChangedSignal("RebirthEarned"):Connect(function()
	updateEntry()
	if page=="Rebirth" or page=="Confirm Rebirth" then render() end
end)
player:GetAttributeChangedSignal("Gems"):Connect(function()
	if page=="Rebirth" or page=="Confirm Rebirth" then render() end
end)
player.CharacterRemoving:Connect(close)
