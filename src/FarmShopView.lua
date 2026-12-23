local Shared=game.ReplicatedStorage.Mining
local UI=require(Shared.UI)
local Catalog=require(Shared.FarmCatalog)
local FarmRebirth=require(Shared.FarmRebirthRules)
local GateRules=require(Shared.FarmGateRules)
local Config=require(Shared.Config)
local cans=Config.FarmWateringCans
local Farmers=require(Shared.FarmerCatalog)
local FarmerModel=require(Shared.FarmerModel)
local BagModel=require(Shared.BagModel)
local Tutorial=require(Shared.FarmTutorial)
local View={}
local farmerSalaryRefresh
local localPlayer=game:GetService("Players").LocalPlayer
if localPlayer then
	localPlayer:GetAttributeChangedSignal("FarmerSalary"):Connect(function()
		if farmerSalaryRefresh then farmerSalaryRefresh() end
	end)
	localPlayer:GetAttributeChangedSignal("FarmerSalaryDueAt"):Connect(function()
		if farmerSalaryRefresh then farmerSalaryRefresh() end
	end)
end
View.CategoryIcons={Grains="FarmSeedSack",Bushes="FarmBush",Saplings="FarmTree",Farmers="FarmFarmer",Clearing="FarmClearingTool"}
local categoryNames={Grains="Bags of Grain seeds",Bushes="Bushes",Saplings="Saplings",Clearing="Clearing"}

local function categoryArt(parent,icon,variant)
	if icon=="Bag" then
		local preview=BagModel.Preview(parent,6)
		preview.Ambient=Color3.fromHex("F2DCC6")
		preview.LightDirection=Vector3.new(-1,-2,3)
		preview.CurrentCamera.FieldOfView=31
		return preview
	end
	if icon=="FarmBoot" then return View.UpgradeArt(parent,"Run") end
	return UI.Preview(parent,icon,nil,variant)
end

function View.UpgradeArt(parent,kind)
	local view=Instance.new("ViewportFrame")
	view.BackgroundTransparency=1
	view.Ambient=Color3.fromHex("C4BCAD")
	view.LightColor=Color3.fromHex("FFF0CE")
	view.LightDirection=Vector3.new(-1,-2,-1)
	view.Parent=parent
	local camera=Instance.new("Camera",view)
	camera.FieldOfView=24
	camera.CFrame=CFrame.lookAt(Vector3.new(4,3.1,7.6),Vector3.new(0,.85,0))
	view.CurrentCamera=camera
	local function piece(size,position,tint,shape,angle)
		local part=Instance.new("Part")
		part.Size=size
		part.CFrame=CFrame.new(position)*CFrame.Angles(0,0,angle or 0)
		part.Color=Color3.fromHex(tint)
		part.Shape=shape or Enum.PartType.Block
		part.Anchored=true
		part.Parent=view
	end
	local ball=Enum.PartType.Ball
	if kind=="Run" then
		for _,offset in {Vector3.new(-.56,.12,-.53),Vector3.new(.35,0,.26)} do
			piece(Vector3.new(.84,.24,1.92),offset+Vector3.new(0,.16,0),"3E2925")
			piece(Vector3.new(.85,.65,1.88),offset+Vector3.new(0,.48,0),"B57544",ball)
			piece(Vector3.new(.78,1.23,.88),offset+Vector3.new(0,.91,-.45),"9E593A")
			piece(Vector3.new(.91,.23,1),offset+Vector3.new(0,1.48,-.45),"D99B60")
			for index=1,3 do
				piece(Vector3.new(.57,.06,.07),offset+Vector3.new(0,.67+index*.19,.015),"FFE1A1")
			end
		end
	elseif kind=="Endurance" then
		piece(Vector3.new(1.78,1.85,.87),Vector3.new(0,.95,0),"8A542F",ball)
		piece(Vector3.new(1.55,1.62,.88),Vector3.new(0,.95,.12),"469F81",ball)
		piece(Vector3.new(.54,.30,.49),Vector3.new(0,1.86,0),"ECBA66")
		piece(Vector3.new(.26,1.53,.08),Vector3.new(0,.95,.55),"DCA362",nil,-.7)
		piece(Vector3.new(.39,.39,.08),Vector3.new(0,.95,.62),"F7D185",ball)
	else
		for _,x in {-.77,.77} do
			piece(Vector3.new(.23,.87,.76),Vector3.new(x,.46,0),"584032")
			piece(Vector3.new(.18,.98,.20),Vector3.new(x,1.38,-.38),"584032")
		end
		for _,z in {-.30,0,.30} do
			piece(Vector3.new(2.35,.16,.27),Vector3.new(0,.85,z),"C79556")
		end
		for _,y in {1.27,1.61} do
			piece(Vector3.new(2.35,.27,.18),Vector3.new(0,y,-.38),"DCA86B")
		end
		piece(Vector3.new(.63,.40,.58),Vector3.new(.55,1.06,.03),"E7C67E",ball)
	end
	return view
end

local categoryThemes={
	Grains={"766039","3C3B31","D3B469"}, Bushes={"526A50","273C38","91BC81"},
	Saplings={"4B6E5D","273F3F","9BC5A2"}, Upgrades={"73593F","3B3731","E3B474"},
	Permanent={"595376","343448","C4ACDE"}, WateringCans={"436C75","293D48","9BD6DA"},
	Food={"76553D","3F3430","E2B081"}, Clearing={"546447","303C32","B4C88A"},
}

