local TweenService=game:GetService("TweenService")
local player=game:GetService("Players").LocalPlayer
local shared=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(shared.UI)
local Catalog=require(shared.FarmCatalog)
local sale=shared:WaitForChild("FarmFarmerSale")
local salary=shared:WaitForChild("FarmFarmerSalary")
local depleted=shared:WaitForChild("FarmFarmerDepleted")

local gui=Instance.new("ScreenGui")
gui.Name="FarmerFeed"
gui.DisplayOrder=18
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")

local feed=Instance.new("Frame")
feed.Name="Sales"
feed.BackgroundTransparency=1
feed.Visible=false
feed.Position=UDim2.fromOffset(12,8)
feed.Parent=gui
local layout=Instance.new("UIListLayout",feed)
layout.SortOrder=Enum.SortOrder.LayoutOrder
layout.Padding=UDim.new(0,3)
local title=UI.Text(feed,"Farmer Feed",UDim2.new(1,0,0,21),nil,13)
title.Font=Enum.Font.GothamBold
title.TextXAlignment=Enum.TextXAlignment.Left

UI.Responsive(gui,function(_,viewport)
	feed.Size=UDim2.fromOffset(math.clamp(viewport.X*.47,148,245),159)
	feed.Position=UDim2.fromOffset(12,UI.HUDLayout(viewport).FeedY)
end)

local messages={}
local sequence=0
local strikeRow
local fadeDuration=.3
local fade=TweenInfo.new(fadeDuration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local function refreshVisibility() feed.Visible=#messages>0 or strikeRow~=nil end
local function remove(row)
	local index=table.find(messages,row)
	if not index then return end
	table.remove(messages,index)
	row:Destroy()
	refreshVisibility()
end

local function addMessage(caption,color,duration)
	if #messages==5 then remove(messages[1]) end
	sequence+=1
	local row=Instance.new("CanvasGroup")
	row.Name="Sale"
	row.Size=UDim2.new(1,0,0,24)
	row.BackgroundColor3=Color3.fromHex(color=="Orange" and "392D1B" or "15281B")
	row.BackgroundTransparency=.18
	row.LayoutOrder=sequence+1
	Instance.new("UICorner",row).CornerRadius=UDim.new(0,6)
	local label=UI.Text(row,caption,UDim2.new(1,-12,1,0),UDim2.fromOffset(6,0),13)
	label.Name="Message"
	label.TextScaled=true
	label.TextWrapped=false
	label.TextXAlignment=Enum.TextXAlignment.Left
	label.TextColor3=Color3.fromHex(color=="Orange" and "F6B14A" or "ADE594")
	local limit=Instance.new("UITextSizeConstraint",label)
	limit.MaxTextSize=13
	table.insert(messages,row)
	row.Parent=feed
	refreshVisibility()
	task.delay(math.max(0,(duration or 10)-fadeDuration),function()
		if not row.Parent then return end
		local tween=TweenService:Create(row,fade,{GroupTransparency=1})
		tween.Completed:Once(function()
			tween:Destroy()
			remove(row)
	end)
		tween:Play()
	end)
end

sale.OnClientEvent:Connect(function(items,coins,candy)
	local sold={}
	for _,item in items do
		table.insert(sold,string.format("%d %s",item.Count,item.Name))
	end
	if #sold==0 then
		if candy>0 then addMessage("Collected "..Catalog.FormatCoins(candy).." candy canes","Green") end
		return
	end
	local caption="Sold "..table.concat(sold," + ")..", +◉ "..Catalog.FormatCoins(coins)
	if candy>0 then caption..=" + "..Catalog.FormatCoins(candy).." candy canes" end
	addMessage(caption,"Green")
end)

depleted.OnClientEvent:Connect(function(cropName)
	if type(cropName)=="string" and cropName~="" then
		addMessage("Crop depleted: "..cropName,"Orange")
	end
end)

salary.OnClientEvent:Connect(function(action,amount)
	if action=="Paid" then
		addMessage("Farmer salary, - ◉ "..Catalog.FormatCoins(amount),"Orange",30)
	end
end)

local function updateStrike()
	local striking=player:GetAttribute("FarmersOnStrike")==true
	if striking and not strikeRow then
		strikeRow=Instance.new("CanvasGroup")
		strikeRow.Name="Strike"
		strikeRow.Size=UDim2.new(1,0,0,30)
		strikeRow.BackgroundColor3=Color3.fromHex("4A2421")
		strikeRow.BackgroundTransparency=.08
		strikeRow.LayoutOrder=1
		Instance.new("UICorner",strikeRow).CornerRadius=UDim.new(0,6)
		local label=UI.Text(strikeRow,"Farmers on strike, not enough money",UDim2.new(1,-12,1,0),UDim2.fromOffset(6,0),14)
		label.Name="Message";label.TextScaled=true;label.TextXAlignment=Enum.TextXAlignment.Left;label.TextColor3=Color3.fromHex("F46F69")
		local limit=Instance.new("UITextSizeConstraint",label);limit.MaxTextSize=14
		strikeRow.Parent=feed
	elseif not striking and strikeRow then
		strikeRow:Destroy();strikeRow=nil
	end
	refreshVisibility()
end
player:GetAttributeChangedSignal("FarmersOnStrike"):Connect(updateStrike)
updateStrike()
