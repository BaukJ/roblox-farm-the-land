local Players=game:GetService("Players")
local PromptService=game:GetService("ProximityPromptService")
local Shared=game:GetService("ReplicatedStorage"):WaitForChild("Mining")
local Catalog=require(Shared.FarmCatalog)
local Config=require(Shared.Config)
local UI=require(Shared.UI)
local FarmView=require(Shared.FarmShopView)
local GateVisuals=require(Shared.FarmGateVisuals)
local player=Players.LocalPlayer
local request=Shared:WaitForChild("ShopRequest")
local gateTiers=Config.FarmEntranceGate.Tiers
local snowGateTiers=Config.FarmSnowGate.Tiers
local categoryNames={Grains="Grains",Bushes="Bushes",Saplings="Trees",Seasonal="Seasonal"}
local categoryColors={Grains=Color3.fromHex("E1B960"),Bushes=Color3.fromHex("79B870"),Saplings=Color3.fromHex("81AD6D")}

local gui=Instance.new("ScreenGui")
gui.Name="FarmEntranceMenu"
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.DisplayOrder=45
gui.Enabled=false
gui.Parent=player:WaitForChild("PlayerGui")

local shade=Instance.new("TextButton")
shade.Name="Shade"
shade.Text=""
shade.AutoButtonColor=false
shade.Modal=true
shade.Size=UDim2.fromScale(1,1)
shade.BackgroundColor3=Color3.new(0,0,0)
shade.BackgroundTransparency=.42
shade.Visible=false
shade.Parent=gui

local panel=Instance.new("Frame")
panel.Name="Panel"
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.new(.94,0,.86,0)
panel.BackgroundColor3=UI.Colors.Panel
panel.BackgroundTransparency=UI.ShopPanelTransparency
panel.Active=true
panel.Visible=false
panel.Parent=shade
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,12)
local panelLimit=Instance.new("UISizeConstraint",panel)
panelLimit.MinSize=Vector2.new(310,280)
panelLimit.MaxSize=Vector2.new(760,640)
local viewportSize=Vector2.new(800,600)

local title=UI.Text(panel,"FARM ENTRANCE",UDim2.new(1,-70,0,30),UDim2.fromOffset(16,10),21)
title.Font=Enum.Font.GothamBold
title.TextXAlignment=Enum.TextXAlignment.Left
local close=UI.Button(panel,"×",UDim2.fromOffset(42,40),UDim2.new(1,-52,0,6),function() end)
close.Name="CloseFarmEntrance"
close.TextSize=25
local description=UI.Text(panel,"Crop gates boost the named crop, its crop type and, at higher stars, all crops.",UDim2.new(1,-30,0,46),UDim2.fromOffset(16,42),13)
description.TextColor3=Color3.fromHex("D7BE96")
description.TextXAlignment=Enum.TextXAlignment.Left

local tabs=Instance.new("Frame")
tabs.Name="Categories"
tabs.Size=UDim2.new(1,-24,0,40)
tabs.Position=UDim2.fromOffset(12,92)
tabs.BackgroundTransparency=1
tabs.Parent=panel
local tabLayout=Instance.new("UIListLayout",tabs)
tabLayout.FillDirection=Enum.FillDirection.Horizontal
tabLayout.SortOrder=Enum.SortOrder.LayoutOrder
tabLayout.HorizontalAlignment=Enum.HorizontalAlignment.Center
tabLayout.Padding=UDim.new(0,8)

local current=UI.Text(panel,"",UDim2.new(1,-32,0,22),UDim2.fromOffset(16,132),14)
current.TextColor3=UI.Colors.Gold
current.TextXAlignment=Enum.TextXAlignment.Left
local body=Instance.new("ScrollingFrame")
body.Name="GateCards"
body.Size=UDim2.new(1,-24,1,-168)
body.Position=UDim2.fromOffset(12,158)
body.BackgroundTransparency=1
body.BorderSizePixel=0
body.ScrollBarThickness=6
body.CanvasSize=UDim2.new()
body.AutomaticCanvasSize=Enum.AutomaticSize.Y
body.Parent=panel

local unlockMessage=UI.Text(panel,"Permanently unlock the second gate",UDim2.new(1,-40,0,48),UDim2.new(0,20,.38,0),22)
unlockMessage.Name="SecondGateUnlockMessage"
unlockMessage.Font=Enum.Font.GothamBold
unlockMessage.TextWrapped=true
unlockMessage.TextColor3=UI.Colors.Text
unlockMessage.Visible=false
local unlockPrice=UI.Text(panel,UI.GemText("5,000",false),UDim2.new(1,-40,0,30),UDim2.new(0,20,.54,0),20)
unlockPrice.Name="SecondGateUnlockPrice"
unlockPrice.Font=Enum.Font.GothamBold
unlockPrice.TextColor3=UI.Colors.Gems
unlockPrice.Visible=false
local unlockButton=UI.Button(panel,"Unlock second gate",UDim2.new(1,-60,0,48),UDim2.new(0,30,.67,0),function() end)
unlockButton.Name="UnlockSecondGate"
unlockButton.Visible=false
unlockButton.TextSize=17

