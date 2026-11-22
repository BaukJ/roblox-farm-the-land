local Market = {}
local floorY = -3.2
local entryRadius = 44
local colors = {
	Stone = "C2AB8B", Riser = "AA9275", Grass = "87A268", Soil = "865737",
	Wood = "795235", Dark = "523C2D", Trim = "E3CC99", Plaster = "D6B792",
}

function Market.PaintPlot(tile,tilled,api)
	local I,V,CF,C,E=api.Instance,api.Vector3,api.CFrame,api.Color3,api.Enum
	local surface=tile:FindFirstChild("PlotSurface") or tile
	local material=tilled and E.Material.Ground or E.Material.Grass
	surface.Color=C.fromHex(tilled and colors.Soil or colors.Grass)
	surface.Material=material
	if surface~=tile then
		tile.Color=C.fromHex(tilled and "735033" or "748D58")
		tile.Material=material
	end
	if not tilled then
		for _,stripe in tile:GetChildren() do
			if stripe.Name=="Furrow" then stripe:Destroy() end
		end
	elseif not tile:FindFirstChild("Furrow") then
		for _,x in {-1.4,0,1.4} do
			local stripe=I.new("Part")
			stripe.Name="Furrow"
			stripe.Size=V.new(.23,.045,4.4)
			stripe.CFrame=surface.CFrame*CF.new(x,surface.Size.Y/2+.025,0)
			stripe.Color=C.fromHex("694733")
			stripe.Material=E.Material.Ground
			stripe.Anchored=true
			stripe.CanCollide=false
			stripe.CanTouch=false
			stripe.CanQuery=false
			stripe.Parent=tile
		end
	end
end

