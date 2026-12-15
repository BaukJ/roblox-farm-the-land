local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local catalog=require('../src/core/FarmCatalog')
local module={}
local env=setmetatable(table.clone(roblox),{__index=getfenv()})
env.script={Parent={FindFirstChild=function(_,name) return name=='FarmCatalog' and module or nil end}}
env.require=function(target) if target==module then return catalog end return require(target) end
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),'=FarmConfig')),env)()

for _,category in {'Bushes','Saplings'} do
	for _,crop in catalog.Order[category] do
		local prices=assert(config.FarmPerennialPrices[crop.Id])
		assert(crop.UnlockPrice==prices.Buy and crop.Price==prices.Plant and crop.UnitPrice==prices.Sell,crop.Id)
		assert(crop.Yield==(category=='Bushes' and 3 or 4),crop.Id)
		assert(crop.Harvests==(category=='Bushes' and 5 or 20),crop.Id)
		local net=crop.UnitPrice*crop.Yield*crop.Harvests-crop.Price
		assert(crop.Price>0 and net>0,'Base planting must be profitable: '..crop.Id)
		assert(net/crop.Price>=.0999,'Base return on planting cost: '..crop.Id)
	end
end
print('PASS: perennial yields, harvest counts and positive base returns')
