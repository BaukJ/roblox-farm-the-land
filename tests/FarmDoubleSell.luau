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

local examples={Wheat=133.33,Blueberry=1353.3,Apple=24387,Blackcurrant=140430,Cloudberry=23710000,Emberberry=122490000,EclipseTree=8.0134e14}
local count=0
for _,category in {'Grains','Bushes','Saplings'} do
	for _,crop in catalog.Order[category] do
		local base=rules.UnitPrice(crop,0,tuning)
		local doubled=rules.UnitPrice(crop,5,tuning)
		assert(doubled==base*2,'Five sell ranks must double unit price: '..crop.Id)
		local tiles=(crop.Footprint or (category=='Grains' and 1 or category=='Bushes' and 2 or 3))^2
		local seconds=crop.Grow+crop.Harvests*crop.Ripen
		local expense=category=='Grains' and 0 or crop.Price
		local rate=(doubled*crop.Yield*crop.Harvests-expense)*60/seconds/tiles
		assert(rate>0,crop.Id)
		if examples[crop.Id] then
			assert(math.abs(rate/examples[crop.Id]-1)<.001,'Double-sell profit changed: '..crop.Id)
		end
		count+=1
	end
end
assert(count==52)
print('PASS: doubled sell prices and net profit rates for all 52 crops')
