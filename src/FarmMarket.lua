local Market = {}
local floorY = -3.2
local marketBaseRadius = 44
local octagonScale = 1.1
local octagonOuterRadius = marketBaseRadius*octagonScale
local leaderboardZ = -24.5
local leaderboardScale = .58
local stallBaseWidth = 11
local sideStallWidth = 9.5
local upgradesTint = "AA79CF"
local itemsTint = "56B1BE"
local sellCanopyTint = "C18A56"
local colors = {
	Stone = "C2AB8B", Riser = "AA9275", Grass = "87A268", Soil = "865737",
	Wood = "795235", Dark = "523C2D", Trim = "E3CC99", Plaster = "D6B792",
}

local function farmEntryRadius(plots)
	-- A small shared edge keeps the two collidable surfaces free of a hairline seam.
	return octagonOuterRadius-plots.PathStartZ-.1
end

function Market.LeaderboardPlacement(api)
	local V,C=api.Vector3,api.CFrame
	local origin=V.new(0,floorY-2*leaderboardScale,leaderboardZ)
	return C.lookAt(origin,origin+V.new(0,0,1)),leaderboardScale
end

local plotColors={
	Grass={Top="91AA69"},
	Dirt={Top="B38961"},
	Grain={Top="956343",Furrow="68462E"},
	Bed={Top="81553C"},
}

function Market.PaintPlot(tile,state,api)
	local I,V,CF,C,E=api.Instance,api.Vector3,api.CFrame,api.Color3,api.Enum
	local surface=tile:FindFirstChild("PlotSurface") or tile
	local palette=plotColors[state]
	local material=state=="Grass" and E.Material.Grass or E.Material.Ground
	local tint=C.fromHex(palette.Top)
	local variation=((tile:GetAttribute("PlotId") or 0)*17%7)/90
	if state~="Bed" then tint=tint:Lerp(C.fromHex("454C33"),variation) end
	local originalSize=surface:GetAttribute("BedOriginalSize")
	if originalSize then
		surface.Size=originalSize
		surface.CFrame=surface:GetAttribute("BedOriginalFrame")
		surface:SetAttribute("BedOriginalSize",nil)
		surface:SetAttribute("BedOriginalFrame",nil)
	end
	surface.Color=tint
	surface.Material=material
	tile:SetAttribute("FarmOwned",state~="Grass")
	tile:SetAttribute("FarmSurface",state)
	if surface~=tile then
		tile.Color=C.fromHex("788F56")
		tile.Material=E.Material.Grass
	end
	for _,stripe in tile:GetChildren() do
		if stripe.Name=="Furrow" then
			stripe:Destroy()
		elseif stripe:GetAttribute("PlotTop") then
			stripe:SetAttribute("DryTint",nil)
			stripe.Color=tint
			stripe.Material=material
			stripe.Transparency=state=="Bed" and stripe~=surface and 1 or 0
		end
	end
	if palette.Furrow then
		local spacing=tile.Size.X*.28
		for _,x in {-spacing,0,spacing} do
			local stripe=I.new("Part")
			stripe.Name="Furrow"
			stripe.Size=V.new(.22,.055,surface.Size.Z-.48)
			stripe.CFrame=surface.CFrame*CF.new(0,surface.Size.Y/2+.025,0)*CF.new(x,0,0)
			stripe.Color=C.fromHex(palette.Furrow)
			stripe.Material=E.Material.Ground
			stripe.Anchored=true
			stripe.CanCollide=false
			stripe.CanTouch=false
			stripe.CanQuery=false
			stripe.Parent=tile
		end
	end
end

function Market.WetPlot(tile,wetUntil,key,source)
	tile:SetAttribute("FarmWetUntil",wetUntil)
	tile:SetAttribute("FarmWetSource",key)
	local effects=tile:FindFirstChild("WetGroundEffect")
	if effects then effects:Destroy() end
	for _,piece in tile:GetChildren() do
		if piece:GetAttribute("PlotTop") or piece.Name=="Furrow" then
			local original=piece:GetAttribute("DryTint")
			if wetUntil and not original then
				piece:SetAttribute("DryTint",piece.Color)
				piece.Color=piece.Color:Lerp(Color3.fromHex("32281F"),.23)
			elseif not wetUntil and original then
				piece.Color=original
				piece:SetAttribute("DryTint",nil)
			end
		end
	end
	if wetUntil and source and source.GroundEffect then
		local folder=Instance.new("Folder")
		folder.Name="WetGroundEffect"
		if require(script.Parent.FarmWaterGround).Render(tile,folder,source) then folder.Parent=tile else folder:Destroy() end
	end
end

function Market.JoinBed(tile,left,right,near,far)
	local surface=tile.PlotSurface
	local outerInset=(tile.Size.Z-surface.Size.Z)/2
	local minX=left and 0 or outerInset
	local maxX=right and 0 or outerInset
	local minZ=near and 0 or outerInset
	local maxZ=far and 0 or outerInset
	surface:SetAttribute("BedOriginalSize",surface.Size)
	surface:SetAttribute("BedOriginalFrame",surface.CFrame)
	surface.Size=Vector3.new(tile.Size.X-minX-maxX,surface.Size.Y,tile.Size.Z-minZ-maxZ)
	surface.CFrame*=CFrame.new((minX-maxX)/2,0,(minZ-maxZ)/2)
end

