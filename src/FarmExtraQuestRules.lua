local Rules={Total=30,Slots=3,FinalGems=100}

local rotation={
	"MixedGrains","FullBag","PlantTree","PlantBush","Delivery","HarvestGrains",
	"ReplantGrains","HarvestVariety","HarvestFruit","Water","Delivery","HarvestNamed",
	"MixedCrops","MixedSale","HarvestBushes","Delivery","HarvestBerries","FloorCoins",
	"HarvestTrees","FarmerSales","Delivery","PlantVariety","FireFarmer","SellGrains",
	"VisitWindmill","Delivery","PlantGrains","HarvestGrains","BinDeposit","HarvestVariety",
}

Rules.Supplies={
	{Id="Bread",Name="Bread",Icon="Bread"},
	{Id="EnergyDrinks",Name="Energy Drink",Icon="EnergyDrink"},
	{Id="SuperBoosts",Name="Super-boost sweet",Icon="SuperBoost"},
	{Id="Cake",Name="Cake",Icon="Cake"},
}

local fudgeSlots={[7]=true,[19]=true,[28]=true}
local function rotatingSupplySlot(index)
	return index>=5 and index%3==2
end

local function reward(index,kind)
	if kind=="Delivery" then return nil end
	if kind~="FullBag" and fudgeSlots[index] then
		return {Item="EnergyFudge",Name="Energy Fudge",Icon="EnergyFudge"}
	end
	if kind~="FullBag" and rotatingSupplySlot(index) then
		local supply=Rules.Supplies[((index-5)/3)%#Rules.Supplies+1]
		return {Item=supply.Id,Name=supply.Name,Icon=supply.Icon}
	end
	return {Gems=math.min(5,1+math.floor((index-1)/6))}
end

function Rules.Next(index,context,rows,previousKind,itemShopQuestIssued)
	local occupied={}
	for _,row in rows do occupied[row.Kind]=true end
	if previousKind then occupied[previousKind]=true end
	local grown=context.Delivery
	local asked=grown[index%math.max(1,#grown)+1]
	local quantity=asked and math.min(context.Capacity,asked.Target)
	local named=context.GrainOptions and context.GrainOptions[index%math.max(1,#context.GrainOptions)+1]
	local water=math.min(context.WateringUses or 0,3+index)
	local candidates={
		MixedGrains=context.Grains>=3 and {Text="Grow 3 different grains at once",Target=3},
		FullBag={Text="Fill every space in your Bag",Target=1},
		PlantTree=context.Trees and {Text="Plant a tree",Event="PlantTree",Target=1},
		PlantBush=context.Bushes and {Text="Plant a bush",Event="PlantBush",Target=1},
		Delivery=asked and quantity>=1 and {Text="Send "..quantity.." "..asked.Name,Target=quantity,Crop=asked.Id},
		HarvestGrains={Text="Harvest 100 grains",Event="HarvestGrains",Target=100},
		PlantGrains={Text="Plant "..(4+index).." grain crops",Event="PlantGrains",Target=4+index},
		PlantVariety=context.Grains>=2 and {Text="Plant "..math.min(context.Grains,4).." different grains",
			Event="PlantVariety",Target=math.min(context.Grains,4)},
		HarvestNamed=named and {Text="Harvest "..(30+index*3).." "..named.Name,Event="HarvestGrains",OnlyCrop=named.Id,Target=30+index*3},
		HarvestVariety=context.Grains>=2 and {Text="Harvest "..math.min(context.Grains,4).." different grains",Event="HarvestVariety",Target=math.min(context.Grains,4)},
		HarvestFruit=context.Trees and {Text="Pick "..(4+index).." fruit from trees",Event="HarvestFruit",Target=4+index},
		Water=water>0 and {Text="Water "..water..(water==1 and " plant" or " plants"),Event="Water",Target=water},
		MixedCrops=context.MixedCrops and {Text="Grow grain and a bush or tree at the same time",Target=2},
		SellGrains={Text="Sell "..(15+index*3).." grains",Event="SellGrains",Target=15+index*3},
		HarvestBerries=context.Bushes and {Text="Pick "..(5+index).." berries",Event="HarvestBerries",Target=5+index},
		ReplantGrains={Text="Replant 6 grains from your bag",Event="ReplantGrains",Target=6},
		HarvestBushes=context.Bushes and {Text="Harvest bushes 3 times",Event="HarvestBushes",Target=3},
		HarvestTrees=context.Trees and {Text="Harvest trees 3 times",Event="HarvestTrees",Target=3},
		MixedSale={Event="MixedSale"},
		FarmerSales=context.FarmerSales and {Text="Have your farmers make 2 sales",Event="FarmerSales",Target=2},
		FireFarmer=context.FireFarmer and {Text="Fire a farmer",Event="FireFarmer",Target=1},
		FloorCoins={Event="FloorCoins"},
		VisitWindmill={Text="Visit a windmill",Event="VisitWindmill",Target=1},
		BinDeposit={Event="BinDeposit"},
	}
	local kind
	if index>=6 and not itemShopQuestIssued then
		kind="ItemShopGems"
		candidates[kind]={Text="Spend gems at the item shop",Event=kind,Target=1}
	else
		for step=0,#rotation-1 do
			local option=rotation[(index+step-1)%#rotation+1]
			if candidates[option] and not occupied[option] then
				kind=option
				if option~="FullBag" or not (fudgeSlots[index] or rotatingSupplySlot(index)) then break end
			end
		end
	end
	if not kind then return end
	local quest=candidates[kind]
	if kind=="MixedSale" then
		quest.Target=math.random(2,math.max(2,context.SaleKinds or 0))
		quest.Text="Sell "..quest.Target.." different crops in one sale"
	elseif kind=="FloorCoins" then
		quest.Target=math.random(1,5)
		quest.Text="Collect "..quest.Target..(quest.Target==1 and " coin" or " coins").." from the floor"
	elseif kind=="BinDeposit" then
		quest.Target=math.random(3,10)
		quest.Text="Place "..quest.Target.." items in a shared bin"
	end
	quest.Id=index
	quest.Kind=kind
	quest.Progress=0
	quest.Reward=reward(index,kind)
	return quest
end

function Rules.Description(quest)
	if quest.Kind=="Water" then return "Water "..quest.Target..(quest.Target==1 and " plant" or " plants") end
	if quest.Kind~="Delivery" then return quest.Text end
	local description=quest.Text:gsub("^Give ","Send ")
	if quest.Progress>=quest.Target then return description end
	return description.." (taken from your bag when you claim)"
end

function Rules.Record(row,event,amount,cropId)
	if row.Event~=event or row.OnlyCrop and row.OnlyCrop~=cropId or row.Progress>=row.Target then return false end
	if event=="HarvestVariety" or event=="PlantVariety" then
		row.Seen=row.Seen or {}
		if row.Seen[cropId] then return false end
		row.Seen[cropId]=true
	end
	if event=="MixedSale" then
		if amount<row.Target then return false end
		row.Progress=row.Target
	else
		row.Progress=math.min(row.Target,row.Progress+amount)
	end
	return true
end

return Rules
