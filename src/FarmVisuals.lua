local Catalog = require(game.ReplicatedStorage.Mining.FarmCatalog)
local Plots = require(game.ReplicatedStorage.Mining.FarmPlots)
local cans=require(game.ReplicatedStorage.Mining.Config).FarmWateringCans
local Woody = require(game.ReplicatedStorage.Mining.WoodyCropModel)
local GemTree = require(game.ReplicatedStorage.Mining.ChristmasGemTree)
local Grain = require(game.ReplicatedStorage.Mining.GrainModel)
local Candy = require(game.ReplicatedStorage.Mining.CandyCaneModel)
local World = {}
local wood = Color3.fromHex("87593B")
function World.Position(farm,id)
 local cell = farm.Folder["Plot "..id]
 local surface = cell:FindFirstChild("PlotSurface") or cell
 return Vector3.new(cell.Position.X,surface.Position.Y+surface.Size.Y/2,cell.Position.Z)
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

function World.PlantingTool(crop,kind)
	local tool=Instance.new("Tool")
	tool.Name=kind=="Seed" and crop.Name or crop.Produce
	tool.ManualActivationOnly=true
	tool.CanBeDropped=false
	local tint=Color3.fromHex(crop.Color)
	local sapling=crop.Category=="Saplings"
	local bush=crop.Category=="Bushes"
	local sack=part(tool,"Handle",sapling and Vector3.new(.16,1.1,.16) or Vector3.new(.68,.78,.46),CFrame.new(),bush and Color3.fromHex("568543") or sapling and wood or Color3.fromHex("B58B59"),false,Enum.Material.Fabric)
	if not sapling then sack.Shape=Enum.PartType.Ball end
	local function detail(name,size,offset,color,shape)
		local piece=part(tool,name,size,sack.CFrame*offset,color,false)
		piece.Shape=shape or Enum.PartType.Block
		local weld=Instance.new("WeldConstraint")
		weld.Part0=sack
		weld.Part1=piece
		weld.Parent=piece
		return piece
	end
	if bush then
		for i,offset in {Vector3.new(-.28,.14,0),Vector3.new(.26,.09,0),Vector3.new(0,.32,.12)} do
			detail("Leaf cluster",Vector3.new(.55,.43,.48),CFrame.new(offset),Color3.fromHex(i==2 and "6D9E4E" or "83AE58"),Enum.PartType.Ball)
		end
	elseif sapling then
		for _,side in {-1,1} do
			detail("Leaf",Vector3.new(.46,.14,.28),CFrame.new(side*.22,.38+side*.15,0)*CFrame.Angles(0,0,side*.45),Color3.fromHex("81AE55"),Enum.PartType.Ball)
		end
		detail("Leaf",Vector3.new(.35,.18,.25),CFrame.new(0,.68,0),Color3.fromHex("9ABD67"),Enum.PartType.Ball)
	else
		detail("Tied top",Vector3.new(.28,.22,.24),CFrame.new(0,.37,0),Color3.fromHex("CBA16F"))
		detail("Seed patch",Vector3.new(.33,.39,.08),CFrame.new(0,0,-.23),tint,Enum.PartType.Ball)
	end
	for _,piece in tool:GetChildren() do
		piece.Massless=true
		piece.CanQuery=false
		piece.Anchored=false
	end
	return tool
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

function World.Harvest(farm,id)
	local model=farm.Models[id]
	if not model then return end
	local pieces={}
	local candy=model:GetAttribute("Candy")==true
	for _,node in model:GetChildren() do
		if node.Name=="Fruit" and (candy or not node:GetAttribute("FruitDetail")) then
			table.insert(pieces,{node.CFrame,node.Size,node.Color,candy and node.Shape.Name or nil,node:GetAttribute("FruitGroup"),node:GetAttribute("FruitPivot")})
		end
	end
	local center=model.PrimaryPart.Position
	for _,viewer in game.Players:GetPlayers() do
		local root=viewer.Character and viewer.Character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position-center).Magnitude<65 then
			game.ReplicatedStorage.Mining.FarmHarvestFX:FireClient(viewer,center,pieces,candy and "Candy" or model:GetAttribute("GemTree") and "Gem" or model:GetAttribute("Tree"))
		end
	end
end