function Market.AddShopPads(map,api)
	local V=api.Vector3
	for _,style in {{"PickaxeShop","66F57D",stallBaseWidth},{"SellShop",sellCanopyTint,stallBaseWidth},
		{"TempleShop",upgradesTint,sideStallWidth},{"FarmItemsShop",itemsTint,sideStallWidth}} do
		local stall=map:FindFirstChild(style[1])
		if not stall then continue end
		local anchor=stall:FindFirstChild("InteractHere")
		local oldPrompt=anchor and anchor:FindFirstChild("OpenFarmStall")
		if oldPrompt and oldPrompt:IsA("ProximityPrompt") then oldPrompt:Destroy() end
		local name=style[1].."Pad"
		local pad=map:FindFirstChild(name)
		if not pad then
			pad=api.Instance.new("Part")
			pad.Name=name
			pad.Anchored=true
			pad.CanCollide=false
			pad.CanTouch=false
			pad.CanQuery=false
			pad.Material=api.Enum.Material.Neon
		end
		pad.Color=api.Color3.fromHex(style[2])
		pad.Transparency=.93
		local depth=4.5
		pad.Size=V.new(style[3],.08,depth)
		pad.CFrame=stall.CFrame*api.CFrame.new(0,-1.95,.55-depth/2)
		pad.Parent=map
	end

	-- The farmer's pad sits only in front of the booking window.
	local booking=map:FindFirstChild("FarmersShop")
	if booking then
		local oldPrompt=booking:FindFirstChild("BookFarmers")
		if oldPrompt then oldPrompt:Destroy() end
		local pad=map:FindFirstChild("FarmersShopPad")
		if not pad then
			pad=api.Instance.new("Part")
			pad.Name="FarmersShopPad"
			pad.Anchored=true
			pad.CanCollide=false
			pad.CanTouch=false
			pad.CanQuery=false
			pad.Material=api.Enum.Material.Neon
		end
		pad.Color=api.Color3.fromHex("8B5A2B")
		pad.Transparency=.93
		pad.Size=V.new(6,.08,4.5)
		pad.CFrame=booking.CFrame*api.CFrame.new(0,-1.95,1.65)
		pad.Parent=map
	end
end

local function addFarmEntrancePrompt(post,api,secondGate)
	if not post then return end
	local anchorName=secondGate and "SecondGatePromptPoint" or "EntrancePromptPoint"
	local anchor=post:FindFirstChild(anchorName)
	if not anchor then
		anchor=api.Instance.new("Attachment")
		anchor.Name=anchorName
		anchor.Parent=post
	end
	anchor.Position=secondGate and api.Vector3.new(0,.35,0) or api.Vector3.new(0,-post.Size.Y/2+2.5,0)
	local promptName=secondGate and "ConfigureSecondFarmGate" or "ConfigureFarmEntrance"
	local prompt=anchor:FindFirstChild(promptName) or post:FindFirstChild(promptName)
	if not prompt then
		prompt=api.Instance.new("ProximityPrompt")
		prompt.Name=promptName
		prompt.ObjectText=secondGate and "Second gate" or "Farm Gate"
		prompt.KeyboardKeyCode=api.Enum.KeyCode.E
		prompt.MaxActivationDistance=8
		prompt.RequiresLineOfSight=false
	end
	prompt.ActionText=secondGate and "Second gate" or "Configure"
	prompt.Parent=anchor
end

local function ensureSecondGateSpots(farm,frame,plots,api,part)
	local V,CF,E=api.Vector3,api.CFrame,api.Enum
	local z=plots.SecondGateZ
	local groundY=plots.GroundY
	for index,side in {-1,1} do
		local name="Second gate spot "..(side<0 and "left" or "right")
		local spot=farm:FindFirstChild(name)
		if not spot then
			spot=part(farm,name,V.new(1.6,.16,1.6),frame*CF.new(side*9.075,groundY+.08,z),colors.Trim,E.Material.Slate,false)
		else
			spot.Size=V.new(1.6,.16,1.6)
			spot.CFrame=frame*CF.new(side*9.075,groundY+.08,z)
			spot.Shape=E.PartType.Block
			spot.Color=api.Color3.fromHex(colors.Trim)
			spot.Material=E.Material.Slate
			spot.Transparency=0
			spot.CanCollide=false
			spot.CanQuery=false
		end
		local anchor=spot:FindFirstChild("SecondGatePromptPoint")
		if not anchor then
			anchor=api.Instance.new("Attachment")
			anchor.Name="SecondGatePromptPoint"
			anchor.Parent=spot
		end
		anchor.Position=V.new(0,.35,0)
		addFarmEntrancePrompt(spot,api,true)
	end
end

function Market.AddPrompts(map,api)
	local function attach(part,objectText,offset)
		if not part or part:FindFirstChild("InteractHere") then return end
		local anchor=api.Instance.new("Attachment")
		anchor.Name="InteractHere"
		anchor.Position=offset
		local prompt=api.Instance.new("ProximityPrompt")
		prompt.Name="OpenFarmStall"
		prompt.ActionText="Open"
		prompt.ObjectText=objectText
		prompt.MaxActivationDistance=6
		prompt.RequiresLineOfSight=false
		prompt.Parent=anchor
		anchor.Parent=part
	end
	local bins=map:FindFirstChild("SharedBins")
	if bins then
		for _,name in {"BinLeft","BinRight"} do
			-- Bin bases are rotated cylinders, so convert the world-up offset.
			local bin=bins:FindFirstChild(name)
			if bin then attach(bin,"Rubbish Bin",bin.CFrame:VectorToObjectSpace(api.Vector3.new(0,2,0))) end
		end
	end
end

local function toolsFor(api)
	local I,C=api.Instance,api.Color3
	local function make(parent, class, name, props)
		local item = I.new(class)
		item.Name = name
		for key, value in props do item[key] = value end
		item.Parent = parent
		return item
	end
	local function part(parent, name, size, frame, tint, material, solid)
		return make(parent,"Part",name,{
			Size = size, CFrame = frame, Color = C.fromHex(tint), Material = material,
			Anchored = true, CanCollide = solid ~= false, CanTouch = false, CanQuery = solid ~= false,
		})
	end
	return make,part
end

