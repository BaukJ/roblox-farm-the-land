-- Deterministic, horizontal-distance route timing shared by server and clients.
-- Points use {x, y, z} triples so serialized journeys stay compact.
local Journey = {}
-- Farmers use horizontal distance for their route timing, but large height changes
-- should read as separate stair risers instead of a straight ramp between points.
local MAX_RISER_HEIGHT = 0.72
local MIN_STAIR_RISE = 0.12

local function point(value)
	if typeof and typeof(value) == "Vector3" then
		return {value.X, value.Y, value.Z}
	end
	return {value[1] or value.x, value[2] or value.y, value[3] or value.z}
end

local function horizontalLength(a, b)
	local dx, dz = b[1] - a[1], b[3] - a[3]
	return math.sqrt(dx * dx + dz * dz)
end

function Journey.Build(points)
	local route = {Points = {}, Cumulative = {}, Distance = 0}
	for _, raw in points do
		local p = point(raw)
		assert(type(p[1]) == "number" and type(p[2]) == "number" and type(p[3]) == "number", "route point must contain x, y, z")
		local prior = route.Points[#route.Points]
		table.insert(route.Points, p)
		if prior then route.Distance += horizontalLength(prior, p) end
		table.insert(route.Cumulative, route.Distance)
	end
	if #route.Points == 1 then
		table.insert(route.Points, table.clone(route.Points[1]))
		table.insert(route.Cumulative, route.Distance)
	end
	return route
end

function Journey.Duration(route, speed)
	return route.Distance / math.max(.001, speed)
end

function Journey.At(route, elapsed, speed)
	local points, cumulative = route.Points, route.Cumulative
	if #points == 0 then return {0, 0, 0}, {0, 0, 1}, 0, true end
	local travelled = math.clamp(elapsed * math.max(.001, speed), 0, route.Distance)
	if travelled >= route.Distance then
		local a = points[math.max(1, #points - 1)]
		local b = points[#points]
		local length = horizontalLength(a, b)
		local facing = length > .001 and {(b[1]-a[1])/length, 0, (b[3]-a[3])/length} or {0, 0, 1}
		return table.clone(b), facing, #points - 1, true
	end
	local segment = 1
	while segment < #points and (cumulative[segment + 1] < travelled
		or horizontalLength(points[segment], points[segment + 1]) < .001) do segment += 1 end
	local a, b = points[segment], points[segment + 1]
	local startDistance = cumulative[segment] or 0
	local length = horizontalLength(a, b)
	local alpha = length > .001 and math.clamp((travelled - startDistance) / length, 0, 1) or 1
	local facing = length > .001 and {(b[1]-a[1])/length, 0, (b[3]-a[3])/length} or {0, 0, 1}
	local rise = b[2] - a[2]
	local heightAlpha = alpha
	if math.abs(rise) >= MIN_STAIR_RISE then
		local risers = math.max(1, math.ceil(math.abs(rise) / MAX_RISER_HEIGHT))
		-- Route points are generally centered on a tread, so the next riser sits
		-- halfway between them. Evenly spaced risers also suit the farm's broader
		-- terrace climbs, without changing horizontal travel time.
		heightAlpha = math.floor(alpha * risers + .5) / risers
	end
	return {a[1] + (b[1]-a[1])*alpha, a[2] + rise*heightAlpha, a[3] + (b[3]-a[3])*alpha}, facing, segment, false
end

function Journey.Encode(route, revision, startedAt, speed, carrying, destination)
	local flat = table.create(#route.Points * 3)
	for _, p in route.Points do
		local index = #flat
		-- Hundredth-stud coordinates keep the replicated waypoint list compact while
		-- remaining well inside the existing route placement tolerance.
		flat[index + 1], flat[index + 2], flat[index + 3] = math.round(p[1]*100), math.round(p[2]*100), math.round(p[3]*100)
	end
	return {r = revision, t = startedAt, v = speed, c = carrying == true, d = destination, p = flat}
end

function Journey.Decode(encoded)
	local points = {}
	for i = 1, #encoded.p, 3 do
		table.insert(points, {encoded.p[i]/100, encoded.p[i + 1]/100, encoded.p[i + 2]/100})
	end
	return Journey.Build(points)
end

return Journey