function View.Categories(body,name,entries,navigate)
	local row=Instance.new("Frame")
	row.Name=name
	row.Size=UDim2.new(1,-4,0,186)
	row.BackgroundTransparency=1
	row.Parent=body
	local layout=Instance.new("UIListLayout",row)
	layout.FillDirection=Enum.FillDirection.Horizontal
	layout.HorizontalAlignment=Enum.HorizontalAlignment.Center
	layout.SortOrder=Enum.SortOrder.LayoutOrder
	layout.Padding=UDim.new(0,10)
	for order,entry in entries do
		local button=UI.Button(row,"",UDim2.new(1/#entries,-8,1,0),nil,function() navigate(entry.Target or entry.Id) end)
		button.Name=entry.Name or entry.Id
		button.LayoutOrder=order
		Instance.new("UISizeConstraint",button).MaxSize=Vector2.new(248,186)
		button.BackgroundColor3=Color3.new(1,1,1)
		button:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,12)
		local theme=categoryThemes[entry.Id]
		local gradient=Instance.new("UIGradient",button)
		gradient.Color=ColorSequence.new(Color3.fromHex(theme[1]),Color3.fromHex(theme[2]))
		gradient.Rotation=90
		local rim=Instance.new("UIStroke",button)
		rim.Color=Color3.fromHex(theme[3])
		rim.Transparency=.46
		local art=categoryArt(button,entry.Icon,entry.Variant)
		art.Name=entry.Icon
		art.AnchorPoint=Vector2.new(.5,.5)
		art.Position=UDim2.new(.5,0,0,entry.Detail and 58 or 70)
		art.Size=UDim2.new(.9,0,0,entry.Detail and 104 or 122)
		Instance.new("UIAspectRatioConstraint",art).AspectRatio=1.15
		local label=UI.Text(button,entry.Title,UDim2.new(1,-12,0,36),UDim2.fromOffset(6,entry.Detail and 110 or 132),18)
		label.Font=Enum.Font.GothamBold
		label.TextScaled=true
		local limit=Instance.new("UITextSizeConstraint",label)
		limit.MaxTextSize=18
		limit.MinTextSize=11
		if entry.Detail then
			local detail=UI.Text(button,entry.Detail,UDim2.new(1,-12,0,30),UDim2.fromOffset(6,146),13)
			detail.TextColor3=Color3.fromHex(theme[3])
		end
		if entry.Guide then UI.TutorialGlow(button,true) end
	end
end

function View.UpgradeCategories(body,entries,navigate)
	local cards={}
	for index,entry in entries do
		cards[index]={Id=entry.Id,Target=index,Name="UpgradeCategory_"..entry.Id,Title=entry.Title,Icon=entry.Icon,Detail=entry.Detail}
	end
	View.Categories(body,"UpgradeCategories",cards,navigate)
end

function View.ItemCategories(body,navigate)
	View.Categories(body,"ItemCategories",{
		{Id="WateringCans",Name="ItemCategory_WateringCans",Title="Watering Cans",Icon="WateringCan"},
		{Id="Food",Name="ItemCategory_Food",Title="Food",Icon="Bread"},
		{Id="Clearing",Name="ItemCategory_Clearing",Title="Clearing Tools",Icon="FarmClearingTool",Variant="Machete"},
	},navigate)
end

function View.StatIcon(parent,kind,size,position,color)
	size=size or 34
	local holder=Instance.new("Frame")
	holder.Name="StatIcon"
	holder.Size=UDim2.fromOffset(size,size)
	holder.Position=position or UDim2.new()
	holder.BackgroundTransparency=1
	holder.ZIndex=parent:IsA("GuiObject") and parent.ZIndex+1 or 1
	holder.Parent=parent
	local z=holder.ZIndex+1
	local function shape(name,width,height,x,y,color,rotation,round)
		local part=Instance.new("Frame")
		part.Name=name
		part.Size=UDim2.fromOffset(width,height)
		part.Position=UDim2.fromOffset(x,y)
		part.Rotation=rotation or 0
		part.BackgroundColor3=color
		part.BorderSizePixel=0
		part.ZIndex=z
		part.Parent=holder
		if round then Instance.new("UICorner",part).CornerRadius=UDim.new(1,0) end
		return part
	end
	local function glyph(name,text,color,textSize)
		local label=Instance.new("TextLabel")
		label.Name=name
		label.Size=UDim2.fromScale(1,1)
		label.BackgroundTransparency=1
		label.Text=text
		label.TextColor3=color
		label.TextSize=textSize or size*.74
		label.Font=Enum.Font.GothamBold
		label.TextXAlignment=Enum.TextXAlignment.Center
		label.TextYAlignment=Enum.TextYAlignment.Center
		label.ZIndex=z+2
		label.Parent=holder
		return label
	end
	local s=size/34
	if kind=="GrowTime" or kind=="RipenTime" then
		if kind=="GrowTime" then
			shape("Leaf",23*s,14*s,5.5*s,10*s,Color3.fromHex("79B870"),-34,true)
			shape("LeafVein",17*s,1.5*s,8.5*s,16*s,Color3.fromHex("D9EDB3"),-34,true)
		else
			local apple=Color3.fromHex("D95047")
			shape("AppleBody",20*s,17*s,7*s,9*s,apple,0,true)
			shape("AppleLeftLobe",12*s,12*s,7*s,5*s,apple,0,true)
			shape("AppleRightLobe",12*s,12*s,15*s,5*s,apple,0,true)
			shape("AppleStem",2.5*s,6*s,16*s,1*s,Color3.fromHex("79533D"),12,true)
			shape("AppleLeaf",8*s,4*s,17*s,2*s,Color3.fromHex("86B85F"),-28,true)
		end
		local hourglass=glyph("Hourglass","⌛",Color3.fromHex("FFF0CF"),size*.69)
		hourglass.TextStrokeColor3=Color3.fromHex("304749")
		hourglass.TextStrokeTransparency=.35
	elseif kind=="Yield" then
		local green=Color3.fromHex("75A954")
		shape("CornLeftLeaf",13*s,26*s,3*s,5*s,green,-29,true)
		shape("CornRightLeaf",13*s,26*s,18*s,5*s,green,29,true)
		shape("CornCob",13*s,26*s,10.5*s,4*s,Color3.fromHex("E8BE4D"),0,true)
		for row=0,3 do
			for column=0,1 do
				shape("Kernel",3*s,3*s,(12+column*6)*s,(8+row*5)*s,Color3.fromHex("FFF0A3"),0,true)
			end
		end
	elseif kind=="Harvests" then
		local green=Color3.fromHex("6FA764")
		shape("TreeTrunk",6*s,13*s,9*s,17*s,Color3.fromHex("8C6142"),0,true)
		shape("TreeCrownLeft",15*s,15*s,0,8*s,green,0,true)
		shape("TreeCrownTop",16*s,16*s,5*s,1*s,green,0,true)
		shape("TreeCrownRight",14*s,14*s,10*s,9*s,green,0,true)
		glyph("TimesSign","×",Color3.fromHex("FFF0CF"),size*.4)
		local sign=holder:FindFirstChild("TimesSign")
		sign.Size=UDim2.fromOffset(size*.4,size*.45)
		sign.Position=UDim2.fromOffset(size*.59,size*.47)
	elseif kind=="SellPrice" then
		local coin=shape("Coin",24*s,24*s,5*s,5*s,Color3.fromHex("E9B84C"),0,true)
		local stroke=Instance.new("UIStroke",coin)
		stroke.Color=Color3.fromHex("FFF0A3")
		stroke.Thickness=2*s
		local inset=shape("CoinInset",16*s,16*s,9*s,9*s,Color3.fromHex("B88430"),0,true)
		local symbol=Instance.new("TextLabel")
		symbol.Name="CoinMark"
		symbol.Size=UDim2.fromScale(1,1)
		symbol.BackgroundTransparency=1
		symbol.Text="◉"
		symbol.TextColor3=Color3.fromHex("FFF0CF")
		symbol.TextSize=size*.49
		symbol.Font=Enum.Font.GothamBold
		symbol.ZIndex=inset.ZIndex+1
		symbol.Parent=inset
	else
		glyph("Symbol",tostring(kind or "•"),color or Color3.fromHex("FFF0CF"),size*.62)
	end
	return holder
end

local function icon(row,crop,kind,size)
	local isGrain=crop.Category=="Grains"
	local image=UI.Preview(row,crop.Candy and "CandyCrop" or isGrain and "FarmGrainHead" or kind,Color3.fromHex(crop.Color),crop.Id)
	image.Size=UDim2.fromOffset(size,size)
	image.Position=UDim2.new(.5,-size/2,0,4)
	return image
end
local function buyPrice(player,crop)
	return Catalog.BuyPrice(crop,player:GetAttribute(Catalog.BuyStallAttribute) or 0)
end
local function cropLocked(player,crop)
	return crop.UnlockPrice~=nil and player:GetAttribute("FarmCropUnlocked_"..crop.Id)~=true
end
local function unlockPrice(player,crop)
	return Catalog.BuyStallPrice(crop.UnlockPrice,player:GetAttribute(Catalog.BuyStallAttribute) or 0)
end

local function coins(amount)
	return "◉ "..Catalog.FormatCoins(amount)
end
local function gateMultiplier(player,crop,kind)
	local first=player:GetAttribute("FarmEntranceGate")
	local second=player:GetAttribute("FarmSecondEntranceGate")
	local counts={}
	for _,id in {first,second} do
		counts[id]=player:GetAttribute("FarmHarvestCount_"..id) or 0
	end
	return GateRules.Multiplier(crop,kind,first,second,counts,player:GetAttribute("FarmCandyCanesEarned"),Catalog.Crops,Config)
end

local function rate(player,crop)
	return FarmRebirth.UnitPrice(crop,player:GetAttribute("SellBonus_"..crop.Id),Config.RebirthRules)*gateMultiplier(player,crop,"Sell")
end

local function gateSpeed(player,crop,field)
	return gateMultiplier(player,crop,field)
end

local function cropTile(grid,crop,kind,size,callback)
	local tile=UI.Button(grid,"",UDim2.new(),nil,callback)
	tile.LayoutOrder=#grid:GetChildren()
	icon(tile,crop,kind,size)
	return tile
end

function View.InfoButton(tile,open)
	local info=UI.Button(tile,"ⓘ",UDim2.fromOffset(32,30),UDim2.new(1,-36,0,4),open)
	info.Name="CropInfo"
	info.ZIndex=8
	return info
end

local function duration(seconds)
	if seconds<=0 then return "Instant" end
	if seconds<10 then return string.format("%.1fs",seconds) end
	local units={}
	for _,unit in {{3600,"h"},{60,"m"},{1,"s"}} do
		local count=math.floor(seconds/unit[1])
		if count>0 then table.insert(units,count..unit[2]) end
		seconds%=unit[1]
	end
	return table.concat(units," ")
end

local bonusKinds={"Price","Yield","GrowTime","HarvestTime","Harvest"}
local function bonusRank(player,crop,kind)
	if kind=="GrowTime" or kind=="HarvestTime" then
		return player:GetAttribute(kind.."Bonus_"..crop.Id) or 0
	end
	return player:GetAttribute(Catalog.BonusAttributes[kind]..crop.Id) or 0
end

local function bonusAvailable(player,crop,rank,kind)
	if kind=="GrowTime" or kind=="HarvestTime" then
		return rank<10 and (player:GetAttribute("RebirthTokens") or 0)>=FarmRebirth.BonusCost(rank,"Time",crop,Config.RebirthRules)
	end
	return rank<(FarmRebirth.BonusCap(kind,Config.RebirthRules) or Catalog.BonusCap(crop,kind)) and (player:GetAttribute("RebirthTokens") or 0)>=FarmRebirth.BonusCost(rank,kind,crop,Config.RebirthRules)
end

local function watchBonuses(object,player,crop,update)
	local connections={}
	for _,attribute in {"SellBonus_"..crop.Id,"YieldBonus_"..crop.Id,"HarvestBonus_"..crop.Id,"GrowTimeBonus_"..crop.Id,"HarvestTimeBonus_"..crop.Id,"FarmHarvestCount_"..crop.Id,"FarmCandyCanesEarned","GlobalGrowSpeedRank","GlobalHarvestSpeedRank","FarmEntranceGate","FarmSecondEntranceGate","RebirthTokens"} do
		table.insert(connections,player:GetAttributeChangedSignal(attribute):Connect(update))
	end
	object.Destroying:Once(function()
		for _,connection in connections do connection:Disconnect() end
	end)
	update()
end

local lightsPreview
local function foodDetails(equipmentKey)
	return equipmentKey=="Bread" and {
		Name="Bread",Icon="Bread",Stats={{"×","Energy recovery","1.5×","96C8A5"},{"#","Uses","1","B7CBDD"},{"s","Duration",duration(Config.Bread.Duration),"E8BA68"}},
		Note="Eat bread for 1.5× energy recovery for one minute.",
	} or equipmentKey=="EnergyDrinks" and {
		Name="Energy drink",Icon="EnergyDrink",Stats={{"↻","Refills","Full energy","96C8A5"},{"#","Uses","4","B7CBDD"},{"s","Duration","Instant","E8BA68"}},
		Note="Equip it from your Bag, then use it to refill your energy.",
	} or equipmentKey=="Cake" and Config.Features.Cake and Config.FarmCake and {
		Name="Cake",Icon="Cake",Stats={{"×","Energy recovery","2×","96C8A5"},{"#","Uses",tostring(Config.FarmCake.Uses),"B7CBDD"},{"s","Duration",duration(Config.FarmCake.Duration),"E8BA68"}},
		Note="Eat cake for 2× energy recovery for five minutes.",
	} or equipmentKey=="EnergyFudge" and Config.Features.EnergyFudge and {
		Name="Energy Fudge",Icon="EnergyFudge",Category="Sweet",
		Stats={{"ϟ","Energy restored","+"..Config.EnergyFudge.Restore,"E8BA68"},{"#","Uses","1","B7CBDD"},{"s","Effect","Instant","96C8A5"}},
		Note="Equip from your Bag, then tap Eat or press E.",
	}
end

function View.BindItemInfo(tile,itemKey,open)
	local crop=Catalog.Item(itemKey)
	if crop then
		return View.InfoButton(tile,function() open(crop) end)
	end
	if cans[itemKey] or Config.FarmClearingTools[itemKey] or Config.ChristmasLights[itemKey] or itemKey=="SuperBoosts" or foodDetails(itemKey) then
		return View.InfoButton(tile,function() open(nil,itemKey) end)
	end
end

function View.Details(parent,player,crop,buy,close,upgrade,equipmentKey)
	local can=cans[equipmentKey]
	local clearing=Config.FarmClearingTools[equipmentKey]
	local sweet=equipmentKey=="SuperBoosts" and Config.SuperBoost
	local lights=Config.ChristmasLights[equipmentKey]
	local food=foodDetails(equipmentKey)
	local shade=Instance.new("TextButton")
	shade.Name=upgrade and "CropUpgrades" or "CropDetails"
	shade.Text=""
	shade.Modal=true
	shade.AutoButtonColor=false
	shade.Size=UDim2.fromScale(1,1)
	shade.BackgroundColor3=Color3.fromHex("111B1C")
	shade.BackgroundTransparency=.32
	shade.ZIndex=40
	shade.Parent=parent
	local card=Instance.new("Frame",shade)
	card.Name="Card"
	card.AnchorPoint=Vector2.new(.5,.5)
	card.Position=UDim2.fromScale(.5,.5)
	card.Active=true
	card.BackgroundColor3=Color3.fromHex("223638")
	Instance.new("UICorner",card).CornerRadius=UDim.new(0,16)
	local border=Instance.new("UIStroke",card)
	border.Color=Color3.fromHex("C7A06C")
	border.Transparency=.35

	local tree=crop and crop.Category=="Saplings"
	local bush=crop and crop.Category=="Bushes"
	local hero=Instance.new("Frame",card)
	hero.Size=UDim2.fromOffset(78,68)
	hero.Position=UDim2.fromOffset(16,14)
	hero.BackgroundColor3=Color3.fromHex("334D48")
	Instance.new("UICorner",hero).CornerRadius=UDim.new(0,10)
	if crop then
		icon(hero,crop,"FarmSeed",60)
	elseif lights then
		local image=lightsPreview(hero,equipmentKey=="LargeChristmasLights")
		image.Size=UDim2.fromScale(1,1)
		image.Position=UDim2.new()
	else
		local can=UI.Preview(hero,sweet and "SuperBoost" or food and food.Icon or clearing and clearing.Icon or "WateringCan",nil,clearing and clearing.Kind or equipmentKey)
		can.Size=UDim2.fromOffset(60,60)
		can.Position=UDim2.fromOffset(9,4)
	end
	local candy=crop and crop.Candy
	local name=UI.Text(card,candy and crop.Name or crop and crop.Produce or lights and lights.Name or clearing and clearing.Name or sweet and "Super-boost" or food and food.Name or can and can.Name or "Item",UDim2.new(1,-158,0,37),UDim2.fromOffset(108,15),24)
	name.Font=Enum.Font.GothamBold
	name.TextScaled=true
	name.TextWrapped=false
	local titleLimit=Instance.new("UITextSizeConstraint",name)
	titleLimit.MaxTextSize=24
	name.TextXAlignment=Enum.TextXAlignment.Left
	local subtitle=UI.Text(card,lights and "Fairy lights" or candy and (tree and "Forest" or bush and "Bush" or "Seed") or tree and "Sapling" or bush and "Bush" or crop and "Grain" or clearing and "Clearing" or sweet and "Sweet" or food and (food.Category or "Food") or "Tool",UDim2.new(1,-158,0,22),UDim2.fromOffset(108,51),14)
	subtitle.TextXAlignment=Enum.TextXAlignment.Left
	subtitle.TextColor3=Color3.fromHex("D7BE96")
	UI.Button(card,"×",UDim2.fromOffset(38,36),UDim2.new(1,-50,0,14),close).Name="CloseCropDetails"

	if upgrade then
		for index,kind in bonusKinds do
			local harvest=kind=="Harvest"
			local timeKind=kind=="GrowTime" or kind=="HarvestTime"
			local rowIndex=harvest and 2 or (index<=2 and 0 or 1)
			local column=(index==1 or kind=="GrowTime") and 0 or 1
			local size=harvest and UDim2.new(1,-32,0,76) or UDim2.new(.5,-22,0,74)
			local position=harvest and UDim2.fromOffset(16,260) or UDim2.new(column*.5,column==0 and 16 or 6,0,96+rowIndex*80)
			local button=UI.Button(card,"",size,position,function()
				upgrade(crop.Id,kind)
			end)
			button.Name=kind
			button.TextSize=14
			watchBonuses(button,player,crop,function()
				local rank=bonusRank(player,crop,kind)
				local available=bonusAvailable(player,crop,rank,kind)
				local cap=timeKind and 10 or (FarmRebirth.BonusCap(kind,Config.RebirthRules) or Catalog.BonusCap(crop,kind))
				local maxed=rank>=cap
				local function describe(value)
					if kind=="Price" then return "+"..FarmRebirth.PricePercent(value,Config.RebirthRules,crop).."%" end
					if kind=="GrowTime" then return duration(crop.Grow*math.max(.5,1-.05*value)/(1+(player:GetAttribute("GlobalGrowSpeedRank") or 0)/100)/gateSpeed(player,crop,"Grow")) end
					if kind=="HarvestTime" then return duration(crop.Ripen*math.max(.5,1-.05*value)/(1+(player:GetAttribute("GlobalHarvestSpeedRank") or 0)/100)/gateSpeed(player,crop,"Harvest")) end
					return value==0 and "0" or "+"..value
				end
				local progress=describe(rank)
				if not maxed then progress..=" → "..describe(rank+1) end
				local costKind=timeKind and "Time" or kind
				local cost=maxed and "Max" or Catalog.FormatCoins(FarmRebirth.BonusCost(rank,costKind,crop,Config.RebirthRules)).." tokens"
				local heading=harvest and "Extra harvests" or timeKind and (kind=="GrowTime" and "Grow time" or "Harvest time") or kind=="Yield" and "Extra Yield" or kind=="Price" and "Sell price" or kind
				button.Text=heading.."\n"..progress.."\n"..cost
				View.HighlightUpgrade(button,available)
				button.Interactable=available
				button.AutoButtonColor=available
			end)
		end
	else
		local stats=Instance.new("Frame",card)
		stats.Name="Stats"
		stats.BackgroundTransparency=1
		stats.Size=UDim2.new(1,-32,0,200)
		stats.Position=UDim2.fromOffset(16,94)
		local grid=Instance.new("UIGridLayout",stats)
		grid.CellSize=UDim2.new(.5,-4,0,58)
		grid.CellPadding=UDim2.fromOffset(8,8)
		grid.SortOrder=Enum.SortOrder.LayoutOrder
		local sellValue,yieldValue,harvestValue,growValue,ripenValue
		local definitions=candy and {
			{"GrowTime","Grow time",duration(crop.Grow),"83BD8E"},
			{"RipenTime","Ripen time",duration(crop.Ripen),"E8BA68"},
			{"Yield",crop.Gem and "Gems each" or "Candy canes each",require(Shared.NumberFormat).Compact(crop.GemYield or crop.Yield),"96C8A5"},
			{"Harvests","Harvests",tostring(crop.Harvests),"B7CBDD"},
			{"❄","Total",require(Shared.NumberFormat).Compact((crop.GemYield or crop.Yield)*crop.Harvests),"EDC576"},
			{"▦","Plots needed",crop.Footprint and (crop.Footprint.." × "..crop.Footprint) or tree and "3 × 3" or bush and "2 × 2" or "1","D3B89A"},
		} or crop and {
			{"GrowTime","Grow time",duration(crop.Grow),"83BD8E"},
			{"RipenTime","Ripen time",duration(crop.Ripen),"E8BA68"},
			{"Yield","Yield",tostring(crop.Yield),"96C8A5"},
			{"Harvests","Harvests",tostring(crop.Harvests),"B7CBDD"},
			{"SellPrice","Sell each",coins(FarmRebirth.UnitPrice(crop,0,Config.RebirthRules)),"EDC576"},
			{"▦","Plots needed",crop.Footprint and (crop.Footprint.." × "..crop.Footprint) or tree and "3 × 3" or bush and "2 × 2" or "1","D3B89A"},
		} or lights and {
			{"×","Farmer speed","+"..math.round((lights.SpeedMultiplier-1)*100).."%","96C8A5"},
			{"s","Duration",duration(lights.Duration),"E8BA68"},
		} or clearing and {
			{"↻","Uses",tostring(clearing.Uses),"B7CBDD"},
			{"✂","Tool type",clearing.Kind,"96C8A5"},
		} or sweet and {
			{"×","Walk and run","×"..sweet.SpeedMultiplier,"96C8A5"},
			{"s","Duration",duration(sweet.Duration),"E8BA68"},
		} or food and food.Stats or {
			{"◈","Durability",can.Uses.." uses","B7CBDD"},
			{"×","Speed boost","×"..can.Multiplier,"96C8A5"},
			{"s","Duration",duration(can.Duration),"E8BA68"},
		}
		for index,stat in definitions do
			local tile=UI.Row(stats,58)
			tile.Name=stat[2]
			tile.LayoutOrder=index
			tile.BackgroundColor3=Color3.fromHex("304749")
			View.StatIcon(tile,stat[1],34,UDim2.fromOffset(8,12),Color3.fromHex(stat[4]))
			local label=UI.Text(tile,stat[2],UDim2.new(1,-52,0,17),UDim2.fromOffset(48,8),12)
			label.TextXAlignment=Enum.TextXAlignment.Left
			label.TextColor3=Color3.fromHex("C9D8CF")
			local value=UI.Text(tile,stat[3],UDim2.new(1,-52,0,24),UDim2.fromOffset(48,24),16)
			value.Name="Value"
			value.Font=Enum.Font.GothamBold
			value.TextXAlignment=Enum.TextXAlignment.Left
			if stat[2]=="Grow time" then growValue=value end
			if stat[2]=="Ripen time" then ripenValue=value end
			if index==3 then yieldValue=value end
			if index==4 then harvestValue=value end
			if index==5 then sellValue=value end
		end
		if lights then
			local note=UI.Text(card,"Your farmers move faster while the lights are active.",UDim2.new(1,-32,0,40),UDim2.fromOffset(16,164),13)
			note.TextColor3=Color3.fromHex("C9D8CF")
		elseif sweet then
			local note=UI.Text(card,"Equip from your Bag, then use it to eat the sweet.",UDim2.new(1,-32,0,40),UDim2.fromOffset(16,164),13)
			note.TextColor3=Color3.fromHex("C9D8CF")
		elseif clearing then
			local note=UI.Text(card,clearing.Note,UDim2.new(1,-32,0,40),UDim2.fromOffset(16,230),13)
			note.TextColor3=Color3.fromHex("C9D8CF")
		elseif food then
			local note=UI.Text(card,food.Note,UDim2.new(1,-32,0,40),UDim2.fromOffset(16,230),13)
			note.TextColor3=Color3.fromHex("C9D8CF")
		elseif candy then
			local note=UI.Text(card,crop.Gem and "Harvests add Gems to your balance." or "Harvests add candy canes to your balance.",UDim2.new(1,-32,0,30),UDim2.fromOffset(16,286),13)
			note.TextColor3=Color3.fromHex("C9D8CF")
		elseif crop then
			local function statValue(label,original,current)
				label.RichText=true
				label.Text=original==current and original or '<font color="#829495"><s>'..original..'</s></font>  '..current
			end
			for _,value in {sellValue,yieldValue,harvestValue,growValue,ripenValue} do
				if value then
					value.TextScaled=true
					local limit=Instance.new("UITextSizeConstraint",value)
					limit.MaxTextSize=(value==growValue or value==ripenValue) and 14 or 16
				end
			end
			watchBonuses(shade,player,crop,function()
				local growGate=gateSpeed(player,crop,"Grow")
				local harvestGate=gateSpeed(player,crop,"Harvest")
				local growMultiplier=math.max(.5,1-.05*bonusRank(player,crop,"GrowTime"))/(1+(player:GetAttribute("GlobalGrowSpeedRank") or 0)/100)/growGate
				local ripenMultiplier=math.max(.5,1-.05*bonusRank(player,crop,"HarvestTime"))/(1+(player:GetAttribute("GlobalHarvestSpeedRank") or 0)/100)/harvestGate
				statValue(growValue,duration(crop.Grow),duration(crop.Grow*growMultiplier))
				statValue(ripenValue,duration(crop.Ripen),duration(crop.Ripen*ripenMultiplier))
				statValue(sellValue,coins(FarmRebirth.UnitPrice(crop,0,Config.RebirthRules)),coins(rate(player,crop)))
				statValue(yieldValue,tostring(crop.Yield),tostring(Catalog.Yield(crop,bonusRank(player,crop,"Yield"))))
				statValue(harvestValue,tostring(crop.Harvests),tostring(Catalog.Harvests(crop,bonusRank(player,crop,"Harvest"))))
			end)
			local note=UI.Text(card,bush and "Needs four empty plots on the same level." or tree and "Needs an empty block of owned dirt." or "Harvested grain can be sold or replanted.",
				UDim2.new(1,-32,0,30),UDim2.fromOffset(16,286),13)
			note.TextColor3=Color3.fromHex("C9D8CF")
		end
		if buy then
			local gemItem=can or clearing
			local short=crop and player.leaderstats.Cash.Value<buyPrice(player,crop) or gemItem and (player:GetAttribute("Gems") or 0)<gemItem.Gems
			local price=crop and coins(buyPrice(player,crop)) or UI.GemText(tostring(gemItem.Gems),short)
			local button=UI.Button(card,"Buy  •  "..price,UDim2.new(1,-32,0,40),UDim2.fromOffset(16,crop and 325 or 234),buy)
			button.Name="BuyCrop"
			local function updateBuy()
				local locked=crop and cropLocked(player,crop)
				local cost=crop and (locked and unlockPrice(player,crop) or buyPrice(player,crop))
				if cost then
					button.Text=(locked and "Unlock  •  " or "Buy  •  ")..coins(cost)
					UI.Affordability(button,button,player.leaderstats.Cash.Value>=cost)
				else UI.Affordability(button,button,not short) end
			end
			if crop and crop.UnlockPrice then
				local connections={player:GetAttributeChangedSignal("FarmCropUnlocked_"..crop.Id):Connect(updateBuy),
					player:GetAttributeChangedSignal(Catalog.BuyStallAttribute):Connect(updateBuy),player.leaderstats.Cash.Changed:Connect(updateBuy)}
				button.Destroying:Once(function() for _,connection in connections do connection:Disconnect() end end)
			end
			updateBuy()
		end
	end
	local scale=Instance.new("UIScale",card)
	local height=upgrade and 356 or not crop and (lights and 218 or food and (buy and 330 or 300) or clearing and (buy and 300 or 270) or buy and 290 or 234) or buy and 381 or 326
	local function resize()
		local viewport=shade.AbsoluteSize
		if viewport.X<1 or viewport.Y<1 then return end
		card.Size=UDim2.fromOffset(math.clamp(viewport.X-32,282,500),height)
		scale.Scale=math.min(1,(viewport.X-20)/282,(viewport.Y-24)/height)
	end
	local resized=shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	shade.Destroying:Once(function() resized:Disconnect() end)
	card.ZIndex=41
	for _,object in card:GetDescendants() do
		if object:IsA("GuiObject") then
			local depth,ancestor=1,object.Parent
			while ancestor~=card do depth+=1;ancestor=ancestor.Parent end
			object.ZIndex=41+depth
		end
	end
	UI.DismissOutside(card,close)
	resize()
	return shade
end

local function cropLockBadge(row)
	local badge=Instance.new("Frame",row)
	badge.Name="CropLock"
	badge.AnchorPoint=Vector2.new(.5,.5)
	badge.Position=UDim2.new(.5,0,0,37)
	badge.Size=UDim2.fromOffset(36,42)
	badge.BackgroundTransparency=1
	badge.ZIndex=5
	local shackle=Instance.new("Frame",badge)
	shackle.Position=UDim2.fromOffset(8,1)
	shackle.Size=UDim2.fromOffset(20,25)
	shackle.BackgroundTransparency=1
	shackle.ZIndex=5
	Instance.new("UICorner",shackle).CornerRadius=UDim.new(.5,0)
	local rim=Instance.new("UIStroke",shackle)
	rim.Color=Color3.fromHex("E1C184");rim.Thickness=4
	local body=Instance.new("Frame",badge)
	body.Position=UDim2.fromOffset(2,17);body.Size=UDim2.fromOffset(32,23)
	body.BackgroundColor3=Color3.fromHex("D6A552");body.ZIndex=6
	Instance.new("UICorner",body).CornerRadius=UDim.new(0,5)
	local key=Instance.new("Frame",body)
	key.Position=UDim2.fromOffset(13,7);key.Size=UDim2.fromOffset(6,10)
	key.BackgroundColor3=Color3.fromHex("493922");key.ZIndex=7
	Instance.new("UICorner",key).CornerRadius=UDim.new(1,0)
	return badge
end

local function buyingTutorialWheat(player)
	return player:GetAttribute("FarmTutorial")==Tutorial.Buy
		or player:GetAttribute("FarmTutorialGoal")=="AdvancedFarming" and player:GetAttribute("FarmTutorialGoalPhase")=="Buy"
end

function View.Shop(context,page)
	local function jump(label,dest,height)
		local row=UI.Row(context.Body,height or 56)
		return UI.Button(row,label,UDim2.fromScale(1,1),nil,function() context.Navigate(dest) end)
	end
	if not page then
		local player=context.Player
		View.Categories(context.Body,"CropCategories",{
			{Id="Grains",Title="Grains",Icon=View.CategoryIcons.Grains,
				Guide=buyingTutorialWheat(player) or player:GetAttribute("LocalFarmBarleyGuide")==true},
			{Id="Bushes",Title="Bushes",Icon=View.CategoryIcons.Bushes},
			{Id="Saplings",Title="Trees",Icon=View.CategoryIcons.Saplings},
		},context.Navigate)
		return
	end
	jump("‹ Buy",nil)
	local grid=context.Grid(144)
	for _,crop in Catalog.Order[page] do
		local row=cropTile(grid,crop,"FarmSeed",70,function()
			context.Send(cropLocked(context.Player,crop) and "FarmCropUnlock" or "FarmSeed",crop.Id)
		end)
		local lock=crop.UnlockPrice and cropLockBadge(row)
		row.Name="Seed_"..crop.Id
		local priceLabel=UI.Text(row,"",UDim2.new(1,-8,0,62),UDim2.fromOffset(4,73),14)
		View.BindItemInfo(row,"Seed:"..crop.Id,context.Info)
		UI.TutorialGlow(row,(crop.Id=="Wheat" and buyingTutorialWheat(context.Player))
			or (crop.Id=="Barley" and context.Player:GetAttribute("LocalFarmBarleyGuide")==true))
		local function updateRow()
			local required=FarmRebirth.CropRequiredRebirths(crop,Config.FarmCropRebirthGates)
			local rebirthLocked=(context.Player:GetAttribute("Rebirths") or 0)<required
			local locked=cropLocked(context.Player,crop)
			if lock then lock.Visible=locked end
			priceLabel.Text=crop.Produce.."\n"..(locked and "Unlock " or "")..coins(locked and unlockPrice(context.Player,crop) or buyPrice(context.Player,crop))
			if rebirthLocked then
				priceLabel.Text..="\nRequires "..required.." rebirth"..(required==1 and "" or "s")
			end
			priceLabel.TextSize=rebirthLocked and 12 or 14
			priceLabel.TextColor3=rebirthLocked and Color3.fromHex("D7BE96") or UI.Colors.Text
			row.BackgroundColor3=not rebirthLocked and context.Player.leaderstats.Cash.Value>=(locked and unlockPrice(context.Player,crop) or buyPrice(context.Player,crop))
				and UI.Colors.Row or Color3.fromRGB(56,61,68)
			row.Interactable=not rebirthLocked
			row.AutoButtonColor=not rebirthLocked
		end
		context.Watch(updateRow)
		if lock then
			local connection=context.Player:GetAttributeChangedSignal("FarmCropUnlocked_"..crop.Id):Connect(updateRow)
			row.Destroying:Once(function() connection:Disconnect() end)
		end
	end
end

-- Jingles the Elf's shop: the same tiles as the stalls, priced in candy canes.
local compactNumber=require(Shared.NumberFormat).Compact
local function canes(amount)
	return compactNumber(amount)..(amount==1 and " candy cane" or " candy canes")
end
View.CandyCanes=canes
lightsPreview=function(parent,large)
	local view=Instance.new("ViewportFrame")
	view.BackgroundTransparency=1
	view.Ambient=Color3.fromHex("B8C4D1")
	view.LightColor=Color3.fromHex("FFF1D3")
	view.LightDirection=Vector3.new(-1,-2,-1)
	local model=Instance.new("Model",view)
	local function rod(a,b,width,color,neon)
		local p=Instance.new("Part")
		p.Size=Vector3.new((b-a).Magnitude,width,width)
		p.CFrame=CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.pi/2,0)
		p.Shape=Enum.PartType.Cylinder
		p.Color=Color3.fromHex(color)
		p.Material=neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
		p.Parent=model
	end
	for _,x in {-1.6,1.6} do
		rod(Vector3.new(x,0,0),Vector3.new(x,2.8,0),.22,"FFF1D9")
		for i=1,6 do
			local y=i*.4
			rod(Vector3.new(x,y,0),Vector3.new(x,y+.14,0),.23,"C92E40")
		end
		local last=Vector3.new(x,2.8,0)
		for i=1,8 do
			local t=math.pi*i/8
			local nextPoint=Vector3.new(x+.42*(1-math.cos(t)),2.8+.42*math.sin(t),0)
			rod(last,nextPoint,.22,i%3==0 and "C92E40" or "FFF1D9")
			last=nextPoint
		end
	end
	local function cord(t) return Vector3.new(-1.6+3.2*t,2.8-.65*4*t*(1-t),0) end
	for i=1,10 do rod(cord((i-1)/10),cord(i/10),.055,"25553C") end
	for i,color in {"FF5259","FFD467","61DBA3","6CB9FF"} do
		local p=cord(i/5)-Vector3.yAxis*.22
		local bulb=Instance.new("Part")
		bulb.Shape=Enum.PartType.Ball
		bulb.Size=Vector3.new(.22,.34,.22)*(large and 1.4 or 1)
		bulb.Position=p;bulb.Color=Color3.fromHex(color);bulb.Material=Enum.Material.Neon;bulb.Parent=model
	end
	local camera=Instance.new("Camera",view)
	camera.CFrame=CFrame.lookAt(Vector3.new(2,3.4,-8),Vector3.new(.2,1.55,0))
	camera.FieldOfView=32
	view.CurrentCamera=camera
	view.Parent=parent
	return view