-- Small flower boxes frame the seating in the market without blocking the paths.
function Market.AddFlowerBoxes(map,api)
	if map:FindFirstChild("Market flower boxes") then return end
	local make,part=toolsFor(api)
	local V,CF,E=api.Vector3,api.CFrame,api.Enum
	local boxes=make(map,"Folder","Market flower boxes",{})
	for _,x in {-17,17} do
		local seat=V.new(x,floorY,0)
		local frame=CF.lookAt(seat,V.new(0,floorY,leaderboardZ))
		for _,side in {-1,1} do
			local box=make(boxes,"Model","Flower box",{})
			local f=frame*CF.new(side*6.4,0,0)
			local function piece(name,size,offset,color,material)
				local p=part(box,name,size,f*offset,color,material,false)
				p.CastShadow=false
				return p
			end
			piece("Timber box",V.new(2.5,.65,2),CF.new(0,.34,0),"795235",E.Material.WoodPlanks)
			piece("Soil",V.new(2.18,.12,1.68),CF.new(0,.67,0),"65442D",E.Material.Ground)
			for _,z in {-1,1} do
				piece("Rim",V.new(2.65,.16,.16),CF.new(0,.7,z*.96),"AD8253",E.Material.Wood)
			end
			for _,dx in {-1,1} do
				piece("Rim",V.new(.16,.16,1.8),CF.new(dx*1.25,.7,0),"AD8253",E.Material.Wood)
			end
			for i=1,3 do
				local fx=(i-2)*.72
				local z=i==2 and -.27 or .19
				local h= i==2 and 1.65 or 1.38
				piece("Stem",V.new(.09,h-.72,.09),CF.new(fx,(h+.72)/2,z),"568044",E.Material.SmoothPlastic)
				for _,leafSide in {-1,1} do
					local leaf=piece("Leaf",V.new(.4,.15,.24),CF.new(fx+leafSide*.16,1.05,z)*CF.Angles(0,0,leafSide*.4),"7DA34F",E.Material.SmoothPlastic)
					leaf.Shape=E.PartType.Ball
				end
				for petal=1,5 do
					local a=petal*math.pi*2/5
					local p=piece("Petal",V.new(.28,.19,.28),CF.new(fx+math.cos(a)*.2,h,z+math.sin(a)*.2),i==2 and "F1CB72" or "DA806E",E.Material.SmoothPlastic)
					p.Shape=E.PartType.Ball
				end
				local center=piece("Flower center",V.new(.23,.19,.23),CF.new(fx,h+.06,z),"A76B35",E.Material.SmoothPlastic)
				center.Shape=E.PartType.Ball
			end
		end
	end
end

local function buildPlot(farm,f,id,tile,plots,api,make,part)
	local V,CF,C,E=api.Vector3,api.CFrame,api.Color3,api.Enum
	local edgeDepth,edgeWidth,radius=.18,.14,.4
	local height=tile.Height+.4-edgeDepth
	local top=f*CF.new(tile.X*plots.Size,tile.Height,plots.EntryZ+(tile.Row-.5)*plots.Size)
	local cell=part(farm,"Plot "..id,V.new(plots.Size,height,plots.Size),
		top*CF.new(0,-edgeDepth-height/2,0),colors.Grass,E.Material.Grass)
	cell:SetAttribute("PlotId",id)
	local surfaceSize=plots.Size-edgeWidth*2
	local cap=top*CF.new(0,-edgeDepth/2,0)
	local function topPiece(name,size,frame,shape)
		local piece=part(cell,name,size,cap*frame,colors.Grass,E.Material.Grass)
		if shape then piece.Shape=shape end
		piece.CastShadow=name=="PlotSurface"
		piece:SetAttribute("PlotId",id)
		piece:SetAttribute("PlotTop",true)
	end
	topPiece("PlotSurface",V.new(surfaceSize-2*radius,edgeDepth,surfaceSize),CF.new())
	for _,side in {-1,1} do
		local x=side*(surfaceSize/2-radius)
		topPiece("Rounded edge",V.new(radius,edgeDepth,surfaceSize-2*radius),CF.new(x+side*radius/2,0,0))
		for _,endSign in {-1,1} do
			local z=endSign*(surfaceSize/2-radius)
			topPiece("Rounded corner",V.new(edgeDepth,radius*2,radius*2),
				CF.new(x,-.012,z)*CF.Angles(0,0,math.pi/2),E.PartType.Cylinder)
		end
	end
	Market.PaintPlot(cell,"Grass",api)
end

