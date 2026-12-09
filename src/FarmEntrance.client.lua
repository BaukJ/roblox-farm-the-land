local Players=game:GetService("Players")
local PromptService=game:GetService("ProximityPromptService")
local Shared=game:GetService("ReplicatedStorage"):WaitForChild("Mining")
local Catalog=require(Shared.FarmCatalog)
local Config=require(Shared.Config)
local UI=require(Shared.UI)
local player=Players.LocalPlayer
local request=Shared:WaitForChild("ShopRequest")
local gateTiers=Config.FarmEntranceGate.Tiers
local categoryNames={Grains="Grains",Bushes="Bushes",Saplings="Trees"}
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

local title=UI.Text(panel,"FARM ENTRANCE",UDim2.new(1,-70,0,30),UDim2.fromOffset(16,10),21)
title.Font=Enum.Font.GothamBold
title.TextXAlignment=Enum.TextXAlignment.Left
local close=UI.Button(panel,"×",UDim2.fromOffset(42,40),UDim2.new(1,-52,0,6),function() end)
close.Name="CloseFarmEntrance"
close.TextSize=25
local description=UI.Text(panel,"Stars unlock at 100, 1k, 10k, 100k and 1m harvests. They boost crop speed and sale price by 1.5×, 2×, 5×, 10× and 20×.",UDim2.new(1,-30,0,46),UDim2.fromOffset(16,42),13)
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

local category="Grains"
local isOpen=false
local refresh

local function setOpen(open)
	isOpen=open
	gui.Enabled=open
	shade.Visible=open
	panel.Visible=open
	player:SetAttribute("LocalFarmEntranceOpen",open)
	player:SetAttribute("LocalShopActive",open)
	if open and refresh then refresh() end
end

local function sampleGate(parent,crop)
	local preview=Instance.new("Frame")
	preview.Name="GatePreview"
	preview.Size=UDim2.new(1,-20,0,38)
	preview.Position=UDim2.fromOffset(10,31)
	preview.BackgroundColor3=Color3.fromRGB(29,38,43)
	preview.BorderSizePixel=0
	preview.Active=false
	preview.Parent=parent
	Instance.new("UICorner",preview).CornerRadius=UDim.new(0,6)
	local tint=crop and Color3.fromHex(crop.Color) or Color3.fromHex("9D927F")
	local frame=Instance.new("Frame")
	frame.Size=UDim2.new(1,-24,0,5)
	frame.Position=UDim2.fromOffset(12,5)
	frame.BackgroundColor3=tint
	frame.BorderSizePixel=0
	frame.Active=false
	frame.Parent=preview
	local trunk=Instance.new("Frame")
	trunk.AnchorPoint=Vector2.new(.5,1)
	trunk.Size=UDim2.fromOffset(6,25)
	trunk.Position=UDim2.new(.5,0,1,-3)
	trunk.BackgroundColor3=Color3.fromHex("795235")
	trunk.BorderSizePixel=0
	trunk.Active=false
	trunk.Parent=preview
	for _,x in {.27,.73} do
		local post=Instance.new("Frame")
		post.AnchorPoint=Vector2.new(.5,1)
		post.Size=UDim2.fromOffset(5,25)
		post.Position=UDim2.new(x,0,1,-3)
		post.BackgroundColor3=Color3.fromHex("795235")
		post.BorderSizePixel=0
		post.Active=false
		post.Parent=preview
	end
	local ornament=Instance.new("Frame")
	ornament.AnchorPoint=Vector2.new(.5,.5)
	ornament.Size=UDim2.fromOffset(10,10)
	ornament.Position=UDim2.new(.5,0,0,12)
	ornament.BackgroundColor3=tint
	ornament.BorderSizePixel=0
	ornament.Active=false
	ornament.Parent=preview
	Instance.new("UICorner",ornament).CornerRadius=UDim.new(1,0)
end

local function cropCount(crop)
	return math.max(0,player:GetAttribute("FarmHarvestCount_"..crop.Id) or 0)
end