end
function View.Jingles(context)
	local player=context.Player
	local header=UI.Row(context.Body,66)
	header.Name="CandyBalance"
	header.BackgroundColor3=Color3.fromHex("5A2130")
	local art=UI.Preview(header,"CandyCane")
	art.Size=UDim2.fromOffset(56,56)
	art.Position=UDim2.fromOffset(8,5)
	local balance=UI.Text(header,"",UDim2.new(1,-84,1,0),UDim2.fromOffset(72,0),20)
	balance.Name="Balance"
	balance.Font=Enum.Font.GothamBold
	balance.TextXAlignment=Enum.TextXAlignment.Left
	balance.TextColor3=Color3.fromHex("FFE3E6")
	context.Watch(function() balance.Text=canes(player:GetAttribute("CandyCanes") or 0) end)
	local grid=context.Grid(156)
	for index,offer in Config.JinglesOffers do
		local crop=Catalog.Item(offer.Id)
		local can=cans[offer.Id]
		local lights=Config.ChristmasLights[offer.Id]
		local name=crop and crop.Name or can and can.Name or lights and lights.Name or "Super-boost"
		local tile=UI.Button(grid,"",UDim2.new(),nil,function() context.Send("JinglesBuy",offer.Id) end)
		tile.Name="Jingles_"..offer.Id:gsub(":","_")
		tile.LayoutOrder=index
		local image=crop and UI.Preview(tile,"CandyCrop",nil,crop.Id) or can and UI.Preview(tile,"WateringCan",nil,offer.Id) or lights and lightsPreview(tile,offer.Id=="LargeChristmasLights") or UI.Preview(tile,"SuperBoost")
		image.Size=UDim2.fromOffset(70,70)
		image.Position=UDim2.new(.5,-35,0,4)
		local label=UI.Text(tile,name,UDim2.new(1,-8,0,46),UDim2.fromOffset(4,74),14)
		label.Name="Offer"
		local price=UI.Text(tile,canes(offer.Price),UDim2.new(1,-8,0,22),UDim2.fromOffset(4,124),14)
		price.Name="Price"
		price.Font=Enum.Font.GothamBold
		View.BindItemInfo(tile,offer.Id,context.Info)
		context.Watch(function()
			local affordable=(player:GetAttribute("CandyCanes") or 0)>=offer.Price
			tile.BackgroundColor3=affordable and UI.Colors.Row or Color3.fromRGB(56,61,68)
			price.TextColor3=affordable and Color3.fromHex("FFC7CE") or Color3.fromHex("F46F69")
		end)
	end
