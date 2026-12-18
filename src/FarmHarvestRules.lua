local Harvest={}

-- A harvested grain is a different toolbelt item from its purchased seed.
function Harvest.AutoEquip(crop,owned,slots)
	if not crop or crop.Category~="Grains" or crop.Candy or crop.Gem or owned~=0 then return false end
	local key="Produce:"..crop.Id
	return not table.find(string.split(slots or "",","),key)
end

return Harvest
