local Shared=game.ReplicatedStorage.Mining
local UI=require(Shared.UI)
local Catalog=require(Shared.FarmCatalog)
local Farmers=require(Shared.FarmerCatalog)
local View={}
View.CategoryIcons={Grains="FarmSeedSack",Bushes="FarmBush",Saplings="FarmTree",Farmers="FarmFarmer"}
local categoryNames={Grains="Bags of Grain seeds",Bushes="Bushes",Saplings="Saplings"}

local function icon(row,crop,kind,size)
	local isGrain=crop.Category=="Grains"
	local image=UI.Preview(row,isGrain and "FarmGrainHead" or kind,Color3.fromHex(crop.Color),isGrain and crop.Id or crop.Category)
	image.Size=UDim2.fromOffset(size,size)
	image.Position=UDim2.new(.5,-size/2,0,4)
	return image
end
local function coins(amount)
	return "◉ "..Catalog.FormatCoins(amount)
end
local function rate(player,crop)
	return Catalog.UnitPrice(crop,player:GetAttribute("SellBonus_"..crop.Id))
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
	if seconds<60 then return seconds.."s" end
	local minutes,remainder=math.floor(seconds/60),seconds%60
	return minutes.."m"..(remainder>0 and " "..remainder.."s" or "")
end

function View.Details(parent,player,crop,buy,close)
	local shade=Instance.new("TextButton")
	shade.Name="CropDetails"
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

	local tree=crop.Category=="Saplings"
	local bush=crop.Category=="Bushes"
	local hero=Instance.new("Frame",card)
	hero.Size=UDim2.fromOffset(78,68)
	hero.Position=UDim2.fromOffset(16,14)
	hero.BackgroundColor3=Color3.fromHex("334D48")
	Instance.new("UICorner",hero).CornerRadius=UDim.new(0,10)
	icon(hero,crop,"FarmSeed",60)
	local name=UI.Text(card,crop.Produce,UDim2.new(1,-158,0,37),UDim2.fromOffset(108,15),24)
	name.Font=Enum.Font.GothamBold
	name.TextXAlignment=Enum.TextXAlignment.Left
	local subtitle=UI.Text(card,tree and "Sapling" or bush and "Bush" or "Grain",UDim2.new(1,-158,0,22),UDim2.fromOffset(108,51),14)
	subtitle.TextXAlignment=Enum.TextXAlignment.Left
	subtitle.TextColor3=Color3.fromHex("D7BE96")
	UI.Button(card,"×",UDim2.fromOffset(38,36),UDim2.new(1,-50,0,14),close).Name="CloseCropDetails"

	local stats=Instance.new("Frame",card)
	stats.Name="Stats"
	stats.BackgroundTransparency=1
	stats.Size=UDim2.new(1,-32,0,200)
	stats.Position=UDim2.fromOffset(16,94)
	local grid=Instance.new("UIGridLayout",stats)
	grid.CellSize=UDim2.new(.5,-4,0,58)
	grid.CellPadding=UDim2.fromOffset(8,8)
	grid.SortOrder=Enum.SortOrder.LayoutOrder
	local sellValue,yieldValue
	for index,stat in {
		{"⌛","Grow time",duration(crop.Grow),"83BD8E"},
		{"◷","Ripen time",duration(crop.Ripen),"E8BA68"},
		{"✦","Yield",tostring(Catalog.Yield(crop,player:GetAttribute("YieldBonus_"..crop.Id))),"96C8A5"},
		{"↻","Harvests",tostring(crop.Harvests),"B7CBDD"},
		{"◉","Sell each",coins(rate(player,crop)),"EDC576"},
		{"▦","Plots needed",tree and "3 × 3" or bush and "2 × 2" or "1","D3B89A"},
	} do
		local tile=UI.Row(stats,58)
		tile.Name=stat[2]
		tile.LayoutOrder=index
		tile.BackgroundColor3=Color3.fromHex("304749")
		local badge=UI.Text(tile,stat[1],UDim2.fromOffset(34,34),UDim2.fromOffset(8,12),20)
		badge.Name="StatIcon"
		badge.BackgroundColor3=Color3.fromHex("223638")
		badge.BackgroundTransparency=0
		badge.TextColor3=Color3.fromHex(stat[4])
		Instance.new("UICorner",badge).CornerRadius=UDim.new(0,8)
		local label=UI.Text(tile,stat[2],UDim2.new(1,-52,0,17),UDim2.fromOffset(48,8),12)
		label.TextXAlignment=Enum.TextXAlignment.Left
		label.TextColor3=Color3.fromHex("C9D8CF")
		local value=UI.Text(tile,stat[3],UDim2.new(1,-52,0,24),UDim2.fromOffset(48,24),16)
		value.Name="Value"
		value.Font=Enum.Font.GothamBold
		value.TextXAlignment=Enum.TextXAlignment.Left
		if index==3 then yieldValue=value end
		if index==5 then sellValue=value end
	end
	local note=UI.Text(card,bush and "Needs four empty plots on the same level." or tree and "Needs an empty block of owned dirt." or "Harvested grain can be sold or replanted.",
		UDim2.new(1,-32,0,30),UDim2.fromOffset(16,286),13)
	note.TextColor3=Color3.fromHex("C9D8CF")
	if buy then
		local button=UI.Button(card,"Buy  •  "..coins(crop.Price),UDim2.new(1,-32,0,40),UDim2.fromOffset(16,325),buy)
		button.Name="BuyCrop"
		button.BackgroundColor3=UI.Colors.Accent
	end
	local scale=Instance.new("UIScale",card)
	local height=buy and 381 or 326
	local function resize()
		local viewport=shade.AbsoluteSize
		if viewport.X<1 or viewport.Y<1 then return end
		card.Size=UDim2.fromOffset(math.clamp(viewport.X-32,282,500),height)
		scale.Scale=math.min(1,(viewport.X-20)/282,(viewport.Y-24)/height)
	end
	local resized=shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	local bonusChanged=player:GetAttributeChangedSignal("SellBonus_"..crop.Id):Connect(function()
		sellValue.Text=coins(rate(player,crop))
	end)
	local yieldChanged=player:GetAttributeChangedSignal("YieldBonus_"..crop.Id):Connect(function()
		yieldValue.Text=tostring(Catalog.Yield(crop,player:GetAttribute("YieldBonus_"..crop.Id)))
	end)
	shade.Destroying:Once(function() resized:Disconnect();bonusChanged:Disconnect();yieldChanged:Disconnect() end)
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

