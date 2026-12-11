local Clock={}

local function interval(startAt,endAt,cursor,now)
	if type(startAt)~="number" or type(endAt)~="number" then return 0,0 end
	local first=math.max(startAt,cursor or 0)
	local last=math.min(now,endAt)
	if last<=first then return 0,0 end
	return last-first,first
end

function Clock.CropTime(now,wetAt,source,cursor,snowfallStartedAt,snowfallUntil,snowfallMultiplier)
	local waterDuration,waterStart=0,0
	local waterMultiplier=1
	if wetAt and source then
		waterDuration,waterStart=interval(wetAt,wetAt+source.Duration,cursor,now)
		waterMultiplier=source.Multiplier
	end
	local snowfallDuration,snowfallStart=interval(snowfallStartedAt,snowfallUntil,cursor,now)
	local snowfallMultiplier=snowfallDuration>0 and (snowfallMultiplier or 1) or 1
	local waterUntil=wetAt and source and wetAt+source.Duration or 0
	local overlap=math.max(0,math.min(now,waterUntil,snowfallUntil or 0)
		-math.max(cursor or 0,wetAt or 0,snowfallStartedAt or 0))
	local extra=waterDuration*(waterMultiplier-1)+snowfallDuration*(snowfallMultiplier-1)
		extra+=overlap*(waterMultiplier-1)*(snowfallMultiplier-1)
	return now+extra
end

function Clock.RealCropTime(target,wetAt,source,cursor,snowfallStartedAt,snowfallUntil,snowfallMultiplier)
	if target<=0 then return target end
	local low,high=0,target
	for _=1,48 do
		local mid=(low+high)*.5
		if Clock.CropTime(mid,wetAt,source,cursor,snowfallStartedAt,snowfallUntil,snowfallMultiplier)>=target then high=mid else low=mid end
	end
	return high
end

function Clock.Water(entry,now,key,sources,snowfallStartedAt,snowfallUntil,snowfallMultiplier)
	local previous=sources[entry.WetSource]
	if entry.WetAt and previous and now<entry.WetAt+previous.Duration then return false end
	local elapsed=Clock.CropTime(now,entry.WetAt,previous,entry.SantaSnowfallCursor,
		snowfallStartedAt,snowfallUntil,snowfallMultiplier)-now
	if now+elapsed>=entry.ReadyAt then return false end
	entry.Started-=elapsed
	entry.GrowAt-=elapsed
	entry.ReadyAt-=elapsed
	entry.SantaSnowfallCursor=now
	entry.WetAt=now
	entry.WetSource=key
	return true
end

return Clock
