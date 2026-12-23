local Players=game:GetService("Players")
local player=Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining:WaitForChild("UI"))
local Config=require(mining:WaitForChild("Config"))

local gui=Instance.new("ScreenGui")
gui.Name="Santa's snowfall shop"
gui.DisplayOrder=83
gui.ResetOnSpawn=false
gui.Enabled=false
gui.Parent=player:WaitForChild("PlayerGui")

local shade=Instance.new("Frame")
shade.Size=UDim2.fromScale(1,1)
shade.BackgroundColor3=Color3.fromRGB(9,19,30)
shade.BackgroundTransparency=.42
shade.BorderSizePixel=0
shade.Active=true
shade.Parent=gui

local gold=Color3.fromRGB(237,190,70)
local dark=Color3.fromRGB(38,51,54)
local main=Instance.new("Frame")
main.Name="Field choices"
main.AnchorPoint=Vector2.new(.5,.5)
main.Position=UDim2.fromScale(.5,.5)
main.Size=UDim2.new(1,-24,0,336)
main.BackgroundColor3=Color3.fromRGB(23,52,59)
main.Parent=shade
Instance.new("UICorner",main).CornerRadius=UDim.new(0,18)
local mainLimit=Instance.new("UISizeConstraint",main)
mainLimit.MaxSize=Vector2.new(420,336)
local scale=Instance.new("UIScale",main)
local rim=Instance.new("UIStroke",main)
rim.Thickness=2
rim.Color=Color3.fromRGB(233,198,124)

local friends=Instance.new("Frame")
friends.Name="Choose another field"
friends.AnchorPoint=Vector2.new(.5,.5)
friends.Position=UDim2.fromScale(.5,.5)
friends.Size=UDim2.new(1,-24,0,336)
friends.BackgroundColor3=main.BackgroundColor3
friends.Visible=false
friends.Parent=shade
Instance.new("UICorner",friends).CornerRadius=UDim.new(0,18)
local friendLimit=Instance.new("UISizeConstraint",friends)
friendLimit.MaxSize=Vector2.new(420,336)
local friendScale=Instance.new("UIScale",friends)
local friendRim=Instance.new("UIStroke",friends)
friendRim.Thickness=2
friendRim.Color=rim.Color

local function fit()
	if shade.AbsoluteSize.Y>0 then
		local value=math.min(1,math.max(.1,(shade.AbsoluteSize.Y-20)/336))
		scale.Scale=value
		friendScale.Scale=value
	end
end
shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

local title=UI.Text(main,"Santa's Winter Shop",UDim2.new(1,-28,0,32),UDim2.fromOffset(14,10),22)
title.Font=Enum.Font.GothamBold
title.TextColor3=rim.Color
local snowflake=UI.Text(main,"❄",UDim2.fromOffset(48,48),UDim2.new(.5,-24,0,43),38)
snowflake.Font=Enum.Font.GothamBlack
snowflake.TextColor3=Color3.fromRGB(212,239,255)
local offer=UI.Text(main,"Choose where Santa should go",UDim2.new(1,-30,0,24),UDim2.fromOffset(15,94),17)
offer.Font=Enum.Font.GothamBold
local details=UI.Text(main,"He reaches the field in 10 seconds. The snowfall boosts all crops for 5 minutes.",UDim2.new(1,-36,0,38),UDim2.fromOffset(18,120),13)
details.TextWrapped=true
local balance=UI.Text(main,"",UDim2.new(1,-24,0,20),UDim2.fromOffset(12,163),13)
balance.TextColor3=Color3.fromRGB(255,225,160)
local status=UI.Text(main,"",UDim2.new(1,-28,0,23),UDim2.fromOffset(14,186),13)
status.TextColor3=Color3.fromRGB(255,198,171)

local function commas(value)
	local text=tostring(math.max(0,math.floor(tonumber(value) or 0)))
	local reversed=text:reverse():gsub("(%d%d%d)","%1,"):reverse()
	return reversed:gsub("^,","")
end
local function shortPrice(value)
	if value>=1000 and value%1000==0 then return tostring(value/1000).."k" end
	return commas(value)
end
local function updateBalance(value)
	balance.Text="Candy canes: "..commas(value or player:GetAttribute("CandyCanes"))
end

