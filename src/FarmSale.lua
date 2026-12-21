local Shared=game.ReplicatedStorage.Mining
local Config=require(Shared.Config)
local Catalog=require(Shared.FarmCatalog)
local Rebirth=require(Shared.FarmRebirthRules)
local Gates=require(Shared.FarmGateRules)
local Sale={}

local function multiplier(data,crop)
	return Gates.Multiplier(crop,"Sell",data.EntranceGate,data.SecondEntranceGate,
		data.HarvestCounts,data.CandyCanesEarned,Catalog.Crops,Config)
end

function Sale.LegacyUnitPrice(data,crop)
	local price=Config.FarmPerennialPrices[crop.Id]
	local bonus=Rebirth.PricePercent(data.Bonuses[crop.Id],Config.RebirthRules,crop)
	return math.round((price.LegacySell or price.Sell)*(1+bonus/100))*multiplier(data,crop)
end

function Sale.Quote(data,crop,count)
	local unit=Rebirth.UnitPrice(crop,data.Bonuses[crop.Id],Config.RebirthRules)*multiplier(data,crop)
	local held=crop.UnlockPrice and data.LegacyProduce and data.LegacyProduce[crop.Id]
	local legacy=math.min(count,math.max(0,tonumber(held) or 0))
	local total=Catalog.SaleAmount(unit,count-legacy,data.GlobalSaleRank)
	if legacy>0 then total+=Catalog.SaleAmount(Sale.LegacyUnitPrice(data,crop),legacy,data.GlobalSaleRank) end
	return total,legacy
end

return Sale
