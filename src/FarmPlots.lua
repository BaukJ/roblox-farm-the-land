local Plots = {Start = 10, Size = 5, Depth = 25, Radius = 33, Step = .8, Tiles = {}, Index = {}}

local function add(x, row)
	local id = #Plots.Tiles + 1
	Plots.Tiles[id] = {X = x, Row = row, Height = math.floor((row - 1) / 5) * Plots.Step}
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

function Plots.Cost(owned)
	return math.floor(2 * 1.065 ^ (owned - Plots.Start) * 100 + .5) / 100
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
