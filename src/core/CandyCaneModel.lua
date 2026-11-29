-- Candy-cane art shared by crops, previews and the HUD icon. Parts are anchored and inert unless a caller changes them.
local Candy={}
local V,CF=Vector3,CFrame
Candy.Red=Color3.fromHex("D8283A")
Candy.White=Color3.fromHex("F8F5EF")
local snow=Color3.fromHex("F4F8FC")
local leaf=Color3.fromHex("2F6B47")

local function part(parent,name,frame,size,color,shape,material)
	local p=Instance.new("Part")
	p.Name=name
	p.Shape=shape or Enum.PartType.Block
	p.Size=size
	p.CFrame=frame
	p.Color=color
	p.Material=material or Enum.Material.SmoothPlastic
	p.Anchored=true
	p.CanCollide=false
	p.CanTouch=false
	p.CanQuery=false
	p.CastShadow=false
	p.TopSurface=Enum.SurfaceType.Smooth
	p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent
	return p
end

-- A cylinder from a to b; Roblox cylinders run along their local X axis.
local function rod(parent,name,a,b,width,color)
	local axis=(b-a)
	local length=axis.Magnitude
	local up=math.abs(axis.Unit.Y)>.99 and V.zAxis or V.yAxis
	local frame=CF.fromMatrix((a+b)/2,axis.Unit,up:Cross(axis.Unit).Unit)
	return part(parent,name,frame,V.new(length+width*.15,width,width),color,Enum.PartType.Cylinder)
end

-- One striped cane standing on `base` (its foot), hooking towards base's +X. Returns its parts.
function Candy.Cane(parent,base,height,width,name)
	local parts={}
	local radius=width*1.7
	local straight=math.max(width*2,height-radius-width/2)
	local stripes=math.max(4,math.floor(straight/(width*1.05)+.5))
	local step=straight/stripes
	for i=0,stripes-1 do
		local a=base*V.new(0,i*step,0)
		local b=base*V.new(0,(i+1)*step,0)
		table.insert(parts,rod(parent,name,a,b,width,i%2==0 and Candy.Red or Candy.White))
	end
	local centre=V.new(radius,straight,0)
	local segments=7
	local previous=base*V.new(0,straight,0)
	for i=1,segments do
		local angle=math.pi-i*math.pi/segments
		local point=base*(centre+V.new(math.cos(angle)*radius,math.sin(angle)*radius,0))
		table.insert(parts,rod(parent,name,previous,point,width,(stripes+i)%2==0 and Candy.Red or Candy.White))
		previous=point
	end
	return parts
end

local function mound(parent,frame,width,height)
	return part(parent,"Growth",frame*CF.new(0,height*.18,0),V.new(width,height,width*.92),snow,Enum.PartType.Ball,Enum.Material.Snow)
end

-- Tag each cane so the growth script can scale it up from its foot.
local function fruit(parts,group,pivot)
	for _,p in parts do
		p.Name="Fruit"
		p:SetAttribute("FruitGroup",group)
		p:SetAttribute("FruitPivot",pivot)
	end
end

-- Builds a candy crop on `frame` (plot surface centre). Canes are named Fruit so they grow in.
function Candy.Plant(model,crop,frame)
	local random=Random.new(#crop.Id*131+7)
	if crop.Id=="CandyCane" then
		mound(model,frame,1.6,.5)
		local base=frame*CF.Angles(0,random:NextNumber(0,math.pi*2),0)
		fruit(Candy.Cane(model,base,2.4,.24,"Fruit"),1,base.Position)
	elseif crop.Id=="CandyBush" then
		for index,lobe in {{0,1.25,0,4.2,2.6},{-1.25,1.7,.5,2.6,2.2},{1.3,1.6,-.4,2.6,2.3},{.2,2.45,-.2,2.5,1.7}} do
			local x,y,z,w,h=table.unpack(lobe)
			part(model,"Growth",frame*CF.new(x,y,z),V.new(w,h,w*.95),index%2==0 and leaf:Lerp(Color3.new(1,1,1),.08) or leaf,Enum.PartType.Ball,Enum.Material.Grass)
			part(model,"Growth",frame*CF.new(x,y+h*.33,z),V.new(w*.78,h*.42,w*.74),snow,Enum.PartType.Ball,Enum.Material.Snow)
		end
		for index=0,5 do
			local angle=index*math.pi/3+.3
			local base=frame*CF.new(math.cos(angle)*1.7,1.75+(index%2)*.55,math.sin(angle)*1.7)*CF.Angles(0,-angle+math.pi/2,0)
			fruit(Candy.Cane(model,base,1.35,.16,"Fruit"),index+1,base.Position)
		end
	elseif crop.Id=="CandyForest" then
		mound(model,frame,9,1.1)
		local spots={{0,0}}
		for index=0,5 do
			local angle=index*math.pi/3+.4
			table.insert(spots,{math.cos(angle)*6.6,math.sin(angle)*6.6})
		end
		for index,spot in spots do
			local height=index==1 and 13 or random:NextNumber(10,12)
			local base=frame*CF.new(spot[1],0,spot[2])*CF.Angles(0,random:NextNumber(0,math.pi*2),0)
			local parts=Candy.Cane(model,base,height,.95,"Fruit")
			fruit(parts,index,base.Position)
			for _,p in parts do p.CanCollide=true;p.CastShadow=true end
		end
	end
end

-- Small cane standing at the origin, for icons.
function Candy.Icon(parent)
	return Candy.Cane(parent,CF.new(-.55,0,0),3,.42,"Candy cane")
end

-- A wrapped sweet, used for the super-boost.
function Candy.Sweet(parent,frame,scale)
	local body=part(parent,"Sweet",frame,V.new(.78,.62,.62)*scale,Candy.Red,Enum.PartType.Ball)
	part(parent,"Sweet stripe",frame,V.new(.3,.64,.64)*scale,Candy.White,Enum.PartType.Ball)
	for _,side in {-1,1} do
		local wrap=part(parent,"Wrapper",frame*CF.new(side*.5*scale,0,0)*CF.Angles(0,0,side*math.pi/2),V.new(.42,.24,.42)*scale,Color3.fromHex("F2D16B"),Enum.PartType.Ball)
		wrap.Material=Enum.Material.Foil
	end
	return body
end

return Candy
