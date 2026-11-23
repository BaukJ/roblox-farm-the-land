local TweenService=game:GetService("TweenService")
local player=game:GetService("Players").LocalPlayer
local shared=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(shared.UI)
local Catalog=require(shared.FarmCatalog)
local sale=shared:WaitForChild("FarmFarmerSale")

local gui=Instance.new("ScreenGui")
gui.Name="FarmerFeed"
gui.DisplayOrder=18
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")

local feed=Instance.new("Frame")
feed.Name="Sales"
feed.BackgroundTransparency=1
feed.Visible=false
feed.AnchorPoint=Vector2.new(0,.5)
feed.Position=UDim2.new(0,12,.5,0)
feed.Parent=gui
local layout=Instance.new("UIListLayout",feed)
layout.SortOrder=Enum.SortOrder.LayoutOrder
layout.Padding=UDim.new(0,3)
local title=UI.Text(feed,"Farmer Feed",UDim2.new(1,0,0,21),nil,13)
title.Font=Enum.Font.GothamBold
title.TextXAlignment=Enum.TextXAlignment.Left

UI.Responsive(gui,function(_,viewport)
	feed.Size=UDim2.fromOffset(math.clamp(viewport.X*.47,148,245),159)
end)

local messages={}
local sequence=0
local fade=TweenInfo.new(.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local function remove(row)
	local index=table.find(messages,row)
	if not index then return end
	table.remove(messages,index)
	row:Destroy()
	feed.Visible=#messages>0
end

sale.OnClientEvent:Connect(function(id,count,coins)
	local crop=Catalog.Crops[id]
	if not crop then return end
	if #messages==5 then remove(messages[1]) end
	sequence+=1
	local row=Instance.new("CanvasGroup")
	row.Name="Sale"
	row.Size=UDim2.new(1,0,0,24)
	row.BackgroundColor3=Color3.fromHex("15281B")
	row.BackgroundTransparency=.18
	row.LayoutOrder=sequence
	Instance.new("UICorner",row).CornerRadius=UDim.new(0,6)
	local caption=string.format("Sold %d %s, +%s coins",count,crop.Produce:lower(),Catalog.FormatCoins(coins))
	local label=UI.Text(row,caption,UDim2.new(1,-12,1,0),UDim2.fromOffset(6,0),13)
	label.Name="Message"
	label.TextScaled=true
	label.TextWrapped=false
	label.TextXAlignment=Enum.TextXAlignment.Left
	label.TextColor3=Color3.fromHex("ADE594")
	local limit=Instance.new("UITextSizeConstraint",label)
	limit.MaxTextSize=13
	table.insert(messages,row)
	row.Parent=feed
	feed.Visible=true
	task.delay(5,function()
		if not row.Parent then return end
		local tween=TweenService:Create(row,fade,{GroupTransparency=1})
		tween.Completed:Once(function()
			tween:Destroy()
			remove(row)
		end)
		tween:Play()
	end)
end)
