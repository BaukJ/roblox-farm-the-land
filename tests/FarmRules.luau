local Catalog = require("../src/FarmCatalog")
local Plots = require("../src/FarmPlots")

local wheat = Catalog.Crops.Wheat
assert(Catalog.StartingCoins == 1 and wheat.Price == 1 and wheat.UnitPrice * wheat.Yield == 2)
for _, category in {"Grains", "Saplings"} do
	local previous = 0
	for _, crop in Catalog.Order[category] do
		assert(crop.Price > previous and crop.Yield >= 2 and crop.Yield <= 10)
		if category == "Grains" then assert(crop.UnitPrice == crop.Price / 2 and crop.Harvests == 1) end
		previous = crop.Price
	end
end

assert(Plots.Start == 10 and Plots.Cost(10) < Plots.Cost(11))
assert(Plots.Tiles[Plots.Index["5:0"]].Height == 0)
assert(Plots.Tiles[Plots.Index["6:0"]].Height == .8)
assert(Plots.Tiles[Plots.Index["11:0"]].Height == 1.6)
assert(Plots.Index["22:8"] and not Plots.Index["1:8"])
assert(not Plots.Footprint(Plots.Index["1:0"], true))
assert(#Plots.Footprint(Plots.Index["13:0"], true) == 81)
assert(Catalog.UnitPrice(wheat,1)==.55)
assert(Catalog.FormatCoins(.5)=="0.5")
assert(Catalog.FormatCoins(100)=="100")
assert(Catalog.RebirthTokens(999999)==0 and Catalog.RebirthTokens(1000000)==5)
assert(Catalog.RebirthTokens(10000000)>5 and Catalog.BonusCost(1)>Catalog.BonusCost(0))
assert(Catalog.Item("Seed:Wheat")==wheat and not Catalog.Item("Ore:Wheat") and not Catalog.Item(true))
assert(wheat.Name=="Bag of wheat seeds")
assert(Catalog.Plantable("Seed:Wheat")==wheat and Catalog.Plantable("Produce:Wheat")==wheat)
assert(Catalog.Plantable("Seed:Apple")==Catalog.Crops.Apple and not Catalog.Plantable("Produce:Apple"))
print("PASS: $1 wheat start, exponential crop catalogue, terraces, 9×9 tree footprint and rebirth pricing")
