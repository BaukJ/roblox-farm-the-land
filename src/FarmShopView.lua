local Shared=game.ReplicatedStorage.Mining
local UI=require(Shared.UI)
local Catalog=require(Shared.FarmCatalog)
local Farmers=require(Shared.FarmerCatalog)
local View={}
local categoryNames={Grains="Bags of Grain seeds",Saplings="Saplings"}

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

function View.Shop(context,page,id)
	local function jump(label,dest,height)
		local row=UI.Row(context.Body,height or 56)
		return UI.Button(row,label,UDim2.fromScale(1,1),nil,function() context.Navigate(dest) end)
	end
	if not page then
		local function categoryButton(category,iconKind)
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
		local grains=categoryButton("Grains","FarmSeedSack")
		UI.TutorialGlow(grains,context.Player:GetAttribute("FarmTutorial")==1)
		categoryButton("Saplings","FarmTree")
		jump("Items","Items")
		return
	end
	if page=="Info" then
		local crop=Catalog.Crops[id]
		jump("‹ "..categoryNames[crop.Category],crop.Category)
		local row=UI.Row(context.Body,240)
		icon(row,crop,"FarmSeed",90)
		UI.Text(row,crop.Name.."\nGrow time  "..crop.Grow.."s  •  Harvest time  "..crop.Ripen.."s\nYield  "..crop.Yield.."  •  Harvest count  "..crop.Harvests.."\nSell price each  "..coins(rate(context.Player,crop))..(crop.Category=="Grains" and "\nHarvested grain can be sold or replanted." or ""),
			UDim2.new(1,-16,0,100),UDim2.fromOffset(8,94),16)
		if crop.Category=="Saplings" then
			UI.Text(row,"Needs an empty 3 × 3 block of owned dirt plots.",UDim2.new(1,-16,0,34),UDim2.fromOffset(8,196),14)
		end
		UI.Button(context.Footer,"Buy "..crop.Name.."  •  "..coins(crop.Price),UDim2.new(1,0,0,44),UDim2.fromOffset(0,22),function() context.Send("FarmSeed",id) end)
		return
	end
	jump("‹ Shop",nil)
	local grid=context.Grid(144)
	for _,crop in Catalog.Order[page] do
		local row=cropTile(grid,crop,"FarmSeed",70,function() context.Send("FarmSeed",crop.Id) end)
		row.Name="Seed_"..crop.Id
		UI.Text(row,crop.Produce.."\n"..coins(crop.Price),UDim2.new(1,-8,0,62),UDim2.fromOffset(4,73),14)
		local info=UI.Button(row,"ⓘ",UDim2.fromOffset(30,28),UDim2.new(1,-34,0,4),function() context.Navigate("Info",crop.Id) end)
		info.ZIndex=4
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
	for _,offer in Farmers.Order do
		local row=UI.Row(body,60)
		UI.Text(row,offer.Name.."\nSpeed "..offer.Speed,UDim2.new(.56,-10,1,0),UDim2.fromOffset(8,0),15)
		local button=UI.Button(row,"",UDim2.new(.43,-8,1,-12),UDim2.new(.57,0,0,6),function()
			send("FarmFarmerBuy",offer.Id)
		end)
		button.Name="Hire_"..offer.Id
		watch(function()
			local hired=player:GetAttribute("FarmerOwned_"..offer.Id)
			button.Text=hired and "Hired" or coins(offer.Price)
			button.Interactable=not hired
			button.AutoButtonColor=not hired
			button.BackgroundColor3=not hired and player.leaderstats.Cash.Value>=offer.Price and UI.Colors.Accent or UI.Colors.Panel
		end)
	end
end

function View.SellBonuses(body,player,category,buy)
	local grid=UI.ShopGrid(body,144)
	grid.LayoutOrder=#body:GetChildren()
	for _,crop in Catalog.Order[category] do
		local tile=cropTile(grid,crop,"FarmProduce",64,function() buy(crop.Id) end)
		tile.Name="Bonus_"..crop.Id
		UI.Text(tile,crop.Produce,UDim2.new(1,-8,0,22),UDim2.fromOffset(4,68),14)
		local bonus=UI.Text(tile,"",UDim2.new(1,-8,0,25),UDim2.fromOffset(4,90),14)
		bonus.Name="Bonus"
		bonus.TextColor3=UI.Colors.Gold
		local price=UI.Text(tile,"",UDim2.new(1,-8,0,22),UDim2.fromOffset(4,115),13)
		price.Name="Price"
		local attribute="SellBonus_"..crop.Id
		local function update()
			local rank=player:GetAttribute(attribute) or 0
			local maxed=rank>=60
			bonus.Text=maxed and string.format("+%d%%",rank*10) or string.format("+%d%% → +%d%%",rank*10,(rank+1)*10)
			price.Text=maxed and "Maximum" or (Catalog.FormatCoins(Catalog.BonusCost(rank)).." tokens")
			tile.Interactable=not maxed
			tile.AutoButtonColor=not maxed
		end
		local connection=player:GetAttributeChangedSignal(attribute):Connect(update)
		tile.Destroying:Once(function() connection:Disconnect() end)
		update()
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
