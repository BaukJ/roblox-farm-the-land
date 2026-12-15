local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local chunk=assert(loadstring(sourcePath.ConfigText(),'=FarmConfig'))
local config=setfenv(chunk,setmetatable(table.clone(roblox),{__index=getfenv()}))()
local catalog=require('../src/core/FarmCatalog')
local rebirth=require('../src/FarmRebirthRules')

local expectedNeeded={8,15,60,150,200,360,834,2000,3000,6667,20000,40000,75000,133334,500000,750000}
local buyToSell={2,4,6,15,30,50,120,250,400,1000,2000,4000,10000,25000,40000,100000,250000}
local previous,previousNeeded
for index,crop in catalog.Order.Grains do
	local price=assert(config.FarmGrainPrices[crop.Id], 'Missing grain price: '..crop.Id)
	assert(price.Buy%1==0 and price.Sell%1==0)
	assert(price.Buy/price.Sell==buyToSell[index], 'Buy-to-sell ratio changed: '..crop.Id)
	assert(math.round(price.Sell*1.2)==price.Sell*1.2, '20% must give whole coins: '..crop.Id)
	if previous then
		assert(price.Buy>previous.Buy)
		local increase=price.Sell/previous.Sell
		local minimum=index>=4 and 3 or 2
		assert(increase>=minimum and increase<=5, 'Sale increase outside range: '..crop.Id)
		local needed=math.ceil(price.Buy/previous.Sell)
		assert(needed==expectedNeeded[index-1] and (not previousNeeded or needed>previousNeeded), 'Unexpected progression: '..crop.Id)
		previousNeeded=needed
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