function World.Assignment(tile,assigned)
	tile:SetAttribute("FarmerAssigned",assigned or nil)
	local old=tile:FindFirstChild("FarmerOutline")
	if old then old:Destroy() end
	if not assigned then return end
	local edges=Instance.new("Folder")
	edges.Name="FarmerOutline"
	local surface=tile:FindFirstChild("PlotSurface") or tile
	local height=surface.Size.Y/2+.018
	local half=surface.Size.X/2-.06
	local tint=Color3.fromHex("55BBFF")
	for _,sign in {-1,1} do
		for _,line in {
			{Vector3.new(half*2,.037,.07),CFrame.new(0,height,sign*half)},
			{Vector3.new(.07,.037,half*2),CFrame.new(sign*half,height,0)},
		} do
			local edge=part(edges,"Blue edge",line[1],surface.CFrame*line[2],tint,false,Enum.Material.Neon)
			edge.CanQuery=false
			edge.CastShadow=false
		end
	end
	edges.Parent=tile
end

function World.Crop(farm, id, entry)
	local tile=farm.Folder["Plot "..id]
	tile:SetAttribute("HarvestReadyAt",entry and Catalog.RealCropTime(entry.ReadyAt,entry.WetAt,cans[entry.WetSource]))
	tile:SetAttribute("FarmCropCategory",entry and Catalog.Crops[entry.Kind].Category)
	local planted=entry and Catalog.Crops[entry.Kind]
	tile:SetAttribute("FarmFootprint",planted and planted.Footprint or nil)
	tile:SetAttribute("GrainPlanted",planted and planted.Category=="Grains" and not planted.Candy or nil)
	local previous = farm.Models[id]
	if previous and entry then
		previous:SetAttribute("WetSource",entry.WetSource)
		previous:SetAttribute("WetAt",entry.WetAt)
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
	model:SetAttribute("WetSource",entry.WetSource)
	model:SetAttribute("WetAt",entry.WetAt)
	model:SetAttribute("GrowAt", entry.GrowAt)
	model:SetAttribute("ReadyAt", entry.ReadyAt)
	model:SetAttribute("Started", entry.Started)
	model:SetAttribute("Tint", Color3.fromHex(crop.Color))
	model:SetAttribute("Tree", crop.Category ~= "Grains")
	model:SetAttribute("Candy", crop.Candy and not crop.Gem or nil)
	model:SetAttribute("GemTree",crop.Gem or nil)
	model:SetAttribute("Owner", farm.Owner.UserId)
	model:SetAttribute("HarvestsLeft", entry.Left)
	local pos = World.Position(farm,id)
	if crop.Footprint then
		pos+=tile.CFrame:VectorToWorldSpace(Vector3.new(Plots.Size/2,0,Plots.Size/2))
	elseif crop.Category=="Bushes" then
		local half=tile.Size.X/2
		pos+=tile.CFrame:VectorToWorldSpace(Vector3.new(half,0,half))
	end
	local green = Color3.fromHex("68984D")
	local anchor = part(model, "Anchor", Vector3.new(.2,.2,.2), pos + Vector3.yAxis * .2, green)
	anchor.Transparency = 1
	anchor.CanQuery = false
	model.PrimaryPart = anchor
	if crop.Id=="ChristmasGemTree" then
		GemTree.Plant(model,crop,CFrame.new(pos)*tile.CFrame.Rotation)
	elseif crop.Candy then
		Candy.Plant(model,crop,CFrame.new(pos)*tile.CFrame.Rotation)
		-- Canes start hidden; each client grows them in from their feet.
		for _,piece in model:GetChildren() do
			if piece.Name=="Fruit" then piece.Transparency=1 end
		end
	elseif crop.Category=="Grains" then
		Grain.Field(model,crop,pos)
	else
		local trunk=Woody.Plant(model,crop,CFrame.new(pos)*tile.CFrame.Rotation,false)
		if trunk then
			-- Tree trunks are solid; bush stems have no trunk.
			trunk.CanCollide=true
			trunk.CanQuery=true
			trunk:SetAttribute("Plot",id)
			trunk:SetAttribute("FarmSlot",farm.Slot)
		end
	end
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model.Parent = farm.Root
	farm.Models[id] = model
	tile:SetAttribute("FarmFootprint",crop.Footprint or nil)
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