local infoShade=Instance.new("TextButton")
infoShade.Name="GateInfoShade"
infoShade.Text=""
infoShade.AutoButtonColor=false
infoShade.Modal=true
infoShade.Size=UDim2.fromScale(1,1)
infoShade.BackgroundColor3=Color3.new(0,0,0)
infoShade.BackgroundTransparency=.4
infoShade.Visible=false
infoShade.ZIndex=20
infoShade.Parent=panel
local infoPanel=Instance.new("Frame")
infoPanel.Name="GateBoostInfo"
infoPanel.AnchorPoint=Vector2.new(.5,.5)
infoPanel.Position=UDim2.fromScale(.5,.5)
infoPanel.Size=UDim2.new(.94,0,.92,0)
infoPanel.BackgroundColor3=UI.Colors.Panel
infoPanel.BackgroundTransparency=UI.ShopPanelTransparency
infoPanel.Active=true
infoPanel.ZIndex=21
infoPanel.Parent=infoShade
Instance.new("UICorner",infoPanel).CornerRadius=UDim.new(0,10)
local infoStroke=Instance.new("UIStroke",infoPanel)
infoStroke.Color=Color3.fromRGB(89,108,120)
infoStroke.Thickness=1
local infoTitle=UI.Text(infoPanel,"Gate boosts",UDim2.new(1,-62,0,30),UDim2.fromOffset(15,12),19)
infoTitle.Font=Enum.Font.GothamBold
infoTitle.ZIndex=22
infoTitle.TextXAlignment=Enum.TextXAlignment.Left
local infoClose=UI.Button(infoPanel,"×",UDim2.fromOffset(36,34),UDim2.new(1,-44,0,8),function() end)
infoClose.Name="CloseGateBoostInfo"
infoClose.TextSize=22
infoClose.ZIndex=22
local infoPreview=Instance.new("ViewportFrame")
infoPreview.Name="GatePicture"
infoPreview.Size=UDim2.fromOffset(86,68)
infoPreview.Position=UDim2.fromOffset(14,50)
infoPreview.BackgroundColor3=Color3.fromRGB(38,51,48)
infoPreview.BackgroundTransparency=.18
infoPreview.BorderSizePixel=0
infoPreview.ZIndex=22
infoPreview.Parent=infoPanel
Instance.new("UICorner",infoPreview).CornerRadius=UDim.new(0,9)
local infoSubtitle=UI.Text(infoPanel,"",UDim2.new(1,-142,0,38),UDim2.fromOffset(130,54),14)
infoSubtitle.Name="CurrentGateLevel"
infoSubtitle.ZIndex=22
infoSubtitle.TextXAlignment=Enum.TextXAlignment.Left
infoSubtitle.TextColor3=Color3.fromHex("D7BE96")
infoSubtitle.Size=UDim2.new(1,-122,0,54)
infoSubtitle.Position=UDim2.fromOffset(112,54)
infoSubtitle.TextWrapped=true
local infoCards=Instance.new("ScrollingFrame")
infoCards.Name="GateCardsScroll"
infoCards.Size=UDim2.new(1,-24,1,-132)
infoCards.Position=UDim2.fromOffset(12,122)
infoCards.BackgroundTransparency=1
infoCards.BorderSizePixel=0
infoCards.ScrollBarThickness=6
infoCards.ScrollingDirection=Enum.ScrollingDirection.Y
infoCards.AutomaticCanvasSize=Enum.AutomaticSize.Y
infoCards.CanvasSize=UDim2.new()
infoCards.ZIndex=22
infoCards.Parent=infoPanel
local infoCardsLayout=Instance.new("UIListLayout")
infoCardsLayout.Padding=UDim.new(0,7)
infoCardsLayout.SortOrder=Enum.SortOrder.LayoutOrder
infoCardsLayout.Parent=infoCards

local infoSelection
local infoTier
local infoRenderedKind
local infoRenderedId

local category="Grains"
local targetSlot="First"
local isOpen=false
local refresh

local function setOpen(open)
	isOpen=open
	if not open then infoShade.Visible=false end
	gui.Enabled=open
	shade.Visible=open
	panel.Visible=open
	player:SetAttribute("LocalFarmEntranceOpen",open)
	player:SetAttribute("LocalShopActive",open)
	if open and refresh then refresh() end
end

