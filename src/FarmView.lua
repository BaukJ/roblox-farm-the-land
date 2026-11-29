-- Admin Farm view: real, fresh-planted plots for every crop, north of the farms (see FarmViewLayout).
-- The plots live in the admin's own farm folder, so planting, watering and harvesting work as usual.
local Catalog = require(game.ReplicatedStorage.Mining.FarmCatalog)
local Plots = require(game.ReplicatedStorage.Mining.FarmPlots)
local Layout = require(game.ReplicatedStorage.Mining.FarmViewLayout)
local Market = require(script.Parent.FarmMarket)
local View = {}

local plotApi = {Instance = Instance, Vector3 = Vector3, CFrame = CFrame, Color3 = Color3, Enum = Enum}
-- South edge of the view, centred east to west. The farms stay well inside this distance of the market.
local ORIGIN = CFrame.new(0, 0, -560) * CFrame.Angles(0, math.pi, 0)
local FLOOR_MARGIN = 40
local world
local user

local function part(parent, name, size, frame, color, material)
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.CFrame = frame
	item.Color = color
	item.Material = material or Enum.Material.SmoothPlastic
	item.Anchored = true
	item.TopSurface = Enum.SurfaceType.Smooth
	item.BottomSurface = Enum.SurfaceType.Smooth
	item.Parent = parent
	return item
end

local function sign(parent, position, title, subtitle, width)
	local post = part(parent, "Sign post", Vector3.new(.5, 4, .5), CFrame.new(position + Vector3.new(0, 2, 0)), Color3.fromHex("87593B"), Enum.Material.Wood)
	post.CanCollide = false
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(width or 190, subtitle and 46 or 30)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 220
	gui.Parent = post
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.fromHex("FFF2CF")
	label.TextStrokeTransparency = .3
	label.TextScaled = true
	label.Text = subtitle and (title .. "\n" .. subtitle) or title
	label.Parent = gui
end

-- Where a plot's top surface sits: X counts westward and Row northward from the origin.
local function topFrame(tile)
	return ORIGIN * CFrame.new(tile.X * Plots.Size, 0, (tile.Row - Layout.FirstRow + .5) * Plots.Size)
end

-- The same plot the market bakes for each farm, at the tile's place in the view.
local function buildPlot(folder, id)
	local tile = Plots.Tiles[id]
	local size = Plots.Size
	local edgeDepth, edgeWidth, radius = .18, .14, .4
	local height = tile.Height + .4 - edgeDepth
	local top = topFrame(tile)
	local cell = part(folder, "Plot " .. id, Vector3.new(size, height, size), top * CFrame.new(0, -edgeDepth - height / 2, 0),
		Color3.fromHex("87A268"), Enum.Material.Grass)
	cell:SetAttribute("PlotId", id)
	local surfaceSize = size - edgeWidth * 2
	local cap = top * CFrame.new(0, -edgeDepth / 2, 0)
	local function topPiece(name, pieceSize, frame, shape)
		local piece = part(cell, name, pieceSize, cap * frame, Color3.fromHex("87A268"), Enum.Material.Grass)
		if shape then piece.Shape = shape end
		piece.CastShadow = name == "PlotSurface"
		piece:SetAttribute("PlotId", id)
		piece:SetAttribute("PlotTop", true)
	end
	topPiece("PlotSurface", Vector3.new(surfaceSize - 2 * radius, edgeDepth, surfaceSize), CFrame.new())
	for _, side in {-1, 1} do
		local x = side * (surfaceSize / 2 - radius)
		topPiece("Rounded edge", Vector3.new(radius, edgeDepth, surfaceSize - 2 * radius), CFrame.new(x + side * radius / 2, 0, 0))
		for _, endSign in {-1, 1} do
			local z = endSign * (surfaceSize / 2 - radius)
			topPiece("Rounded corner", Vector3.new(edgeDepth, radius * 2, radius * 2), CFrame.new(x, -.012, z) * CFrame.Angles(0, 0, math.pi / 2), Enum.PartType.Cylinder)
		end
	end
	Market.PaintPlot(cell, "Dirt", plotApi)
	return cell
end

-- The ground and signs are shared and built once.
local function buildWorld(view)
	local root = Instance.new("Folder")
	root.Name = "FarmView"
	local size = Plots.Size
	local floorWidth, floorDepth = (view.Width + 2) * size + FLOOR_MARGIN * 2, (view.Depth + 2) * size + FLOOR_MARGIN * 2
	-- The slab's top sits just under the plots' bottoms; its middle is halfway up the view.
	part(root, "Farm view ground", Vector3.new(floorWidth, 2, floorDepth),
		ORIGIN * CFrame.new(0, -1.5, (view.Depth * size) / 2 - 10), Color3.fromHex("5E8F45"), Enum.Material.Grass)
	local function point(column, line)
		return (ORIGIN * CFrame.new(-column * size, 0, line * size)).Position
	end
	for _, row in view.Rows do
		sign(root, point(-math.floor(row.Width / 2) - 1.5, row.Line + row.Depth / 2), row.Name:upper(), nil, 200)
		for _, bed in row.Beds do
			sign(root, point(bed.Column + (bed.Tiles - 1) / 2, bed.Line - .5), bed.Crop.Produce, "◉ " .. Catalog.FormatCoins(bed.Crop.Price))
		end
	end
	root.Parent = workspace
	return root
end

function View.Layout()
	return Layout.Register(Plots, Catalog)
end

-- Builds (or reuses) the plots in this farm folder. Returns false if another admin is using the view.
function View.Prepare(player, folder)
	if user and user ~= player and user.Parent then return false end
	user = player
	local view = View.Layout()
	if not world or not world.Parent then world = buildWorld(view) end
	for _, row in view.Rows do
		for _, bed in row.Beds do
			for _, id in bed.Ids do
				if not folder:FindFirstChild("Plot " .. id) then buildPlot(folder, id) end
			end
		end
	end
	return true
end

-- Removes the plots when their owner's farm is released, so the next player of the folder starts clean.
function View.Release(player, folder)
	if user == player then user = nil end
	for _, child in folder:GetChildren() do
		local id = tonumber(child.Name:match("^Plot (%d+)$"))
		if id and Plots.AdminTiles[id] then child:Destroy() end
	end
end

-- Moves the admin to the south edge of the view, facing north.
function View.Teleport(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local target = (ORIGIN * CFrame.new(0, 4, -20)).Position
	-- Make sure the new area is loaded before arriving.
	pcall(player.RequestStreamAroundAsync, player, target)
	if player.Character ~= character then return end
	character:PivotTo(CFrame.lookAt(target, target + Vector3.new(0, 0, -1)))
	root.AssemblyLinearVelocity = Vector3.zero
end

return View
