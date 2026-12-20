local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(Shared.UI)
local Catalog=require(Shared.FarmCatalog)
local FarmRebirth=require(Shared.FarmRebirthRules)
local Config=require(Shared.Config)
local FarmShop=require(Shared.FarmShopView)
local Farmers=require(Shared.FarmerCatalog)
local FarmerModel=require(Shared.FarmerModel)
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
hud.DisplayOrder=18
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
local profileReady=player:GetAttribute("ProfileReady")==true
local lastRebirth=profileReady and (player:GetAttribute("Rebirths") or 0) or 0
local function rebirthUnlocks(level)
	local items={}
	local function add(required,name,icon,detail,color,spec)
		if required==level then table.insert(items,{Name=name,Icon=icon,Detail=detail,Color=color,Spec=spec}) end
	end
	for _,category in Catalog.Categories do
		for _,crop in Catalog.Order[category] do
			local required=FarmRebirth.CropRequiredRebirths(crop,Config.FarmCropRebirthGates)
			if required>0 then add(required,crop.Name,"FarmProduce","Plant and sell "..crop.Produce..".\n\nRebirth gate: "..required..".",Color3.fromHex(crop.Color),crop.Id) end
		end
	end
	for _,offer in Farmers.Order do
		if (offer.RequiredRebirths or 0)>0 then add(offer.RequiredRebirths,offer.Name,"FarmFarmer","Hire this farmer at the Farmers stall.\n\nSpeed: "..offer.Speed..".",Color3.fromHex(offer.Color),offer.Id) end
	end
	for _,id in Config.UpgradeOrder do
		local upgrade=Config.Upgrades[id]
		for rank,required in upgrade.RebirthUnlocks or {} do
			if required>0 then
				add(required,upgrade.Name.." "..rank,id,upgrade.Description.."\n\nRank "..rank.." is available at Upgrades.",gold)
			end
		end
	end
	add(1,"Farmers stall","FarmFarmer","The Farmers stall is now open.",gold)
	add(3,"Cake","Cake","Buy cake for 10,000 coins. Three uses give 2× energy recovery for five minutes.",gold)
	add(5,"Rebirth Shops","FarmSeedSack","Open the Shops page in the Rebirth Shop.",gold)
	add(10,"Rebirth Upgrades","FarmFarmer","Open the Upgrades page in the Rebirth Shop.",gold)
	table.sort(items,function(a,b)return a.Name<b.Name end)
	return items
end
local function nextRebirthUnlock(level)
	local nextLevel
	for candidate=level+1,level+300 do
		if #rebirthUnlocks(candidate)>0 then nextLevel=candidate;break end
	end
	return nextLevel,nextLevel and rebirthUnlocks(nextLevel) or {}