end

function View.FarmersLocked(gui,close)
	local shade=UI.Button(gui,"",UDim2.fromScale(1,1),nil,close)
	shade.Name="FarmersLocked"
	shade.Modal=true
	shade.AutoButtonColor=false
	shade.BackgroundColor3=Color3.new()
	shade.BackgroundTransparency=.42
	shade.ZIndex=30
	local card=Instance.new("Frame",shade)
	card.Name="Card"
	card.AnchorPoint=Vector2.new(.5,.5)
	card.Position=UDim2.fromScale(.5,.5)
	card.Size=UDim2.new(.92,0,0,248)
	card.BackgroundColor3=Color3.fromHex("263C35")
	card.Active=true
	card.ZIndex=31
	Instance.new("UISizeConstraint",card).MaxSize=Vector2.new(390,248)
	Instance.new("UICorner",card).CornerRadius=UDim.new(0,16)
	local rim=Instance.new("UIStroke",card)
	rim.Color=Color3.fromHex("91AB7D")
	rim.Transparency=.3
	local art=FarmerModel.Portrait(card,Farmers.Order[1])
	art.Size=UDim2.fromOffset(94,86)
	art.Position=UDim2.new(.5,-47,0,10)
	local heading=UI.Text(card,"Hire your first farmer",UDim2.new(1,-24,0,31),UDim2.fromOffset(12,99),22)
	heading.Font=Enum.Font.GothamBold
	heading.TextColor3=Color3.fromHex("F4D397")
	UI.Text(card,"Complete your first rebirth to hire farmers. They harvest and sell the crops you assign.",
		UDim2.new(1,-40,0,54),UDim2.fromOffset(20,134),15)
	local button=UI.Button(card,"Got it",UDim2.new(1,-36,0,44),UDim2.fromOffset(18,194),close)
	button.Name="CloseFarmersLocked"
	button.BackgroundColor3=Color3.fromHex("4C6D4C")
	for _,element in card:GetDescendants() do
		if element:IsA("GuiObject") then element.ZIndex=32 end
	end
	return shade
