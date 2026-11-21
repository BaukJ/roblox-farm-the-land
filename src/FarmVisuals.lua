local Catalog = require(game.ReplicatedStorage.Mining.FarmCatalog)
local World = {}
local wood = Color3.fromHex("87593B")
function World.Position(farm,id)
 local cell = farm.Folder["Plot "..id]
 return cell.Position + Vector3.yAxis * (cell.Size.Y/2)
end

local function part(parent, name, size, cf, color, collide, material)
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.CFrame = typeof(cf) == "Vector3" and CFrame.new(cf) or cf
	item.Color = color
	item.Material = material or Enum.Material.SmoothPlastic
	item.Anchored = true
	item.CanCollide = collide == true
	item.CanTouch = false
	item.Parent = parent
	return item
end

local function label(parent, size, offset, text, surface, face)
	local gui = Instance.new(surface and "SurfaceGui" or "BillboardGui")
	if surface then
		gui.Face = face or Enum.NormalId.Front
		gui.CanvasSize = Vector2.new(480, 100)
	else
		gui.Size = UDim2.fromOffset(size.X, size.Y)
		gui.StudsOffsetWorldSpace = offset
		gui.AlwaysOnTop = true
		gui.MaxDistance = 65
	end
	gui.Parent = parent
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 1)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextColor3 = Color3.fromHex("FFF2CF")
	title.TextStrokeTransparency = .35
	title.TextScaled = true
	title.Text = text
	title.Parent = gui
	return title
end

local function leaf(parent, name, size, position, color)
	local item = part(parent, name, size, position, color)
	item.Shape = Enum.PartType.Ball
	item.CanQuery = false
	return item
end

function World.Crop(farm, id, entry)
	local previous = farm.Models[id]
	if previous and entry then
		previous:SetAttribute("Started", entry.Started)
		previous:SetAttribute("GrowAt", entry.GrowAt)
		previous:SetAttribute("ReadyAt", entry.ReadyAt)
		previous:SetAttribute("HarvestsLeft", entry.Left)
		return
	end
	if previous then previous:Destroy() end
	if not entry then farm.Models[id] = nil return end
	local crop = Catalog.Crops[entry.Kind]
	local model = Instance.new("Model")
	model.Name = crop.Produce
	model:SetAttribute("Plot", id)
	model:SetAttribute("FarmSlot", farm.Slot)
	model:SetAttribute("GrowAt", entry.GrowAt)
	model:SetAttribute("ReadyAt", entry.ReadyAt)
	model:SetAttribute("Started", entry.Started)
	model:SetAttribute("Tint", Color3.fromHex(crop.Color))
	model:SetAttribute("Tree", crop.Category == "Saplings")
	model:SetAttribute("Owner", farm.Owner.UserId)
	model:SetAttribute("HarvestsLeft", entry.Left)
	local pos = World.Position(farm, id)
	local green = Color3.fromHex("68984D")
	local anchor = part(model, "Anchor", Vector3.new(.2,.2,.2), pos + Vector3.yAxis * .2, green)
	anchor.Transparency = 1
	anchor.CanQuery = false
	model.PrimaryPart = anchor
	local fruit = Color3.fromHex(crop.Color)
	if crop.Category == "Saplings" then
		local trunk = part(model, "Growth", Vector3.new(.85, 6, .85), pos + Vector3.yAxis * 3, wood, false, Enum.Material.Wood)
		trunk:SetAttribute("Plot", id)
		trunk:SetAttribute("FarmSlot", farm.Slot)
		for index = 0, 5 do
			local angle = index * math.pi / 3
			local spread = Vector3.new(math.cos(angle) * 2.6, 0, math.sin(angle) * 2.6)
			leaf(model, "Growth", Vector3.new(4, 4, 4), pos + spread * .65 + Vector3.yAxis * (5.8 + index % 2), green:Lerp(fruit, .12 * (index % 3)))
			leaf(model, "Fruit", Vector3.one * .7, pos + spread + Vector3.yAxis * (5 + index % 2), fruit)
		end
		leaf(model, "Growth", Vector3.one * 4.6, pos + Vector3.yAxis * 8, green)
	else
		for i = 1, 7 do
			local angle = i * 2.4
			local base = pos + Vector3.new(math.cos(angle) * (i % 3) * .56, 0, math.sin(angle) * (i % 3) * .56)
			local height = 1.25 + i % 3 * .4
			local stem = part(model, "Growth", Vector3.new(.11, height, .11), base + Vector3.yAxis * height / 2, green)
			stem.CanQuery = false
			leaf(model, "Growth", Vector3.new(.62, .16, .22), base + Vector3.new(.23, height * .52, 0), green)
			leaf(model, "Fruit", Vector3.new(.35, .62, .35), base + Vector3.yAxis * height, fruit)
		end
	end
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model.Parent = farm.Root
	farm.Models[id] = model
end

function World.Drop(farm, id, record)
	local previous = farm.Drops[id]
	if previous then previous:Destroy() end
	farm.Drops[id] = nil
	if not record then return end
	local crop = Catalog.Item(record.Key)
	local color = crop and Color3.fromHex(crop.Color) or Color3.fromHex("E1B675")
	local variant = 0
	for i=1,#record.Key do variant=(variant*17+string.byte(record.Key,i))%997 end
	local angle=variant/997*math.pi*2
	local position = World.Position(farm, record.Plot) + Vector3.new(math.cos(angle)*1.48, .36, math.sin(angle)*1.48)
	local drop = part(farm.Folder, "Dropped produce", Vector3.new(.95, .7, .95), position, color)
	drop.Shape = Enum.PartType.Ball
	drop.CanQuery = true
	drop:SetAttribute("Drop", id)
	drop:SetAttribute("FarmSlot", farm.Slot)
	label(drop, Vector2.new(118, 22), Vector3.yAxis * 1.1, crop.Produce .. " ×" .. record.Count)
	farm.Drops[id] = drop
end

return World