local function populateGatePreview(preview,cropId,tier,snow)
	for _,child in preview:GetChildren() do
		if child:IsA("WorldModel") or child:IsA("Camera") then child:Destroy() end
	end
	preview.BackgroundColor3=snow and Color3.fromRGB(34,61,76) or Color3.fromRGB(35,49,45)
	preview.Ambient=Color3.fromRGB(150,158,148)
	preview.LightColor=Color3.fromRGB(255,244,221)
	preview.LightDirection=Vector3.new(-.45,-1,-.7)
	local world=Instance.new("WorldModel")
	world.Name="GateWorld"
	world.Parent=preview
	local model=GateVisuals.Preview(cropId,math.max(tier or 0,1))
	if model then
		model.Parent=world
		local bounds,modelSize=model:GetBoundingBox()
		local camera=Instance.new("Camera")
		camera.FieldOfView=30
		camera.Parent=preview
		preview.CurrentCamera=camera
		local distance=math.max(modelSize.Y,modelSize.X*.64)/(2*math.tan(math.rad(camera.FieldOfView/2)))*1.07
		local focus=bounds.Position
		camera.CFrame=CFrame.lookAt(focus+Vector3.new(modelSize.X*.045,modelSize.Y*.09,-distance),focus)
	end
	return model
end

local function sampleGate(parent,cropId,tier,size,position,snow)
	local preview=Instance.new("ViewportFrame")
	preview.Name="GatePreview"
	preview.Size=size or UDim2.new(1,-16,0,84)
	preview.Position=position or UDim2.fromOffset(8,30)
	preview.BackgroundTransparency=.16
	preview.BorderSizePixel=0
	preview.Active=false
	preview.Parent=parent
	Instance.new("UICorner",preview).CornerRadius=UDim.new(0,7)
	populateGatePreview(preview,cropId,tier,snow)
	return preview
end

local function cropCount(crop)
	return math.max(0,player:GetAttribute("FarmHarvestCount_"..crop.Id) or 0)
end

local function gateAt(slot)
	local value
	if slot=="Second" then value=player:GetAttribute("FarmSecondEntranceGate") else value=player:GetAttribute("FarmEntranceGate") end
	return value~="" and value or nil
end

local function gateName(id)
	if id=="SnowGate" then return "Snow Gate" end
	local crop=Catalog.Crops[id]
	return crop and crop.Produce.." Gate" or "Basic"
end

local function gateTier(id)
	if not id then return 0 end
	if id=="SnowGate" then return Config.FarmSnowGate.TierFor(player:GetAttribute("FarmCandyCanesEarned") or 0) end
	local crop=Catalog.Crops[id]
	return crop and Config.FarmEntranceGate.TierFor(cropCount(crop),Config.FarmEntranceGate.RankFor(crop.Id)) or 0
end

local function multiplierText(value)
	return string.format("%.2f",value):gsub("0+$",""):gsub("%.$","")
end

local function updateCurrentGateText()
	local activeId=gateAt(targetSlot)
	local otherSlot=targetSlot=="First" and "Second" or "First"
	local otherId=gateAt(otherSlot)
	local activeTier=activeId and gateTier(activeId) or 0
	local otherTier=otherId and gateTier(otherId) or 0
	current.Text="Here: "..gateName(activeId)..(activeId and " · "..activeTier.."★" or "")..
		"    Other: "..gateName(otherId)..(otherId and " · "..otherTier.."★" or "")
end

local function infoSection(order,text)
	local label=UI.Text(infoCards,text,UDim2.new(1,-8,0,22),nil,12)
	label.Name="Section_"..order
	label.LayoutOrder=order
	label.Font=Enum.Font.GothamBold
	label.TextXAlignment=Enum.TextXAlignment.Left
	label.TextColor3=Color3.fromHex("D7BE96")
	label.ZIndex=23
end

local function infoScopeCard(order,titleText,entries,color)
	local card=Instance.new("Frame")
	card.Name="BoostCard_"..order
	card.LayoutOrder=order
	card.Size=UDim2.new(1,-8,0,84)
	card.BackgroundColor3=Color3.fromHex(color)
	card.BorderSizePixel=0
	card.ZIndex=23
	card.Parent=infoCards
	Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
	local heading=UI.Text(card,titleText,UDim2.new(1,-16,0,20),UDim2.fromOffset(8,5),12)
	heading.Font=Enum.Font.GothamBold
	heading.TextXAlignment=Enum.TextXAlignment.Left
	heading.TextColor3=Color3.fromHex("FFF0CF")
	heading.ZIndex=24
	for index,entry in entries do
		local stat=UI.Text(card,entry.Label.."\n"..entry.Value,UDim2.new(1/3,-34,0,48),UDim2.new((index-1)/3,32,0,29),10)
		stat.Name="BoostStat_"..index
		stat.TextWrapped=true
		stat.TextYAlignment=Enum.TextYAlignment.Center
		stat.TextXAlignment=Enum.TextXAlignment.Left
		stat.TextColor3=Color3.fromHex("F1F3E9")
		stat.ZIndex=24
		FarmView.StatIcon(card,entry.Kind,24,UDim2.new((index-1)/3,4,0,40))
	end
end

