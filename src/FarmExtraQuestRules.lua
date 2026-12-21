local Rules={Total=30,Slots=3,FinalGems=100}

local rotation={
	"MixedGrains","FullBag","PlantTree","PlantBush","Delivery","HarvestGrains",
	"PlantGrains","HarvestVariety","HarvestFruit","Water","Delivery","HarvestNamed",
	"MixedCrops","SellGrains","PlantTree","Delivery","HarvestBerries","HarvestGrains",
	"PlantBush","HarvestVariety","Delivery","PlantVariety","Water","SellGrains",
	"MixedCrops","Delivery","HarvestFruit","HarvestGrains","FullBag","HarvestVariety",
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

function Rules.Next(index,context,rows,previousKind)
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
		Water=water>0 and {Text=water==1 and "Water a crop" or "Water crops "..water.." times",Event="Water",Target=water},
		MixedCrops=context.MixedCrops and {Text="Grow grain and a bush or tree at the same time",Target=2},
		SellGrains={Text="Sell "..(15+index*3).." grains",Event="SellGrains",Target=15+index*3},
		HarvestBerries=context.Bushes and {Text="Pick "..(5+index).." berries",Event="HarvestBerries",Target=5+index},
	}
	local kind
	for step=0,#rotation-1 do
		local option=rotation[(index+step-1)%#rotation+1]
		if candidates[option] and not occupied[option] then
			kind=option
			if option~="FullBag" or not (fudgeSlots[index] or rotatingSupplySlot(index)) then break end
		end
	end
	if not kind then return end
	local quest=candidates[kind]
	quest.Id=index
	quest.Kind=kind
	quest.Progress=0
	quest.Reward=reward(index,kind)
	return quest
end

function Rules.Description(quest)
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
	row.Progress=math.min(row.Target,row.Progress+amount)
	return true
end

return Rules