function View.Shop(context,page)
	local function jump(label,dest,height)
		local row=UI.Row(context.Body,height or 56)
		return UI.Button(row,label,UDim2.fromScale(1,1),nil,function() context.Navigate(dest) end)
	end
	if not page then
		local function categoryButton(category)
			local iconKind=View.CategoryIcons[category]
			local button=jump("",category,74)
			button.Name=category
			local art=UI.Preview(button,iconKind)
			art.Name=iconKind
			art.Size=UDim2.fromOffset(68,68)
			art.Position=UDim2.fromOffset(8,3)
			local label=UI.Text(button,categoryNames[category],UDim2.new(1,-90,1,0),UDim2.fromOffset(84,0),16)
			label.TextXAlignment=Enum.TextXAlignment.Left
			return button
		end
		local grains=categoryButton("Grains")
		UI.TutorialGlow(grains,context.Player:GetAttribute("FarmTutorial")==1)
		categoryButton("Bushes")
		categoryButton("Saplings")
		return
	end
	jump("‹ Shop",nil)
	local grid=context.Grid(144)
	for _,crop in Catalog.Order[page] do
		local row=cropTile(grid,crop,"FarmSeed",70,function() context.Send("FarmSeed",crop.Id) end)
		row.Name="Seed_"..crop.Id
		UI.Text(row,crop.Produce.."\n"..coins(crop.Price),UDim2.new(1,-8,0,62),UDim2.fromOffset(4,73),14)
		View.InfoButton(row,function() context.Info(crop) end)
		UI.TutorialGlow(row,crop.Id=="Wheat" and context.Player:GetAttribute("FarmTutorial")==1)
		context.Watch(function()
			row.BackgroundColor3=context.Player.leaderstats.Cash.Value>=crop.Price and UI.Colors.Row or Color3.fromRGB(56,61,68)
		end)
	end
end

function View.Farmers(body,player,send,watch)
	local function caption(text,height)
		local row=UI.Row(body,height)
		UI.Text(row,text,UDim2.new(1,-20,1,0),UDim2.fromOffset(10,0),15)
	end
	if (player:GetAttribute("Rebirths") or 0)<1 then
		caption("Rebirth once to unlock Farmers.",64)
		return
	end
	local rank=player:GetAttribute("FarmerRank") or 0
	caption((rank+1).." active farmer limit • Your fastest hires work first.",50)
	local green=Color3.fromHex("416B49")
	local red=Color3.fromHex("824643")
	local grey=Color3.fromHex("4C5152")
	for _,offer in Farmers.Order do
		local row=UI.Row(body,68)
		UI.Text(row,offer.Name.."\nSpeed "..offer.Speed,UDim2.new(.40,-10,1,0),UDim2.fromOffset(8,0),14)
		local hire=UI.Button(row,"",UDim2.new(.34,-6,1,-12),UDim2.new(.40,0,0,6),function()
			send("FarmFarmerBuy",offer.Id)
		end)
		hire.Name="Hire_"..offer.Id
		hire.TextSize=13
		local fire=UI.Button(row,"Fire",UDim2.new(.26,-8,1,-12),UDim2.new(.74,0,0,6),function()
			send("FarmFarmerFire",offer.Id)
		end)
		fire.Name="Fire_"..offer.Id
		watch(function()
			local hired=player:GetAttribute("FarmerOwned_"..offer.Id)==true
			local count=player:GetAttribute("FarmersHired") or 0
			local hasSlot=count<1+rank
			local canHire=not hired and hasSlot and player.leaderstats.Cash.Value>=offer.Price
			local canFire=hired and count>1
			hire.Text=hired and "Hired" or "Hire\n"..coins(offer.Price)
			hire.Interactable=canHire
			hire.AutoButtonColor=canHire
			hire.BackgroundColor3=hired and grey or canHire and green or red
			fire.Interactable=canFire
			fire.AutoButtonColor=canFire
			fire.BackgroundColor3=canFire and red or grey
		end)
	end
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