local function infoEmptyCard(order,text)
	local card=Instance.new("Frame")
	card.Name="NoBoostsAtStar"
	card.LayoutOrder=order
	card.Size=UDim2.new(1,-8,0,44)
	card.BackgroundColor3=Color3.fromHex("304749")
	card.BorderSizePixel=0
	card.ZIndex=23
	card.Parent=infoCards
	Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
	local message=UI.Text(card,text,UDim2.new(1,-18,1,-8),UDim2.fromOffset(9,4),12)
	message.TextXAlignment=Enum.TextXAlignment.Left
	message.TextColor3=Color3.fromHex("C9D8CF")
	message.ZIndex=24
end

local function renderGateInfo()
	if not infoSelection then return end
	local kind,id=infoSelection.Kind,infoSelection.Id
	local crop=id and Catalog.Crops[id]
	local tier=kind=="Snow" and Config.FarmSnowGate.TierFor(player:GetAttribute("FarmCandyCanesEarned") or 0)
		or crop and Config.FarmEntranceGate.TierFor(cropCount(crop),Config.FarmEntranceGate.RankFor(crop.Id)) or 0
	if infoTier==tier and infoRenderedKind==kind and infoRenderedId==id then return end
	infoTier,infoRenderedKind,infoRenderedId=tier,kind,id
	infoTitle.Text=kind=="Snow" and "Snow Gate" or crop and (crop.Produce.." Gate") or "Basic Gate"
	local categoryName=crop and (crop.Category=="Grains" and "All grains" or crop.Category=="Bushes" and "All berry bushes" or "All trees")
	local rank=crop and Config.FarmEntranceGate.RankFor(crop.Id)
	infoSubtitle.Text=kind=="Snow" and (tier>0 and ("Current level · "..tier.."★") or "No stars earned yet") or
		crop and (categoryName.." · Gate "..rank.." · "..tier.."★") or "Standard gate"
	for _,item in infoCards:GetChildren() do if item~=infoCardsLayout then item:Destroy() end end
	local multiplier=kind=="Snow" and (tier>0 and Config.FarmSnowGate.Tiers[tier].SpeedMultiplier or 1) or 1
	local sale=kind=="Snow" and (tier>0 and Config.FarmSnowGate.Tiers[tier].SellMultiplier or 1) or 1
	local order=0
	local function addBoostCards(boost,section)
		local specific=boost.SpecificPercent
		local group=boost.GroupPercent
		local all=boost.AllCropsPercent
		if section then infoSection(order+1,section) order+=1 end
		if specific>0 or group>0 or all>0 then
			if specific>0 then
				order+=1
				local value="+"..multiplierText(specific).."%"
				infoScopeCard(order,crop.Produce,{
					{Kind="GrowTime",Label=crop.Produce.." grow speed",Value=value},
					{Kind="RipenTime",Label=crop.Produce.." harvest speed",Value=value},
					{Kind="SellPrice",Label=crop.Produce.." sell price",Value=value},
				},"354D72")
			end
			if group>0 then
				order+=1
				local value="+"..multiplierText(group).."%"
				infoScopeCard(order,categoryName,{
					{Kind="GrowTime",Label=categoryName.." grow speed",Value=value},
					{Kind="RipenTime",Label=categoryName.." harvest speed",Value=value},
					{Kind="SellPrice",Label=categoryName.." sell price",Value=value},
				},"355A45")
			end
			if all>0 then
				order+=1
				local value="+"..multiplierText(all).."%"
				infoScopeCard(order,"All crops",{
					{Kind="GrowTime",Label="All crops grow speed",Value=value},
					{Kind="RipenTime",Label="All crops harvest speed",Value=value},
					{Kind="SellPrice",Label="All crops sell price",Value=value},
				},"55446F")
			end
		elseif section then
			order+=1
			infoEmptyCard(order,"No crop boosts at "..string.gsub(section,"NEXT STAR · ","")..".")
		end
	end
	if kind=="Snow" then
		order+=1
		infoScopeCard(order,"Candy crops · excludes the Gem Tree",{
			{Kind="GrowTime",Label="Candy crop grow speed",Value=multiplierText(multiplier).."×"},
			{Kind="RipenTime",Label="Candy crop harvest speed",Value=multiplierText(multiplier).."×"},
			{Kind="SellPrice",Label="Candy crop sell price",Value=multiplierText(sale).."×"},
		},"6B5831")
	elseif kind=="Basic" then
		order+=1
		infoEmptyCard(order,"Standard gate · No crop boosts.")
	else
		if tier>0 then
			infoSection(order+1,"CURRENT STAR · "..tier.."★")
			order+=1
			addBoostCards(Config.FarmEntranceGate.BoostFor(tier,rank))
		end
		if tier<#gateTiers then
			local nextTier=tier+1
			local nextBoost=Config.FarmEntranceGate.BoostFor(nextTier,rank)
			addBoostCards(nextBoost,"NEXT STAR · "..nextTier.."★")
		end
	end
	populateGatePreview(infoPreview,kind=="Snow" and "SnowGate" or id,math.max(tier,1),kind=="Snow")
	infoShade.Visible=true
end