function Market.Build(map, plots, bins, api)
	local I, V, CF, C, E, D, V2 = api.Instance, api.Vector3, api.CFrame, api.Color3, api.Enum, api.UDim2, api.Vector2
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
	local inner = 36
	local straight = inner*math.tan(math.pi/8)
	slab(map,"Village square",inner*2,straight*2,0,floorY,0,colors.Stone,E.Material.Pavement)
	local slices = 32
	local span = (inner-straight)/slices
	for side=-1,1,2 do
		for i=1,slices do
			local z=straight+(i-.5)*span
			slab(market,"Octagonal paving",2*halfWidth(inner,z),span,0,floorY,side*z,colors.Stone,E.Material.Pavement)
		end
	end

	-- Each continuous ring has four straight and four diagonal sides.
	for step=1,4 do
		local lo, hi = inner+(step-1)*2, inner+step*2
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

	local extent = 185
	local pastureWidth = extent-entryRadius
	local offset = (extent+entryRadius)/2
	for _,ground in {
		{0,offset,2*extent,pastureWidth,"Meadow"}, {0,-offset,2*extent,pastureWidth,"Pasture"},
		{offset,0,pastureWidth,2*entryRadius,"Pasture"}, {-offset,0,pastureWidth,2*entryRadius,"Pasture"},
	} do
		slab(map,ground[5],ground[3],ground[4],ground[1],-.12,ground[2],colors.Grass,E.Material.Grass)
	end
	slab(map,"Market foundation",2*extent,2*extent,0,floorY-.25,0,colors.Grass,E.Material.Grass)

	make(map,"SpawnLocation","CampSpawn",{
		Size=V.new(5,.5,5),CFrame=CF.new(0,floorY+.25,7),Anchored=true,CanCollide=false,
		CanQuery=false,Neutral=true,Transparency=1,Duration=0,
	})
	local function shop(id, title, side, shift, recess, tint)
		local angle = (side-1)*math.pi/4
		local radius = recess and 37 or 22
		local f=CF.Angles(0,angle,0)*CF.new(shift,floorY,radius)
		local stall=make(market,"Model",title,{})
		local function block(name, size, x,y,z,color, material, solid)
			return part(stall,name,size,f*CF.new(x,y,z),color,material,solid)
		end
		if recess then
			block("Stone back",V.new(13,6,1),0,3,2.8,colors.Plaster,E.Material.Brick)
		end
		for _,x in {-5.8,5.8} do
			block("Timber post",V.new(.65,6.1,.65),x,3,-1.9,colors.Dark,E.Material.Wood)
			if recess then block("Stone jamb",V.new(.9,5.7,5),x,2.85,.35,colors.Riser,E.Material.Brick) end
		end
		block("Counter",V.new(11,2.8,2),0,1.4,-2.3,colors.Wood,E.Material.WoodPlanks)
		block("Countertop",V.new(11.5,.28,2.3),0,2.82,-2.3,colors.Dark,E.Material.Wood)
		for i=-5,5 do
			block("Awning",V.new(1.12,.24,4.3),i*1.12,6.2,-.9,i%2==0 and tint or colors.Trim,E.Material.SmoothPlastic)
		end
		letters(block("Shop sign",V.new(10.5,1.45,.38),0,5.15,-2.15,colors.Dark,E.Material.Wood,false),title,E.NormalId.Front)
		local trigger = part(map,id,V.new(10,4,2),f*CF.new(0,2,-4.1),tint,E.Material.SmoothPlastic,false)
		trigger.Transparency = 1
		trigger.CanQuery = true
	end
	shop("PickaxeShop","Shop",1,-10,false,"789363")
	shop("SellShop","Sell",1,10,false,"C18A56")
	shop("TempleShop","Upgrades",3,13,true,"9887A2")
	local farmerFrame=CF.Angles(0,math.pi,0)*CF.new(-13,floorY,35)
	local farmers=make(market,"Model","Farmers",{})
	local function facade(name,size,x,y,z,tint,material)
		return part(farmers,name,size,farmerFrame*CF.new(x,y,z),tint,material)
	end
	for _,side in {-1,1} do
		facade("Stone wall",V.new(3.1,6.3,3.5),side*4.4,3.15,1.3,colors.Riser,E.Material.Brick)
		facade("Door jamb",V.new(.68,5.4,.7),side*2.95,2.7,-.45,colors.Dark,E.Material.Wood)
	end
	facade("Stone lintel",V.new(11.8,1.2,3.8),0,5.85,1.18,colors.Stone,E.Material.Slate)
	facade("Doorway",V.new(5.3,5.3,.28),0,2.65,.12,"242D2B",E.Material.SmoothPlastic)
	letters(facade("Shop sign",V.new(7.8,1.12,.35),0,5.97,-.92,colors.Dark,E.Material.WoodPlanks),"Farmers",E.NormalId.Front)
	for _,marker in {
		{"FarmersShop",V.new(6,4,2),0,2,-3.5},
		{"FarmerHome",V.new(.25,.25,.25),0,0,.8},
		{"FarmerExit",V.new(.25,.25,.25),0,0,-2.8},
	} do
		local trigger=part(map,marker[1],marker[2],farmerFrame*CF.new(marker[3],marker[4],marker[5]),"FFFFFF",E.Material.SmoothPlastic,false)
		trigger.Transparency=1
	end

	local pip=part(map,"PedlarSpot",V.one*.2,CF.new(-11,floorY,-23),"FFFFFF",E.Material.SmoothPlastic,false)
	pip.Transparency=1
	for _,x in {-17,17} do
		local frame=CF.new(x,floorY,0)
		make(map,"Seat","Rest Bench",{
			Size=V.new(6,.5,2.4),CFrame=frame*CF.new(0,1.35,0),Color=C.fromHex(colors.Wood),
			Material=E.Material.WoodPlanks,Anchored=true,
		}):SetAttribute("EnergyRestBench",true)
		for _,leg in {-2.25,2.25} do
			part(market,"Bench foot",V.new(.55,1.25,2),frame*CF.new(leg,.625,0),colors.Dark,E.Material.Wood)
		end
		part(market,"Bench back",V.new(6,1.2,.4),frame*CF.new(0,2,1.05),colors.Wood,E.Material.WoodPlanks)
	end
	bins.Build(map,{
		{Name="BinLeft",Position=V.new(-26,floorY,-6),Scale=.66},
		{Name="BinRight",Position=V.new(26,floorY,6),Scale=.66},
	},api)

	local farms=make(map,"Folder","Farms",{})
	for slot=1,8 do
		local f=CF.Angles(0,(slot-1)*math.pi/4,0)*CF.new(0,0,entryRadius)
		local farm=make(farms,"Folder","Farm "..slot,{})
		local board=part(farm,"Entrance sign",V.new(13.4,1.75,.66),f*CF.new(0,6.3,0),colors.Dark,E.Material.WoodPlanks)
		for _,face in {E.NormalId.Front,E.NormalId.Back} do letters(board,"Available Farm",face) end
		for _,x in {-6.05,6.05} do
			part(farm,"Entrance post",V.new(.7,7,.7),f*CF.new(x,3.4,0),colors.Dark,E.Material.Wood)
		end
		part(farm,"Entry landing",V.new(11.4,.8,13.8),f*CF.new(0,-.4,5.1),colors.Stone,E.Material.Pavement)
		for id, tile in plots.Tiles do
			local tilled=tile.UnlockRank<=plots.Start
			local edgeDepth,edgeWidth=.16,.17
			local height=tile.Height+.4-edgeDepth
			local top=f*CF.new(tile.X*plots.Size,tile.Height,12+(tile.Row-.5)*plots.Size)
			local cell=part(farm,"Plot "..id,V.new(plots.Size,height,plots.Size),
				top*CF.new(0,-edgeDepth-height/2,0),colors.Grass,E.Material.Grass)
			cell:SetAttribute("PlotId",id)
			local surfaceSize=plots.Size-edgeWidth*2
			local surface=part(cell,"PlotSurface",V.new(surfaceSize,edgeDepth,surfaceSize),
				top*CF.new(0,-edgeDepth/2,0),colors.Grass,E.Material.Grass)
			surface:SetAttribute("PlotId",id)
			Market.PaintPlot(cell,tilled,api)
		end
	end
end

return Market