end
local function showRebirthPopup(level)
	local unlocked=rebirthUnlocks(level)
	local nextLevel,nextItems=nextRebirthUnlock(level)
	local shade=Instance.new("TextButton",gui)
	shade.Name="RebirthCelebration"
	shade.Text="";shade.Modal=true;shade.AutoButtonColor=false
	shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.fromRGB(9,16,23);shade.BackgroundTransparency=.16
	shade.ZIndex=150;shade.Active=true
	local rays=Instance.new("Frame",shade);rays.Name="CelebrationLights";rays.Size=UDim2.fromScale(1,1);rays.BackgroundTransparency=1;rays.ZIndex=150
	for i=1,8 do
		local ray=Instance.new("Frame",rays);ray.AnchorPoint=Vector2.new(.5,.5);ray.Position=UDim2.fromScale((i-.5)/8,.5)
		ray.Size=UDim2.new(.11,0,1.4,0);ray.Rotation=(i-4.5)*9;ray.BorderSizePixel=0
		ray.BackgroundColor3=({Color3.fromRGB(255,222,130),Color3.fromRGB(130,233,255),Color3.fromRGB(255,151,209)})[(i-1)%3+1]
		ray.BackgroundTransparency=.93;ray.ZIndex=150
		TweenService:Create(ray,TweenInfo.new(1.2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{BackgroundTransparency=.83}):Play()
	end
	local panel=Instance.new("Frame",shade);panel.Name="CelebrationCard";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5)
	panel.Size=UDim2.fromOffset(650,unlocked and 390 or 330);panel.BackgroundColor3=Color3.fromRGB(27,43,53);panel.ZIndex=160
	Instance.new("UICorner",panel).CornerRadius=UDim.new(0,22)
	local stroke=Instance.new("UIStroke",panel);stroke.Color=gold;stroke.Thickness=3;stroke.Transparency=.08
	TweenService:Create(stroke,TweenInfo.new(.7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Thickness=5,Transparency=.35}):Play()
	local scale=Instance.new("UIScale",panel)
	local heading=UI.Text(panel,"YOU REACHED REBIRTH "..level.."!",UDim2.new(1,-32,0,52),UDim2.fromOffset(16,22),30)
	heading.Font=Enum.Font.GothamBlack;heading.TextColor3=gold;heading.ZIndex=161
	local listTop=unlocked and 106 or 108
	if unlocked then
		local label=UI.Text(panel,"YOU'VE UNLOCKED",UDim2.new(1,-36,0,24),UDim2.fromOffset(20,80),16)
		label.Font=Enum.Font.GothamBold;label.TextXAlignment=Enum.TextXAlignment.Left;label.TextColor3=Color3.fromRGB(202,236,205);label.ZIndex=161
	end
	local function cardStrip(y,items,caption)
		local scroll=Instance.new("ScrollingFrame",panel);scroll.Name=caption;scroll.Position=UDim2.fromOffset(18,y);scroll.Size=UDim2.new(1,-36,0,126)
		scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=4;scroll.ScrollingDirection=Enum.ScrollingDirection.X
		scroll.AutomaticCanvasSize=Enum.AutomaticSize.None;scroll.CanvasSize=UDim2.fromOffset(#items*126,0);scroll.ZIndex=161
		scroll.Size=UDim2.new(1,-36,0,102)
		local layout=Instance.new("UIListLayout",scroll);layout.FillDirection=Enum.FillDirection.Horizontal;layout.Padding=UDim.new(0,8);layout.SortOrder=Enum.SortOrder.LayoutOrder
		for index,item in items do
			local tile=Instance.new("Frame",scroll);tile.Name="Unlock_"..index;tile.Size=UDim2.fromOffset(118,92);tile.BackgroundColor3=Color3.fromRGB(45,65,70);tile.LayoutOrder=index;tile.ZIndex=162
			Instance.new("UICorner",tile).CornerRadius=UDim.new(0,12)
			local picture=UI.Preview(tile,item.Icon,item.Color,item.Spec);picture.Size=UDim2.fromOffset(62,56);picture.Position=UDim2.new(.5,-31,0,0);picture.ZIndex=163
			local itemName=UI.Text(tile,item.Name,UDim2.new(1,-28,0,29),UDim2.fromOffset(4,59),11);itemName.Font=Enum.Font.GothamBold;itemName.ZIndex=163
			local info=UI.Button(tile,"ⓘ",UDim2.fromOffset(26,25),UDim2.new(1,-27,0,3),function()
				local tip=Instance.new("TextLabel",panel);tip.Name="UnlockInfo";tip.AnchorPoint=Vector2.new(.5,.5);tip.Position=UDim2.fromScale(.5,.52);tip.Size=UDim2.new(1,-60,0,110)
				tip.BackgroundColor3=Color3.fromRGB(17,29,35);tip.TextColor3=Color3.new(1,1,1);tip.TextWrapped=true;tip.Font=Enum.Font.Gotham;tip.TextSize=16;tip.Text=item.Detail;tip.ZIndex=170
				Instance.new("UICorner",tip).CornerRadius=UDim.new(0,14);task.delay(3,function()if tip.Parent then tip:Destroy()end end)
			end);info.ZIndex=164
		end
	end
	if #unlocked>0 then cardStrip(listTop,unlocked,"UnlockedItems") end
	local nextY=unlocked and 218 or 108
	if nextLevel then
		local nextTitle=UI.Text(panel,"REACH REBIRTH "..nextLevel.." TO UNLOCK",UDim2.new(1,-36,0,23),UDim2.fromOffset(20,nextY),15)
		nextTitle.Font=Enum.Font.GothamBold;nextTitle.TextXAlignment=Enum.TextXAlignment.Left;nextTitle.TextColor3=Color3.fromRGB(153,218,238);nextTitle.ZIndex=161
		cardStrip(nextY+25,nextItems,"NextUnlocks")
	end
	UI.Button(panel,"Continue",UDim2.fromOffset(170,36),UDim2.new(.5,-85,1,-42),function()shade:Destroy()end).ZIndex=162
	for i=1,54 do
		local confetti=Instance.new("Frame",shade);confetti.Name="Confetti";confetti.BorderSizePixel=0;confetti.AnchorPoint=Vector2.new(.5,.5)
		confetti.Position=UDim2.new(math.random(),0,math.random()*.2-.1,0);confetti.Size=UDim2.fromOffset(math.random(5,10),math.random(9,16))
		confetti.Rotation=math.random(-80,80);confetti.BackgroundColor3=({gold,Color3.fromRGB(100,225,255),Color3.fromRGB(255,113,174),Color3.fromRGB(133,230,153)})[math.random(1,4)];confetti.ZIndex=155
		local duration=math.random(18,30)/10
		TweenService:Create(confetti,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(confetti.Position.X.Scale,0,1.1,0),Rotation=confetti.Rotation+math.random(180,560),BackgroundTransparency=.2}):Play()
		task.delay(duration,function()if confetti.Parent then confetti:Destroy()end end)
	end
	local function resizePopup()
		local viewport=gui.AbsoluteSize
		panel.Size=UDim2.fromOffset(650,unlocked and 390 or 330)
		scale.Scale=math.min(1,(viewport.X-24)/650,(viewport.Y-24)/(unlocked and 390 or 330))
	end
	resizePopup()
	local resizeConnection=gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizePopup)
	shade.Destroying:Once(function()resizeConnection:Disconnect()end)
