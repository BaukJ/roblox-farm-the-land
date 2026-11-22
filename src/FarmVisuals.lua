local Catalog = require(game.ReplicatedStorage.Mining.FarmCatalog)
local World = {}
local wood = Color3.fromHex("87593B")
function World.Position(farm,id)
 local cell = farm.Folder["Plot "..id]
 local surface = cell:FindFirstChild("PlotSurface") or cell
 return surface.Position + Vector3.yAxis * (surface.Size.Y/2)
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
	local sack=part(tool,"Handle",sapling and Vector3.new(.16,1.1,.16) or Vector3.new(.68,.78,.46),CFrame.new(),sapling and wood or Color3.fromHex("B58B59"),false,Enum.Material.Fabric)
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
	if sapling then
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

local function leaf(parent, name, size, position, color)
	local item = part(parent, name, size, position, color)
	item.Shape = Enum.PartType.Ball
	item.CanQuery = false
	return item
end

local grainArt = {
	Wheat={7,1.6,.6,"spike","769650"}, Barley={7,1.8,.57,"awn","91A660"},
	Oats={6,1.6,.68,"droop","85A45E"}, Rye={5,2.35,.48,"spike","576E4B"},
	Rice={8,1.42,.55,"droop","62A65D"}, Millet={5,1.45,.56,"cluster","80A155"},
	Corn={3,2.55,.82,"ear","527B40"}, Sorghum={4,2.1,.67,"cluster","657D4C"},
	Teff={9,1.3,.59,"spray","9AA667"}, Quinoa={5,1.85,.7,"spray","728951"},
	Amaranth={4,2.05,.65,"droop","754D55"}, GoldenCorn={3,2.8,.82,"ear","8D9D48"},
	SunRice={7,1.75,.7,"droop","A9AB57"}, MoonMillet={5,1.62,.66,"cluster","557D78"},
}

local function grain(model,crop,pos,fruit)
	local count,tall,spread,style,greenHex=table.unpack(grainArt[crop.Id])
	local green=Color3.fromHex(greenHex)
	local function piece(name,size,center,tint,lean,angle)
		local p=leaf(model,name,size,center,tint)
		p.CFrame*=CFrame.Angles(0,angle or 0,lean or 0)
		return p
	end
	for i=1,count do
		local angle=i*2.4
		local distance=(.35+(i%3)*.55)*spread
		local direction=Vector3.new(math.cos(angle),0,math.sin(angle))
		local base=pos+direction*distance
		local height=tall*(.82+(i%4)*.07)
		local width=style=="ear" and .17 or .09
		local stem=part(model,"Growth",Vector3.new(width,height,width),base+Vector3.yAxis*height/2,green)
		stem.CanQuery=false
		piece("Growth",style=="ear" and Vector3.new(1.05,.2,.48) or Vector3.new(.66,.12,.25),
			base+direction*.27+Vector3.yAxis*(height*.45),green,.33,angle)
		local tip=base+Vector3.yAxis*height
		if style=="ear" then
			piece("Growth",Vector3.new(.82,.2,.37),base-direction*.2+Vector3.yAxis*(height*.64),green,-.44,angle)
			piece("Fruit",Vector3.new(.36,.72,.37),base+direction*.19+Vector3.yAxis*(height*.72),fruit,-.3,angle)
			piece("Fruit",Vector3.new(.16,.36,.16),tip,fruit,.15,angle)
		elseif style=="droop" then
			piece("Growth",Vector3.new(.47,.08,.12),tip+direction*.21,green,-.45,angle)
			for j=1,3 do
				piece("Fruit",Vector3.new(.14,.31,.16),tip+direction*(.12+j*.13)-Vector3.yAxis*(j*.085),fruit,-.42,angle)
			end
		elseif style=="cluster" or style=="spray" then
			local size=style=="cluster" and Vector3.new(.36,.45,.32) or Vector3.new(.14,.27,.16)
			for j=-1,1 do
				piece("Fruit",size,tip+direction*(j*.17)+Vector3.yAxis*(.18-math.abs(j)*.1),fruit,j*.36,angle)
			end
		else
			local head=style=="awn" and Vector3.new(.22,.86,.22) or Vector3.new(.29,.59,.27)
			piece("Fruit",head,tip,fruit,i%2==0 and -.12 or .12,angle)
			if style=="awn" then
				piece("Fruit",Vector3.new(.065,.53,.065),tip+direction*.1+Vector3.yAxis*.4,fruit,.18,angle)
			end
		end
	end
end

function World.Harvest(farm,id)
	local model=farm.Models[id]
	if not model then return end
	local pieces={}
	for _,node in model:GetChildren() do
		if node.Name=="Fruit" then table.insert(pieces,{node.CFrame,node.Size,node.Color}) end
	end
	local center=World.Position(farm,id)
	for _,viewer in game.Players:GetPlayers() do
		local root=viewer.Character and viewer.Character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position-center).Magnitude<65 then
			game.ReplicatedStorage.Mining.FarmHarvestFX:FireClient(viewer,center,pieces,model:GetAttribute("Tree"))
		end
	end
end

function World.Crop(farm, id, entry)
	farm.Folder["Plot "..id]:SetAttribute("HarvestReadyAt",entry and entry.ReadyAt)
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
		grain(model,crop,pos,fruit)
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
