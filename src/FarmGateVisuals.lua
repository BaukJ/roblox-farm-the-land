local Catalog=require(game.ReplicatedStorage.Mining.FarmCatalog)
local Plots=require(game.ReplicatedStorage.Mining.FarmPlots)

local Gates={}
local wood=Color3.fromHex("795235")
local leaf=Color3.fromHex("6D9148")

local function eligible(crop)
	return crop and (crop.Category=="Grains" or crop.Category=="Bushes" or crop.Category=="Saplings")
		and not crop.Candy and not crop.Gem
end

local function makePart(parent,name,size,frame,color,material,shape)
	local part=Instance.new("Part")
	part.Name=name
	part.Size=size
	part.CFrame=frame
	part.Color=color
	part.Material=material or Enum.Material.Wood
	part.Anchored=true
	part.CanCollide=false
	part.CanTouch=false
	part.CanQuery=false
	if shape then part.Shape=shape end
	part.Parent=parent
	return part
end

local function gateIndex(crop)
	for _,category in {"Grains","Bushes","Saplings"} do
		for index,item in Catalog.Order[category] do
			if item.Id==crop.Id then return index end
		end
	end
	return 1
end

function Gates.Apply(farm,cropId)
	if not farm then return end
	local old=farm:FindFirstChild("ActiveCropGate")
	if old then old:Destroy() end
	local crop=Catalog.Crops[cropId]
	if not eligible(crop) then crop=nil end
	local sign=farm:FindFirstChild("Entrance sign")
	if sign then
		for _,caption in sign:GetDescendants() do
			if caption:IsA("TextLabel") then caption.Text=crop and (crop.Produce.." Gate") or "" end
		end
	end
	if not crop then return end

	local farmFrame=farm:GetAttribute("FarmFrame")
	if typeof(farmFrame)~="CFrame" then return end
	local frame=farmFrame* CFrame.new(0,0,Plots.PathStartZ)
	local primary=Color3.fromHex(crop.Color)
	local secondary=primary:Lerp(Color3.new(1,1,1),.34)
	local deep=primary:Lerp(wood,.45)
	local count=gateIndex(crop)
	local model=Instance.new("Model")
	model.Name="ActiveCropGate"
	model:SetAttribute("CropId",crop.Id)
	model.Parent=farm

	-- Repeating this timber-and-crop silhouette keeps the full opening walkable while
	-- giving every crop its own colour, fruit and crop-family ornament.
	for _,x in {-8.65,8.65} do
		makePart(model,"Gate colour inlay",Vector3.new(.3,2.4,.76),frame*CFrame.new(x,3.05,-.39),deep)
		makePart(model,"Gate fruit",Vector3.new(.58,.58,.58),frame*CFrame.new(x,4.7,-.5),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
	end
	makePart(model,"Crest rail",Vector3.new(11.2,.3,.32),frame*CFrame.new(0,7.15,-.42),deep)
	makePart(model,"Crest gem",Vector3.new(.7,.7,.3),frame*CFrame.new(0,7.7,-.44)*CFrame.Angles(0,0,math.rad(45)),secondary,Enum.Material.SmoothPlastic)

	if crop.Category=="Grains" then
		local stalks=3+count%3
		for index=1,stalks do
			local x=(index-(stalks+1)/2)*1.65
			local height=1.25+(index+count)%3*.2
			makePart(model,"Grain stalk",Vector3.new(.13,height,.13),frame*CFrame.new(x,7.65+height/2,-.35)*CFrame.Angles(0,0,math.rad((index%2==0 and 1 or -1)*8)),leaf,Enum.Material.Wood)
			for _,side in {-1,1} do
				makePart(model,"Grain leaf",Vector3.new(.55,.13,.16),frame*CFrame.new(x+side*.24,7.9+height*.34,-.38)*CFrame.Angles(0,0,math.rad(side*28)),secondary,Enum.Material.Grass)
			end
			makePart(model,"Grain head",Vector3.new(.43,.56,.43),frame*CFrame.new(x,7.65+height,-.38),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
		end
	elseif crop.Category=="Bushes" then
		local leaves=5+count%4
		for index=1,leaves do
			local x=(index-(leaves+1)/2)*1.55
			makePart(model,"Vine leaf",Vector3.new(.8,.55,.3),frame*CFrame.new(x,7.65+(index%2)*.22,-.4)*CFrame.Angles(0,0,math.rad((index%2==0 and 1 or -1)*20)),index%2==0 and leaf or secondary,Enum.Material.Grass,Enum.PartType.Ball)
			if index%2==count%2 then
				makePart(model,"Hanging fruit",Vector3.new(.38,.42,.38),frame*CFrame.new(x,7.05,-.46),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
			end
		end
	else
		local branches=2+count%3
		for index=1,branches do
			local x=(index-(branches+1)/2)*1.55
			makePart(model,"Branch",Vector3.new(.2,1.2,.2),frame*CFrame.new(x,7.7,-.38)*CFrame.Angles(0,0,math.rad((index%2==0 and 1 or -1)*25)),wood)
			makePart(model,"Tree canopy",Vector3.new(1.05,1,.6),frame*CFrame.new(x,8.35,-.42),index%2==0 and leaf or secondary,Enum.Material.Grass,Enum.PartType.Ball)
			makePart(model,"Tree fruit",Vector3.new(.36,.36,.36),frame*CFrame.new(x+.22,8.1,-.76),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
		end
	end
end

return Gates
