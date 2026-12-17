local Players=game:GetService("Players")
local player=Players.LocalPlayer
local Shared=game:GetService("ReplicatedStorage"):WaitForChild("Mining")
local UI=require(Shared.UI)
local Config=require(Shared.Config)
local Catalog=require(Shared.FarmCatalog)

local gold=Color3.fromRGB(238,201,126)
local pale=Color3.fromRGB(235,242,232)
local green=Color3.fromRGB(49,69,66)
local dark=Color3.fromRGB(26,43,48)
local rowColor=Color3.fromRGB(39,59,59)
local mint=Color3.fromRGB(142,211,158)
local blue=Color3.fromRGB(130,191,225)

local gui=Instance.new("ScreenGui")
gui.Name="FarmBoosts"
-- Keep the shortcut in the HUD strip, behind HUD overlays and other screens.
gui.DisplayOrder=39
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")

-- The modal stays above the toolbar; only the shortcut uses the lower layer.
local popupGui=Instance.new("ScreenGui")
popupGui.Name="FarmBoostsPopup"
popupGui.DisplayOrder=42
popupGui.IgnoreGuiInset=true
popupGui.ResetOnSpawn=false
popupGui.Parent=player.PlayerGui

-- The quest panel stays high above the HUD, but its shortcut shares the low HUD layer.
local questGui=player.PlayerGui:WaitForChild("DailyQuests")
local questShortcut=Instance.new("ScreenGui")
questShortcut.Name="QuestShortcut"
questShortcut.DisplayOrder=18
questShortcut.IgnoreGuiInset=questGui.IgnoreGuiInset
questShortcut.ResetOnSpawn=false
questShortcut.Parent=player.PlayerGui
questGui:WaitForChild("OpenQuests").Parent=questShortcut

local entry=UI.Button(gui,"",UDim2.fromOffset(60,46),nil,function()end)
entry.Name="OpenBoosts"
entry.Font=Enum.Font.Gotham
entry.TextSize=12
entry.TextColor3=gold
entry.TextXAlignment=Enum.TextXAlignment.Center
entry.TextYAlignment=Enum.TextYAlignment.Center
entry.TextScaled=true
entry.AnchorPoint=Vector2.new(1,0)
entry.BackgroundColor3=green
entry.AutoButtonColor=true
entry:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,4)
local entryTextLimit=Instance.new("UITextSizeConstraint",entry)
entryTextLimit.MinTextSize=8
entryTextLimit.MaxTextSize=12
local entryStroke=Instance.new("UIStroke",entry)
entryStroke.Color=gold
entryStroke.Thickness=1

local shade=Instance.new("TextButton")
shade.Name="Backdrop"
shade.Size=UDim2.fromScale(1,1)
shade.Text=""
shade.Modal=true
shade.BackgroundColor3=Color3.new(0,0,0)
shade.BackgroundTransparency=.34
shade.Visible=false
shade.Parent=popupGui

local card=Instance.new("Frame")
card.Name="BoostsCard"
card.AnchorPoint=Vector2.new(.5,.5)
card.Position=UDim2.fromScale(.5,.5)
card.Size=UDim2.fromOffset(720,650)
card.BackgroundColor3=dark
card.BorderSizePixel=0
card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local cardStroke=Instance.new("UIStroke",card)
cardStroke.Color=Color3.fromRGB(102,150,116)
cardStroke.Thickness=2