local function makeCard(grid,crop)
	local amount=cropCount(crop)
	local tier=Config.FarmEntranceGate.TierFor(amount)
	local unlocked=tier>0
	local activeGate=player:GetAttribute("FarmEntranceGate")
	local selected=activeGate==crop.Id
	local card=Instance.new("TextButton")
	card.Name="Gate_"..crop.Id
	card.Text=""
	-- Locked and active cards still absorb clicks so they cannot reach the backdrop.
	card.AutoButtonColor=unlocked and not selected
	card.Interactable=true
	card.Active=true
	card.BackgroundColor3=selected and Color3.fromRGB(76,72,54) or UI.Colors.Row
	card.Parent=grid
	Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
	local stroke=Instance.new("UIStroke",card)
	stroke.Color=selected and UI.Colors.Gold or Color3.fromRGB(62,75,83)
	stroke.Thickness=selected and 2 or 1

	local name=UI.Text(card,crop.Produce,UDim2.new(1,-12,0,22),UDim2.fromOffset(6,5),14)
	name.Font=Enum.Font.GothamBold
	name.TextTruncate=Enum.TextTruncate.AtEnd
	sampleGate(card,crop)
	local starText=UI.Text(card,"",UDim2.new(1,-12,0,18),UDim2.fromOffset(6,70),15)
	starText.Name="GateStars"
	starText.RichText=true
	starText.Text=string.format('<font color="#FFD166">%s</font><font color="#667078">%s</font>',string.rep("★",tier),string.rep("☆",5-tier))
	starText.TextXAlignment=Enum.TextXAlignment.Center
	local nextTier=gateTiers[tier+1]
	local lastThreshold=tier>0 and gateTiers[tier].Harvests or 0
	local progress=nextTier and math.clamp((amount-lastThreshold)/(nextTier.Harvests-lastThreshold),0,1) or 1
	local progressText=UI.Text(card,Catalog.FormatCoins(amount).." / "..(nextTier and Catalog.FormatCoins(nextTier.Harvests) or "MAX"),UDim2.new(1,-12,0,16),UDim2.fromOffset(6,89),11)
	progressText.TextColor3=unlocked and UI.Colors.Gold or Color3.fromRGB(195,207,210)
	local track=Instance.new("Frame")
	track.Name="ProgressTrack"
	track.Size=UDim2.new(1,-16,0,7)
	track.Position=UDim2.fromOffset(8,108)
	track.BackgroundColor3=Color3.fromRGB(21,27,33)
	track.BorderSizePixel=0
	track.Parent=card
	Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
	local fill=Instance.new("Frame")
	fill.Name="Progress"
	fill.Size=UDim2.new(progress,0,1,0)
	fill.BackgroundColor3=unlocked and UI.Colors.Gold or (categoryColors[crop.Category] or UI.Colors.Accent)
	fill.BorderSizePixel=0
	fill.Parent=track
	Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
	local state=UI.Text(card,selected and "ACTIVE" or unlocked and "Choose gate" or "Harvest 100 to unlock",UDim2.new(1,-12,0,19),UDim2.fromOffset(6,118),12)
	state.Font=Enum.Font.GothamBold
	state.TextColor3=selected and UI.Colors.Gold or unlocked and UI.Colors.Text or Color3.fromRGB(157,167,174)
	card.Activated:Connect(function()
		if unlocked and not selected then request:FireServer("FarmEntranceSelect",crop.Id) end
	end)
end

