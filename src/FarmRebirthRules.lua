-- Farm-specific rebirth formula and shop tuning. Kept outside src/core so other games retain their own economy.
local Rules={}

function Rules.Tokens(earnedCoins,tuning)
	local minimum=tuning.Minimum or 100000
	if earnedCoins<minimum then return 0 end
	local start=tuning.StartTokens or 1
	local step=tuning.IncomeMultiplier or 1.1
	return math.floor(start+math.log(earnedCoins/minimum)/math.log(step))
end

function Rules.Award(earnedCoins,tuning,doubleTokens)
	local tokens=Rules.Tokens(earnedCoins,tuning)
	return doubleTokens and tokens*2 or tokens
end

function Rules.BonusCost(rank,kind,crop,tuning)
	local base=tuning.BonusBase[kind]
	base*=(kind=="Harvest" or kind=="Yield") and 2.6^rank or 1.65^rank
	local tierCost=crop and crop.Tier and tuning.TierGrowth^(crop.Tier-1) or 1
	return math.ceil(base*tierCost)
end

function Rules.BonusCap(kind,tuning)
	if kind=="Price" then return tuning.PriceMaxRank end
	if kind=="Yield" then return tuning.YieldMaxRank end
end

function Rules.PriceStep(tuning,crop)
	if crop and (crop.Category=="Bushes" or crop.Category=="Saplings") then return tuning.PerennialPriceStep end
	return tuning.PriceStep
end

function Rules.PricePercent(rank,tuning,crop)
	return math.clamp(math.floor(rank or 0),0,tuning.PriceMaxRank)*Rules.PriceStep(tuning,crop)
end

function Rules.UnitPrice(crop,rank,tuning)
	return math.round(crop.UnitPrice*(1+Rules.PricePercent(rank,tuning,crop)/100))
end

-- Convert old crop ranks once. Preserve the old price bonus up to the new cap,
-- and return the original token cost of ranks whose benefits exceed the new caps.
function Rules.MigrateCropBonuses(data,crops,tuning)
	if type(data.CropUpgradeVersion)=="number" and data.CropUpgradeVersion>=1 then return end
	local function valid(rank,maximum)
		return type(rank)=="number" and rank>=0 and rank<=maximum and rank==math.floor(rank)
	end
	local function refund(rank,first,crop)
		local tier=crop.Tier and tuning.TierGrowth^(crop.Tier-1) or 1
		local total=0
		for index=first,rank-1 do total+=math.ceil(1.65^index*tier) end
		return total
	end
	for id,rank in data.Bonuses do
		local crop=crops[id]
		if crop and not crop.Candy and valid(rank,38) then
			local oldPercent=math.min(rank,20)*50+math.max(0,rank-20)*500
			local step=Rules.PriceStep(tuning,crop)
			data.Bonuses[id]=math.min(tuning.PriceMaxRank,math.ceil(oldPercent/step))
			local retained=math.min(20,math.floor(tuning.PriceMaxRank*step/50))
			data.Tokens+=refund(rank,retained,crop)
		end
	end
	for id,rank in data.YieldBonuses do
		local crop=crops[id]
		if crop and not crop.Candy and valid(rank,60) then
			data.YieldBonuses[id]=math.min(rank,tuning.YieldMaxRank)
			data.Tokens+=refund(rank,tuning.YieldMaxRank,crop)
		end
	end
	data.CropUpgradeVersion=1
end

function Rules.CropRequiredRebirths(crop,gates)
	if not crop or not gates then return 0 end
	if gates.ById and gates.ById[crop.Id]~=nil then return gates.ById[crop.Id] end
	local gate=gates[crop.Category]
	if not gate or not crop.Tier or crop.Tier<gate.StartTier then return 0 end
	local offset=crop.Tier-gate.StartTier
	return gate.FirstRebirth+offset*(offset+1)/2
end

return Rules