local header=Instance.new("Frame")
header.Name="Header"
header.Size=UDim2.new(1,-28,0,48)
header.Position=UDim2.fromOffset(14,8)
header.BackgroundTransparency=1
header.Parent=card
local headerIcon=UI.Text(header,"💪",UDim2.fromOffset(32,36),UDim2.fromOffset(0,5),28)
headerIcon.TextColor3=gold
local title=UI.Text(header,"ACTIVE BOOSTS",UDim2.fromOffset(190,32),UDim2.fromOffset(38,5),23)
title.Name="Title"
title.TextXAlignment=Enum.TextXAlignment.Left
title.TextColor3=gold
title.Font=Enum.Font.Gotham
title.TextScaled=true
local titleTextLimit=Instance.new("UITextSizeConstraint",title)
titleTextLimit.MinTextSize=14
titleTextLimit.MaxTextSize=23
local countText=UI.Text(header,"",UDim2.fromOffset(96,26),UDim2.fromOffset(236,9),14)
countText.Name="ActiveSummary"
countText.TextXAlignment=Enum.TextXAlignment.Left
countText.TextColor3=Color3.fromRGB(191,210,198)
countText.TextScaled=true
local countTextLimit=Instance.new("UITextSizeConstraint",countText)
countTextLimit.MinTextSize=8
countTextLimit.MaxTextSize=14
local close=UI.Button(card,"×",UDim2.fromOffset(42,42),UDim2.new(1,-48,0,8),function()end)
close.Name="Close"
close.TextSize=29
close.ZIndex=5

local scroll=Instance.new("ScrollingFrame")
scroll.Name="ActiveBoostList"
scroll.Position=UDim2.fromOffset(16,58)
scroll.Size=UDim2.new(1,-32,1,-220)
scroll.BackgroundTransparency=1
scroll.BorderSizePixel=0
scroll.ScrollBarThickness=5
scroll.ScrollingDirection=Enum.ScrollingDirection.Y
scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
scroll.CanvasSize=UDim2.new()
scroll.Parent=card
local list=Instance.new("UIListLayout",scroll)
list.Padding=UDim.new(0,9)
list.SortOrder=Enum.SortOrder.LayoutOrder

local footer=Instance.new("Frame")
footer.Name="TotalBoosts"
footer.AnchorPoint=Vector2.new(0,1)
footer.Position=UDim2.new(0,14,1,-12)
footer.Size=UDim2.new(1,-28,0,145)
footer.BackgroundColor3=Color3.fromRGB(34,57,54)
footer.BorderSizePixel=0
footer.Parent=card
Instance.new("UICorner",footer).CornerRadius=UDim.new(0,12)
local footerStroke=Instance.new("UIStroke",footer)
footerStroke.Color=Color3.fromRGB(91,135,103)
footerStroke.Thickness=1
local totalTitle=UI.Text(footer,"TOTAL BOOSTS",UDim2.new(1,-24,0,23),UDim2.fromOffset(12,8),16)
totalTitle.Name="TotalTitle"
totalTitle.Font=Enum.Font.Gotham
totalTitle.TextXAlignment=Enum.TextXAlignment.Left
totalTitle.TextColor3=gold
local totalText=UI.Text(footer,"",UDim2.new(1,-24,0,70),UDim2.fromOffset(12,32),13)
totalText.Name="TotalSummary"
totalText.TextXAlignment=Enum.TextXAlignment.Left
totalText.TextYAlignment=Enum.TextYAlignment.Top
totalText.TextColor3=pale
totalText.TextWrapped=true
local permanentText=UI.Text(footer,"",UDim2.new(1,-24,0,20),UDim2.fromOffset(12,footer.Size.Y.Offset-27),11)
permanentText.Name="PermanentNote"
permanentText.TextXAlignment=Enum.TextXAlignment.Left
permanentText.TextColor3=Color3.fromRGB(169,190,178)

local opened=false
local narrow=false
local short=false
local cards={}
local descriptors={}

local function number(value)
	return string.format("%.2f",value):gsub("0+$",""):gsub("%.$","")
end