local function showGateInfo(kind,id)
	infoSelection={Kind=kind,Id=id}
	infoTier=nil
	infoCards.CanvasPosition=Vector2.zero
	renderGateInfo()
end

local progressUpdaters={}
local snowProgressUpdater

local function makeCard(grid,crop)
	local card=Instance.new("TextButton")
	card.Name="Gate_"..crop.Id
	card.Text=""
	card.Interactable=true
	card.Active=true
	card.Parent=grid
	Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
	local stroke=Instance.new("UIStroke",card)
	local name=UI.Text(card,crop.Produce,UDim2.new(1,-48,0,22),UDim2.fromOffset(6,5),14)
	name.Font=Enum.Font.GothamBold
	name.TextTruncate=Enum.TextTruncate.AtEnd
	FarmView.InfoButton(card,function() showGateInfo("Crop",crop.Id) end)
		local preview=sampleGate(card,crop.Id,1,UDim2.new(1,-16,0,84),UDim2.fromOffset(8,30))
		local starText=UI.Text(card,"",UDim2.new(1,-12,0,18),UDim2.fromOffset(6,116),15)
	starText.Name="GateStars"
	starText.RichText=true
	starText.TextXAlignment=Enum.TextXAlignment.Center
		local progressText=UI.Text(card,"",UDim2.new(1,-12,0,16),UDim2.fromOffset(6,135),11)
	local track=Instance.new("Frame")
	track.Name="ProgressTrack"
	track.Size=UDim2.new(1,-16,0,7)
		track.Position=UDim2.fromOffset(8,153)
	track.BackgroundColor3=Color3.fromRGB(21,27,33)
	track.BorderSizePixel=0
	track.Parent=card
	Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
	local fill=Instance.new("Frame")
	fill.Name="Progress"
	fill.Size=UDim2.new(0,0,1,0)
	fill.BackgroundColor3=categoryColors[crop.Category] or UI.Colors.Accent
	fill.BorderSizePixel=0
	fill.Parent=track
	Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
		local state=UI.Text(card,"",UDim2.new(1,-12,0,19),UDim2.fromOffset(6,162),12)
	state.Font=Enum.Font.GothamBold
	local renderedTier=1
	local function update()
		local amount=cropCount(crop)
		local rank=Config.FarmEntranceGate.RankFor(crop.Id)
		local tier=Config.FarmEntranceGate.TierFor(amount,rank)
		local unlocked=tier>0
		local activeGate=gateAt(targetSlot)
		local selected=activeGate==crop.Id
		local otherSlot=targetSlot=="First" and "Second" or "First"
		local usedElsewhere=gateAt(otherSlot)==crop.Id
		local nextTier=gateTiers[tier+1]
		local nextThreshold=Config.FarmEntranceGate.ThresholdFor(rank,tier+1)
		local lastThreshold=tier>0 and Config.FarmEntranceGate.ThresholdFor(rank,tier) or 0
		local progress=nextTier and math.clamp((amount-lastThreshold)/(nextThreshold-lastThreshold),0,1) or 1
		card.AutoButtonColor=unlocked and not selected and not usedElsewhere
		card.BackgroundColor3=(selected or usedElsewhere) and Color3.fromRGB(76,72,54) or UI.Colors.Row
		stroke.Color=selected and UI.Colors.Gold or usedElsewhere and Color3.fromRGB(102,165,207) or Color3.fromRGB(62,75,83)
		stroke.Thickness=selected and 2 or 1
		starText.Text=string.format('<font color="#FFD166">%s</font><font color="#667078">%s</font>',string.rep("★",tier),string.rep("☆",5-tier))
		progressText.Text=Catalog.FormatCoins(amount).." / "..(nextTier and Catalog.FormatCoins(nextThreshold) or "MAX")
		progressText.TextColor3=unlocked and UI.Colors.Gold or Color3.fromRGB(195,207,210)
		fill.Size=UDim2.new(progress,0,1,0)
		fill.BackgroundColor3=unlocked and UI.Colors.Gold or (categoryColors[crop.Category] or UI.Colors.Accent)
		state.Text=selected and "ACTIVE HERE" or usedElsewhere and ("Used at "..string.lower(otherSlot).." gate") or unlocked and "Choose gate" or ("Harvest "..Catalog.FormatCoins(Config.FarmEntranceGate.ThresholdFor(rank,1)).." to unlock")
		state.TextColor3=selected and UI.Colors.Gold or usedElsewhere and Color3.fromRGB(131,191,225) or unlocked and UI.Colors.Text or Color3.fromRGB(157,167,174)
		local previewTier=math.max(tier,1)
		if renderedTier~=previewTier then
			renderedTier=previewTier
			populateGatePreview(preview,crop.Id,previewTier)
		end
		if infoSelection and infoSelection.Kind=="Crop" and infoSelection.Id==crop.Id then renderGateInfo() end
		updateCurrentGateText()
	end
	progressUpdaters[crop.Id]=update
	card.Activated:Connect(function()
		local nowUnlocked=Config.FarmEntranceGate.TierFor(cropCount(crop),Config.FarmEntranceGate.RankFor(crop.Id))>0
		local nowSelected=gateAt(targetSlot)==crop.Id
		local other=targetSlot=="First" and "Second" or "First"
		local inUse=gateAt(other)==crop.Id
		if nowUnlocked and not nowSelected and not inUse then request:FireServer("FarmEntranceSelect",crop.Id,targetSlot) end
	end)
	update()
