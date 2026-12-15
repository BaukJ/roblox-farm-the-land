local Priority={DefaultPreference="HighestValue"}

function Priority.IsPreference(value)
	return value=="FirstReady" or value=="HighestValue"
end

local function before(a,b)
	if a.At~=b.At then return a.At<b.At end
	local left,right=tonumber(a.Id),tonumber(b.Id)
	if left and right then return left<right end
	return tostring(a.Id)<tostring(b.Id)
end

-- Grain and tree tiers take precedence within their category. Compare the
-- expected payouts of the remaining candidates in coins.
function Priority.Select(ready,preference)
	if preference=="FirstReady" then
		local selected
		for _,candidate in ready do
			if not selected or before(candidate,selected) then selected=candidate end
		end
		return selected
	end

	local bestByCategory={}
	local function betterValue(a,b)
		if not b then return true end
		local av,bv=a.Value or 0,b.Value or 0
		return av>bv or av==bv and before(a,b)
	end
	for _,candidate in ready do
		local crop=candidate.Crop
		local category=(crop.Candy and "Candy:" or "Coins:")..crop.Category
		local current=bestByCategory[category]
		local ranked=not crop.Candy and (crop.Category=="Grains" or crop.Category=="Saplings")
		local tier=ranked and (crop.Tier or 0) or 0
		local currentTier=current and ranked and (current.Crop.Tier or 0) or 0
		if not current or tier>currentTier or tier==currentTier and betterValue(candidate,current) then
			bestByCategory[category]=candidate
		end
	end

	local coinWinner,candyWinner
	for _,candidate in bestByCategory do
		if candidate.Crop.Candy then
			if not candyWinner or before(candidate,candyWinner) then candyWinner=candidate end
		elseif betterValue(candidate,coinWinner) then coinWinner=candidate end
	end
	if candyWinner and (not coinWinner or before(candyWinner,coinWinner)) then return candyWinner end
	return coinWinner
end

return Priority