local function gateInfo(gateId)
	if gateId=="" or gateId==nil then return nil end
	if gateId=="SnowGate" then
		local tier=Config.FarmSnowGate.TierFor(player:GetAttribute("FarmCandyCanesEarned") or 0)
		if tier<1 then return nil end
		local row=Config.FarmSnowGate.Tiers[tier]
		return {Key="gate:"..gateId,Kind="Gate",Name="Snow Gate",Subtitle="Tier "..tier.." · Candy crops · Grow & ripen ×"..number(row.SpeedMultiplier).." · Sale ×"..number(row.SellMultiplier),Icon="CandyCane",Tier=tier,Order=1,Snow=true,SpeedMultiplier=row.SpeedMultiplier,SellMultiplier=row.SellMultiplier}
	end
	local crop=Catalog.Crops[gateId]
	if not crop then return nil end
	local harvests=player:GetAttribute("FarmHarvestCount_"..crop.Id) or 0
	local rank=Config.FarmEntranceGate.RankFor(crop.Id)
	local tier=Config.FarmEntranceGate.TierFor(harvests,rank)
	if tier<1 then return nil end
	local boost=Config.FarmEntranceGate.BoostFor(tier,rank)
	local groupName=crop.Category=="Grains" and "All grains" or crop.Category=="Bushes" and "All berry bushes" or "All trees"
	local effects={}
	if boost.SpecificPercent>0 then table.insert(effects,crop.Produce.." +"..number(boost.SpecificPercent).."%") end
	if boost.GroupPercent>0 then table.insert(effects,groupName.." +"..number(boost.GroupPercent).."%") end
	if boost.AllCropsPercent>0 then table.insert(effects,"All crops +"..number(boost.AllCropsPercent).."%") end
	local effectText=#effects>0 and table.concat(effects," · ") or "Next boost at 2★"
	return {Key="gate:"..gateId,Kind="Gate",Name=crop.Produce.." Gate",Subtitle="Tier "..tier.." · "..effectText,Icon="FarmProduce",Variant=crop.Id,Tier=tier,Order=1,CropId=crop.Id,TargetCategory=crop.Category,SpecificPercent=boost.SpecificPercent,GroupPercent=boost.GroupPercent,AllCropsPercent=boost.AllCropsPercent}
end

local function makeDescriptors()
	local result={}
	local first=gateInfo(player:GetAttribute("FarmEntranceGate"))
	local second=gateInfo(player:GetAttribute("FarmSecondEntranceGate"))
	if first then first.Name=first.Name.." · Gate 1";first.Key=first.Key..":first";first.Order=1;table.insert(result,first) end
	if second then second.Name=second.Name.." · Gate 2";second.Key=second.Key..":second";second.Order=2;table.insert(result,second) end
	local breadUntil=player:GetAttribute("BreadUntil") or 0
	local cakeUntil=player:GetAttribute("CakeUntil") or 0
	local foodName,foodUntil,foodDuration
	if cakeUntil>os.time() then
		foodName="Cake";foodUntil=cakeUntil;foodDuration=Config.FarmCake.Duration
	elseif breadUntil>os.time() then
		foodName="Bread";foodUntil=breadUntil;foodDuration=Config.Bread.Duration
	end
	if foodName then
		local definition=foodName=="Cake" and Config.FarmCake or Config.Bread
		table.insert(result,{Key="food:"..foodName,Kind="Timed",Name=foodName,Subtitle="Energy recovery ×"..number(definition.RecoveryMultiplier),Icon=foodName,Until=foodUntil,Duration=foodDuration,Order=3,RecoveryMultiplier=definition.RecoveryMultiplier})
	end
	local sweetUntil=player:GetAttribute("SuperBoostUntil") or 0
	if sweetUntil>workspace:GetServerTimeNow() then
		table.insert(result,{Key="sweet",Kind="Timed",Name="Sweet Boost",Subtitle="Walk & run speed ×"..number(Config.SuperBoost.SpeedMultiplier),Icon="SuperBoost",Until=sweetUntil,Duration=Config.SuperBoost.Duration,Clock="Server",Order=4,SpeedMultiplier=Config.SuperBoost.SpeedMultiplier})
	end
	local snowfallUntil=player:GetAttribute("SantaSnowfallUntil") or 0
	if snowfallUntil>workspace:GetServerTimeNow() then
		table.insert(result,{Key="santaSnowfall",Kind="Timed",Name="Santa snowfall",
			Subtitle="Crop growth ×"..number(Config.SantaSnowfall.GrowthMultiplier).." on all crops",
			Icon="Snowball",Until=snowfallUntil,Duration=Config.SantaSnowfall.Duration,Clock="Server",Order=5,
			CropGrowthMultiplier=Config.SantaSnowfall.GrowthMultiplier})
	end
	local lights=Config.ChristmasLights[player:GetAttribute("ChristmasLights")]
	local lightsUntil=player:GetAttribute("ChristmasLightsUntil") or 0
	if lights and lightsUntil>workspace:GetServerTimeNow() then
		local percent=math.round((lights.SpeedMultiplier-1)*100)
		table.insert(result,{Key="christmasLights",Kind="Timed",Name=lights.Name,
			Subtitle="Farmers walk "..percent.."% faster",Icon="CandyCane",Until=lightsUntil,
			Duration=lights.Duration,Clock="Server",Order=6,FarmerSpeedPercent=percent})
	end
	table.sort(result,function(a,b)return a.Order<b.Order end)
	return result
