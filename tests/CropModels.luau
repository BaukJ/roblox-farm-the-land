local roblox=require("@lune/roblox")
local fs=require("@lune/fs")
local catalog=require("../src/core/FarmCatalog")
local function loadModel(name)
	local chunk=assert(loadstring(fs.readFile((fs.isFile("src/core/"..name..".lua") and "src/core/" or "src/")..name..".lua")))
	return setfenv(chunk,setmetatable(table.clone(roblox),{__index=getfenv()}))()
end
local woody=loadModel("WoodyCropModel")
local grain=loadModel("GrainModel")
local christmasTree=loadModel("ChristmasGemTree")
local frame=roblox.CFrame.new(17,4,31)*roblox.CFrame.Angles(0,math.pi/5,0)

local function inside(part,point)
	local p=part.CFrame:PointToObjectSpace(point)
	local radius=part.Size/2
	return (p.X/radius.X)^2+(p.Y/radius.Y)^2+(p.Z/radius.Z)^2<1
end

local function inFoliage(foliage,point)
	for _,leaf in foliage do if inside(leaf,point) then return true end end
	return false
end

local function checkFruit(crop)
	local plant=roblox.Instance.new("Model")
	woody.Plant(plant,crop,frame,true)
	local foliage,groups={},{}
	for _,part in plant:GetChildren() do
		if part.Name=="Growth" and part.Shape==roblox.Enum.PartType.Ball then
			table.insert(foliage,part)
		elseif part.Name=="Fruit" then
			local id=part:GetAttribute("FruitGroup")
			groups[id]=groups[id] or {}
			table.insert(groups[id],part)
		end
	end
	assert(#groups==(crop.Id=="EclipseTree" and 10 or 6),crop.Id)
	for _,pieces in groups do
		local pivot=pieces[1]:GetAttribute("FruitPivot")
		local stalk=pieces[#pieces]
		local root=stalk.CFrame:PointToWorldSpace(roblox.Vector3.new(-stalk.Size.X/2,0,0))
		local tip=stalk.CFrame:PointToWorldSpace(roblox.Vector3.new(stalk.Size.X/2,0,0))
		assert((root-pivot).Magnitude<.001 and inside(pieces[1],tip),crop.Id)
		assert(inFoliage(foliage,root),crop.Id.." stalk root must overlap foliage")
		for _,part in pieces do assert(part:GetAttribute("FruitPivot")==pivot,crop.Id) end
		assert(not inFoliage(foliage,pieces[1].CFrame.Position),crop.Id.." lead berry should be exposed")
	end
	local produce=roblox.Instance.new("Model")
	woody.Produce(produce,crop)
	assert(#produce:GetChildren()>1,crop.Id)
end
for _,crop in catalog.Order.Bushes do checkFruit(crop) end
for _,id in {"BloodOrange","BlackSapote","IceCreamBean","CrystalPear","DragonFruit","EclipseTree"} do checkFruit(catalog.Crops[id]) end

-- The last bushes and trees glow and sparkle like the last grains stand out.
for _,id in {"Moonberry","Emberberry","CrystalPear","DragonFruit","EclipseTree"} do
	local plant=roblox.Instance.new("Model")
	woody.Plant(plant,catalog.Crops[id],frame,true)
	local glowFruit,flecks,distinct=0,0,{}
	for _,part in plant:GetChildren() do
		if part.Material==roblox.Enum.Material.Neon then
			if part.Name=="Fruit" then glowFruit+=1 else flecks+=1 end
		end
		if part.Name=="Fruit" then distinct[part.Color:ToHex()]=true end
	end
	local colors=0
	for _ in distinct do colors+=1 end
	assert(flecks>=12 and colors>=3,id.." needs sparkles and a multi-coloured fruit")
	assert(id=="DragonFruit" or glowFruit>=6,id.." fruit should glow")
	local produce=roblox.Instance.new("Model")
	woody.Produce(produce,catalog.Crops[id])
	assert(#produce:GetChildren()>=5,id.." produce preview needs its detailed form")
end

-- The Eclipse Tree is the biggest plant on a farm and fits inside its 4x4 plots (32 studs).
do
	local plant=roblox.Instance.new("Model")
	woody.Plant(plant,catalog.Crops.EclipseTree,roblox.CFrame.new(),true)
	local low,high,reach=math.huge,-math.huge,0
	for _,part in plant:GetChildren() do
		local position=part.CFrame.Position
		low=math.min(low,position.Y-part.Size.Y/2);high=math.max(high,position.Y+part.Size.Y/2)
		reach=math.max(reach,math.abs(position.X)+part.Size.X/2,math.abs(position.Z)+part.Size.Z/2)
	end
	assert(high-low>=24 and reach>=11 and reach<=16,"Eclipse Tree should tower over every other tree: "..(high-low).." tall, reach "..reach)
	for _,crop in catalog.Order.Saplings do
		if crop.Id~="EclipseTree" then
			local other=roblox.Instance.new("Model")
			woody.Plant(other,crop,roblox.CFrame.new(),true)
			local top=-math.huge
			for _,part in other:GetChildren() do top=math.max(top,part.CFrame.Position.Y+part.Size.Y/2) end
			assert(top<high*.6,crop.Id.." should be far shorter than the Eclipse Tree")
		end
	end
end

local gemTreeModel=roblox.Instance.new("Model")
christmasTree.Plant(gemTreeModel,catalog.Crops.ChristmasGemTree,frame)
local fruit,snow,hulls,solid=0,0,0,0
local lowest,highest=math.huge,-math.huge
local minX,maxX,minZ,maxZ=math.huge,-math.huge,math.huge,-math.huge
for _,part in gemTreeModel:GetChildren() do
	if part.Name=="Fruit" then
		fruit+=1
		assert(typeof(part:GetAttribute("FruitPivot"))=="Vector3" and part:GetAttribute("FruitGroup"))
	end
	if part.Material==roblox.Enum.Material.Snow then snow+=1 end
	local cf,size=part.CFrame,part.Size
	local half=roblox.Vector3.new(
		math.abs(cf.RightVector.X)*size.X+math.abs(cf.UpVector.X)*size.Y+math.abs(cf.LookVector.X)*size.Z,
		math.abs(cf.RightVector.Y)*size.X+math.abs(cf.UpVector.Y)*size.Y+math.abs(cf.LookVector.Y)*size.Z,
		math.abs(cf.RightVector.Z)*size.X+math.abs(cf.UpVector.Z)*size.Y+math.abs(cf.LookVector.Z)*size.Z)/2
	local pos=cf.Position
	lowest=math.min(lowest,pos.Y-half.Y);highest=math.max(highest,pos.Y+half.Y)
	minX=math.min(minX,pos.X-half.X);maxX=math.max(maxX,pos.X+half.X)
	minZ=math.min(minZ,pos.Z-half.Z);maxZ=math.max(maxZ,pos.Z+half.Z)
	if part.Name=="Hull" then
		hulls+=1
		assert(part.CanCollide and part.CanQuery and part.Transparency==1 and part:GetAttribute("GemTreeHull"),"the hull is solid and hidden")
	elseif part.CanCollide then
		solid+=1
	else
		assert(not part.CanTouch and not part.CanQuery)
	end
	if part.Name=="Fruit" and not part:GetAttribute("FruitDetail") then
		-- Every gem sits outside the hull so it can fall clear of the tree.
		local p=part:GetAttribute("FruitPivot")
		local flat=math.sqrt((p.X-frame.Position.X)^2+(p.Z-frame.Position.Z)^2)
		local hullRadius=p.Y-frame.Position.Y<8 and 7.4 or christmasTree.Radius(math.ceil((p.Y-frame.Position.Y-8)/3)*3+8)*.92
		assert(flat-part.Size.X*.71>hullRadius-.05,"gem clear of the hull")
	end
end
assert(hulls>=5 and solid==1,"a hidden hull and the trunk make the tree solid")
assert(fruit>=50 and snow>=15 and highest-lowest>24.4 and math.min(maxX-minX,maxZ-minZ)>16,
	"Christmas Gem Tree needs visible gems, snow, width and twice the height")

for _,id in {"CrimsonSpelt","OpalSorghum","DragonAmaranth"} do
	local crop=catalog.Crops[id]
	local preview=roblox.Instance.new("Model")
	local field=roblox.Instance.new("Model")
	grain.Add(preview,crop,frame,1)
	grain.Field(field,crop,frame.Position)
	local colors={}
	local seeds=0
	for _,part in preview:GetChildren() do
		if part.Name=="Fruit" then
			colors[part.Color:ToHex()]=true
			seeds+=1
		end
	end
	local colorCount=0
	for _ in colors do colorCount+=1 end
	assert(seeds>=13 and colorCount==3,id)
	assert(#field:GetChildren()>2*#preview:GetChildren(),id)
end
for _,crop in catalog.Order.Grains do
	local field=roblox.Instance.new("Model")
	grain.Field(field,crop,frame.Position)
	local stems,harvestable=0,{}
	for _,part in field:GetChildren() do
		if part.Name=="Fruit" then table.insert(harvestable,part) end
		if part.Name=="Growth" then stems+=1 end
	end
	assert(#harvestable>0 and stems>0,crop.Id)
	for _,part in harvestable do part:Destroy() end
	assert(#field:GetChildren()==stems,crop.Id.." must keep its stems after harvesting")
end
print("PASS: attached fruit, giant snowy gem tree, late crop previews, and separate grain stems on all field models")