end

local function makeSnowGateCard(grid)
	local card=Instance.new("TextButton")
	card.Name="Gate_SnowGate"
	card.Text=""
	card.Interactable=true
	card.Active=true
	card.Parent=grid
	Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
	local stroke=Instance.new("UIStroke",card)
	local name=UI.Text(card,"Snow Gate",UDim2.new(1,-48,0,22),UDim2.fromOffset(6,5),14)
	name.Font=Enum.Font.GothamBold
	FarmView.InfoButton(card,function() showGateInfo("Snow","SnowGate") end)
	local preview=sampleGate(card,"SnowGate",1,UDim2.new(1,-16,0,84),UDim2.fromOffset(8,30),true)
	local stars=UI.Text(card,"",UDim2.new(1,-12,0,18),UDim2.fromOffset(6,116),15)
	stars.Name="GateStars"
	stars.RichText=true
	stars.TextXAlignment=Enum.TextXAlignment.Center
	local boost=UI.Text(card,"",UDim2.new(1,-12,0,16),UDim2.fromOffset(6,134),10)
	boost.TextColor3=Color3.fromRGB(190,220,233)
	local progressText=UI.Text(card,"",UDim2.new(1,-12,0,16),UDim2.fromOffset(6,150),10)
	local track=Instance.new("Frame")
	track.Name="ProgressTrack"
	track.Size=UDim2.new(1,-16,0,7)
	track.Position=UDim2.fromOffset(8,168)
	track.BackgroundColor3=Color3.fromRGB(21,27,33)
	track.BorderSizePixel=0
	track.Parent=card
	Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
	local fill=Instance.new("Frame")
	fill.Name="Progress"
	fill.BackgroundColor3=Color3.fromRGB(142,210,239)
	fill.BorderSizePixel=0
	fill.Parent=track
	Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
	local state=UI.Text(card,"",UDim2.new(1,-12,0,19),UDim2.fromOffset(6,177),11)
	state.Font=Enum.Font.GothamBold
	local renderedTier=1
	local function update()
		local amount=math.max(0,player:GetAttribute("FarmCandyCanesEarned") or 0)
		local tier=Config.FarmSnowGate.TierFor(amount)
		local unlocked=tier>0
		local otherSlot=targetSlot=="First" and "Second" or "First"
		local selected=gateAt(targetSlot)=="SnowGate"
		local usedElsewhere=gateAt(otherSlot)=="SnowGate"
		local nextTier=snowGateTiers[tier+1]
		local lastThreshold=tier>0 and snowGateTiers[tier].CandyCanes or 0
		local progress=nextTier and math.clamp((amount-lastThreshold)/(nextTier.CandyCanes-lastThreshold),0,1) or 1
		local sale=tier>0 and snowGateTiers[tier].SellMultiplier or 1
		local speed=tier>0 and snowGateTiers[tier].SpeedMultiplier or 1
		card.AutoButtonColor=unlocked and not selected and not usedElsewhere
		card.BackgroundColor3=(selected or usedElsewhere) and Color3.fromRGB(51,76,91) or UI.Colors.Row
		stroke.Color=selected and UI.Colors.Gold or usedElsewhere and Color3.fromRGB(102,165,207) or Color3.fromRGB(62,75,83)
		stroke.Thickness=selected and 2 or 1
		stars.Text=string.format('<font color="#B9E8FF">%s</font><font color="#667078">%s</font>',string.rep("★",tier),string.rep("☆",5-tier))
		boost.Text="Sales "..multiplierText(sale).."× · Candy crops "..multiplierText(speed).."×"
		progressText.Text=Catalog.FormatCoins(amount).." / "..(nextTier and Catalog.FormatCoins(nextTier.CandyCanes) or "MAX").." candy canes"
		progressText.TextColor3=unlocked and UI.Colors.Gold or Color3.fromRGB(195,207,210)
		fill.Size=UDim2.new(progress,0,1,0)
		state.Text=selected and "ACTIVE HERE" or usedElsewhere and ("Used at "..string.lower(otherSlot).." gate") or unlocked and "Choose gate" or "Earn 100 candy canes"
		state.TextColor3=selected and UI.Colors.Gold or usedElsewhere and Color3.fromRGB(131,191,225) or unlocked and UI.Colors.Text or Color3.fromRGB(157,167,174)
		local previewTier=math.max(tier,1)
		if renderedTier~=previewTier then
			renderedTier=previewTier
			populateGatePreview(preview,"SnowGate",previewTier,true)
		end
		if infoSelection and infoSelection.Kind=="Snow" then renderGateInfo() end
		updateCurrentGateText()
	end
	snowProgressUpdater=update
	card.Activated:Connect(function()
		local nowUnlocked=Config.FarmSnowGate.TierFor(player:GetAttribute("FarmCandyCanesEarned") or 0)>0
		local other=targetSlot=="First" and "Second" or "First"
		if nowUnlocked and gateAt(targetSlot)~="SnowGate" and gateAt(other)~="SnowGate" then
			request:FireServer("FarmEntranceSelect","SnowGate",targetSlot)
		end
	end)
	update()
