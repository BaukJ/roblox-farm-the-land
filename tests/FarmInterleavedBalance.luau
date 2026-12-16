local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local catalog=require('../src/core/FarmCatalog')
local rules=require('../src/FarmRebirthRules')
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
		table.insert(rows,{Crop=crop,Buy=crop.UnlockPrice or crop.Price,Rate=rate,Gate=rules.CropRequiredRebirths(crop,config.FarmCropRebirthGates)})
	end
end
table.sort(rows,function(a,b) return a.Buy<b.Buy end)
assert(#rows==52)
assert(rows[1].Crop.Id=='Wheat' and rows[2].Crop.Id=='Barley' and rows[3].Crop.Id=='Oats' and rows[4].Crop.Id=='Blueberry')
local bushes,between,previousGrain,seenTree=0,0,false,false
for i,row in rows do
	local crop=row.Crop
	if i>1 then
		assert(row.Buy>rows[i-1].Buy and row.Rate>rows[i-1].Rate,'Increasing price and profit: '..crop.Id)
		assert(row.Gate>=rows[i-1].Gate,'Increasing rebirth requirements: '..crop.Id)
	end
	if crop.Category=='Grains' then
		if i>3 then assert(not previousGrain and between>=1 and between<=3,'Grain spacing: '..crop.Id) end
		between=0;previousGrain=true
	else
		between+=1;previousGrain=false
		if crop.Category=='Bushes' then bushes+=1 end
		if crop.Category=='Saplings' and not seenTree then
			assert(bushes==3,'First tree follows three bushes')
			seenTree=true
		end
	end
end
assert(between==5 and rows[#rows].Crop.Id=='EclipseTree','Five crops follow the final grain, ending in Eclipse')
assert(rows[#rows].Buy==7.32e16 and rows[#rows].Gate==71,'Eclipse balance')
print('PASS: interleaved crop prices, profit, rebirth gates and Eclipse endpoint')
