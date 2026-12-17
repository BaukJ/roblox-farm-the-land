-- Shared gate effects for crop sales, growth and ripening.
local Rules={}

function Rules.Multiplier(crop,kind,first,second,harvestCounts,candyCanes,crops,config)
	local multiplier=1
	for _,gateId in {first,second} do
		local gateCrop=gateId and crops[gateId]
		if gateCrop then
			local gate=config.FarmEntranceGate
			local rank=gate.RankFor(gateId)
			local tier=gate.TierFor(harvestCounts[gateId] or 0,rank)
			multiplier*=1+gate.PercentFor(gate.BoostFor(tier,rank),crop,gateCrop)/100
		end
	end
	if first=="SnowGate" or second=="SnowGate" then
		local snow=config.FarmSnowGate
		if kind=="Sell" then
			multiplier*=snow.SellMultiplierFor(candyCanes or 0)
		elseif crop.Candy and not crop.Gem then
			multiplier*=snow.SpeedMultiplierFor(candyCanes or 0)
		end
	end
	return multiplier
end

return Rules
