-- Pure rules shared by generic world item spawn points.
local Rules={}

function Rules.ValidPoint(point)
	return type(point)=="table"
		and type(point.SpawnPointId)=="string" and point.SpawnPointId~=""
		and type(point.Items)=="table" and #point.Items>0
		and type(point.AverageSeconds)=="number" and point.AverageSeconds>0 and point.AverageSeconds<math.huge
		and type(point.Limit)=="number" and point.Limit>=1 and point.Limit%1==0
		and (point.BootSpawnChance==nil or type(point.BootSpawnChance)=="number"
			and point.BootSpawnChance>=0 and point.BootSpawnChance<=1)
end

-- Missing chances leave existing configurations unchanged.
function Rules.BootSpawn(chance,unitRandom)
	return type(chance)=="number" and chance>0 and chance<=1
		and type(unitRandom)=="number" and unitRandom>=0 and unitRandom<=1
		and (chance==1 or unitRandom<chance)
end

function Rules.Delay(averageSeconds,unitRandom)
	if type(averageSeconds)~="number" or averageSeconds<=0 or averageSeconds>=math.huge then return nil end
	unitRandom=tonumber(unitRandom) or .5
	if unitRandom~=unitRandom then unitRandom=.5 end
	unitRandom=math.clamp(unitRandom,0,1-1e-9)
	return -averageSeconds*math.log(1-unitRandom)
end

function Rules.Choose(items,index)
	if type(items)~="table" or #items==0 then return nil end
	index=math.floor(tonumber(index) or 1)
	return items[((index-1)%#items)+1]
end

function Rules.CanSpawn(current,limit)
	return type(current)=="number" and current>=0 and type(limit)=="number" and current<limit
end

-- Sample the horizontal rectangle left after keeping the item's footprint and a
-- little breathing room inside the spawn area's bounds.
function Rules.AreaOffset(areaX,areaZ,itemX,itemZ,sampleX,sampleZ,padding)
	padding=math.max(0,tonumber(padding) or 0)
	local rangeX=math.max(0,areaX/2-itemX/2-padding)
	local rangeZ=math.max(0,areaZ/2-itemZ/2-padding)
	return (math.clamp(sampleX,0,1)*2-1)*rangeX,(math.clamp(sampleZ,0,1)*2-1)*rangeZ
end

function Rules.ForceSpawn(points,currentCount,spawn)
	local spawned,full=0,0
	for _,point in points do
		local count=currentCount(point.SpawnPointId)
		if count==nil then continue end
		if not Rules.CanSpawn(count,point.Limit) then
			full+=1
		elseif spawn(point)==true then
			spawned+=1
		end
	end
	return spawned,full
end

return Rules
