local roblox=require("@lune/roblox")
local fs=require("@lune/fs")
local catalog=require("../src/FarmCatalog")
local loadModel=assert(loadstring(fs.readFile("src/WoodyCropModel.lua")))
local woody=setfenv(loadModel,setmetatable(table.clone(roblox),{__index=getfenv()}))()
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

for _,crop in catalog.Order.Bushes do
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
print("PASS: all 15 bush models have six attached fruit clusters and produce previews")
