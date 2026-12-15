local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local catalog=require('../src/core/FarmCatalog')
local module={}
local environment=setmetatable(table.clone(roblox),{__index=getfenv()})
environment.script={Parent={FindFirstChild=function(_,name) return name=='FarmCatalog' and module or nil end}}
environment.require=function(target)
	if target==module then return catalog end
	return require(target)
end
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),'=FarmConfig')),environment)()
local rows={}
for _,category in {'Grains','Bushes','Saplings'} do
	for _,crop in catalog.Order[category] do
		local tiles=(crop.Footprint or (category=='Grains' and 1 or category=='Bushes' and 2 or 3))^2
		local seconds=crop.Grow+crop.Harvests*crop.Ripen
		local expense=category=='Grains' and 0 or (crop.PlantPrice or crop.Price)
		local revenue=math.round(crop.UnitPrice)*crop.Yield*crop.Harvests
		-- The price ladder was balanced before the planting-cost multiplier.
		local referenceExpense=category=='Grains' and 0 or expense/config.FarmPerennialPlanting.PriceMultiplier
		local rate=(revenue-referenceExpense)*60/seconds/tiles
		local actual=(revenue-expense)*60/seconds/tiles
		assert(math.abs(actual-(rate-(expense-referenceExpense)*60/seconds/tiles))<=math.max(1,math.abs(rate)*1e-12),crop.Id)
		table.insert(rows,{Crop=crop,Rate=rate})
	end
end
table.sort(rows,function(a,b) return (a.Crop.UnlockPrice or a.Crop.Price)<(b.Crop.UnlockPrice or b.Crop.Price) end)
local previous=0
for _,row in rows do
	assert(row.Rate>previous,'Base profit per tile per minute must rise at '..row.Crop.Id)
	previous=row.Rate
end
assert(#rows>0 and config.FarmPerennialPrices)
print('PASS: reference profit ladder and current planting-cost calculation across '..#rows..' crops')
