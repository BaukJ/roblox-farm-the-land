local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local catalog=require('../src/core/FarmCatalog')

-- Original Farm grain prices used to locate each perennial between grains.
local oldGrainPrices={10,60,360,2200,13000,78000,540000,3800000,27000000,190000000,3300000000,150000000000,18000000000000,5400000000000000,4100000000000000000,8000000000000000000000,40000000000000000000000000}
local original={}
for _,category in {'Bushes','Saplings'} do
	for _,crop in catalog.Order[category] do
		original[crop.Id]={Price=crop.Price,UnitPrice=crop.UnitPrice}
	end
end

-- Run the same Config override block used by Roblox against the actual catalog.
local module={}
local parent={FindFirstChild=function(_,name) return name=='FarmCatalog' and module or nil end}
local environment=setmetatable(table.clone(roblox),{__index=getfenv()})
environment.script={Parent=parent}
environment.require=function(target)
	if target==module then return catalog end
	return require(target)
end
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),'=FarmConfig')),environment)()

for _,category in {'Bushes','Saplings'} do
	local previous=0
	for _,crop in catalog.Order[category] do
		local before=original[crop.Id]
		local price=assert(config.FarmPerennialPrices[crop.Id])
		assert(crop.UnlockPrice==price.Buy and crop.Price==crop.PlantPrice)
		assert(crop.PlantPrice>0 and crop.PlantPrice<crop.UnlockPrice)
		assert(crop.PlantPrice<=crop.UnlockPrice*.1+1,crop.Id)
		local oldProfit=price.Sell*crop.Yield*crop.Harvests-price.Buy
		local newProfit=crop.UnitPrice*crop.Yield*crop.Harvests-crop.PlantPrice
		assert(math.abs(newProfit-oldProfit)<=math.max(1,math.abs(oldProfit)*1e-12),crop.Id)
		assert(newProfit/crop.PlantPrice>=.49,crop.Id)
		assert(crop.UnlockPrice>previous and crop.UnitPrice>0 and crop.UnitPrice%1==0, crop.Id)
		previous=crop.UnlockPrice
		if crop.Id=='EclipseTree' then
			assert(crop.UnlockPrice==config.FarmGrainPrices.DragonAmaranth.Buy*5000)
			assert(math.abs(price.Sell*crop.Yield*crop.Harvests/crop.UnlockPrice-3)<.001)
		else
			local found=false
			for index=1,#oldGrainPrices-1 do
				if before.Price>oldGrainPrices[index] and before.Price<oldGrainPrices[index+1] then
					local lower=catalog.Order.Grains[index].Price
					local upper=catalog.Order.Grains[index+1].Price
				assert(crop.UnlockPrice>lower and crop.UnlockPrice<upper, 'Grain bracket changed: '..crop.Id)
					found=true
					break
				end
			end
			assert(found, 'Missing original grain bracket: '..crop.Id)
		end
	end
end
print('PASS: bush and tree buy prices retain their grain brackets')
