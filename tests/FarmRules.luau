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

assert(Plots.Size==7.7 and Plots.Start==15 and Plots.Cost(0)==20 and Plots.Cost(0)<Plots.Cost(1))
assert(#Plots.UnlockOrder==#Plots.Tiles)
local widths={}
for rank,id in Plots.UnlockOrder do
	local tile=Plots.Tiles[id]
	assert(tile.UnlockRank==rank)
	assert(tile.Height==math.floor((tile.Row-1)/3)*Plots.Step)
	widths[tile.Row]=(widths[tile.Row] or 0)+1
	assert((math.abs(tile.X)+.5)*Plots.Size<(56+(tile.Row-1)*Plots.Size)*math.tan(math.pi/8))
end
assert(widths[1]==5 and widths[4]==7 and widths[7]==9)
for row=1,Plots.Depth,3 do
	assert(widths[row]==widths[row+1] and widths[row]==widths[row+2])
	if row>1 then assert(widths[row]>=widths[row-1]) end
end
assert(not Plots.Footprint(Plots.Index["1:0"],true))
assert(#Plots.Footprint(Plots.Index["2:0"],true)==9)
assert(#Plots.Tiles>=335)
local fresh={Owned=Plots.Start,ExtraPlots={}}
local edge=Plots.Index["4:2"]
local diagonal=Plots.Index["4:3"]
assert(Plots.CanBuy(fresh,edge) and not Plots.CanBuy(fresh,diagonal))
fresh.ExtraPlots[tostring(edge)]=true
assert(Plots.CanBuy(fresh,diagonal) and not Plots.CanBuy(fresh,edge))
local LayoutMigration=require("../src/FarmLayoutMigration")
local lastLayout={LayoutVersion=3,Owned=93,ExtraPlots={}}
LayoutMigration.Apply(lastLayout,Plots,Catalog)
assert(lastLayout.Owned==93 and lastLayout.PlotPurchases==12 and Plots.Owns(lastLayout,93))
local apple={Kind="Apple",Started=12,GrowAt=20,ReadyAt=40,Left=7}
local wheatPlant={Kind="Wheat",Started=24,GrowAt=36,ReadyAt=41,Left=1}
local legacy={LayoutVersion=2,Owned=81,Crops={["13"]=apple,["310"]=wheatPlant},FarmerPlots={["310"]=true},Drops={old={Plot=310,Count=4}}}
LayoutMigration.Apply(legacy,Plots,Catalog)
assert(legacy.LayoutVersion==4 and legacy.Owned>=81 and legacy.PlotPurchases==0)
local dropsPlot=legacy.Drops.old.Plot
assert(legacy.Crops[tostring(dropsPlot)]==wheatPlant and legacy.FarmerPlots[tostring(dropsPlot)])
assert(legacy.Drops.old.Count==4)
local tree=Plots.Index["2:0"]
assert(legacy.Crops[tostring(tree)]==apple)
for _,id in Plots.Footprint(tree,true) do assert(Plots.Tiles[id].UnlockRank<=legacy.Owned) end
local oldOwned=legacy.Owned
LayoutMigration.Apply(legacy,Plots,Catalog)
assert(legacy.Owned==oldOwned and legacy.Crops[tostring(tree)]==apple)
local second={LayoutVersion=2,Owned=230,Crops={["13"]=apple,["90"]=apple},FarmerPlots={},Drops={}}
LayoutMigration.Apply(second,Plots,Catalog)
local used={}
local treeCount=0
for id,entry in second.Crops do
	assert(entry==apple)
	treeCount+=1
	for _,cell in Plots.Footprint(tonumber(id),true) do
		assert(not used[cell] and Plots.Tiles[cell].UnlockRank<=second.Owned)
		used[cell]=true
	end
end
assert(treeCount==2 and second.Owned>=230 and second.PlotPurchases==149)
local full={LayoutVersion=2,Owned=335,Crops={},FarmerPlots={},Drops={}}
for id=1,335 do full.Crops[tostring(id)]=wheatPlant end
LayoutMigration.Apply(full,Plots,Catalog)
local plants=0
for _,entry in full.Crops do assert(entry==wheatPlant);plants+=1 end
assert(plants==335 and full.Owned==335)
assert(Catalog.UnitPrice(wheat,1)==6)
assert(Catalog.FormatCoins(.5)=="1")
assert(Catalog.FormatCoins(100)=="100")
assert(Catalog.RebirthTokens(9999999)==0 and Catalog.RebirthTokens(10000000)==5)
assert(Catalog.RebirthTokens(100000000)>5 and Catalog.BonusCost(1)>Catalog.BonusCost(0))
assert(Catalog.Item("Seed:Wheat")==wheat and not Catalog.Item("Ore:Wheat") and not Catalog.Item(true))
assert(wheat.Name=="Bag of wheat seeds")
assert(Catalog.Plantable("Seed:Wheat")==wheat and Catalog.Plantable("Produce:Wheat")==wheat)
assert(Catalog.Plantable("Seed:Apple")==Catalog.Crops.Apple and not Catalog.Plantable("Produce:Apple"))
print("PASS: 10-coin wheat start, exponential crop catalogue, terraces, 3×3 tree footprint and rebirth pricing")
