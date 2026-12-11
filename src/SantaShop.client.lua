local player=game:GetService("Players").LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining:WaitForChild("UI"))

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

local card=Instance.new("Frame")
card.AnchorPoint=Vector2.new(.5,.5)
card.Position=UDim2.fromScale(.5,.5)
card.Size=UDim2.new(1,-24,0,296)
card.BackgroundColor3=Color3.fromRGB(23,52,59)
card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local limit=Instance.new("UISizeConstraint",card)
limit.MaxSize=Vector2.new(380,296)
local scale=Instance.new("UIScale",card)
local function fit()
	if shade.AbsoluteSize.Y>0 then scale.Scale=math.min(1,math.max(.1,(shade.AbsoluteSize.Y-20)/296)) end
end
shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
local rim=Instance.new("UIStroke",card)
rim.Thickness=2
rim.Color=Color3.fromRGB(233,198,124)

local title=UI.Text(card,"Santa's Winter Shop",UDim2.new(1,-28,0,32),UDim2.fromOffset(14,12),22)
title.Font=Enum.Font.GothamBold
title.TextColor3=rim.Color
local snowflake=UI.Text(card,"❄",UDim2.fromOffset(62,62),UDim2.new(.5,-31,0,48),48)
snowflake.Font=Enum.Font.GothamBlack
snowflake.TextColor3=Color3.fromRGB(212,239,255)
local offer=UI.Text(card,"A snowfall for your whole field",UDim2.new(1,-30,0,27),UDim2.fromOffset(15,116),18)
offer.Font=Enum.Font.GothamBold
local details=UI.Text(card,"For 5 minutes, every growing crop gets the Christmas watering can's snow and growth boost.",UDim2.new(1,-36,0,48),UDim2.fromOffset(18,145),14)
local balance=UI.Text(card,"",UDim2.new(1,-24,0,23),UDim2.fromOffset(12,196),14)
balance.TextColor3=Color3.fromRGB(255,225,160)
local status=UI.Text(card,"",UDim2.new(1,-28,0,24),UDim2.fromOffset(14,220),13)
status.TextColor3=Color3.fromRGB(255,198,171)
local buy=UI.Button(card,"Make it snow · 1,000 candy canes",UDim2.new(.68,-20,0,42),UDim2.new(0,14,1,-54))
buy.BackgroundColor3=Color3.fromRGB(132,42,50)
local close=UI.Button(card,"Close",UDim2.new(.32,-14,0,42),UDim2.new(.68,0,1,-54))

local function commas(value)
	local text=tostring(math.max(0,math.floor(tonumber(value) or 0)))
	local reversed=text:reverse():gsub("(%d%d%d)","%1,"):reverse()
	return reversed:gsub("^,","")
end
local function updateBalance(value)
	balance.Text=commas(value or player:GetAttribute("CandyCanes")).." candy canes"
end
updateBalance()
player:GetAttributeChangedSignal("CandyCanes"):Connect(function() updateBalance() end)

local function show(value)
	gui.Enabled=value
	player:SetAttribute("LocalSantaShopActive",value)
end
close.Activated:Connect(function()
	show(false)
	mining.GameRequest:FireServer("SantaFarmClose")
end)
buy.Activated:Connect(function()
	if not buy.Active then return end
	status.Text=""
	buy.Active=false
	mining.GameRequest:FireServer("SantaSnowfall")
end)

mining.Feedback.OnClientEvent:Connect(function(message,cue,payload)
	if cue~="SantaFarm" or typeof(payload)~="table" then return end
	if payload.Balance~=nil then updateBalance(payload.Balance) end
	if payload.Phase=="Close" then
		show(false)
		return
	elseif payload.Phase=="Open" then
		status.Text=""
		buy.Active=true
		buy.Text="Make it snow · "..commas(payload.Price or 1000).." candy canes"
		show(true)
	elseif payload.Phase=="Traveling" then
		status.Text="Santa is on his way to your farm…"
		buy.Active=false
	elseif payload.Phase=="Complete" then
		status.Text=message
		buy.Text="Snowfall delivered"
		buy.Active=false
	elseif payload.Phase=="Error" then
		if gui.Enabled then status.Text=message;buy.Active=true end
	end
end)
player.CharacterRemoving:Connect(function() show(false) end)
