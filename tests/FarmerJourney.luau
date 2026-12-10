local Journey = require("../src/FarmerJourney")

local route = Journey.Build({
	{0, 0, 0},
	{0, 4, 10},
	{10, 4, 10},
})
assert(route.Distance == 20, "journey distance preserves horizontal movement semantics")
assert(Journey.Duration(route, 5) == 4 and Journey.Duration(route, 2.5) == 8, "speed controls expected arrival")

local point, facing, segment, arrived = Journey.At(route, 1, 5)
assert(math.abs(point[1]) < .001 and math.abs(point[2] - 2) < .001 and math.abs(point[3] - 5) < .001, "route interpolation includes precomputed elevation")
assert(facing[3] == 1 and segment == 1 and not arrived, "first segment direction and index")

point = Journey.At(route, .1, 5)
assert(math.abs(point[2]) < .001, "climbing routes hold the current tread height before the first riser")
point = Journey.At(route, .2, 5)
assert(point[2] > 0 and point[2] < 1, "climbing routes advance in stair risers instead of a straight slope")

point, facing, segment, arrived = Journey.At(route, 3, 5)
assert(math.abs(point[1] - 5) < .001 and math.abs(point[2] - 4) < .001 and math.abs(point[3] - 10) < .001, "segment boundary interpolation")
assert(facing[1] == 1 and facing[3] == 0 and segment == 2 and not arrived, "second segment direction")

point, _, segment, arrived = Journey.At(route, 100, 5)
assert(point[1] == 10 and point[2] == 4 and point[3] == 10 and segment == 2 and arrived, "late clients clamp to exact destination")
local early = Journey.At(route, -5, 5)
assert(early[1] == 0, "early clients clamp to route origin")

local verticalOnly = Journey.Build({{0, 0, 0}, {0, 4, 0}, {0, 4, 8}})
assert(verticalOnly.Distance == 8, "vertical segment does not change horizontal-distance travel duration")
local flat = Journey.Encode(route, 7, 123, 5, true, "Sell")
assert(flat.r == 7 and flat.t == 123 and flat.v == 5 and flat.c and flat.d == "Sell", "journey delta contains revision, start, speed and task state")
local decoded = Journey.Decode(flat)
local decodedPoint = Journey.At(decoded, 3, 5)
assert(decoded.Distance == route.Distance and decodedPoint[1] == 5, "encoded journey reconstructs identically")
local duplicate = Journey.Build({{3, 0, 4}, {3, 0, 4}, {3, 2.345, 9}})
local duplicatePoint, _, duplicateSegment = Journey.At(duplicate, 0, 5)
assert(duplicatePoint[1] == 3 and duplicatePoint[3] == 4 and duplicateSegment == 2, "zero-length route segments do not skip the origin")
local quantized = Journey.Decode(Journey.Encode(duplicate, 8, 2, 5, false, "Plot"))
assert(math.abs(quantized.Points[3][2] - 2.35) < .001, "replicated route coordinates round to hundredths of a stud")
print("PASS: route distances, horizontal speed, interpolation, stairs, boundaries, late arrivals and serialized state")
