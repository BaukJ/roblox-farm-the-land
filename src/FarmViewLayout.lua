-- Pure layout for the admin "Farm view": one bed per crop, a row per category, in catalogue order.
-- Distances are in studs. X runs east; North is the distance north of the south edge of the view.
local Layout = {}

-- Tiles across (and deep) for each category's beds. Larger crops widen their own bed and their row.
Layout.Rows = {
	{Category = "Grains", Name = "Grains", Tiles = 1},
	{Category = "Bushes", Name = "Bushes", Tiles = 3},
	{Category = "Saplings", Name = "Trees", Tiles = 4},
}
Layout.GapTiles = 1

function Layout.Build(catalog, tile)
	local gap = Layout.GapTiles * tile
	local rows, widest, north = {}, 0, 0
	for _, definition in Layout.Rows do
		local crops = catalog.Order[definition.Category]
		local tiles = definition.Tiles
		for _, crop in crops do tiles = math.max(tiles, crop.Footprint or 0) end
		local depth = tiles * tile
		local width = -gap
		for _, crop in crops do width += math.max(definition.Tiles, crop.Footprint or 0) * tile + gap end
		local row = {Name = definition.Name, Category = definition.Category, Depth = depth, Width = width, South = north, Beds = {}}
		local x = -width / 2
		for _, crop in crops do
			local size = math.max(definition.Tiles, crop.Footprint or 0)
			table.insert(row.Beds, {Crop = crop, Tiles = size, X = x + size * tile / 2, North = north + depth / 2})
			x += size * tile + gap
		end
		table.insert(rows, row)
		widest = math.max(widest, width)
		north += depth + gap
	end
	return {Rows = rows, Width = widest, Depth = north - gap}
end

return Layout
