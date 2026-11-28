local roblox=require("@lune/roblox")
local fs=require("@lune/fs")
local catalog=require("../src/FarmCatalog")
local function loadModel(name)
	local chunk=assert(loadstring(fs.readFile("src/"..name..".lua")))
	return setfenv(chunk,setmetatable(table.clone(roblox),{__index=getfenv()}))()
end
local woody=loadModel("WoodyCropModel")
local grain=loadModel("GrainModel")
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
	assert(#groups==6,crop.Id)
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
for _,id in {"BloodOrange","BlackSapote","IceCreamBean"} do checkFruit(catalog.Crops[id]) end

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
print("PASS: attached fruit, late crop previews, and separate grain stems on all field models")