end

local function farmerPreference(body,slotCaption,player,send)
	slotCaption.Size=UDim2.new(1,-62,1,0)
	local preferencePanel=UI.Row(body,82)
	preferencePanel.Name="FarmerPreferencePanel"
	preferencePanel.Visible=false
	UI.Text(preferencePanel,"Crop priority",UDim2.new(1,-16,0,26),UDim2.fromOffset(8,2),14)
	local buttons={}
	for index,entry in {{"FirstReady","First ready"},{"HighestValue","Highest value"}} do
		local id=entry[1]
		local button=UI.Button(preferencePanel,entry[2],UDim2.new(.5,-12,0,42),UDim2.new((index-1)*.5,index==1 and 8 or 4,0,34),function()
			send("FarmFarmerPreference",id)
		end)
		button.Name=id.."Preference"
		buttons[id]=button
	end
	local function refreshPreference()
		local selected=player:GetAttribute("FarmerPreference") or "FirstReady"
		for id,button in buttons do
			button.BackgroundColor3=Color3.fromHex(selected==id and "416B49" or "4C5152")
		end
	end
	refreshPreference()
	local connection=player:GetAttributeChangedSignal("FarmerPreference"):Connect(refreshPreference)
	preferencePanel.Destroying:Once(function() connection:Disconnect() end)
	local cog=UI.Button(slotCaption.Parent,"⚙",UDim2.new(0,44,1,-8),UDim2.new(1,-50,0,4),function()
		preferencePanel.Visible=not preferencePanel.Visible
	end)
	cog.Name="FarmerPreferenceCog"
	cog.TextSize=22
	cog.TextColor3=Color3.fromHex("F0D47D")