local function optionButton(name,text,amount,position)
	local button=UI.Button(main,"",UDim2.new(.5,-18,0,50),position)
	button.Name=name
	button.BackgroundColor3=gold
	button.TextColor3=dark
	button.AutoButtonColor=true
	local label=UI.Text(button,text,UDim2.new(0,84,1,0),UDim2.fromOffset(6,0),13)
	label.Font=Enum.Font.GothamBold
	label.TextColor3=dark
	label.TextXAlignment=Enum.TextXAlignment.Left
	label.TextWrapped=false
	label.TextScaled=true
	local labelLimit=Instance.new("UITextSizeConstraint",label)
	labelLimit.MinTextSize=9
	labelLimit.MaxTextSize=13
	local icon=UI.Preview(button,"CandyCane",gold)
	icon.Active=false
	local price=UI.Text(button,shortPrice(amount),UDim2.new(0,42,1,0),UDim2.new(1,-46,0,0),14)
	price.Font=Enum.Font.GothamBlack
	price.TextColor3=dark
	price.TextWrapped=false
	local function layout()
		local width=button.AbsoluteSize.X
		if width<1 then return end
		local priceWidth=math.clamp(width*.24,32,42)
		local iconSize=math.clamp(width*.17,22,30)
		local priceX=width-priceWidth-4
		local iconX=priceX-iconSize-1
		label.Size=UDim2.new(0,math.max(38,iconX-13),1,0)
		icon.Size=UDim2.fromOffset(iconSize,34)
		icon.Position=UDim2.new(0,iconX,.5,-17)
		price.Size=UDim2.new(0,priceWidth,1,0)
		price.Position=UDim2.new(0,priceX,0,0)
	end
	button:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	task.defer(layout)
	return button
end

local myField=optionButton("My Field","My Field",Config.SantaSnowfall.CandyCanes,UDim2.new(0,12,0,218))
local friendsField=optionButton("Friends Field","Friends Field",Config.SantaSnowfall.FriendCandyCanes,UDim2.new(.5,6,0,218))
local close=UI.Button(main,"Close",UDim2.new(.48,0,0,36),UDim2.new(.26,0,0,281))

local friendTitle=UI.Text(friends,"Friends Field",UDim2.new(1,-28,0,32),UDim2.fromOffset(14,10),22)
friendTitle.Font=Enum.Font.GothamBold
friendTitle.TextColor3=rim.Color
local friendHelp=UI.Text(friends,"Choose another player in this server",UDim2.new(1,-28,0,22),UDim2.fromOffset(14,46),14)
local friendStatus=UI.Text(friends,"",UDim2.new(1,-28,0,22),UDim2.fromOffset(14,270),13)
friendStatus.TextColor3=Color3.fromRGB(255,198,171)
local list=Instance.new("ScrollingFrame")
list.Name="Players"
list.Size=UDim2.new(1,-24,0,208)
list.Position=UDim2.fromOffset(12,74)
list.BackgroundTransparency=1
list.BorderSizePixel=0
list.ScrollBarThickness=5
list.AutomaticCanvasSize=Enum.AutomaticSize.Y
list.CanvasSize=UDim2.new()
list.Parent=friends
local layout=Instance.new("UIListLayout",list)
layout.Padding=UDim.new(0,6)
layout.SortOrder=Enum.SortOrder.LayoutOrder
local empty=UI.Text(friends,"No other players are in this server.",UDim2.new(1,-32,0,46),UDim2.fromOffset(16,145),15)
empty.Visible=false
local friendClose=UI.Button(friends,"Close",UDim2.new(.48,0,0,36),UDim2.new(.26,0,0,292))

local function show(view)
	gui.Enabled=view~=nil
	main.Visible=view=="Main"
	friends.Visible=view=="Friends"
	player:SetAttribute("LocalSantaShopActive",gui.Enabled)
end
local function closeShop()
	show(nil)
	mining.GameRequest:FireServer("SantaFarmClose")
end
close.Activated:Connect(closeShop)
friendClose.Activated:Connect(closeShop)
local returnMode=false
local renderPlayers

local function chooseMyField()
	if not myField.Active then return end
	status.Text="Ordering your snowfall…"
	myField.Active=false
	friendsField.Active=false
	mining.GameRequest:FireServer("SantaSnowfall")
end
myField.Activated:Connect(chooseMyField)
friendsField.Activated:Connect(function()
	if not friendsField.Active then return end
	renderPlayers()
	show("Friends")
	status.Text=""
end)

