-- Farm-specific rebirth formula and shop tuning. Kept outside src/core so other games retain their own economy.
local Rules={}

function Rules.Tokens(earnedCoins,tuning)
	local minimum=tuning.Minimum or 10000000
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
	base*=kind=="Harvest" and 2.6^rank or 1.65^rank
	local tierCost=crop and crop.Tier and tuning.TierGrowth^(crop.Tier-1) or 1
	return math.ceil(base*tierCost)
end

function Rules.CropRequiredRebirths(crop,gates)
	if not crop or not gates then return 0 end
	local gate=gates[crop.Category]
	if not gate or not crop.Tier or crop.Tier<gate.StartTier then return 0 end
	local offset=crop.Tier-gate.StartTier
	return gate.FirstRebirth+offset*(offset+1)/2
end

return Rules