end

local function permanentCount()
	local count=0
	for _,crop in Catalog.Crops do
		for _,prefix in Catalog.BonusAttributes do count+=math.max(0,player:GetAttribute(prefix..crop.Id) or 0) end
		count+=math.max(0,player:GetAttribute("GrowTimeBonus_"..crop.Id) or 0)
		count+=math.max(0,player:GetAttribute("HarvestTimeBonus_"..crop.Id) or 0)
	end
	for _,attribute in {"GlobalGrowSpeedRank","GlobalHarvestSpeedRank",Catalog.GlobalSaleAttribute} do
		count+=math.max(0,player:GetAttribute(attribute) or 0)
	end
	return count
end

local function sameField(rows,left,right)
	for _,row in rows do
		if math.abs(row[left]-row[right])>.000001 then return false end
	end
	return true
end

local function targetName(targets,total,base)
	if base or #targets==total then return "crops" end
	local candyCount=0
	for _,crop in Catalog.Crops do if crop.Candy and not crop.Gem then candyCount+=1 end end
	local remaining=table.clone(targets)
	local parts={}
	if candyCount>0 then
		local candySet={}
		for _,crop in Catalog.Crops do if crop.Candy and not crop.Gem then candySet[crop.Id]=true end end
		local count=0
		for _,crop in remaining do if candySet[crop.Id] then count+=1 end end
		if count==candyCount then
			table.insert(parts,"candy crops")
			local nextRemaining={}
			for _,crop in remaining do if not candySet[crop.Id] then table.insert(nextRemaining,crop) end end
			remaining=nextRemaining
		end
	end
	for category in Catalog.Order do
		local selected={}
		for _,crop in remaining do if crop.Category==category then table.insert(selected,crop) end end
		local categoryTotal=0
		for _,crop in Catalog.Crops do if crop.Category==category then categoryTotal+=1 end end
		if #selected==categoryTotal and #selected>0 then
			table.insert(parts,category=="Grains" and "grain crops" or category=="Bushes" and "berry bushes" or category=="Saplings" and "trees" or "crops")
			local selectedIds={}
			for _,crop in selected do selectedIds[crop.Id]=true end
			local nextRemaining={}
			for _,crop in remaining do if not selectedIds[crop.Id] then table.insert(nextRemaining,crop) end end
			remaining=nextRemaining
		end
	end
	if #remaining==1 then table.insert(parts,string.lower(remaining[1].Produce))
	else
		local names={}
		for _,crop in remaining do table.insert(names,string.lower(crop.Produce)) end
		table.sort(names)
		if #names>0 then table.insert(parts,table.concat(names,", ")) end
	end
	if #parts==1 then return parts[1] end
	if #parts>1 then return table.concat(parts,", ") end
	local names={}
	for _,crop in targets do table.insert(names,string.lower(crop.Produce)) end
	table.sort(names)
	return table.concat(names,", ")
end