end

local function buildTabs()
	for _,child in tabs:GetChildren() do if child:IsA("GuiButton") then child:Destroy() end end
	for index,kind in {"Grains","Bushes","Saplings","Seasonal"} do
		local button=UI.Button(tabs,categoryNames[kind],UDim2.new(1/4,-8,1,0),nil,function()
			category=kind
			refresh()
		end)
		button.Name="Tab_"..kind
		button.LayoutOrder=index
		button.TextSize=14
		button.BackgroundColor3=category==kind and UI.Colors.Accent or UI.Colors.Row
	end
end

refresh=function()
	if not isOpen then return end
	local lockedSecond=targetSlot=="Second" and player:GetAttribute("FarmSecondGateUnlocked")~=true
	if lockedSecond then
		panelLimit.MinSize=Vector2.new(300,230)
		panelLimit.MaxSize=Vector2.new(420,260)
		panel.Size=UDim2.fromOffset(math.min(420,math.max(300,viewportSize.X-32)),math.min(260,math.max(230,viewportSize.Y-40)))
		unlockMessage.Position=UDim2.fromOffset(20,58);unlockMessage.Size=UDim2.new(1,-40,0,46)
		unlockMessage.TextSize=18
		unlockPrice.Position=UDim2.fromOffset(20,112);unlockPrice.Size=UDim2.new(1,-40,0,30)
		unlockButton.Position=UDim2.fromOffset(30,165);unlockButton.Size=UDim2.new(1,-60,0,44)
	else
		panelLimit.MinSize=Vector2.new(310,280)
		panelLimit.MaxSize=Vector2.new(760,640)
		panel.Size=UDim2.new(.94,0,.86,0)
	end
	title.Text=targetSlot=="Second" and "SECOND GATE" or "FARM ENTRANCE"
	for _,item in {description,tabs,current,body} do item.Visible=not lockedSecond end
	unlockMessage.Visible=lockedSecond
	unlockPrice.Visible=lockedSecond
	unlockButton.Visible=lockedSecond
	if lockedSecond then return end
	table.clear(progressUpdaters)
	snowProgressUpdater=nil
	buildTabs()
	updateCurrentGateText()
	description.Text=category=="Seasonal"
		and "Earn candy canes to raise the Snow Gate's stars. It boosts all crop sale prices and speeds candy-cane crops."
		or "Crop gates boost that crop's speed and sale price. Seasonal gates boost sales globally and speed seasonal crops."
	for _,child in body:GetChildren() do if not child:IsA("UIGridLayout") then child:Destroy() end end
	local grid=UI.ShopGrid(body,category=="Seasonal" and 220 or 190)
	local activeId=gateAt(targetSlot)
	local basic=Instance.new("TextButton")
	basic.Name="BasicGate"
	basic.Text=""
	basic.AutoButtonColor=activeId~=nil
	basic.Active=true
	basic.Interactable=true
	basic.BackgroundColor3=not activeId and Color3.fromRGB(76,72,54) or UI.Colors.Row
	basic.Parent=grid
	Instance.new("UICorner",basic).CornerRadius=UDim.new(0,8)
	local rim=Instance.new("UIStroke",basic)
	rim.Color=not activeId and UI.Colors.Gold or Color3.fromRGB(62,75,83)
	rim.Thickness=not activeId and 2 or 1
	local label=UI.Text(basic,"Basic",UDim2.new(1,-12,0,22),UDim2.fromOffset(6,5),14)
	label.Size=UDim2.new(1,-48,0,22)
	label.Font=Enum.Font.GothamBold
	FarmView.InfoButton(basic,function() showGateInfo("Basic",nil) end)
	sampleGate(basic,nil,0,UDim2.new(1,-16,0,84),UDim2.fromOffset(8,30))
	local noBoost=UI.Text(basic,"No gate bonus",UDim2.new(1,-12,0,16),UDim2.fromOffset(6,135),11)
	noBoost.TextColor3=Color3.fromRGB(195,207,210)
	local emptyTrack=Instance.new("Frame",basic)
	emptyTrack.Name="ProgressTrack";emptyTrack.Size=UDim2.new(1,-16,0,7);emptyTrack.Position=UDim2.fromOffset(8,153);emptyTrack.BackgroundColor3=Color3.fromRGB(21,27,33);emptyTrack.BorderSizePixel=0
	Instance.new("UICorner",emptyTrack).CornerRadius=UDim.new(1,0)
	local basicState=UI.Text(basic,not activeId and "ACTIVE HERE" or "Choose basic gate",UDim2.new(1,-12,0,19),UDim2.fromOffset(6,162),12)
	basicState.Font=Enum.Font.GothamBold
	basicState.TextColor3=not activeId and UI.Colors.Gold or UI.Colors.Text
	if activeId then basic.Activated:Connect(function() request:FireServer("FarmEntranceSelect","None",targetSlot) end) end
	if category=="Seasonal" then
		makeSnowGateCard(grid)
	else
		for _,crop in Catalog.Order[category] do
			if not crop.Candy and not crop.Gem then makeCard(grid,crop) end
		end
	end