end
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
	open(page and page:match("^Farmer:") and "Farmers" or (page=="Rebirth Shop" or page=="Confirm Rebirth") and "Rebirth" or "Rebirth Shop")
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
		if (player:GetAttribute("Rebirths") or 0)<1 then return false end
		if farmerAvailable(rank) and balance>=Farmers.SlotCost(rank) then return true end
		for _,offer in Farmers.Order do
			for _,kind in {"Salary","Discount","Bag"} do
				local cost=Farmers.UpgradeCost(offer,kind,player:GetAttribute("Farmer"..kind.."_"..offer.Id) or 0)
				if cost and balance>=cost then return true end
			end
		end
		return false
	end
	for _,crop in Catalog.Order[category] do
		for kind,prefix in Catalog.BonusAttributes do
			local rank=player:GetAttribute(prefix..crop.Id) or 0
			if rank<(FarmRebirth.BonusCap(kind,Config.RebirthRules) or Catalog.BonusCap(crop,kind)) and balance>=FarmRebirth.BonusCost(rank,kind,crop,Config.RebirthRules) then return true end
		end
		for _,kind in {"GrowTime","HarvestTime"} do
			local rank=player:GetAttribute(kind.."Bonus_"..crop.Id) or 0
			if rank<10 and balance>=FarmRebirth.BonusCost(rank,"Time",crop,Config.RebirthRules) then return true end
		end
	end
	return false