local function summarizeField(rows,field,total)
	local groups={}
	for _,row in rows do
		local multiplier=row[field]
		local key=number(multiplier)
		groups[key]=groups[key] or {Multiplier=multiplier,Crops={}}
		table.insert(groups[key].Crops,row.Crop)
	end
	local baseline
	for key,group in groups do
		if not baseline or #group.Crops>#groups[baseline].Crops then baseline=key end
	end
	local rowsOut={}
	local baseGroup=baseline and groups[baseline]
	local broadBase=baseGroup and baseGroup.Multiplier>1 and #baseGroup.Crops>total/2
	if broadBase then table.insert(rowsOut,"×"..baseline.." on crops") end
	local remaining={}
	for key,group in groups do
		if group.Multiplier>1 and (not broadBase or key~=baseline) then
			table.insert(remaining,{Key=key,Group=group})
		end
	end
	table.sort(remaining,function(a,b)
		if a.Group.Multiplier~=b.Group.Multiplier then return a.Group.Multiplier>b.Group.Multiplier end
		return a.Key<b.Key
	end)
	for _,entry in remaining do
		table.insert(rowsOut,"×"..entry.Key.." on "..targetName(entry.Group.Crops,total,false))
	end
	return table.concat(rowsOut," · ")
end

local function totalSummary(items)
	local cropGateMultipliers={}
	local snowSpeed,snowSale=1,1
	local recovery,speed,allCropSpeed,farmerSpeed=1,1,1,0
	for _,item in items do
		if item.Kind=="Gate" then
			if item.Snow then snowSpeed=item.SpeedMultiplier;snowSale=item.SellMultiplier
		elseif item.CropId then cropGateMultipliers[item.CropId]=item end
		elseif item.CropGrowthMultiplier then allCropSpeed*=item.CropGrowthMultiplier
		elseif item.FarmerSpeedPercent then farmerSpeed=item.FarmerSpeedPercent
		elseif item.RecoveryMultiplier then recovery=item.RecoveryMultiplier
		elseif item.SpeedMultiplier then speed=item.SpeedMultiplier end
	end
	local cropRows,total={},0
	for _,crop in Catalog.Crops do
		total+=1
		local growGate,harvestGate,saleGate=1,1,1
		for _,item in cropGateMultipliers do
			local gateCrop=Catalog.Crops[item.CropId]
			local percent=gateCrop and math.max(
				crop.Id==gateCrop.Id and item.SpecificPercent or 0,
				crop.Category==gateCrop.Category and item.GroupPercent or 0,
				item.AllCropsPercent
			) or 0
			local multiplier=1+percent/100
			growGate*=multiplier
			harvestGate*=multiplier
			saleGate*=multiplier
		end
		local snowApplies=crop.Candy and not crop.Gem
		local cropSpeed=allCropSpeed*(snowApplies and snowSpeed or 1)
		table.insert(cropRows,{Crop=crop,Grow=cropSpeed*growGate,Harvest=cropSpeed*harvestGate,Sale=saleGate*snowSale})
	end
	local parts={}
	if #cropRows>0 and (not sameField(cropRows,"Grow","Sale") or not sameField(cropRows,"Grow","Harvest")) then
		local growRipen=summarizeField(cropRows,"Grow",total)
		local harvest=summarizeField(cropRows,"Harvest",total)
		local sale=summarizeField(cropRows,"Sale",total)
		if growRipen~="" then table.insert(parts,"Grow speed: "..growRipen) end
		if harvest~="" then table.insert(parts,"Harvest speed: "..harvest) end
		if sale~="" then table.insert(parts,"Sale: "..sale) end
	elseif #cropRows>0 then
		local crops=summarizeField(cropRows,"Grow",total)
		if crops~="" then table.insert(parts,crops) end
	end
	if recovery>1 then table.insert(parts,"×"..number(recovery).." energy recovery") end
	if speed>1 then table.insert(parts,"×"..number(speed).." walk/run speed") end
	if farmerSpeed>0 then table.insert(parts,"Farmers +"..farmerSpeed.."% walk speed") end
	if #parts==0 then return "No non-permanent boosts are active right now." end
	return table.concat(parts,"\n")
end

local function timerNow(item)
	return item.Clock=="Server" and workspace:GetServerTimeNow() or os.time()
end