end

close.Activated:Connect(function() setOpen(false) end)
shade.Activated:Connect(function() setOpen(false) end)
infoClose.Activated:Connect(function() infoShade.Visible=false end)
infoShade.Activated:Connect(function() infoShade.Visible=false end)
unlockButton.Activated:Connect(function() request:FireServer("FarmSecondGateUnlock") end)
local function ownPrompt(prompt)
	local post=prompt.Parent
	local farm=post and post:FindFirstAncestorWhichIsA("Folder")
	while farm and not farm.Name:match("^Farm %d+$") do farm=farm.Parent end
	return farm and farm.Name==player:GetAttribute("FarmSlot")
end
local function updatePrompts()
	local map=workspace:FindFirstChild(Config.WorldName)
	local farms=map and map:FindFirstChild("Farms")
	if not farms then return end
	for _,item in farms:GetDescendants() do
		if item:IsA("ProximityPrompt") and (item.Name=="ConfigureFarmEntrance" or item.Name=="ConfigureSecondFarmGate") then
			item.Enabled=ownPrompt(item)
		end
	end
end
PromptService.PromptTriggered:Connect(function(prompt,who)
	if who~=player or not ownPrompt(prompt) then return end
	if prompt.Name=="ConfigureSecondFarmGate" then
		targetSlot="Second"
	elseif prompt.Name=="ConfigureFarmEntrance" then
		targetSlot="First"
	else
		return
	end
	setOpen(true)
end)
PromptService.PromptHidden:Connect(function(prompt)
	local targetName=targetSlot=="Second" and "ConfigureSecondFarmGate" or "ConfigureFarmEntrance"
	if isOpen and prompt.Name==targetName and ownPrompt(prompt) then setOpen(false) end
end)
player:GetAttributeChangedSignal("FarmSlot"):Connect(updatePrompts)
workspace.DescendantAdded:Connect(function(item)
	if item:IsA("ProximityPrompt") and (item.Name=="ConfigureFarmEntrance" or item.Name=="ConfigureSecondFarmGate") then task.defer(updatePrompts) end
end)
for _,kind in {"Grains","Bushes","Saplings"} do
	for _,crop in Catalog.Order[kind] do
		if not crop.Candy and not crop.Gem then
			player:GetAttributeChangedSignal("FarmHarvestCount_"..crop.Id):Connect(function()
				if not isOpen then return end
				local update=progressUpdaters[crop.Id]
				if update then update() else updateCurrentGateText() end
			end)
		end
	end
end
player:GetAttributeChangedSignal("FarmEntranceGate"):Connect(function() if isOpen then refresh() end end)
player:GetAttributeChangedSignal("FarmSecondEntranceGate"):Connect(function() if isOpen then refresh() end end)
player:GetAttributeChangedSignal("FarmSecondGateUnlocked"):Connect(function() if isOpen then refresh() end end)
player:GetAttributeChangedSignal("FarmCandyCanesEarned"):Connect(function()
	if not isOpen then return end
	if snowProgressUpdater then snowProgressUpdater() else updateCurrentGateText() end
end)
updatePrompts()
UI.Responsive(gui,function(small,viewport)
	viewportSize=viewport
	if targetSlot=="Second" and player:GetAttribute("FarmSecondGateUnlocked")~=true then
		panelLimit.MinSize=Vector2.new(300,230)
		panelLimit.MaxSize=Vector2.new(420,260)
		panel.Size=UDim2.fromOffset(math.min(420,math.max(300,viewport.X-32)),math.min(260,math.max(230,viewport.Y-40)))
	else
		panel.Size=UDim2.new(.94,0,.86,0)
	end
	description.TextSize=small and 11 or 13
	title.TextSize=small and 17 or 21
	infoTitle.TextSize=small and 16 or 19
	infoSubtitle.TextSize=small and 12 or 14
	infoCards.ScrollBarThickness=small and 5 or 6
	if viewport.Y<340 then
		current.Position=UDim2.fromOffset(16,126)
		body.Position=UDim2.fromOffset(12,150)
		body.Size=UDim2.new(1,-24,1,-160)
	else
		current.Position=UDim2.fromOffset(16,132)
		body.Position=UDim2.fromOffset(12,158)
		body.Size=UDim2.new(1,-24,1,-168)
	end
end)
