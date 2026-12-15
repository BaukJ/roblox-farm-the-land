local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),'=FarmConfig')),setmetatable(table.clone(roblox),{__index=getfenv()}))()
local catalog=require('../src/core/FarmCatalog')
local rules=require('../src/FarmRebirthRules')
local tuning=config.RebirthRules
local wheat=catalog.Crops.Wheat

assert(rules.BonusCap('Price',tuning)==10 and rules.BonusCap('Yield',tuning)==5)
for rank=0,10 do
	assert(rules.PricePercent(rank,tuning)==rank*20)
	assert(rules.UnitPrice({UnitPrice=5},rank,tuning)==5+rank)
end
assert(rules.PricePercent(100,tuning)==200 and rules.UnitPrice({UnitPrice=5},100,tuning)==15)
for _,category in {'Bushes','Saplings'} do
	local crop={Category=category,UnitPrice=100}
	for rank=0,10 do
		assert(rules.PricePercent(rank,tuning,crop)==rank*10)
		assert(rules.UnitPrice(crop,rank,tuning)==100+rank*10)
	end
	assert(rules.PricePercent(100,tuning,crop)==100)
end
assert(rules.BonusCost(0,'Yield',wheat,tuning)==5)
for rank=0,4 do
	assert(rules.BonusCost(rank,'Yield',wheat,tuning)==rules.BonusCost(rank,'Harvest',wheat,tuning))
end
assert(rules.BonusCost(0,'Time',wheat,tuning)==1 and rules.BonusCost(1,'Time',wheat,tuning)==2)

local saved={Tokens=100,Bonuses={Wheat=6,Barley=1},YieldBonuses={Wheat=7},HarvestBonuses={Wheat=1}}
rules.MigrateCropBonuses(saved,catalog.Crops,tuning)
assert(saved.CropUpgradeVersion==1 and saved.Bonuses.Wheat==10 and saved.Bonuses.Barley==3)
assert(saved.YieldBonuses.Wheat==5 and saved.HarvestBonuses.Wheat==1)
assert(saved.Tokens==155, 'Refund original costs of excess ranks')
rules.MigrateCropBonuses(saved,catalog.Crops,tuning)
assert(saved.Tokens==155 and saved.Bonuses.Barley==3, 'Migration must run only once')
print('PASS: sell price ranks, extra yield costs and caps, time costs, and legacy rank conversion')
