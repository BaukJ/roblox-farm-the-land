local Catalog = require("../src/FarmCatalog")
local Plots = require("../src/FarmPlots")
local Farmers = require("../src/FarmerCatalog")

local crew={Hand=true,Foreman=true,Master=true}
assert(#Farmers.Active(crew,0)==1 and Farmers.Active(crew,0)[1].Id=="Master")
assert(#Farmers.Active(crew,1)==2 and Farmers.Active(crew,1)[2].Id=="Foreman")
assert(#Farmers.Active({},0)==0 and Farmers.SlotCost(0)==3)
for i=2,#Farmers.Order do
	local current,previous=Farmers.Order[i],Farmers.Order[i-1]
	assert(current.Speed>previous.Speed and current.Price==previous.Price*8)
	assert(Farmers.SlotCost(i-1)>Farmers.SlotCost(i-2))
end

local wheat = Catalog.Crops.Wheat
assert(Catalog.StartingCoins == 10 and wheat.Price == 10 and Catalog.UnitPrice(wheat) * wheat.Yield == 20)
for _, category in {"Grains", "Saplings"} do
	local previous = 0
	for _, crop in Catalog.Order[category] do
		assert(crop.Price > previous and crop.Yield >= 2 and crop.Yield <= 10)
		if category == "Grains" then assert(crop.Harvests == 1) end
		previous = crop.Price
	end
end

local barley=Catalog.Crops.Barley
assert(Catalog.UnitPrice(wheat)==5 and barley.Price==50 and Catalog.UnitPrice(barley)==25)
local previousRecovery=Catalog.UnitPrice(barley)*barley.Yield/barley.Price
for rank=3,#Catalog.Order.Grains do
	local crop=Catalog.Order.Grains[rank]
	local unitPrice=Catalog.UnitPrice(crop)
	local recovery=unitPrice*crop.Yield/crop.Price
	assert(unitPrice==math.floor(unitPrice) and recovery<previousRecovery)
	assert((recovery<1)==(rank>=4))
	assert(crop.Yield*recovery>1)
	previousRecovery=recovery
end
for index,divisor in {12,18,26,36,50,65,72,90} do
	local crop=Catalog.Order.Saplings[index]
	assert(crop.Price==10000*10^(index-1))
	assert(Catalog.UnitPrice(crop)==math.round(crop.Price/divisor))
end

assert(Plots.Start==81 and Plots.Cost(81)==20 and Plots.Cost(81)<Plots.Cost(82))
assert(#Plots.UnlockOrder==#Plots.Tiles)
for rank,id in Plots.UnlockOrder do
	local tile=Plots.Tiles[id]
	assert(tile.UnlockRank==rank)
	assert((rank<=Plots.Start)==(tile.Row<=9 and math.abs(tile.X)<=4))
end
assert(Plots.LoadOwned(10,nil)==81 and Plots.LoadOwned(11,nil)==82)
assert(Plots.LoadOwned(82,Plots.LayoutVersion)==82)
for oldId=1,100 do
	assert(Plots.Tiles[oldId].UnlockRank<=Plots.LoadOwned(oldId,nil))
end
local starterTree=Plots.Footprint(Plots.Index["5:0"],true)
assert(#starterTree==81)
for _,id in starterTree do assert(Plots.Tiles[id].UnlockRank<=Plots.Start) end
for row=1,Plots.Depth do
	assert(Plots.Tiles[Plots.Index[row..":0"]].Height==math.floor((row-1)/3)*Plots.Step)
end
assert(Plots.Index["22:8"] and not Plots.Index["1:8"])
assert(not Plots.Footprint(Plots.Index["1:0"], true))
assert(#Plots.Footprint(Plots.Index["13:0"], true) == 81)
assert(Catalog.UnitPrice(wheat,1)==6)
assert(Catalog.FormatCoins(.5)=="1")
assert(Catalog.FormatCoins(100)=="100")
assert(Catalog.RebirthTokens(9999999)==0 and Catalog.RebirthTokens(10000000)==5)
assert(Catalog.RebirthTokens(100000000)>5 and Catalog.BonusCost(1)>Catalog.BonusCost(0))
assert(Catalog.Item("Seed:Wheat")==wheat and not Catalog.Item("Ore:Wheat") and not Catalog.Item(true))
assert(wheat.Name=="Bag of wheat seeds")
assert(Catalog.Plantable("Seed:Wheat")==wheat and Catalog.Plantable("Produce:Wheat")==wheat)
assert(Catalog.Plantable("Seed:Apple")==Catalog.Crops.Apple and not Catalog.Plantable("Produce:Apple"))
print("PASS: 10-coin wheat start, exponential crop catalogue, terraces, 9×9 tree footprint and rebirth pricing")