end

function View.Farmers(body,player,send,watch)
	local salaryRefreshers={}
	farmerSalaryRefresh=function()
		for _,refresh in salaryRefreshers do refresh() end
	end
	local function watchSalary(refresh)
		table.insert(salaryRefreshers,refresh)
		watch(refresh)
	end
	local function caption(text,height)
		local row=UI.Row(body,height)
		return UI.Text(row,text,UDim2.new(1,-20,1,0),UDim2.fromOffset(10,0),15)
	end
	local salaryRow=UI.Row(body,34)
	salaryRow.Name="CurrentSalary"
	salaryRow.ClipsDescendants=true
	local salaryFill=Instance.new("Frame")
	salaryFill.Name="NextSalaryProgress"
	salaryFill.Size=UDim2.fromScale(0,1)
	salaryFill.BackgroundColor3=Color3.fromHex("416B49")
	salaryFill.BackgroundTransparency=.65
	salaryFill.BorderSizePixel=0
	salaryFill.ZIndex=salaryRow.ZIndex+1
	salaryFill.Parent=salaryRow
	Instance.new("UICorner",salaryFill).CornerRadius=UDim.new(0,7)
	local currentSalary=UI.Text(salaryRow,"",UDim2.new(1,-20,1,0),UDim2.fromOffset(10,0),15)
	currentSalary.ZIndex=salaryFill.ZIndex+1
	local function refreshSalary()
		currentSalary.Text="Current salary: ◉ "..Catalog.FormatCoins(player:GetAttribute("FarmerSalary") or 0).." / 5 minutes"
		local dueAt=player:GetAttribute("FarmerSalaryDueAt")
		local remaining=dueAt and math.clamp((dueAt-workspace:GetServerTimeNow())/Farmers.SalaryPeriod,0,1) or 0
		salaryFill.Size=UDim2.new(remaining,0,1,0)
	end
	watchSalary(refreshSalary)
	task.spawn(function()
		while currentSalary.Parent do
			refreshSalary()
			task.wait(.25)
		end
	end)
	local rank=player:GetAttribute("FarmerRank") or 0
	local slotCaption=caption("",56)
	if player:GetAttribute("AdminEnabled")==true then farmerPreference(body,slotCaption,player,send) end
	local function refreshSlotCaption()
		slotCaption.Text=(player:GetAttribute("FarmersHired") or 0).."/"..(rank+1).." farmer slots used\nStand on a crop to assign a farmer."
	end
	watch(refreshSlotCaption)
	local green=Color3.fromHex("416B49")
	local red=Color3.fromHex("824643")
	local grey=Color3.fromHex("4C5152")
	for _,offer in Farmers.Order do
		local row=UI.Row(body,80)
		local required=offer.RequiredRebirths or 0
		local unlocked=(player:GetAttribute("Rebirths") or 0)>=required
		local portrait=FarmerModel.Portrait(row,offer)
		portrait.Size=UDim2.new(.12,-4,0,54)
		portrait.Position=UDim2.fromOffset(4,13)
		local name=UI.Text(row,"",UDim2.new(.20,-4,1,0),UDim2.new(.12,2,0,0),12)
		name.TextXAlignment=Enum.TextXAlignment.Left
		name.Name="FarmerStats"
		local fire=UI.Button(row,"Fire",UDim2.new(.14,-5,1,-12),UDim2.new(.32,0,0,6),function()
			send("FarmFarmerFire",offer.Id)
		end)
		fire.Name="Fire_"..offer.Id
		fire.TextSize=13
		local owned=UI.Text(row,"",UDim2.new(.14,-5,1,-12),UDim2.new(.46,0,0,6),12)
		owned.Name="Owned_"..offer.Id
		owned.BackgroundColor3=UI.Colors.Panel
		owned.BackgroundTransparency=0
		Instance.new("UICorner",owned).CornerRadius=UDim.new(0,7)
		local hire=UI.Button(row,"",UDim2.new(.39,-8,1,-12),UDim2.new(.61,0,0,6),function()
			send("FarmFarmerBuy",offer.Id)
		end)
		hire.Name="Hire_"..offer.Id
		hire.TextSize=11
		local refreshOffer=function()
			local hired=player:GetAttribute("FarmerOwned_"..offer.Id) or 0
			local price=Farmers.HireCost(offer,hired,player:GetAttribute("FarmerDiscount_"..offer.Id) or 0)
			local salary=Farmers.Salary(offer,player:GetAttribute("FarmerSalary_"..offer.Id) or 0)
			local bags=Farmers.BagSize(player:GetAttribute("FarmerBag_"..offer.Id),offer.Id)
			name.Text=offer.Name.."\nSpeed "..offer.Speed.."\n"..View.FarmerBagCapacity(bags)
			local count=player:GetAttribute("FarmersHired") or 0
			local hasSlot=count<1+rank
			local canHire=unlocked and hasSlot and player.leaderstats.Cash.Value>=price
			local canFire=hired>0
			owned.Text="Hired\n"..hired
			hire.Text=not unlocked and ("Rebirth "..required.." to unlock") or ("Hire\n"..coins(price).." + "..coins(salary).." salary")
			hire.Interactable=canHire
			hire.AutoButtonColor=canHire
			hire.BackgroundColor3=canHire and green or grey
			fire.Interactable=canFire
			fire.AutoButtonColor=canFire
			fire.BackgroundColor3=canFire and red or grey
		end
		watchSalary(refreshOffer)
		for _,kind in {"Discount","Salary","Bag"} do
			local connection=player:GetAttributeChangedSignal("Farmer"..kind.."_"..offer.Id):Connect(refreshOffer)
			row.Destroying:Once(function() connection:Disconnect() end)
		end
		local rebirthConnection=player:GetAttributeChangedSignal("Rebirths"):Connect(function()
			unlocked=(player:GetAttribute("Rebirths") or 0)>=required
			refreshOffer()
		end)
		row.Destroying:Once(function() rebirthConnection:Disconnect() end)
	end