local function updateTimers()
	local expired=false
	for _,cell in cards do
		local item=cell.Item
		if item and item.Kind=="Timed" then
			local remaining=math.max(0,item.Until-timerNow(item))
			if remaining<=0 then expired=true end
			local fraction=math.clamp(remaining/math.max(1,item.Duration),0,1)
			cell.Fill.Size=UDim2.fromScale(fraction,1)
			cell.Timer.Text=string.format("%d:%02d remaining",math.floor(remaining/60),math.floor(remaining%60))
		end
	end
	return expired
end

local function clearCards()
	for _,cell in cards do cell.Row:Destroy() end
	table.clear(cards)
end

local function createCard(item,index)
	local height=item.Kind=="Timed" and (short and 102 or 119) or item.Kind=="Gate" and (short and 98 or 112) or (short and 80 or 94)
	local row=Instance.new("Frame")
	row.Name="Boost_"..item.Key
	row.Size=UDim2.new(1,-8,0,height)
	row.BackgroundColor3=item.Kind=="Timed" and Color3.fromRGB(44,65,56) or rowColor
	row.BorderSizePixel=0
	row.LayoutOrder=index
	row.Parent=scroll
	Instance.new("UICorner",row).CornerRadius=UDim.new(0,11)
	local outline=Instance.new("UIStroke",row)
	outline.Color=item.Kind=="Timed" and Color3.fromRGB(103,151,111) or Color3.fromRGB(73,105,98)
	outline.Thickness=1
	local icon=UI.Preview(row,item.Icon,nil,item.Variant)
	icon.Name="Icon"
	icon.Size=UDim2.fromOffset(short and 52 or 64,short and 52 or 64)
	icon.Position=UDim2.fromOffset(9,short and 7 or 11)
	if item.Kind=="Gate" then
		local gateMark=UI.Text(row,"GATE",UDim2.fromOffset(short and 34 or 38,15),UDim2.fromOffset(7,short and 7 or 11),9)
		gateMark.Name="GateMark"
		gateMark.BackgroundColor3=gold
		gateMark.BackgroundTransparency=.08
		gateMark.TextColor3=Color3.fromRGB(54,48,34)
		gateMark.Font=Enum.Font.Gotham
		gateMark.ZIndex=4
		Instance.new("UICorner",gateMark).CornerRadius=UDim.new(0,5)
	end
	local name=UI.Text(row,item.Name,UDim2.new(1,-(short and 82 or 96),0,26),UDim2.fromOffset(short and 70 or 86,short and 7 or 12),short and 15 or 18)
	name.Name="Name"
	name.Font=Enum.Font.Gotham
	name.TextXAlignment=Enum.TextXAlignment.Left
	name.TextColor3=item.Kind=="Timed" and mint or gold
	local subtitle=UI.Text(row,item.Subtitle,UDim2.new(1,-(short and 82 or 96),0,item.Kind=="Gate" and height-36 or 38),UDim2.fromOffset(short and 70 or 86,short and 31 or 40),item.Kind=="Gate" and 12 or short and 12 or 14)
	subtitle.Name="Effects"
	subtitle.TextXAlignment=Enum.TextXAlignment.Left
	subtitle.TextYAlignment=Enum.TextYAlignment.Top
	subtitle.TextWrapped=true
	subtitle.TextColor3=pale
	local timer,fill
	if item.Kind=="Timed" then
		local bar=Instance.new("Frame")
		bar.Name="TimerBar"
		bar.Size=UDim2.new(1,-20,0,short and 7 or 9)
		bar.Position=UDim2.new(0,10,1,-(short and 15 or 18))
		bar.BackgroundColor3=Color3.fromRGB(22,37,34)
		bar.BorderSizePixel=0
		bar.ClipsDescendants=true
		bar.Parent=row
		Instance.new("UICorner",bar).CornerRadius=UDim.new(1,0)
		fill=Instance.new("Frame")
		fill.Name="Remaining"
		fill.Size=UDim2.fromScale(1,1)
		fill.BackgroundColor3=item.Name=="Sweet Boost" and blue or mint
		fill.BorderSizePixel=0
		fill.Parent=bar
		Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
		timer=UI.Text(row,"",UDim2.new(1,-20,0,16),UDim2.new(0,10,1,-(short and 32 or 39)),11)
		timer.Name="TimeRemaining"
		timer.TextXAlignment=Enum.TextXAlignment.Right
		timer.TextColor3=Color3.fromRGB(205,224,209)
	end
	table.insert(cards,{Row=row,Item=item,Fill=fill,Timer=timer,Icon=icon,Name=name,Subtitle=subtitle})
