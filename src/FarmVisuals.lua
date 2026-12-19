local Catalog = require(game.ReplicatedStorage.Mining.FarmCatalog)
local Plots = require(game.ReplicatedStorage.Mining.FarmPlots)
local Config=require(game.ReplicatedStorage.Mining.Config)
local cans=Config.FarmWateringCans
local CropClock=require(game.ReplicatedStorage.Mining.FarmCropClock)
local Woody = require(game.ReplicatedStorage.Mining.WoodyCropModel)
local GemTree = require(game.ReplicatedStorage.Mining.ChristmasGemTree)
local FarmGrain = require(script.Parent.FarmGrainField)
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

local function attachBushFruit(model,crop,origin)
	local groups={}
	for _,item in model:GetChildren() do
		if item.Name=="Fruit" and item:IsA("BasePart") then
			local key=item:GetAttribute("FruitGroup")
			if key~=nil then
				local group=groups[key]
				if group then
					table.insert(group.Parts,item)
				else
					groups[key]={Parts={item},Pivot=item:GetAttribute("FruitPivot")}
				end
			end
		end
	end
	local foliage=Color3.fromHex("6F984D")
	local leafColor=Color3.fromHex(crop.Color):Lerp(foliage,.78)
	for key,group in groups do
		local pivot=group.Pivot
		if typeof(pivot)=="Vector3" then
			local sum,count=Vector3.zero,0
			for _,item in group.Parts do
				if item:GetAttribute("FruitDetail")~=true then sum+=item.Position;count+=1 end
			end
			if count>0 then
				local center=sum/count
				local horizontal=Vector3.new(pivot.X-origin.X,0,pivot.Z-origin.Z)
				if horizontal.Magnitude>.01 then
					local outward=horizontal.Unit
					local hanging=crop.Id=="Blackcurrant" or crop.Id=="Redcurrant" or crop.Id=="Elderberry"
					local shift=-outward*(hanging and .5 or .7)+Vector3.yAxis*(hanging and .1 or .18)
					local newPivot=pivot+shift
					for _,item in group.Parts do
						item.CFrame=CFrame.new(item.Position+shift)*item.CFrame.Rotation
						item:SetAttribute("FruitPivot",newPivot)
					end
					local target=center+shift
					local start=newPivot-outward*.45
					local finish=target-outward*.22
					local delta=finish-start
					if delta.Magnitude>.08 then
						local axis=delta.Unit
						local cross=math.abs(axis.Y)>.98 and Vector3.zAxis or Vector3.yAxis
						local stem=part(model,"Fruit",Vector3.new(delta.Magnitude,.1,.1),CFrame.fromMatrix((start+finish)/2,axis,cross:Cross(axis).Unit),foliage,false,Enum.Material.SmoothPlastic)
						stem.Shape=Enum.PartType.Cylinder
						stem.Transparency=1
						stem:SetAttribute("FruitGroup",key);stem:SetAttribute("FruitPivot",newPivot);stem:SetAttribute("FruitDetail",true)
					end
					local right=Vector3.new(-outward.Z,0,outward.X)
					local collar=finish-outward*.05
					for side in {-1,1} do
						local position=collar+right*(side*.105)+Vector3.yAxis*(side==1 and .055 or 0)
						local leaf=part(model,"Fruit",Vector3.new(.3,.08,.15),CFrame.lookAt(position,position+right*side)*CFrame.Angles(0,0,side*.25),leafColor,false)
						leaf.Shape=Enum.PartType.Ball
						leaf.Transparency=1
						leaf:SetAttribute("FruitGroup",key);leaf:SetAttribute("FruitPivot",newPivot);leaf:SetAttribute("FruitDetail",true)
					end
				end
			end
		end
	end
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
	-- A depleted woody plant is removed immediately. Send its visible structure so
	-- clients can finish the shake even after the model has been removed.
	local structure
	if model:GetAttribute("Tree") and not candy and model:GetAttribute("HarvestsLeft")==1 then
		structure={}
		for _,node in model:GetChildren() do
			if node:IsA("Part") and node.Name~="Fruit" and node.Transparency<1 then
				table.insert(structure,{node.CFrame,node.Size,node.Color,node.Shape.Name,node.Material.Name,node.Transparency})
			end
		end
	end
	for _,viewer in game.Players:GetPlayers() do
		local root=viewer.Character and viewer.Character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position-center).Magnitude<65 then
			game.ReplicatedStorage.Mining.FarmHarvestFX:FireClient(viewer,center,pieces,candy and "Candy" or model:GetAttribute("GemTree") and "Gem" or model:GetAttribute("Tree"),model,structure,model:GetAttribute("HarvestsLeft")==1)
		end
	end
end