end
local function upgradeCard(grid,name,icon,heading,detail,affordable,activate,order,farmer)
	local button=UI.Button(grid,"",UDim2.new(),nil,activate)
	button.Name=name
	button.LayoutOrder=order
	if farmer then
		local preview=FarmerModel.Portrait(button,farmer)
		preview.Size=UDim2.fromOffset(66,60)
		preview.Position=UDim2.new(.5,-33,0,3)
	elseif icon=="HarvestBag" then
		local preview=FarmerModel.BagPreview(button)
		preview.Size=UDim2.fromOffset(66,60)
		preview.Position=UDim2.new(.5,-33,0,3)
	elseif icon=="FarmFarmer" or icon=="FarmSeedSack" then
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
		normal.Text=award>0 and "Rebirth\n+"..NumberFormat.Compact(award,3).." tokens" or "Rebirth\nEarn "..NumberFormat.Compact(Config.RebirthRules.Minimum,3).." first"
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
		row("Lose all fields and coins. Gain "..NumberFormat.Compact(rebirthAward,3).." Rebirth Tokens.",nil,58)
		if gemCost>0 then row("This costs "..UI.GemText(tostring(gemCost)).." Gems.",nil,34) end
		local canConfirm=award>0 and (not pendingDouble or (player:GetAttribute("Gems") or 0)>=gemCost)
		local actions=Instance.new("Frame",list)
		actions.Name="RebirthConfirmationActions"
		actions.Size=UDim2.new(1,-12,0,48)
		actions.BackgroundTransparency=1
		actions.LayoutOrder=#list:GetChildren()
		local confirm=UI.Button(actions,"Confirm",UDim2.new(.5,-5,1,0),UDim2.new(),function()
			Shared.ShopRequest:FireServer("FarmRebirth",pendingDouble)
			close()
		end)
		UI.Button(actions,"Close",UDim2.new(.5,-5,1,0),UDim2.new(.5,5,0,0),function()
			open("Rebirth")
		end)
		FarmShop.HighlightUpgrade(confirm,canConfirm)
		confirm.Interactable=canConfirm
		confirm.AutoButtonColor=canConfirm
	elseif page=="Rebirth Shop" then
		local grid=UI.ShopGrid(list,130)
		FarmShop.PadCardGrid(grid)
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
		FarmShop.PadCardGrid(grid)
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
		FarmShop.PadCardGrid(grid)
		local rebirths=(player:GetAttribute("Rebirths") or 0)>=1
		local rank=player:GetAttribute("FarmerRank") or 0
		local slotCost=rank<Farmers.MaxRank and Farmers.SlotCost(rank) or nil
		local slotDetail=not rebirths and "Rebirth once to unlock" or rank>=Farmers.MaxRank and "Maximum slots" or ((rank+1).." slots • next "..slotCost.." tokens")
		upgradeCard(grid,"FarmerSlots","FarmFarmer","Farmer slots",slotDetail,rebirths and slotCost~=nil and balance>=slotCost,function()
			Shared.ShopRequest:FireServer("FarmFarmerSlot")
		end,1)
		for index,offer in Farmers.Order do
			local button=upgradeCard(grid,"Farmer_"..offer.Id,"FarmFarmer",offer.Name,"Price, salary and bag upgrades",
				rebirths,function() open("Farmer:"..offer.Id) end,index+1,offer)
			button.Interactable=rebirths
		end
	elseif page:match("^Farmer:") then
		local offer=Farmers.ById[page:sub(8)]
		if not offer then return end
		title.Text=offer.Name:upper()
		local grid=UI.ShopGrid(list,146)
		FarmShop.PadCardGrid(grid)
		for index,kind in {"Discount","Salary","Bag"} do
			local rank=player:GetAttribute("Farmer"..kind.."_"..offer.Id) or 0
			local cost=Farmers.UpgradeCost(offer,kind,rank)
			local heading=kind=="Discount" and "Price reduction" or kind=="Salary" and "Salary reduction" or "Harvest bag"
			local detail=kind=="Bag" and FarmShop.FarmerBagCapacity(Farmers.BagSize(rank,offer.Id)) or (rank*5).."% reduction"
			detail=detail..(cost and ("\n"..cost.." tokens") or "\nMaximum")
			upgradeCard(grid,"Farmer"..kind,kind=="Bag" and "HarvestBag" or "◉",heading,detail,cost~=nil and balance>=cost,function()
				Shared.ShopRequest:FireServer("FarmFarmerUpgrade",offer.Id,kind)
			end,index)
		end
	elseif page=="Upgrades" then
		local grid=UI.ShopGrid(list,146)
		FarmShop.PadCardGrid(grid)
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
for _,attribute in {"FarmerRank","FarmerSalaryRank","FarmerDiscountRank","RebirthStartingCoinsRank","GlobalGrowSpeedRank","GlobalHarvestSpeedRank","Rebirths"} do
	player:GetAttributeChangedSignal(attribute):Connect(function()
		if page then render() end
	end)
end
for _,offer in Farmers.Order do
	for _,kind in {"Salary","Discount","Bag"} do
		player:GetAttributeChangedSignal("Farmer"..kind.."_"..offer.Id):Connect(function()
			if page=="Farmers" or page=="Farmer:"..offer.Id then render() end
		end)
	end
end
player:GetAttributeChangedSignal("Rebirths"):Connect(function()
	local current=player:GetAttribute("Rebirths") or 0
	if profileReady and current>lastRebirth then
		lastRebirth=current
		task.defer(showRebirthPopup,current)
	else lastRebirth=current end
end)
player:GetAttributeChangedSignal("ProfileReady"):Connect(function()
	profileReady=player:GetAttribute("ProfileReady")==true
	if profileReady then lastRebirth=player:GetAttribute("Rebirths") or 0 end
end)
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