end

local function rebuild()
	descriptors=makeDescriptors()
	entry.Text=tostring(#descriptors).." BOOST"..(#descriptors==1 and "" or "S")
	countText.Text=#descriptors==1 and "1 active" or (#descriptors.." active")
	totalText.Text=totalSummary(descriptors)
	permanentText.Text="Not including "..permanentCount().." permanent Rebirth Shop boosts"
	clearCards()
	if #descriptors==0 then
		local empty=Instance.new("Frame")
		empty.Name="EmptyState"
		empty.Size=UDim2.new(1,-8,0,80)
		empty.BackgroundColor3=rowColor
		empty.BorderSizePixel=0
		empty.Parent=scroll
		Instance.new("UICorner",empty).CornerRadius=UDim.new(0,11)
		local msg=UI.Text(empty,"Your gates, food, sweets and seasonal boosts will show here while active.",UDim2.new(1,-28,1,-18),UDim2.fromOffset(14,9),16)
		msg.Name="EmptyMessage"
		msg.TextColor3=Color3.fromRGB(198,216,207)
		msg.TextXAlignment=Enum.TextXAlignment.Left
		table.insert(cards,{Row=empty})
	end
	for index,item in descriptors do createCard(item,index) end
	updateTimers()
	countText.Visible=#descriptors>0
	entry.Visible=player:GetAttribute("ProfileReady")==true
	if not opened then return end
end

local function isBlocked()
	for _,attribute in {"LocalShopActive","LocalMerchantActive","LocalGiftActive","LocalLevelActive","LocalSettingsActive","LocalTutorialActive","LocalDailyActive","LocalQuestActive","LocalBoostsActive"} do
		if attribute~="LocalBoostsActive" and player:GetAttribute(attribute) then return true end
	end
	return false
end

local function setOpen(value)
	if value==opened then return end
	if value and isBlocked() then return end
	opened=value
	shade.Visible=value
	player:SetAttribute("LocalBoostsActive",value)
	if value then rebuild() end
end

entry.Activated:Connect(function()setOpen(not opened)end)
close.Activated:Connect(function()setOpen(false)end)
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function()setOpen(false)end)
UI.DismissOutside(card,function()setOpen(false)end)

local function refreshVisibility()
	entry.Visible=player:GetAttribute("ProfileReady")==true and not isBlocked()
	if opened and isBlocked() then setOpen(false) end
end

for _,attribute in {"FarmEntranceGate","FarmSecondEntranceGate","FarmCandyCanesEarned","BreadUntil","CakeUntil","SuperBoostUntil","SantaSnowfallUntil","ChristmasLights","ChristmasLightsUntil","ProfileReady","LocalShopActive","LocalMerchantActive","LocalGiftActive","LocalLevelActive","LocalSettingsActive","LocalTutorialActive","LocalDailyActive","LocalQuestActive"} do
	player:GetAttributeChangedSignal(attribute):Connect(function()
		rebuild()
		refreshVisibility()
	end)
end
for _,crop in Catalog.Crops do
	player:GetAttributeChangedSignal("FarmHarvestCount_"..crop.Id):Connect(rebuild)
end
for _,prefix in Catalog.BonusAttributes do
	for _,crop in Catalog.Crops do player:GetAttributeChangedSignal(prefix..crop.Id):Connect(function()
		permanentText.Text="Not including "..permanentCount().." permanent Rebirth Shop boosts"
	end) end
end
for _,crop in Catalog.Crops do
	for _,prefix in {"GrowTimeBonus_","HarvestTimeBonus_"} do
		player:GetAttributeChangedSignal(prefix..crop.Id):Connect(function()
			permanentText.Text="Not including "..permanentCount().." permanent Rebirth Shop boosts"
		end)
	end
