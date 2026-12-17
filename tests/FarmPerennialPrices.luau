local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local catalog=require('../src/core/FarmCatalog')
local module={}
local env=setmetatable(table.clone(roblox),{__index=getfenv()})
env.script={Parent={FindFirstChild=function(_,name) return name=='FarmCatalog' and module or nil end}}
env.require=function(target) if target==module then return catalog end return require(target) end
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),'=FarmConfig')),env)()
assert(catalog.Crops.Apple.UnlockPrice==20000 and catalog.Crops.Apple.Price==12000)

local earlyBushPrices={Blueberry={1000,400},Raspberry={2670,1200},Boysenberry={4740,2200},
	Blackberry={28200,8000},Gooseberry={53100,16000}}
local earlyTreePrices={Apple=12000,Pear=72000,Apricot=120000}
for _,category in {'Bushes','Saplings'} do
	for _,crop in catalog.Order[category] do
		local prices=assert(config.FarmPerennialPrices[crop.Id])
		assert(crop.UnlockPrice==prices.Buy and crop.Price==prices.Plant and crop.UnitPrice==prices.Sell,crop.Id)
		assert(crop.Yield==(category=='Bushes' and 3 or 4),crop.Id)
		assert(crop.Harvests==(category=='Bushes' and 5 or 20),crop.Id)
		local net=crop.UnitPrice*crop.Yield*crop.Harvests-crop.Price
		assert(crop.Price>0 and net>0,'Base planting must be profitable: '..crop.Id)
		assert(net/crop.Price>=.0999,'Base return on planting cost: '..crop.Id)
		local expected=earlyBushPrices[crop.Id]
		if expected then
			local first=crop.UnitPrice*crop.Yield
			assert(crop.UnlockPrice==expected[1] and crop.Price==expected[2],crop.Id)
			assert(first<crop.Price and 2*first>crop.Price,'Second harvest pays back planting: '..crop.Id)
		end
		if category=='Saplings' then
			assert(crop.UnlockPrice>=crop.Price,'Tree unlock must cover planting price: '..crop.Id)
			local first=crop.UnitPrice*crop.Yield
			assert(crop.Price>2*first,'Trees need at least three harvests: '..crop.Id)
			if earlyTreePrices[crop.Id] then
				assert(crop.Price==earlyTreePrices[crop.Id] and crop.Price<=3*first,'Third harvest pays back: '..crop.Id)
			end
		end
	end
end
print('PASS: perennial yields, harvest counts and positive base returns')
