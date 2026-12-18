-- Counts planted crops, one per plant, at the time a player returns.
local Return={}
local categories={Grains=true,Bushes=true,Saplings=true}

function Return.Summary(crops,catalog,lastSeen,now,cropTime)
	local known=type(lastSeen)=="number" and lastSeen>0 and lastSeen<=now
	local result={Known=known,Grains={Total=0,Grown=0,Ready=0},Bushes={Total=0,Grown=0,Ready=0},Saplings={Total=0,Grown=0,Ready=0}}
	for _,entry in crops do
		local crop=type(entry)=="table" and catalog[entry.Kind]
		if not crop or not categories[crop.Category] or type(entry.GrowAt)~="number" or type(entry.ReadyAt)~="number" or (entry.Left or 0)<=0 then continue end
		local group=result[crop.Category]
		local current=cropTime(entry,now)
		group.Total+=1
		if known and cropTime(entry,lastSeen)<entry.GrowAt and current>=entry.GrowAt then group.Grown+=1 end
		if current>=entry.ReadyAt then group.Ready+=1 end
	end
	return result
end

return Return
