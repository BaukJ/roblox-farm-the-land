-- Jingles' giant Christmas tree: a full, layered spruce with snow-tipped boughs, a gold garland, baubles
-- and a glowing star, hung with large gemstones that ripen in place. A hidden stepped hull makes it solid:
-- it stops players (its lowest step is too tall to jump onto) and gems falling off it bounce away.
local Tree={}
local V,C=Vector3,CFrame
local TOP,BASE,WIDTH=25.5,1.5,11

-- The crown's radius at height y: a cone from WIDTH just above the trunk to a point at TOP.
function Tree.Radius(y)
	return math.max(0,WIDTH*(1-(y-BASE)/(TOP-BASE)))
end

local function part(model,name,size,frame,color,material,shape)
	local p=Instance.new("Part")
	p.Name=name;p.Size=size;p.CFrame=frame;p.Color=Color3.fromHex(color);p.Material=material or Enum.Material.SmoothPlastic
	p.Shape=shape or Enum.PartType.Block;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
	p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=model
	return p
end

local function wedge(model,name,size,frame,color,material)
	local p=Instance.new("WedgePart")
	p.Name=name;p.Size=size;p.CFrame=frame;p.Color=Color3.fromHex(color);p.Material=material or Enum.Material.SmoothPlastic
	p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
	p.Parent=model
	return p
end

