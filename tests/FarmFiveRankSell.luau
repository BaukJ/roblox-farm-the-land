local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local catalog=require('../src/core/FarmCatalog')
local rules=require('../src/FarmRebirthRules')
local module={}
local environment=setmetatable(table.clone(roblox),{__index=getfenv()})
environment.script={Parent={FindFirstChild=function(_,name) return name=='FarmCatalog' and module or nil end}}
environment.require=function(target)
	if target==module then return catalog end
	return require(target)
end
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),'=FarmConfig')),environment)()
local tuning=config.RebirthRules
assert(rules.PricePercent(5,tuning)==100)

local count=0
for _,category in {'Grains','Bushes','Saplings'} do
	for _,crop in catalog.Order[category] do
		local base=rules.UnitPrice(crop,0,tuning)
		local step=category=='Grains' and 20 or 10
		assert(rules.PricePercent(5,tuning,crop)==5*step,crop.Id)
		assert(rules.PricePercent(10,tuning,crop)==10*step,crop.Id)
		assert(rules.PricePercent(99,tuning,crop)==10*step,crop.Id)
		local upgraded=rules.UnitPrice(crop,5,tuning)
		assert(upgraded==math.round(crop.UnitPrice*(1+5*step/100)),crop.Id)
		assert(rules.UnitPrice(crop,10,tuning)==math.round(crop.UnitPrice*(1+10*step/100)),crop.Id)
		local tiles=(crop.Footprint or (category=='Grains' and 1 or category=='Bushes' and 2 or 3))^2
		local seconds=crop.Grow+crop.Harvests*crop.Ripen
		local expense=category=='Grains' and 0 or crop.Price
		local rate=(upgraded*crop.Yield*crop.Harvests-expense)*60/seconds/tiles
		assert(rate>0,crop.Id)
		count+=1
	end
end
assert(count==52)
print('PASS: five- and ten-rank sell prices for all 52 crops')