end

function View.FarmerBagCapacity(harvests)
	return "Bag holds "..harvests.." harvest"..(harvests==1 and "" or "s")
end

function View.HighlightUpgrade(button,affordable)
	button.BackgroundColor3=affordable and Color3.fromHex("416B49") or Color3.fromHex("303B3D")
	button.TextColor3=affordable and Color3.fromHex("FFF2B1") or Color3.fromHex("CBD1CE")
	local rim=button:FindFirstChild("AffordableRim")
	if not rim then
		rim=Instance.new("UIStroke")
		rim.Name="AffordableRim"
		rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		rim.Color=Color3.fromHex("E8C969")
		rim.Thickness=2
		rim.Parent=button
	end
	rim.Enabled=affordable
end

function View.PadCardGrid(grid)
	local padding=Instance.new("UIPadding",grid)
	padding.PaddingLeft=UDim.new(0,7)
	padding.PaddingRight=UDim.new(0,7)
	padding.PaddingTop=UDim.new(0,8)
	padding.PaddingBottom=UDim.new(0,8)
end

function View.CropBonuses(body,player,category,open)
	local grid=UI.ShopGrid(body,146)
	grid.LayoutOrder=#body:GetChildren()
	View.PadCardGrid(grid)
	for _,crop in Catalog.Order[category] do
		local tile=cropTile(grid,crop,"FarmProduce",64,function() open(crop) end)
		tile.Name="Bonus_"..crop.Id
		UI.Text(tile,crop.Produce,UDim2.new(1,-8,0,26),UDim2.fromOffset(4,70),14)
		local summary=UI.Text(tile,"",UDim2.new(1,-8,0,42),UDim2.fromOffset(4,96),12)
		summary.Name="Boosts"
		watchBonuses(tile,player,crop,function()
			local price=bonusRank(player,crop,"Price")
			local yield=bonusRank(player,crop,"Yield")
			local harvest=bonusRank(player,crop,"Harvest")
			summary.Text="Sell price +"..FarmRebirth.PricePercent(price,Config.RebirthRules,crop).."%  •  Extra Yield +"..yield.."\nHarvests +"..harvest
			View.HighlightUpgrade(tile,bonusAvailable(player,crop,price,"Price") or bonusAvailable(player,crop,yield,"Yield") or bonusAvailable(player,crop,harvest,"Harvest"))
		end)
	end