-- Invisible, solid steps that follow the crown just inside its boughs.
local function hull(model,frame)
	local pieces={}
	local function step(bottom,top,radius)
		local piece=part(model,"Hull",V.new(top-bottom,radius*2,radius*2),frame*C.new(0,(bottom+top)/2,0)*C.Angles(0,0,math.pi/2),"2E7D4F",Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
		piece.Transparency=1;piece.CanCollide=true;piece.CanQuery=true;piece.CastShadow=false
		piece:SetAttribute("GemTreeHull",true)
		table.insert(pieces,piece)
	end
	-- The bottom step is taller than a jump, so the tree cannot be climbed.
	step(0,8,7.4)
	local y=8
	while y<TOP-2 do
		step(y,y+3,math.max(.8,Tree.Radius(y+3)*.92))
		y+=3
	end
	return pieces
end

function Tree.Plant(model,crop,frame)
	-- Trunk, root flare and a red tree skirt with a gold hem.
	local trunk=part(model,"Growth",V.new(20,2.3,2.3),frame*C.new(0,10,0)*C.Angles(0,0,math.pi/2),"5E3B26",Enum.Material.Wood,Enum.PartType.Cylinder)
	for index=0,4 do
		local angle=index*math.pi*2/5+.3
		wedge(model,"Growth",V.new(.9,1.4,1.6),frame*C.Angles(0,-angle,0)*C.new(0,.7,1.6)*C.Angles(0,math.pi,0),"553522",Enum.Material.Wood)
	end
	part(model,"Growth",V.new(.18,10.5,10.5),frame*C.new(0,.09,0)*C.Angles(0,0,math.pi/2),"A8242C",Enum.Material.Fabric,Enum.PartType.Cylinder)
	part(model,"Growth",V.new(.2,11.2,11.2),frame*C.new(0,.05,0)*C.Angles(0,0,math.pi/2),"E1B34E",Enum.Material.Fabric,Enum.PartType.Cylinder)

	-- A dark inner core fills the crown so no light shows between the boughs.
	for y=BASE+1,TOP-2,2 do
		local radius=Tree.Radius(y+1)*.86
		part(model,"Growth",V.new(2.2,radius*2,radius*2),frame*C.new(0,y+1,0)*C.Angles(0,0,math.pi/2),"1C4F33",Enum.Material.Grass,Enum.PartType.Cylinder).CastShadow=false
	end

	-- Layers of drooping boughs, three greens, every other one tipped with snow.
	local greens={"2E7D4F","276B45","3B8C58"}
	local layer=0
	for y=BASE+.6,TOP-1.4,1.9 do
		layer+=1
		local radius=Tree.Radius(y)
		local count=math.max(7,math.floor(radius*1.7))
		for index=0,count-1 do
			local angle=(index+layer*.5)/count*math.pi*2
			local length=math.max(1.2,radius*.62)
			local width=math.max(.9,radius*math.pi*2/count*1.35)
			local root=C.Angles(0,-angle,0)*C.new(0,y,0)
			-- The wedge's slope faces up and outwards, tipping down at the end like a heavy branch.
			local bough=root*C.new(0,0,radius-length/2)*C.Angles(math.rad(14),0,0)
			wedge(model,"Growth",V.new(width,1.15,length),frame*bough*C.Angles(0,math.pi,0),greens[(index+layer)%3+1],Enum.Material.Grass)
			if (index+layer)%2==0 and radius>1.5 then
				local snow=bough*C.new(0,.05,length*.05)
				wedge(model,"Growth",V.new(width*.62,.3,length*.42),frame*snow*C.Angles(0,math.pi,0),"F3F7FA",Enum.Material.Snow).CastShadow=false
			end
		end
	end

	-- A gold garland winds three times around the crown.
	for index=0,63 do
		local t=index/63
		local y=BASE+2+(TOP-BASE-5.5)*t
		local angle=t*math.pi*6
		local radius=Tree.Radius(y)+.15
		part(model,"Growth",V.new(.34,.34,.34),frame*C.new(math.cos(angle)*radius,y,math.sin(angle)*radius),"F4C95D",Enum.Material.Neon,Enum.PartType.Ball).CastShadow=false
	end

	-- Shiny baubles between the gems.
	local baubles={"C0392B","E7B83C","D8DEE6","8E2F9E"}
	for index=1,26 do
		local y=BASE+2.4+(TOP-BASE-6)*((index-.5)/26)^.85
		local angle=index*2.39996+1.2
		local radius=Tree.Radius(y)+.2
		local ball=part(model,"Growth",V.new(.62,.62,.62),frame*C.new(math.cos(angle)*radius,y-.25,math.sin(angle)*radius),baubles[index%#baubles+1],Enum.Material.SmoothPlastic,Enum.PartType.Ball)
		ball.Reflectance=.35
	end

	-- A glowing five-pointed star, built twice at right angles so it reads from every side.
	local starCentre=frame*C.new(0,TOP+.9,0)
	local core=part(model,"Growth",V.new(.9,.9,.9),starCentre,"FFE27A",Enum.Material.Neon,Enum.PartType.Ball)
	local light=Instance.new("PointLight");light.Color=Color3.fromHex("FFD978");light.Range=18;light.Brightness=1.6;light.Parent=core
	for _,turn in {0,math.pi/2} do
		for point=0,4 do
			local angle=point*math.pi*2/5
			local spike=starCentre*C.Angles(0,turn,0)*C.Angles(angle,0,0)*C.new(0,.95,0)
			for _,side in {-1,1} do
				wedge(model,"Growth",V.new(.18,1.25,.42),spike*C.new(0,0,side*.21)*C.Angles(0,side==1 and math.pi or 0,0),point%2==0 and "FFD45C" or "FFE89A",Enum.Material.Neon)
			end
		end
	end

	-- Gemstones sit on the outside of the boughs, clear of the hull, and ripen from tiny buds in place.
	local colors={"5FE3FF","9B7BFF","F06FD8","6FF0A8","FFC85C","FF6F6F"}
	local count=48
	for index=1,count do
		local t=(index-.5)/count
		local y=BASE+2.6+(TOP-BASE-6.2)*t^.9
		local angle=index*2.39996
		local radius=Tree.Radius(y)+.5
		local size=1.25-.55*t
		local centre=frame*C.new(math.cos(angle)*radius,y,math.sin(angle)*radius)
		-- A cube stood on its point reads as a cut gem.
		local turn=C.Angles(0,-angle,0)*C.Angles(math.rad(45),0,math.rad(35))
		local tint=colors[(index-1)%#colors+1]
		local gem=part(model,"Fruit",V.new(size,size,size),centre*turn,tint,Enum.Material.Glass)
		gem.Reflectance=.25;gem.Transparency=.08
		gem:SetAttribute("FruitGroup",index);gem:SetAttribute("FruitPivot",centre.Position)
		local glow=part(model,"Fruit",V.new(size*.58,size*.58,size*.58),centre*turn,tint,Enum.Material.Neon)
		glow:SetAttribute("FruitDetail",true);glow:SetAttribute("FruitGroup",index);glow:SetAttribute("FruitPivot",centre.Position)
		glow.CastShadow=false
	end

	hull(model,frame)
	trunk.CanCollide=true;trunk.CanQuery=true
	return trunk
end

return Tree
