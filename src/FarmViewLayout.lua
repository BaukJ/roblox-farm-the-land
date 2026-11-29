-- Layout of the admin "Farm view": a bed for every crop, a row per category, in catalogue order.
-- Everything is counted in tiles. Column is the tile's distance east of the middle, Line its distance
-- north of the south edge. The beds become real plots (see Layout.Register), so crops can be watered,
-- harvested and replanted there like on any farm.
local Layout = {}

-- Tiles across (and deep) for each category's beds. Larger crops widen their own bed and their row.
Layout.Rows = {
	{Category = "Grains", Name = "Grains", Tiles = 1},
	{Category = "Bushes", Name = "Bushes", Tiles = 3},
	{Category = "Saplings", Name = "Trees", Tiles = 4},
}
Layout.GapTiles = 1
-- The default square a crop covers when planted, matching Plots.Footprint.
local function footprintSize(crop)
	if crop.Footprint then return crop.Footprint end
	return crop.Category == "Saplings" and 3 or crop.Category == "Bushes" and 2 or 1
end
-- Plot rows used by the view start here; the farms use rows 1 to 33.
Layout.FirstRow = 101

function Layout.Build(catalog)
	local rows, widest, line = {}, 0, 0
	for _, definition in Layout.Rows do
		local crops = catalog.Order[definition.Category]
		local depth = definition.Tiles
		for _, crop in crops do depth = math.max(depth, footprintSize(crop), crop.Footprint or 0) end
		local width = -Layout.GapTiles
		for _, crop in crops do width += math.max(definition.Tiles, crop.Footprint or 0) + Layout.GapTiles end
		local row = {Name = definition.Name, Category = definition.Category, Depth = depth, Width = width, Line = line, Beds = {}}
		local column = -math.floor(width / 2)
		for _, crop in crops do
			local tiles = math.max(definition.Tiles, crop.Footprint or 0)
			local size = footprintSize(crop)
			table.insert(row.Beds, {
				Crop = crop, Tiles = tiles, Size = size, Column = column,
				-- Beds are centred on their row's depth.
				Line = line + math.floor((depth - tiles) / 2),
			})
			column += tiles + Layout.GapTiles
		end
		table.insert(rows, row)
		widest = math.max(widest, width)
		line += depth + Layout.GapTiles
	end
	return {Rows = rows, Width = widest, Depth = line - Layout.GapTiles}
end

-- Adds the view's tiles to Plots (once) and records each bed's tile ids and planting anchor.
-- Plot X grows westward and Row northward, because the view faces north.
function Layout.Register(Plots, catalog)
	if Plots.AdminLayout then return Plots.AdminLayout end
	local view = Layout.Build(catalog)
	for _, row in view.Rows do
		for _, bed in row.Beds do
			bed.Ids = {}
			for across = 0, bed.Tiles - 1 do
				for deep = 0, bed.Tiles - 1 do
					table.insert(bed.Ids, Plots.AddAdminTile(0 - (bed.Column + across), Layout.FirstRow + bed.Line + deep))
				end
			end
			-- The anchor is the tile Plots.Footprint measures from, so the plant sits in the bed's middle.
			local near = -math.floor((bed.Size - 1) / 2)
			local inset = math.floor((bed.Tiles - bed.Size) / 2)
			local minX = 0 - (bed.Column + bed.Tiles - 1)
			bed.AnchorId = Plots.Index[(Layout.FirstRow + bed.Line + inset - near) .. ":" .. (minX + inset - near)]
		end
	end
	Plots.AdminLayout = view
	return view
end

return Layout