function World.Clearing(farm,id)
	local model=farm.Models[id]
	if not model then return end
	local center=model.PrimaryPart and model.PrimaryPart.Position or World.Position(farm,id)
	local pivot=Vector3.new(center.X,World.Position(farm,id).Y,center.Z)
	local pieces={}
	for _,node in model:GetDescendants() do
		if not node:IsA("BasePart") or node.Name=="Anchor" or node.Transparency>=1 then continue end
		if #pieces>=180 then break end
		local shape=node:IsA("Part") and node.Shape.Name or "Block"
		table.insert(pieces,{node.CFrame,node.Size,node.Color,shape,node:GetAttribute("FruitGroup") or 1,node:GetAttribute("FruitPivot") or pivot})
	end
	for _,viewer in game.Players:GetPlayers() do
		local root=viewer.Character and viewer.Character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position-center).Magnitude<65 then
			game.ReplicatedStorage.Mining.FarmHarvestFX:FireClient(viewer,center,pieces,"Cleared")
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
	local tint=Color3.fromHex("55BBFF")
	local id=tile:GetAttribute("PlotId")
	local category=tile:GetAttribute("FarmCropCategory")
	local footprint=id and Plots.Footprint(id,category,tile:GetAttribute("FarmFootprint")) or nil
	if not footprint then footprint={id} end
	local farm=tile.Parent
	for _,plotId in footprint do
		local plot=Plots.Tiles[plotId]
		local field=plotId and farm and farm:FindFirstChild("Plot "..plotId)
		if not plot or not field then continue end
		local surface=field:FindFirstChild("PlotSurface") or field
		local height=surface.Size.Y/2+.018
		local half=surface.Size.X/2-.06
		local hasLeft,hasRight,hasBack,hasFront=Plots.FootprintEdges(footprint,plotId)
		local function draw(size,offset)
			local edge=part(edges,"Blue edge",size,surface.CFrame*CFrame.new(0,height,0)*CFrame.new(offset),tint,false,Enum.Material.Neon)
			edge.CanQuery=false
			edge.CastShadow=false
		end
		if not hasLeft then draw(Vector3.new(.07,.037,half*2),Vector3.new(-half,0,0)) end
		if not hasRight then draw(Vector3.new(.07,.037,half*2),Vector3.new(half,0,0)) end
		if not hasBack then draw(Vector3.new(half*2,.037,.07),Vector3.new(0,0,-half)) end
		if not hasFront then draw(Vector3.new(half*2,.037,.07),Vector3.new(0,0,half)) end
	end
	edges.Parent=tile
end

function World.Crop(farm, id, entry)
	local tile=farm.Folder["Plot "..id]
	tile:SetAttribute("HarvestReadyAt",entry and CropClock.RealCropTime(entry.ReadyAt,entry.WetAt,cans[entry.WetSource],
		entry.SantaSnowfallCursor,entry.SantaSnowfallStartedAt,entry.SantaSnowfallUntil,Config.SantaSnowfall.GrowthMultiplier))
	tile:SetAttribute("FarmCropCategory",entry and Catalog.Crops[entry.Kind].Category)
	local planted=entry and Catalog.Crops[entry.Kind]
	tile:SetAttribute("FarmCropName",planted and planted.Produce or nil)
	tile:SetAttribute("FarmFootprint",planted and planted.Footprint or nil)
	tile:SetAttribute("GrainPlanted",planted and planted.Category=="Grains" and not planted.Candy or nil)
	tile:SetAttribute("FarmerCrop",planted and (planted.Category=="Grains" or planted.Category=="Bushes" or planted.Category=="Saplings") and not planted.Gem or nil)
	local previous = farm.Models[id]
	if previous and entry then
		previous:SetAttribute("WetSource",entry.WetSource)
		previous:SetAttribute("WetAt",entry.WetAt)
		previous:SetAttribute("SantaSnowfallCursor",entry.SantaSnowfallCursor)
		previous:SetAttribute("SantaSnowfallStartedAt",entry.SantaSnowfallStartedAt)
		previous:SetAttribute("SantaSnowfallUntil",entry.SantaSnowfallUntil)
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
	model:SetAttribute("SantaSnowfallCursor",entry.SantaSnowfallCursor)
	model:SetAttribute("SantaSnowfallStartedAt",entry.SantaSnowfallStartedAt)
	model:SetAttribute("SantaSnowfallUntil",entry.SantaSnowfallUntil)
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
		FarmGrain.Plant(model,crop,pos)
	else
		local trunk=Woody.Plant(model,crop,CFrame.new(pos)*tile.CFrame.Rotation,false)
		if crop.Category=="Bushes" then attachBushFruit(model,crop,pos) end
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
