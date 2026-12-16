local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local catalog=require('../src/core/FarmCatalog')
local module={}
local env=setmetatable(table.clone(roblox),{__index=getfenv()})
env.script={Parent={FindFirstChild=function(_,name) return name=='FarmCatalog' and module or nil end}}
env.require=function(target) if target==module then return catalog end return require(target) end
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),'=FarmConfig')),env)()
local rows={}
for _,category in {'Grains','Bushes','Saplings'} do
	for _,crop in catalog.Order[category] do
		local tiles=(crop.Footprint or (category=='Grains' and 1 or category=='Bushes' and 2 or 3))^2
		local seconds=crop.Grow+crop.Harvests*crop.Ripen
		local cost=category=='Grains' and 0 or crop.Price
		local rate=(math.round(crop.UnitPrice)*crop.Yield*crop.Harvests-cost)*60/seconds/tiles
		table.insert(rows,{Crop=crop,Rate=rate})
	end
end
table.sort(rows,function(a,b) return (a.Crop.UnlockPrice or a.Crop.Price)<(b.Crop.UnlockPrice or b.Crop.Price) end)
local previous={}
local highest=0
for _,row in rows do
	local category=row.Crop.Category
	assert(row.Rate>(previous[category] or 0),'Profit per tile per minute must rise within '..category..' at '..row.Crop.Id)
	previous[category]=row.Rate
	highest=math.max(highest,row.Rate)
end
assert(#rows==52 and config.FarmPerennialPlanting)
assert(rows[#rows].Crop.Id=='EclipseTree' and rows[#rows].Rate==highest,'Eclipse remains the highest base profit rate')
print('PASS: positive base profit per tile per minute rises within each crop category')