renderPlayers=function()
	for _,child in list:GetChildren() do if child~=layout then child:Destroy() end end
	list.CanvasPosition=Vector2.zero
	local choices={}
	for _,other in Players:GetPlayers() do
		if other~=player then table.insert(choices,other) end
	end
	table.sort(choices,function(a,b)
		local left=a.DisplayName:lower();local right=b.DisplayName:lower()
		return left==right and a.Name:lower()<b.Name:lower() or left<right
	end)
	empty.Visible=#choices==0
	for index,target in choices do
		local row=UI.Button(list,"",UDim2.new(1,-8,0,54),nil,function()
			if not friendsField.Active then return end
			if not returnMode then show("Main") else friends.Visible=false;gui.Enabled=false;player:SetAttribute("LocalSantaShopActive",false) end
			status.Text="Ordering snowfall for "..target.DisplayName.."…"
			myField.Active=false
			friendsField.Active=false
			mining.GameRequest:FireServer("SantaSnowfall",target.UserId)
		end)
		row.Name="Field_"..target.UserId
		row.LayoutOrder=index
		row.BackgroundColor3=gold
		row.TextColor3=dark
		local name=UI.Text(row,target.DisplayName,UDim2.new(1,-104,0,21),UDim2.fromOffset(10,4),15)
		name.Font=Enum.Font.GothamBold
		name.TextColor3=dark
		name.TextXAlignment=Enum.TextXAlignment.Left
		name.TextWrapped=false
		local username=UI.Text(row,"@"..target.Name,UDim2.new(1,-104,0,17),UDim2.fromOffset(10,28),11)
		username.TextColor3=dark
		username.TextXAlignment=Enum.TextXAlignment.Left
		username.TextWrapped=false
		local icon=UI.Preview(row,"CandyCane",gold)
		icon.Size=UDim2.fromOffset(30,34)
		icon.Position=UDim2.new(1,-82,.5,-17)
		icon.Active=false
		local price=UI.Text(row,shortPrice(Config.SantaSnowfall.FriendCandyCanes),UDim2.new(0,46,1,0),UDim2.new(1,-50,0,0),14)
		price.Font=Enum.Font.GothamBlack
		price.TextColor3=dark
		price.TextWrapped=false
	end
end
renderPlayers()
Players.PlayerAdded:Connect(function() if friends.Visible then renderPlayers() end end)
Players.PlayerRemoving:Connect(function() if friends.Visible then task.defer(renderPlayers) end end)

updateBalance()
player:GetAttributeChangedSignal("CandyCanes"):Connect(function() updateBalance() end)

local noticeGui=Instance.new("ScreenGui")
noticeGui.Name="Snowfall invitation"
noticeGui.ResetOnSpawn=false
noticeGui.DisplayOrder=90
noticeGui.Parent=player:WaitForChild("PlayerGui")
local notice=UI.Button(noticeGui,"",UDim2.new(1,-32,0,48),UDim2.new(.5,0,0,72))
notice.AnchorPoint=Vector2.new(.5,0)
Instance.new("UISizeConstraint",notice).MaxSize=Vector2.new(470,48)
notice.TextWrapped=true
notice.Visible=false
local noticeRevision=0
notice.Activated:Connect(function()
	notice.Visible=false
	mining.GameRequest:FireServer("SantaFarmReturnOpen")
end)

mining.Feedback.OnClientEvent:Connect(function(message,cue,payload)
	if cue=="SantaGift" and typeof(payload)=="table" and payload.Phase=="ReturnNotice" then
		noticeRevision+=1
		local revision=noticeRevision
		notice.Text=message
		notice.Visible=true
		task.delay(15,function() if revision==noticeRevision then notice.Visible=false end end)
		return
	end
	if cue~="SantaFarm" or typeof(payload)~="table" then return end
	if payload.Balance~=nil then updateBalance(payload.Balance) end
	if payload.Phase=="Close" then
		show(nil)
	elseif payload.Phase=="Open" then
		returnMode=false
		status.Text=""
		myField.Active=true
		friendsField.Active=true
		show("Main")
	elseif payload.Phase=="ReturnOpen" then
		returnMode=true
		myField.Active=true
		friendsField.Active=true
		status.Text=""
		friendStatus.Text=""
		renderPlayers()
		show("Friends")
	elseif payload.Phase=="Traveling" then
		show(nil)
	elseif payload.Phase=="Error" and (payload.BuyerUserId==nil or payload.BuyerUserId==player.UserId) then
		status.Text=message
		myField.Active=true
		friendsField.Active=true
		updateBalance()
		if returnMode then friendStatus.Text=message;renderPlayers();show("Friends") else show("Main") end
	elseif payload.Phase=="Complete" and payload.BuyerUserId==player.UserId and gui.Enabled then
		status.Text=message
	end
end)
player.CharacterRemoving:Connect(function() show(nil) end)
