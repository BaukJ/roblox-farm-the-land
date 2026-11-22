local Plots = {Start = 81, LayoutVersion = 2, Size = 5, Depth = 25, Radius = 33, Step = .8, Tiles = {}, Index = {}}

local function add(x, row)
	local id = #Plots.Tiles + 1
	Plots.Tiles[id] = {X = x, Row = row, Height = math.floor((row - 1) / 3) * Plots.Step}
	Plots.Index[row .. ":" .. x] = id
end

for row = 1, Plots.Depth do
	local halfWidth = math.min(9, 1 + math.max(0, math.floor((row - 3) / 2)))
	add(0, row)
	for x = 1, halfWidth do
		add(-x, row)
		add(x, row)
	end
end

-- Keep existing plot IDs stable for planted crops and harvest drops.
local legacyPlotCount = #Plots.Tiles
Plots.UnlockOrder = {}
local function unlock(id)
	table.insert(Plots.UnlockOrder,id)
	Plots.Tiles[id].UnlockRank=#Plots.UnlockOrder
end
for row = 1, 9 do
	for _, x in {0,-1,1,-2,2,-3,3,-4,4} do
		local key=row..":"..x
		if not Plots.Index[key] then add(x,row) end
		unlock(Plots.Index[key])
	end
end
for id = 1, legacyPlotCount do
	if not Plots.Tiles[id].UnlockRank then unlock(id) end
end

function Plots.LoadOwned(owned,layoutVersion)
	if layoutVersion == Plots.LayoutVersion then
		return math.clamp(owned,Plots.Start,#Plots.Tiles)
	end
	local legacyStart = 10
	local purchased = math.clamp(owned,legacyStart,legacyPlotCount) - legacyStart
	return math.min(Plots.Start+purchased,#Plots.Tiles)
end

function Plots.Cost(owned)
	return math.round(20 * 1.065 ^ (owned - Plots.Start))
end

function Plots.Footprint(id, tree)
	local tile = Plots.Tiles[id]
	if not tile then return end
	if not tree then return {id} end
	local cells = {}
	for row = tile.Row - 4, tile.Row + 4 do
		for x = tile.X - 4, tile.X + 4 do
			local cell = Plots.Index[row .. ":" .. x]
			if not cell then return end
			table.insert(cells, cell)
		end
	end
	return cells
end

return Plots