end
for _,attribute in {"GlobalGrowSpeedRank","GlobalHarvestSpeedRank",Catalog.GlobalSaleAttribute} do
	player:GetAttributeChangedSignal(attribute):Connect(function()
		permanentText.Text="Not including "..permanentCount().." permanent Rebirth Shop boosts"
	end)
end

UI.Responsive(gui,function(_,viewport)
	if viewport.X<100 or viewport.Y<100 then return end
	local hud=UI.HUDLayout(viewport)
	narrow=viewport.X<740 or viewport.Y<600
	short=viewport.Y<440
	local wallet=hud.CashSize
	local gemSize=UDim2.new(wallet.X.Scale/2,(wallet.X.Offset-4)/2,0,25)
	entry.Position=hud.WarehousePosition-UDim2.new(gemSize.X.Scale,gemSize.X.Offset+4,0,0)
	entry.Size=gemSize
	entry.TextSize=narrow and 10 or 12
	local width,height
	if narrow then
		local maxWidth=short and 520 or viewport.X<600 and 380 or 720
		width=math.max(280,math.min(maxWidth,viewport.X-24))
		height=math.max(280,viewport.Y-24)
	else
		width=math.min(720,viewport.X-24);height=math.min(650,viewport.Y-30)
	end
	card.Size=UDim2.fromOffset(width,height)
	local headerContentRight=width-70
	local titleWidth=math.clamp(headerContentRight-38-8-78,110,190)
	title.Size=UDim2.fromOffset(titleWidth,32)
	local countX=38+titleWidth+8
	countText.Position=UDim2.fromOffset(countX,9)
	countText.Size=UDim2.fromOffset(math.max(0,math.min(96,headerContentRight-countX)),26)
	footer.Size=UDim2.new(1,-28,0,short and 105 or narrow and 142 or 145)
	permanentText.Position=UDim2.new(0,12,1,-26)
	permanentText.Size=UDim2.new(1,-24,0,18)
	if short then
		totalTitle.Position=UDim2.fromOffset(12,5)
		totalText.Position=UDim2.fromOffset(12,27)
		totalText.Size=UDim2.new(1,-24,0,54)
		totalText.TextSize=10
		permanentText.Position=UDim2.new(0,12,1,-20)
	else
		totalTitle.Position=UDim2.fromOffset(12,8)
		totalText.Position=UDim2.fromOffset(12,32)
		totalText.Size=UDim2.new(1,-24,0,70)
		totalText.TextSize=13
	end
	scroll.Position=UDim2.fromOffset(16,56)
	scroll.Size=UDim2.new(1,-32,1,-(short and 182 or 220))
	for _,cell in cards do
		if not cell.Item then continue end
		local cardHeight=cell.Item.Kind=="Timed" and (short and 102 or 119) or cell.Item.Kind=="Gate" and (short and 98 or 112) or (short and 80 or 94)
		cell.Row.Size=UDim2.new(1,-8,0,cardHeight)
		cell.Icon.Size=UDim2.fromOffset(short and 52 or narrow and 58 or 64,short and 52 or narrow and 58 or 64)
		cell.Name.TextSize=narrow and 15 or 18
		cell.Subtitle.Size=UDim2.new(1,-(short and 82 or 96),0,cell.Item.Kind=="Gate" and cardHeight-36 or 38)
		cell.Subtitle.TextSize=cell.Item.Kind=="Gate" and (narrow and 10 or 13) or narrow and 12 or 14
	end
end)

for _,attribute in {"LocalShopActive","LocalMerchantActive","LocalGiftActive","LocalLevelActive","LocalSettingsActive","LocalTutorialActive","LocalDailyActive","LocalQuestActive"} do
	player:GetAttributeChangedSignal(attribute):Connect(refreshVisibility)
end
player:GetAttributeChangedSignal("ProfileReady"):Connect(refreshVisibility)
rebuild()
refreshVisibility()
task.spawn(function()
	while gui.Parent do
		task.wait(.2)
		if (shade.Visible or entry.Visible) and updateTimers() then rebuild() end
	end
end)