end

function View.Sell(context,id)
	local player=context.Player
	local bag=player.FarmBag
	local tutorialSale=player:GetAttribute("FarmTutorial")==Tutorial.Sell
	local function saleCount(cropId)
		local count=bag["Produce:"..cropId].Value
		if tutorialSale then return cropId=="Wheat" and math.min(count,1) or 0 end
		return count
	end
	local globalRank=player:GetAttribute(Catalog.GlobalSaleAttribute) or 0
	local function quote(crop,count)
		local base=rate(player,crop)
		local price=coins(base)
		if globalRank>0 then
			local boosted=base*(1+Catalog.GlobalSalePercent(globalRank)/100)
			local compact=require(Shared.NumberFormat).Compact
			local function unitLabel(value)
				if value>=1000 then return "◉ "..compact(value,5) end
				return "◉ "..(string.format("%.3f",value):gsub("0+$",""):gsub("%.$",""))
			end
			price=unitLabel(base).." → "..unitLabel(boosted)
		end
		return price,Catalog.SaleAmount(base,count,globalRank)
	end
	local hint=UI.Text(context.Footer,"",UDim2.new(1,0,0,22),nil,13)
	local amount,total=0,0
	local function refreshHint()
		hint.Text=amount>0 and coins(total) or ""
	end
	local function commit()
		if id and amount<1 then return end
		context.Send("FarmSell",id or "All",id and amount or nil)
		if id then context.Navigate(nil) else context.Close() end
	end
	if id then
		local crop=Catalog.Crops[id]
		amount=saleCount(id)
		local row=UI.Row(context.Body,174)
		row.Name="SaleQuantity"
		row.BackgroundTransparency=1
		icon(row,crop,"FarmProduce",80)
		UI.Text(row,crop.Produce.." • Bag",UDim2.new(1,-16,0,32),UDim2.fromOffset(8,82),20)
		local controls=UI.Row(row,54)
		controls.Position=UDim2.fromOffset(8,118)
		controls.BackgroundTransparency=1
		local label=UI.Text(controls,"",UDim2.new(1,0,0,28))
		local button=UI.Button(context.Footer,"",UDim2.new(.68,-6,0,44),UDim2.new(.32,6,0,26),commit)
		button.Name="SellQuantity"
		UI.Button(context.Footer,"Close",UDim2.new(.32,-6,0,44),UDim2.fromOffset(0,26),function() context.Navigate(nil) end)
		UI.Slider(controls,function() return 0,saleCount(id),amount end,function(n)
			amount=n
			local each
			each,total=quote(crop,n)
			label.Text=n.." / "..saleCount(id).."  •  "..each.." each"
			button.Text="Sell "..n.."  •  "..coins(total)
			button.BackgroundColor3=n>0 and UI.Colors.Accent or UI.Colors.Row
			refreshHint()
		end,function() end)
	else
		local grid=context.Grid(156)
		for _,category in Catalog.Categories do
			for _,crop in Catalog.Order[category] do
				local n=saleCount(crop.Id)
				if n<1 then continue end
				local each,subtotal=quote(crop,n)
				amount+=n
				total+=subtotal
				local row=cropTile(grid,crop,"FarmProduce",78,function() context.Navigate(crop.Id) end)
				row.Name="SellCrop_"..crop.Id
				View.BindItemInfo(row,"Produce:"..crop.Id,context.Info)
				UI.Text(row,crop.Produce.."\n"..each.." each\n"..n.."  •  "..coins(subtotal),UDim2.new(1,-8,0,70),UDim2.fromOffset(4,82),13)
			end
		end
		if amount==0 then
			UI.Text(UI.Row(context.Body,52),"No crops in your Bag to sell.",UDim2.fromScale(1,1),nil,14)
		end
		local caption=tutorialSale and "Sell wheat" or "Sell All"
		local button=UI.Button(context.Footer,context.Touch and caption or caption.." [E]",UDim2.new(1,0,0,44),UDim2.fromOffset(0,26),commit)
		button.Name="SellButton"
		button.BackgroundColor3=amount>0 and UI.Colors.Accent or UI.Colors.Row
		UI.TutorialGlow(button,amount>0 and context.Player:GetAttribute("FarmTutorial")==Tutorial.Sell)
	end
	refreshHint()
	return commit
end

return View
