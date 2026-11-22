local Shared=game.ReplicatedStorage.Mining
local UI=require(Shared.UI)
local Catalog=require(Shared.FarmCatalog)
local View={}

local function icon(row,crop,kind,size)
	local image=UI.Preview(row,kind,Color3.fromHex(crop.Color),crop.Category)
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

function View.Shop(context,page,id)
	local function jump(label,dest)
		local row=UI.Row(context.Body,56)
		return UI.Button(row,label,UDim2.fromScale(1,1),nil,function() context.Navigate(dest) end)
	end
	if not page then
		local grains=jump("Grains","Grains")
		UI.TutorialGlow(grains,context.Player:GetAttribute("FarmTutorial")==1)
		jump("Saplings","Saplings")
		jump("Items","Items")
		return
	end
	if page=="Info" then
		local crop=Catalog.Crops[id]
		jump("‹ "..crop.Category,crop.Category)
		local row=UI.Row(context.Body,240)
		icon(row,crop,"FarmSeed",90)
		UI.Text(row,crop.Name.."\nGrow time  "..crop.Grow.."s  •  Harvest time  "..crop.Ripen.."s\nYield  "..crop.Yield.."  •  Harvest count  "..crop.Harvests.."\nSell price each  "..coins(rate(context.Player,crop))..(crop.Category=="Grains" and "\nHarvested grain can be sold or replanted." or ""),
			UDim2.new(1,-16,0,100),UDim2.fromOffset(8,94),16)
		if crop.Category=="Saplings" then
			UI.Text(row,"Needs an empty 9 × 9 block of owned plots.",UDim2.new(1,-16,0,34),UDim2.fromOffset(8,196),14)
		end
		UI.Button(context.Footer,"Buy "..crop.Name.."  •  "..coins(crop.Price),UDim2.new(1,0,0,44),UDim2.fromOffset(0,22),function() context.Send("FarmSeed",id) end)
		return
	end
	jump("‹ Shop",nil)
	local grid=context.Grid(144)
	for _,crop in Catalog.Order[page] do
		local row=UI.Button(grid,"",UDim2.new(),nil,function() context.Send("FarmSeed",crop.Id) end)
		row.Name="Seed_"..crop.Id
		row.LayoutOrder=#grid:GetChildren()
		icon(row,crop,"FarmSeed",70)
		UI.Text(row,crop.Name.."\n"..coins(crop.Price),UDim2.new(1,-8,0,62),UDim2.fromOffset(4,73),14)
		local info=UI.Button(row,"ⓘ",UDim2.fromOffset(30,28),UDim2.new(1,-34,0,4),function() context.Navigate("Info",crop.Id) end)
		info.ZIndex=4
		UI.TutorialGlow(row,crop.Id=="Wheat" and context.Player:GetAttribute("FarmTutorial")==1)
		context.Watch(function()
			row.BackgroundColor3=context.Player.leaderstats.Cash.Value>=crop.Price and UI.Colors.Row or Color3.fromRGB(56,61,68)
		end)
	end
end

function View.Sell(context,id)
	local bag=context.Player.FarmBag
	local hint=UI.Text(context.Footer,"",UDim2.new(1,0,0,22),nil,13)
	local amount,total=0,0
	local function refreshHint()
		hint.Text=amount>0 and (context.Touch and coins(total) or "Hold E to sell  •  "..coins(total)) or ""
	end
	local function commit()
		if amount<1 then return end
		context.Send("FarmSell",id or "All",id and amount or nil)
		if id then context.Navigate(nil) end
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
		for _,category in {"Grains","Saplings"} do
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
		local button=UI.Button(context.Footer,"Sell All",UDim2.new(1,0,0,44),UDim2.fromOffset(0,26),commit)
		button.Name="SellButton"
		button.BackgroundColor3=amount>0 and UI.Colors.Accent or UI.Colors.Row
		UI.TutorialGlow(button,amount>0 and context.Player:GetAttribute("FarmTutorial")==4)
	end
	refreshHint()
	local frame=game:GetService("RunService").RenderStepped:Connect(function()
		local started=context.SellStarted()
		if not started then return end
		local elapsed=os.clock()-started
		hint.Text="Selling… "..math.min(100,math.floor(elapsed/.7*100)).."%"
		if elapsed>=.7 then context.StopHold();commit();refreshHint() end
	end)
	hint.Destroying:Once(function() frame:Disconnect() end)
end

return View