-- A world baked before the farms grew keeps its old ground, wall and plots: add what is missing.
function Market.Extend(map, plots, api)
	local meadow=map:FindFirstChild("Meadow")
	local farms=map:FindFirstChild("Farms")
	if not meadow or not farms then return end
	Market.AddFlowerBoxes(map,api)
	local make,part=toolsFor(api)
	local V,CF=api.Vector3,api.CFrame
	local entryRadius=farmEntryRadius(plots)
	local landmarks=map:FindFirstChild("Farm Landmarks")
	if landmarks then
		local windmillSource=landmarks:FindFirstChild("Windmill")
		local siloSources={landmarks:FindFirstChild("Corn Silo 1"),landmarks:FindFirstChild("Corn Silo 2")}
		if windmillSource and siloSources[1] and siloSources[2] then
			-- Keep one windmill at each pasture corner and one silo in each gap on a farm's right.
			-- Rebuild the generated copies from the two source models so this stays idempotent on old places.
			windmillSource=windmillSource:Clone()
			siloSources={siloSources[1]:Clone(),siloSources[2]:Clone()}
			for _,item in landmarks:GetChildren() do item:Destroy() end
			local windmillNames={"Windmill","Windmill Corner 2","Windmill Corner 3","Windmill Corner 4"}
			for corner=1,4 do
				local windmill=windmillSource:Clone()
				windmill.Name=windmillNames[corner]
				local turn=CF.Angles(0,(corner-1)*math.pi/2,0)
				local transform=turn
				for _,item in windmill:GetDescendants() do
					if item:IsA("BasePart") then item.CFrame=transform*item.CFrame end
				end
				local rotor=windmill:FindFirstChild("Rotor",true)
				local rest=rotor and rotor:GetAttribute("RestPivot")
				if rest then rotor:SetAttribute("RestPivot",transform*rest) end
				windmill.Parent=landmarks
			end
			local function boundsCenter(model,transform)
				local minX,minY,minZ=math.huge,math.huge,math.huge
				local maxX,maxY,maxZ=-math.huge,-math.huge,-math.huge
				transform=transform or CF.new()
				for _,item in model:GetDescendants() do
					if item:IsA("BasePart") then
						local cf,size=item.CFrame,item.Size
						for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
							local p=transform*(cf.Position+cf.XVector*(sx*size.X/2)+cf.YVector*(sy*size.Y/2)+cf.ZVector*(sz*size.Z/2))
							minX,minY,minZ=math.min(minX,p.X),math.min(minY,p.Y),math.min(minZ,p.Z)
							maxX,maxY,maxZ=math.max(maxX,p.X),math.max(maxY,p.Y),math.max(maxZ,p.Z)
						end end end
					end
				end
				return V.new((minX+maxX)/2,(minY+maxY)/2,(minZ+maxZ)/2),minY
			end
			for slot=1,8 do
				local source=siloSources[(slot-1)%#siloSources+1]
				local silo=source:Clone()
				silo.Name="Corn Silo "..slot
				local farmFrame=CF.Angles(0,(slot-1)*math.pi/4,0)*CF.new(0,0,entryRadius)
				local sourceCenter,sourceBottomY=boundsCenter(source)
				local siloPosition=farmFrame*V.new(62-plots.Size,sourceCenter.Y-sourceBottomY,plots.EntryZ+2.5*plots.Size)
				local targetYaw=math.atan2(siloPosition.X,siloPosition.Z)
				local anchor=source:FindFirstChildWhichIsA("BasePart",true)
				local sourceYaw=math.atan2(-anchor.CFrame.LookVector.X,-anchor.CFrame.LookVector.Z)
				local rotation=CF.Angles(0,targetYaw+math.rad(360-150)-sourceYaw,0)
				local rotatedCenter=boundsCenter(source,rotation)
				local transform=CF.new(siloPosition-rotatedCenter)*rotation
				for _,item in silo:GetDescendants() do
					if item:IsA("BasePart") then item.CFrame=transform*item.CFrame end
				end
				-- Its parent floor part gives the generic service the silo's spawn area.
				local floorPart,floorBottom,floorArea
				for _,item in silo:GetDescendants() do
					if item:IsA("BasePart") then
						local bottom=item.CFrame.Position.Y-item.Size.Y/2
						local area=item.Size.X*item.Size.Z
						if not floorPart or bottom<floorBottom-.05 or (math.abs(bottom-floorBottom)<=.05 and area>floorArea) then
							floorPart,floorBottom,floorArea=item,bottom,area
						end
					end
				end
				assert(floorPart,"Silo has no floor part")
				local spawn=api.Instance.new("Attachment")
				spawn.Name="ItemSpawnPoint"
				spawn:SetAttribute("SpawnPointId","FarmSilo"..slot)
				spawn.Position=V.new(0,floorPart.Size.Y/2,0)
				spawn.Parent=floorPart
				silo.Parent=landmarks
			end
		end
		for _,name in {"Windmill","Windmill Corner 2","Windmill Corner 3","Windmill Corner 4"} do
			local windmill=landmarks:FindFirstChild(name)
			local first=windmill and windmill:FindFirstChildWhichIsA("BasePart",true)
			if first then
				local position=first.CFrame.Position
				local axis=V.new(position.X,0,position.Z).Unit
				local hillMax=-math.huge
				for slot=1,8 do
					local frame=CF.Angles(0,(slot-1)*math.pi/4,0)*CF.new(0,0,entryRadius)
					for _,tile in plots.Tiles do
						local height=tile.Height+.22
						local top=frame*CF.new(tile.X*plots.Size,tile.Height,plots.EntryZ+(tile.Row-.5)*plots.Size)
						local cf=top*CF.new(0,-.18-height/2,0)
						local size=V.new(plots.Size,height,plots.Size)
						for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
							local corner=cf.Position+cf.XVector*(sx*size.X/2)+cf.YVector*(sy*size.Y/2)+cf.ZVector*(sz*size.Z/2)
							hillMax=math.max(hillMax,corner:Dot(axis))
						end end end
					end
				end
				local millMin=math.huge
				for _,item in windmill:GetDescendants() do
					if item:IsA("BasePart") then
						local cf,size=item.CFrame,item.Size
						for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
							local corner=cf.Position+cf.XVector*(sx*size.X/2)+cf.YVector*(sy*size.Y/2)+cf.ZVector*(sz*size.Z/2)
							millMin=math.min(millMin,corner:Dot(axis))
						end end end
					end
				end
				local offset=hillMax+32-millMin
				if math.abs(offset)>.01 then
					local translation=CF.new(axis*offset)
					for _,item in windmill:GetDescendants() do
						if item:IsA("BasePart") then item.CFrame=translation*item.CFrame end
					end
					local fan=windmill:FindFirstChild("Fan")
					local rotor=fan and fan:FindFirstChild("Rotor")
					local rest=rotor and rotor:GetAttribute("RestPivot")
					if rest then rotor:SetAttribute("RestPivot",translation*rest) end
				end
			end
		end
	end
	local extent=math.max(185,entryRadius+plots.EntryZ+plots.Depth*plots.Size+24)
	if landmarks then
		for _,item in landmarks:GetDescendants() do
			if item:IsA("BasePart") then
				local cf,size=item.CFrame,item.Size
				for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
					local corner=cf.Position+cf.XVector*(sx*size.X/2)+cf.YVector*(sy*size.Y/2)+cf.ZVector*(sz*size.Z/2)
					extent=math.max(extent,math.abs(corner.X)+8,math.abs(corner.Z)+8)
				end end end
			end
		end
	end
	local old=math.max(meadow.Size.X/2,map:GetAttribute("WorldExtent") or 0)
	if extent>old+.01 then
		local rim=(old+extent)/2
		local top=meadow.CFrame.Position.Y+meadow.Size.Y/2
		for _,side in {-1,1} do
			part(map,"Meadow extension",V.new(2*extent,1,extent-old),CF.new(0,top-.5,side*rim),colors.Grass,api.Enum.Material.Grass)
			part(map,"Meadow extension",V.new(extent-old,1,2*old),CF.new(side*rim,top-.5,0),colors.Grass,api.Enum.Material.Grass)
		end
		local boundary=map:FindFirstChild("WorldBoundary")
		if boundary then boundary:Destroy() end
		map:SetAttribute("WorldExtent",extent)
		Market.AddBoundary(map,api)
	end
	local pastureWidth=extent-octagonOuterRadius
	local offset=(extent+octagonOuterRadius)/2
	for _,ground in map:GetChildren() do
		if ground:IsA("BasePart") and (ground.Name=="Meadow" or ground.Name=="Pasture") then
			ground:SetAttribute("FarmCoinFloor",true)
			local position=ground.CFrame.Position
			if ground.Name=="Meadow" or math.abs(position.Z)>math.abs(position.X) then
				local north=ground.Name=="Meadow"
				ground.Size=V.new(2*extent,ground.Size.Y,pastureWidth)
				ground.CFrame=CF.new(0,position.Y,(north and 1 or -1)*offset)
			else
				local east=position.X>0
				ground.Size=V.new(pastureWidth,ground.Size.Y,2*octagonOuterRadius)
				ground.CFrame=CF.new((east and 1 or -1)*offset,position.Y,0)
			end
		end
	end
	for slot=1,8 do
		local farm=farms:FindFirstChild("Farm "..slot)
		if farm then
			-- Plots from an older, longer layout that no longer exist.
			for _,item in farm:GetChildren() do
				local number=tonumber(item.Name:match("^Plot (%d+)$"))
				if number and not plots.Tiles[number] then item:Destroy() end
			end
			local f=CF.Angles(0,(slot-1)*math.pi/4,0)*CF.new(0,0,entryRadius)
			farm:SetAttribute("FarmFrame",f)
			local entranceZ=plots.PathStartZ
			local groundY=plots.GroundY
			local gateScale=1.5
			local sign=farm:FindFirstChild("Entrance sign")
			if sign then sign.CFrame=f*CF.new(0,groundY+7.5*gateScale,entranceZ) end
			local posts={}
			for _,item in farm:GetChildren() do
				if item.Name=="Entrance post" and item:IsA("BasePart") then table.insert(posts,item) end
			end
			for index,side in {-1,1} do
				local post=posts[index]
				if post then
					post.CFrame=f*CF.new(side*6.05*gateScale,groundY+3.5*gateScale,entranceZ)
					addFarmEntrancePrompt(post,api)
				end
			end
			ensureSecondGateSpots(farm,f,plots,api,part)
			local landing=farm:FindFirstChild("Entry landing")
			if landing then
				local landingDepth=plots.LandingDepth
				landing.Size=V.new(11.4*1.5,.8,landingDepth)
				landing.CFrame=f*CF.new(0,-.4,plots.EntryZ-landingDepth/2+plots.EntryJoinOverlap)
			end
			for id,tile in plots.Tiles do
				local existing=farm:FindFirstChild("Plot "..id)
				if existing then
					-- A plot from an older layout (another place or height) is rebuilt where it belongs.
					local top=f*CF.new(tile.X*plots.Size,tile.Height,plots.EntryZ+(tile.Row-.5)*plots.Size)
					local height=tile.Height+.22
					local expected=(top*CF.new(0,-.18-height/2,0)).Position
					if (existing.CFrame.Position-expected).Magnitude>.01 or math.abs(existing.Size.Y-height)>.01 then
						existing:Destroy()
						existing=nil
					end
				end
				if not existing then buildPlot(farm,f,id,tile,plots,api,make,part) end
			end
		end
	end
	local market=map:FindFirstChild("Octagonal Market")
	if market then
		for _,entry in {{"Buy","PickaxeShop",-10},{"Sell","SellShop",10}} do
			local title,triggerName,shift=table.unpack(entry)
			local stall=market:FindFirstChild(title)
			local sign=stall and stall:FindFirstChild("Shop sign")
			local trigger=map:FindFirstChild(triggerName)
			if sign and trigger then
				local frame=CF.new(shift,floorY,25)
				local target=frame*CF.new(0,5.15,-2.15)
				local move=target*sign.CFrame:Inverse()
				for _,item in stall:GetDescendants() do
					if item:IsA("BasePart") then item.CFrame=move*item.CFrame end
				end
				trigger.CFrame=frame*CF.new(0,2,-4.1)
			end
		end
		Market.AddShopPads(map,api)
	end
end

function Market.AddBoundary(map, api)
	local meadow=map:FindFirstChild("Meadow")
	if not meadow or map:FindFirstChild("WorldBoundary") then return end

	local extent=map:GetAttribute("WorldExtent") or meadow.Size.X/2
	local top=meadow.CFrame.Position.Y+meadow.Size.Y/2
	local thickness,height=6,100
	local boundary=api.Instance.new("Folder")
	boundary.Name="WorldBoundary"
	for _,side in {-1,1} do
		for _,alongX in {true,false} do
			local wall=api.Instance.new("Part")
			wall.Name=alongX and (side==1 and "East" or "West") or (side==1 and "South" or "North")
			wall.Anchored=true
			wall.Transparency=1
			wall.CastShadow=false
			wall.CanCollide=true
			wall.CanTouch=false
			local length=2*(extent+thickness)
			local edge=side*(extent+thickness/2)
			wall.Size=alongX and api.Vector3.new(thickness,height,length) or api.Vector3.new(length,height,thickness)
			wall.CFrame=api.CFrame.new(alongX and edge or 0,top+height/2-thickness,alongX and 0 or edge)
			wall.Parent=boundary
		end
	end
	boundary.Parent=map
end

function Market.Build(map, plots, bins, api)
	local I, V, CF, C, E, D, V2 = api.Instance, api.Vector3, api.CFrame, api.Color3, api.Enum, api.UDim2, api.Vector2
	local entryRadius=farmEntryRadius(plots)
	local function make(parent, class, name, props)
		local item = I.new(class)
		item.Name = name
		for key, value in props do item[key] = value end
		item.Parent = parent
		return item
	end
	local function part(parent, name, size, frame, tint, material, solid)
		return make(parent,"Part",name,{
			Size = size, CFrame = frame, Color = C.fromHex(tint), Material = material,
			Anchored = true, CanCollide = solid ~= false, CanTouch = false, CanQuery = solid ~= false,
		})
	end
	local function letters(board, text, face, height)
		local gui = make(board,"SurfaceGui","Sign",{Face=face, CanvasSize=V2.new(840,height or 130)})
		make(gui,"TextLabel","Caption",{
			Size=D.fromScale(.94,.88),Position=D.fromScale(.03,.06),BackgroundTransparency=1,
			Text=text,Font=E.Font.GothamBold,TextColor3=C.fromHex("FFF0CF"),TextScaled=true,
		})
	end
	local function slab(parent, name, width, depth, x, y, z, tint, material)
		return part(parent,name,V.new(width,1,depth),CF.new(x,y-.5,z),tint,material)
	end
	local function halfWidth(radius,z)
		return math.max(0,math.min(radius,radius*(1+math.tan(math.pi/8))-math.abs(z)))
	end
	map:SetAttribute("FarmMarket",true)
	local market = make(map,"Folder","Octagonal Market",{})
	make(map,"Folder","Crops",{})
	local inner = 36*octagonScale
	local stepWidth = 2*octagonScale
	local straight = inner*math.tan(math.pi/8)
	local farmersZ=-7.5
	local pitLeft,pitRight,pitBack,pitFront=-8,8,-9.35+farmersZ,10.4+farmersZ
	local upperLandingOverlap=.35
	local function aroundPit(parent,name,halfX,northZ,southZ,y,tint,material)
		local function area(label,left,right,back,front)
			local section=slab(parent,label,right-left,front-back,(left+right)/2,y,(back+front)/2,tint,material)
			if name=="Village square" then section:SetAttribute("FarmCoinFloor",true) end
		end
		-- Overlap the octagon floor over the top stair tread so a ground ray never samples the join.
		local floorFront=name=="Village square" and pitFront-upperLandingOverlap or pitFront
		area(name,-halfX,halfX,floorFront,southZ)
		area(name.." north",-halfX,halfX,-northZ,pitBack)
		area(name.." west",-halfX,pitLeft,pitBack,pitFront)
		area(name.." east",pitRight,halfX,pitBack,pitFront)
	end
	local northPaving=math.max(straight,-pitBack+.5)
	aroundPit(map,"Village square",inner,northPaving,straight,floorY,colors.Stone,E.Material.Pavement)
	local slices = 32
	for side=-1,1,2 do
		local start=side<0 and northPaving or straight
		local span=(inner-start)/slices
		for i=1,slices do
			local z=start+(i-.5)*span
			slab(market,"Octagonal paving",2*halfWidth(inner,z),span,0,floorY,side*z,colors.Stone,E.Material.Pavement)
		end
	end

	-- Each continuous ring has four straight and four diagonal sides.
	for step=1,4 do
		local lo, hi = inner+(step-1)*stepWidth, inner+step*stepWidth
		local y = floorY+step*.8
		local divisions=math.ceil(hi/.5)
		local strip=hi/divisions
		for side=-1,1,2 do
			for i=1,divisions do
				local z=(i-.5)*strip
				local outside=halfWidth(hi,z)
				local inside=z<lo and halfWidth(lo,z) or 0
				if inside==0 then
					slab(market,"Market step "..step,outside*2,strip,0,y,side*z,colors.Riser,E.Material.Slate)
				elseif outside>inside then
					for x=-1,1,2 do
						slab(market,"Market step "..step,outside-inside,strip,x*(outside+inside)/2,y,side*z,colors.Riser,E.Material.Slate)
					end
				end
			end
		end
	end

	-- Fill the space between the outer octagonal step and the square pasture.
	local corners=make(market,"Folder","Grass corners",{})
	local divisions=math.ceil(octagonOuterRadius/.5)
	local strip=octagonOuterRadius/divisions
	for i=1,divisions do
		local z=(i-.5)*strip
		local edge=halfWidth(octagonOuterRadius,z)
		if edge<octagonOuterRadius then
			local innerEdge=edge-.03
			for _,sx in {-1,1} do
				for _,sz in {-1,1} do
					slab(corners,"Corner turf",octagonOuterRadius-innerEdge,strip,sx*(innerEdge+octagonOuterRadius)/2,-.12,sz*z,colors.Grass,E.Material.Grass)
				end
			end
		end
	end

	local extent = math.max(185,entryRadius+plots.EntryZ+plots.Depth*plots.Size+24)
	local pastureWidth = extent-octagonOuterRadius
	local offset = (extent+octagonOuterRadius)/2
	for _,ground in {
		{0,offset,2*extent,pastureWidth,"Meadow"}, {0,-offset,2*extent,pastureWidth,"Pasture"},
		{offset,0,pastureWidth,2*octagonOuterRadius,"Pasture"}, {-offset,0,pastureWidth,2*octagonOuterRadius,"Pasture"},
	} do
		local grass=slab(map,ground[5],ground[3],ground[4],ground[1],-.12,ground[2],colors.Grass,E.Material.Grass)
		grass:SetAttribute("FarmCoinFloor",true)
	end
	aroundPit(map,"Market foundation",extent,extent,extent,floorY-.25,colors.Grass,E.Material.Grass)
	Market.AddBoundary(map,api)

	make(map,"SpawnLocation","CampSpawn",{
		Size=V.new(5,.5,5),CFrame=CF.new(0,floorY+.25,pitFront-upperLandingOverlap+4),Anchored=true,CanCollide=false,
		CanQuery=false,Neutral=true,Transparency=1,Duration=0,
	})
	local function shop(id, title, side, shift, recess, tint)
		local width = recess and sideStallWidth or stallBaseWidth
		local angle = (side-1)*math.pi/4
		local radius = recess and 37 or (id=="PickaxeShop" or id=="SellShop") and 25 or 31
		local f=CF.Angles(0,angle,0)*CF.new(shift,floorY,radius)
		local stall=make(market,"Model",title,{})
		local function block(name, size, x,y,z,color, material, solid)
			return part(stall,name,size,f*CF.new(x,y,z),color,material,solid)
		end
		if recess then
			block("Stone back",V.new(width+2,6,1),0,3,2.8,colors.Plaster,E.Material.Brick)
		end
		for _,x in {-(width/2+.3),width/2+.3} do
			block("Timber post",V.new(.65,6.1,.65),x,3,-1.9,colors.Dark,E.Material.Wood)
			if recess then block("Stone jamb",V.new(.9,5.7,5),x,2.85,.35,colors.Riser,E.Material.Brick) end
		end
		block("Counter",V.new(width,2.8,2),0,1.4,-2.3,colors.Wood,E.Material.WoodPlanks)
		block("Countertop",V.new(width+.5,.28,2.3),0,2.82,-2.3,colors.Dark,E.Material.Wood)
		local awningDepth,awningZ=recess and 5.6 or 4.3,recess and -.25 or -.9
		for i=-5,5 do
			block("Awning",V.new((width+1.32)/11,.24,awningDepth),i*(width+1.32)/11,6.2,awningZ,i%2==0 and tint or colors.Trim,E.Material.SmoothPlastic)
		end
		letters(block("Shop sign",V.new(width-.5,1.45,.38),0,5.15,-2.15,colors.Dark,E.Material.Wood,false),title,E.NormalId.Front)
		local trigger = part(map,id,V.new(width-1,4,2),f*CF.new(0,2,-4.1),tint,E.Material.SmoothPlastic,false)
		trigger.Transparency = 1
		trigger.CanQuery = true
	end
	shop("PickaxeShop","Buy",1,-10,false,"789363")
	shop("SellShop","Sell",1,10,false,sellCanopyTint)
	shop("TempleShop","Upgrades",3,12,true,upgradesTint)
	shop("FarmItemsShop","Items",7,12,true,itemsTint)
	local boothHeight=5.525
	local below=floorY-boothHeight
	local farmers=make(market,"Model","Farmers",{})
	local stepCount,tread=8,.92
	local landingFront=pitFront-stepCount*tread
	slab(farmers,"Lower landing",16,landingFront-pitBack,0,below,(landingFront+pitBack)/2,colors.Stone,E.Material.Pavement)
	for step=1,stepCount do
		local z=pitFront-(step-.5)*tread
		slab(farmers,"Farmers stair "..step,16,tread,0,floorY-step*boothHeight/stepCount,z,colors.Riser,E.Material.Slate)
	end
	local pitDepth=pitFront-pitBack
	for _,side in {-1,1} do
		part(farmers,"Retaining wall",V.new(.48,boothHeight,pitDepth),CF.new(side*7.76,below+boothHeight/2,(pitFront+pitBack)/2),colors.Riser,E.Material.Brick)
		part(farmers,"Stone rim",V.new(.56,.28,pitDepth),CF.new(side*7.75,floorY+.14,(pitFront+pitBack)/2),colors.Stone,E.Material.Slate)
	end
	local frame=CF.Angles(0,math.pi,0)
	local function facade(name,size,x,y,z,tint,material,solid)
		return part(farmers,name,size,CF.new(x,below+y,z+farmersZ)*frame,tint,material,solid)
	end
	facade("Roof",V.new(15.5,.35,6.8),0,5.35,-5.95,colors.Dark,E.Material.WoodPlanks)
	local room=make(farmers,"Model","Booking room",{})
	local function roomWall(name,size,x,z)
		part(room,name,size,CF.new(x,below+2.59,z+farmersZ),colors.Riser,E.Material.Brick)
	end
	roomWall("Back wall",V.new(6.3,5.18,.34),4.15,-9.1)
	for _,x in {.99,7.31} do roomWall("Side wall",V.new(.34,5.18,6.3),x,-6.1) end
	roomWall("Doorway back wall",V.new(8.65,5.18,.34),-3.35,-9.1)
	for _,x in {-7.3,-1.5,.9,7.3} do
		facade("Timber post",V.new(.56,5.05,.6),x,2.525,-2.9,colors.Dark,E.Material.Wood)
	end
	facade("Stone panel",V.new(2.4,5,.55),-.3,2.5,-2.95,colors.Riser,E.Material.Brick)
	facade("Stone jamb",V.new(1.55,5,.55),-6.55,2.5,-2.95,colors.Riser,E.Material.Brick)
	facade("Doorway",V.new(3.65,4.45,.24),-3.94,2.225,-3.2,"252C29",E.Material.Wood)
	facade("Booking counter",V.new(6.15,2.05,.86),4.15,1.025,-2.77,colors.Wood,E.Material.WoodPlanks)
	facade("Windowsill",V.new(6.5,.29,1.12),4.15,2.1,-2.67,colors.Dark,E.Material.WoodPlanks)
	local barrier=facade("Window barrier",V.new(6,2.9,.25),4.15,3.57,-2.9,"FFFFFF",E.Material.SmoothPlastic)
	barrier.Transparency=1
	letters(facade("Shop sign",V.new(7.6,.88,.32),0,5.05,-2.65,colors.Dark,E.Material.WoodPlanks),"Farmers",E.NormalId.Front)
	local farmer=make(farmers,"Model","Booking Farmer",{})
	local function figure(name,size,x,y,z,tint)
		return part(farmer,name,size,CF.new(4.16+x,below+y,z-3.63+farmersZ),tint,E.Material.SmoothPlastic,false)
	end
	figure("Shirt",V.new(1.45,1.42,.75),0,2.27,0,"57795A")
	figure("Apron",V.new(1.03,1.06,.13),0,2.20,.4,"CFBD92")
	figure("Head",V.new(.81,.81,.72),0,3.38,0,"D4A477")
	figure("Hat brim",V.new(1.36,.15,1.1),0,3.84,0,"D8BA70")
	figure("Hat crown",V.new(.82,.33,.72),0,4,0,"D8BA70")
	for _,x in {-.81,.81} do figure("Arm",V.new(.33,.94,.39),x,2.38,.28,"D4A477") end
	for _,x in {-.17,.17} do figure("Eye",V.new(.08,.09,.025),x,3.43,.37,"47362E") end
	figure("Smile",V.new(.19,.04,.025),0,3.22,.37,"795444")
	for _,marker in {
		{"FarmersShop",V.new(6,3.5,1.4),V.new(4.15,below+2,-1.55)},
		{"FarmerHome",V.one*.25,V.new(-3.94,below,-3.9)},
		{"FarmerExit",V.one*.25,V.new(-3.94,below,-1.9)},
		{"FarmerStairs",V.one*.25,V.new(-3.94,floorY,11.15)},
		{"FarmerHub",V.one*.25,V.new(0,floorY,12.65)},
	} do
		local trigger=part(map,marker[1],marker[2],CF.new(marker[3]+V.new(0,0,farmersZ)),"FFFFFF",E.Material.SmoothPlastic,false)
		trigger.Transparency=1
	end

	local pip=part(map,"PedlarSpot",V.one*.2,CF.new(14,-.12,-48),"FFFFFF",E.Material.SmoothPlastic,false)
	pip.Transparency=1
	for _,x in {-17,17} do
		local seatPosition=V.new(x,floorY,0)
		local frame=CF.lookAt(seatPosition,V.new(0,floorY,leaderboardZ))
		local benchWidth=9
		for _,side in {-1,1} do
			make(map,"Seat","Rest Bench",{
				Size=V.new(benchWidth/2-.06,.5,2.4),CFrame=frame*CF.new(side*benchWidth/4,1.35,0),
				Color=C.fromHex(colors.Wood),Material=E.Material.WoodPlanks,Anchored=true,CanTouch=true,
			}):SetAttribute("EnergyRestBench",true)
		end
		for _,leg in {-3.75,3.75} do
			part(market,"Bench foot",V.new(.55,1.25,2),frame*CF.new(leg,.625,0),colors.Dark,E.Material.Wood)
		end
		part(market,"Bench back",V.new(benchWidth,1.2,.4),frame*CF.new(0,2,1.05),colors.Wood,E.Material.WoodPlanks)
	end
	bins.Build(map,{
		{Name="BinLeft",Position=V.new(-26,floorY,-6),Scale=.66},
		{Name="BinRight",Position=V.new(26,floorY,6),Scale=.66},
	},api)
	Market.AddFlowerBoxes(map,api)
	Market.AddPrompts(map,api)
	Market.AddShopPads(map,api)

	local farms=make(map,"Folder","Farms",{})
	local gateScale=1.5
	local groundY=plots.GroundY
	for slot=1,8 do
		local f=CF.Angles(0,(slot-1)*math.pi/4,0)*CF.new(0,0,entryRadius)
		local farm=make(farms,"Folder","Farm "..slot,{})
		-- Where the farm's grid starts, so a position can be turned into a plot without casting rays.
		farm:SetAttribute("FarmFrame",f)
		local entranceZ=plots.PathStartZ
		local board=part(farm,"Entrance sign",V.new(13.4*gateScale,1.75*gateScale,.66),f*CF.new(0,groundY+7.5*gateScale,entranceZ),colors.Dark,E.Material.WoodPlanks)
		for _,face in {E.NormalId.Front,E.NormalId.Back} do letters(board,"",face) end
		for _,x in {-6.05,6.05} do
			local post=part(farm,"Entrance post",V.new(.7*gateScale,7*gateScale,.7),f*CF.new(x*gateScale,groundY+3.5*gateScale,entranceZ),colors.Dark,E.Material.Wood)
			addFarmEntrancePrompt(post,api)
		end
		ensureSecondGateSpots(farm,f,plots,api,part)
		local landingDepth=plots.LandingDepth
		part(farm,"Entry landing",V.new(11.4*gateScale,.8,landingDepth),f*CF.new(0,-.4,plots.EntryZ-landingDepth/2+plots.EntryJoinOverlap),colors.Stone,E.Material.Pavement)
		local waiting=make(farm,"Model","Awaiting farmer",{})
		local waitingFrame=f*CF.new(0,0,plots.EntryZ+plots.Size/2)
		part(waiting,"Stake",V.new(.28,2.5,.28),waitingFrame*CF.new(0,1.25,0),colors.Dark,E.Material.Wood,false)
		local waitingBoard=part(waiting,"Sign",V.new(4.75,1.25,.26),waitingFrame*CF.new(0,2.25,-.16),colors.Dark,E.Material.WoodPlanks,false)
		letters(waitingBoard,"Awaiting farmer",E.NormalId.Front)
		for id, tile in plots.Tiles do buildPlot(farm,f,id,tile,plots,api,make,part) end
	end
end

return Market
