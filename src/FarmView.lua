-- Admin tool: a field of every crop, fully grown, in catalogue order, north of the farms.
local Catalog = require(game.ReplicatedStorage.Mining.FarmCatalog)
local Plots = require(game.ReplicatedStorage.Mining.FarmPlots)
local Woody = require(game.ReplicatedStorage.Mining.WoodyCropModel)
local Grain = require(game.ReplicatedStorage.Mining.GrainModel)
local Layout = require(script.Parent.FarmViewLayout)
local View = {}

-- South edge of the view. The farms stay well inside this distance of the market.
local ORIGIN = Vector3.new(0, 0, -560)
local FLOOR_MARGIN = 40
local built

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

local function build()
	local layout = Layout.Build(Catalog, Plots.Size)
	local tile = Plots.Size
	local root = Instance.new("Folder")
	root.Name = "FarmView"
	local floorWidth, floorDepth = layout.Width + FLOOR_MARGIN * 2, layout.Depth + FLOOR_MARGIN * 2 + 20
	-- The slab's top is the ground the beds sit on; its centre is half the view north of the south edge.
	local floor = part(root, "Farm view ground", Vector3.new(floorWidth, 2, floorDepth),
		CFrame.new(ORIGIN.X, ORIGIN.Y - 1, ORIGIN.Z - layout.Depth / 2 + 10), Color3.fromHex("5E8F45"), Enum.Material.Grass)
	floor.Name = "Farm view ground"
	local ground = ORIGIN.Y
	for _, row in layout.Rows do
		sign(root, Vector3.new(ORIGIN.X - row.Width / 2 - 8, ground, ORIGIN.Z - row.South - tile / 2), row.Name:upper(), nil, 200)
		for _, bed in row.Beds do
			local crop = bed.Crop
			local center = Vector3.new(ORIGIN.X + bed.X, ground, ORIGIN.Z - bed.North)
			local folder = Instance.new("Folder")
			folder.Name = crop.Id
			folder.Parent = root
			for column = 0, bed.Tiles - 1 do
				for line = 0, bed.Tiles - 1 do
					local offset = Vector3.new((column - (bed.Tiles - 1) / 2) * tile, 0, (line - (bed.Tiles - 1) / 2) * tile)
					part(folder, "Farmland", Vector3.new(tile - .3, .4, tile - .3), CFrame.new(center + offset + Vector3.new(0, .2, 0)),
						Color3.fromHex("6B4630"), Enum.Material.Ground)
				end
			end
			local model = Instance.new("Model")
			model.Name = crop.Produce
			local top = center + Vector3.new(0, .4, 0)
			if crop.Category == "Grains" then
				Grain.Field(model, crop, top)
			else
				Woody.Plant(model, crop, CFrame.new(top), true)
			end
			model.Parent = folder
			-- The sign stands in the gap just in front (south) of the bed.
			local front = center + Vector3.new(0, 0, bed.Tiles * tile / 2 + tile * .5)
			sign(folder, front, crop.Produce, "◉ " .. Catalog.FormatCoins(crop.Price))
		end
	end
	root.Parent = workspace
	return root, layout
end

-- Builds the field once, then moves the admin to its south edge, facing north.
function View.Go(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return "Spawn in first." end
	if not built or not built.Parent then built = build() end
	local target = Vector3.new(ORIGIN.X, ORIGIN.Y + 4, ORIGIN.Z + 24)
	-- Make sure the new area is loaded before arriving.
	pcall(player.RequestStreamAroundAsync, player, target)
	if not player.Character or player.Character ~= character then return end
	character:PivotTo(CFrame.lookAt(target, target + Vector3.new(0, 0, -1)))
	root.AssemblyLinearVelocity = Vector3.zero
	return "Farm view: every crop, in order."
end

return View
