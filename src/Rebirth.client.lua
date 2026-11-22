local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(Shared.UI)
local Catalog=require(Shared.FarmCatalog)
local player=game.Players.LocalPlayer
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gold=Color3.fromRGB(238,201,126)
local gui=Instance.new("ScreenGui")
gui.Name="Rebirth"
gui.DisplayOrder=105
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local entry=UI.Button(gui,"Rebirth",UDim2.fromOffset(60,46),nil,nil)
entry.Name="OpenRebirth"
entry.AnchorPoint=Vector2.new(1,0)
entry.BackgroundColor3=Color3.fromRGB(49,69,66)
entry.TextColor3=gold
entry.TextSize=12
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
local list=UI.Scroll(card,UDim2.new(1,-32,1,-68),UDim2.fromOffset(16,55))
local title=UI.Text(card,"",UDim2.new(1,-68,0,38),UDim2.fromOffset(16,9),21)
title.Font=Enum.Font.GothamBold
title.TextColor3=gold
local page
local function close()
	page=nil
	backdrop.Visible=false
	player:SetAttribute("LocalGiftActive",false)
end
UI.Button(card,"×",UDim2.fromOffset(42,42),UDim2.new(1,-51,0,7),close).TextSize=28
local render
local function open(nextPage)
	page=nextPage
	backdrop.Visible=true
	player:SetAttribute("LocalGiftActive",true)
	list.CanvasPosition=Vector2.zero
	render()
end
local function row(caption,callback,height)
	local frame=UI.Row(list,height or 48)
	frame.LayoutOrder=#list:GetChildren()
	if callback then return UI.Button(frame,caption,UDim2.fromScale(1,1),nil,callback) end
	return UI.Text(frame,caption,UDim2.new(1,-16,1,0),UDim2.fromOffset(8,0),15)
end
render=function()
	if not page then return end
	UI.Clear(list)
	local tokens=player:GetAttribute("RebirthTokens") or 0
	local award=Catalog.RebirthTokens(math.max(0,cash.Value-(player:GetAttribute("FarmPaidCoins") or 0)))
	title.Text=page:upper()
	row(Catalog.FormatCoins(tokens).." Rebirth Tokens")
	if page=="Rebirth" then
		if award>0 then row("Rebirth for "..Catalog.FormatCoins(award).." tokens",function() open("Confirm Rebirth") end)
		else row("Reach ◉ 10m in earned coins to rebirth.") end
		row("Rebirth Shop",function() open("Rebirth Shop") end)
	elseif page=="Confirm Rebirth" then
		row("Start your farm over. Keep Gems, gem purchases, paid coins and sell bonuses.",nil,65)
		if award>0 then row("Confirm Rebirth  •  "..Catalog.FormatCoins(award).." tokens",function()
			Shared.ShopRequest:FireServer("FarmRebirth")
			open("Rebirth")
		end) end
		row("Cancel",function() open("Rebirth") end)
	elseif page=="Rebirth Shop" then
		row("‹ Rebirth",function() open("Rebirth") end)
		row("Grain Sell Price",function() open("Grain Sell Price") end)
		row("Fruit Sell Price",function() open("Fruit Sell Price") end)
	else
		row("‹ Rebirth Shop",function() open("Rebirth Shop") end)
		for _,crop in Catalog.Order[page=="Grain Sell Price" and "Grains" or "Saplings"] do
			local rank=player:GetAttribute("SellBonus_"..crop.Id) or 0
			local cost=Catalog.BonusCost(rank)
			row(rank>=60 and (crop.Produce.."  +"..(rank*10).."%  •  Maximum")
				or (crop.Produce.."  +"..(rank*10).."%  →  +"..((rank+1)*10).."%  •  "..Catalog.FormatCoins(cost).." tokens"),
				rank<60 and function() Shared.ShopRequest:FireServer("FarmBonus",crop.Id) end or nil)
		end
	end
end
entry.Activated:Connect(function()
	if page then close() return end
	for _,attr in {"LocalTutorialActive","LocalShopActive","LocalMerchantActive","LocalSettingsActive","LocalDailyActive"} do
		if player:GetAttribute(attr) then return end
	end
	open("Rebirth")
end)
UI.Responsive(gui,function(_,viewport)
	local layout=UI.HUDLayout(viewport)
	entry.Position,entry.Size=layout.ActionPosition,layout.ActionSize
	card.Size=UDim2.fromOffset(math.min(620,viewport.X-24),math.min(480,viewport.Y-35))
end)
player:GetAttributeChangedSignal("RebirthTokens"):Connect(render)
cash.Changed:Connect(function() if page=="Rebirth" or page=="Confirm Rebirth" then render() end end)
player.CharacterRemoving:Connect(close)
