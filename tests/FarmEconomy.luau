local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local chunk=assert(loadstring(sourcePath.ConfigText(),'=FarmConfig'))
local config=setfenv(chunk,setmetatable(table.clone(roblox),{__index=getfenv()}))()
local catalog=require('../src/core/FarmCatalog')
local rebirth=require('../src/FarmRebirthRules')

local expectedNeeded={8,15,30,60,125,240,500,1000,2000,4000,10000,20000,50000,100000,200000,500000}
local previous
for index,crop in catalog.Order.Grains do
	local price=assert(config.FarmGrainPrices[crop.Id], 'Missing grain price: '..crop.Id)
	assert(price.Buy%1==0 and price.Sell%1==0)
	assert(math.round(price.Sell*1.2)==price.Sell*1.2, '20% must give whole coins: '..crop.Id)
	if previous then
		assert(price.Buy>previous.Buy)
		local increase=price.Sell/previous.Sell
		assert(increase>=2 and increase<=5, 'Sale increase outside range: '..crop.Id)
		assert(math.ceil(price.Buy/previous.Sell)==expectedNeeded[index-1], 'Unexpected progression: '..crop.Id)
	end
	previous=price
end
assert(#catalog.Order.Grains==#expectedNeeded+1)
assert(config.RebirthStartingCoins.Base>=config.FarmGrainPrices.Wheat.Buy)
assert(config.FarmGrainPrices.Wheat.Sell==5)
assert(config.RebirthRules.Minimum==100000)
assert(rebirth.Tokens(99999,config.RebirthRules)==0)
assert(rebirth.Tokens(100000,config.RebirthRules)==1)
assert(rebirth.Tokens(1000000,config.RebirthRules)==25)
print('PASS: grain prices, whole-coin 20% increases and 100k rebirth threshold')
