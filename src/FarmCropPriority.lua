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

-- A group winner is the highest ripe tier for grains/trees, or the earliest
-- ripe crop for other categories. Different categories then keep ready-time order.
function Priority.Select(ready,preference)
	if preference=="FirstReady" then
		local selected
		for _,candidate in ready do
			if not selected or before(candidate,selected) then selected=candidate end
		end
		return selected
	end

	local bestByCategory={}
	for _,candidate in ready do
		local crop=candidate.Crop
		local category=crop.Category
		local current=bestByCategory[category]
		local ranked=category=="Grains" or category=="Saplings"
		local tier=ranked and (crop.Tier or 0) or 0
		local currentTier=current and ranked and (current.Crop.Tier or 0) or 0
		if not current or tier>currentTier or tier==currentTier and before(candidate,current) then
			bestByCategory[category]=candidate
		end
	end

	local selected
	for _,candidate in bestByCategory do
		if not selected or before(candidate,selected) then selected=candidate end
	end
	return selected
end

return Priority