local function buildTabs()
	for _,child in tabs:GetChildren() do if child:IsA("GuiButton") then child:Destroy() end end
	for index,kind in {"Grains","Bushes","Saplings"} do
		local button=UI.Button(tabs,categoryNames[kind],UDim2.new(1/3,-8,1,0),nil,function()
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
	buildTabs()
	local activeId=player:GetAttribute("FarmEntranceGate")
	local activeCrop=Catalog.Crops[activeId]
	local activeTier=activeCrop and Config.FarmEntranceGate.TierFor(player:GetAttribute("FarmHarvestCount_"..activeCrop.Id) or 0) or 0
	local activeMultiplier=activeCrop and Config.FarmEntranceGate.MultiplierFor(player:GetAttribute("FarmHarvestCount_"..activeCrop.Id) or 0) or 1
	current.Text="Active: "..(activeCrop and (activeCrop.Produce.." · "..activeTier.."★ · "..tostring(activeMultiplier).."×") or "Basic entrance")
	for _,child in body:GetChildren() do if not child:IsA("UIGridLayout") then child:Destroy() end end
	local grid=UI.ShopGrid(body,138)
	local basic=Instance.new("TextButton")
	basic.Name="BasicGate"
	basic.Text=""
	basic.BackgroundColor3=not activeId and Color3.fromRGB(76,72,54) or UI.Colors.Row
	basic.Parent=grid
	Instance.new("UICorner",basic).CornerRadius=UDim.new(0,8)
	local rim=Instance.new("UIStroke",basic)
	rim.Color=not activeId and UI.Colors.Gold or Color3.fromRGB(62,75,83)
	rim.Thickness=not activeId and 2 or 1
	local label=UI.Text(basic,"Basic",UDim2.new(1,-12,0,22),UDim2.fromOffset(6,5),14)
	label.Font=Enum.Font.GothamBold
	sampleGate(basic,nil)
	local noBoost=UI.Text(basic,"No crop bonus",UDim2.new(1,-12,0,16),UDim2.fromOffset(6,73),11)
	noBoost.TextColor3=Color3.fromRGB(195,207,210)
	local emptyTrack=Instance.new("Frame",basic)
	emptyTrack.Name="ProgressTrack";emptyTrack.Size=UDim2.new(1,-16,0,7);emptyTrack.Position=UDim2.fromOffset(8,93);emptyTrack.BackgroundColor3=Color3.fromRGB(21,27,33);emptyTrack.BorderSizePixel=0
	Instance.new("UICorner",emptyTrack).CornerRadius=UDim.new(1,0)
	local basicState=UI.Text(basic,not activeId and "ACTIVE" or "Choose gate",UDim2.new(1,-12,0,19),UDim2.fromOffset(6,105),12)
	basicState.Font=Enum.Font.GothamBold
	basicState.TextColor3=not activeId and UI.Colors.Gold or UI.Colors.Text
	if activeId then basic.Activated:Connect(function() request:FireServer("FarmEntranceSelect","None") end) end
	for _,crop in Catalog.Order[category] do
		if not crop.Candy and not crop.Gem then makeCard(grid,crop) end
	end
end

close.Activated:Connect(function() setOpen(false) end)
shade.Activated:Connect(function() setOpen(false) end)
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
		if item:IsA("ProximityPrompt") and item.Name=="ConfigureFarmEntrance" then
			item.Enabled=ownPrompt(item)
		end
	end
end
PromptService.PromptTriggered:Connect(function(prompt,who)
	if who~=player or prompt.Name~="ConfigureFarmEntrance" or not ownPrompt(prompt) then return end
	setOpen(true)
end)
PromptService.PromptHidden:Connect(function(prompt)
	if isOpen and prompt.Name=="ConfigureFarmEntrance" and ownPrompt(prompt) then setOpen(false) end
end)
player:GetAttributeChangedSignal("FarmSlot"):Connect(updatePrompts)
workspace.DescendantAdded:Connect(function(item)
	if item:IsA("ProximityPrompt") and item.Name=="ConfigureFarmEntrance" then task.defer(updatePrompts) end
end)
for _,kind in {"Grains","Bushes","Saplings"} do
	for _,crop in Catalog.Order[kind] do
		if not crop.Candy and not crop.Gem then
			player:GetAttributeChangedSignal("FarmHarvestCount_"..crop.Id):Connect(function() if isOpen then refresh() end end)
		end
	end
end
player:GetAttributeChangedSignal("FarmEntranceGate"):Connect(function() if isOpen then refresh() end end)
updatePrompts()
UI.Responsive(gui,function(small,viewport)
	panel.Size=UDim2.new(.96,0,.9,0)
	description.TextSize=small and 11 or 13
	title.TextSize=small and 17 or 21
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