function View.CropBonuses(body,player,category,buy)
	local grid=UI.ShopGrid(body,176)
	grid.LayoutOrder=#body:GetChildren()
	for _,crop in Catalog.Order[category] do
		local tile=UI.Row(grid,176)
		tile.Name="Bonus_"..crop.Id
		tile.LayoutOrder=#grid:GetChildren()
		icon(tile,crop,"FarmProduce",64)
		UI.Text(tile,crop.Produce,UDim2.new(1,-8,0,26),UDim2.fromOffset(4,70),14)
		for i,kind in {"Price","Yield"} do
			local button=UI.Button(tile,"",UDim2.new(.5,-7,0,65),UDim2.new((i-1)*.5, i==1 and 5 or 2,0,103),function()
				buy(crop.Id,kind)
			end)
			button.Name=kind
			button.TextSize=12
			local attribute=Catalog.BonusAttributes[kind]..crop.Id
			local function update()
				local rank=player:GetAttribute(attribute) or 0
				local cost=Catalog.BonusCost(rank,kind)
				local maxed=rank>=Catalog.BonusMaxRank
				local affordable=not maxed and (player:GetAttribute("RebirthTokens") or 0)>=cost
				local current=kind=="Price" and (rank*10).. "%" or (rank==0 and "0" or "+"..rank)
				button.Text=kind.."\n"..current.."\n"..(maxed and "Max" or Catalog.FormatCoins(cost).." tokens")
				View.HighlightUpgrade(button,affordable)
				button.Interactable=affordable
				button.AutoButtonColor=affordable
			end
			local rankConnection=player:GetAttributeChangedSignal(attribute):Connect(update)
			local tokenConnection=player:GetAttributeChangedSignal("RebirthTokens"):Connect(update)
			button.Destroying:Once(function() rankConnection:Disconnect();tokenConnection:Disconnect() end)
			update()
		end
	end
end

function View.Sell(context,id)
	local bag=context.Player.FarmBag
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
		local stock=bag["Produce:"..id]
		amount=stock.Value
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
		UI.Slider(controls,function() return 0,stock.Value,amount end,function(n)
			amount=n
			local each=rate(context.Player,crop)
			total=n*each
			label.Text=n.." / "..stock.Value.."  •  "..coins(each).." each"
			button.Text="Sell "..n.."  •  "..coins(total)
			button.BackgroundColor3=n>0 and UI.Colors.Accent or UI.Colors.Row
			refreshHint()
		end,function() end)
	else
		local grid=context.Grid(156)
		for _,category in Catalog.Categories do
			for _,crop in Catalog.Order[category] do
				local n=bag["Produce:"..crop.Id].Value
				if n<1 then continue end
				local each=rate(context.Player,crop)
				amount+=n
				total+=n*each
				local row=UI.Button(grid,"",UDim2.new(),nil,function() context.Navigate(crop.Id) end)
				row.Name="SellCrop_"..crop.Id
				row.LayoutOrder=#grid:GetChildren()
				icon(row,crop,"FarmProduce",78)
				UI.Text(row,crop.Produce.."  •  "..coins(each).." each\n"..n.."  •  "..coins(each*n),UDim2.new(1,-8,0,70),UDim2.fromOffset(4,82),13)
			end
		end
		if amount==0 then
			UI.Text(UI.Row(context.Body,52),"No crops in your Bag to sell.",UDim2.fromScale(1,1),nil,14)
		end
		local button=UI.Button(context.Footer,context.Touch and "Sell All" or "Sell All [E]",UDim2.new(1,0,0,44),UDim2.fromOffset(0,26),commit)
		button.Name="SellButton"
		button.BackgroundColor3=amount>0 and UI.Colors.Accent or UI.Colors.Row
		UI.TutorialGlow(button,amount>0 and context.Player:GetAttribute("FarmTutorial")==4)
	end
	refreshHint()
	return commit
end

return View
