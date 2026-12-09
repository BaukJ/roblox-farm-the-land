local Catalog=require(game.ReplicatedStorage.Mining.FarmCatalog)
local Plots=require(game.ReplicatedStorage.Mining.FarmPlots)
local Config=require(game.ReplicatedStorage.Mining.Config)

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

function Gates.Apply(farm,cropId,tier)
	if not farm then return end
	local old=farm:FindFirstChild("ActiveCropGate")
	if old then old:Destroy() end
	local crop=Catalog.Crops[cropId]
	if not eligible(crop) then crop=nil end
	tier=crop and math.clamp(math.floor(tonumber(tier) or 0),1,5) or 0
	local farmFrame=farm:GetAttribute("FarmFrame")
	if typeof(farmFrame)~="CFrame" then return end
	local heightScale=Config.FarmEntranceGate.HeightScaleFor(tier)
	local detailScale=tier==0 and .8 or 1+.15*(tier-1)
	local legScale=Config.FarmEntranceGate.LegScaleFor(tier)
	local entranceZ=Plots.PathStartZ
	local sign=farm:FindFirstChild("Entrance sign")
	if sign and sign:IsA("BasePart") then
		sign.Size=Vector3.new(20.1,2.625*heightScale,.99)
		sign.CFrame=farmFrame*CFrame.new(0,11.25*heightScale,entranceZ)
	end
	for _,post in farm:GetChildren() do
		if post.Name~="Entrance post" or not post:IsA("BasePart") then continue end
		local localPosition=farmFrame:PointToObjectSpace(post.Position)
		local side=localPosition.X<0 and -1 or 1
		post.Size=Vector3.new(1.05*legScale,10.5*heightScale,1.05*legScale)
		post.CFrame=farmFrame*CFrame.new(side*9.075,5.25*heightScale,entranceZ)
		local anchor=post:FindFirstChild("EntrancePromptPoint")
		if anchor and anchor:IsA("Attachment") then anchor.Position=Vector3.new(0,-post.Size.Y/2+2.5,0) end
	end
	if not crop then return end
	local frame=farmFrame*CFrame.new(0,0,entranceZ)
	local function scaledSize(x,y,z)
		return Vector3.new(x*detailScale,y*heightScale,z*detailScale)
	end
	local function scaledFrame(x,y,z,angle)
		return frame*CFrame.new(x*detailScale,y*heightScale,z*detailScale)*CFrame.Angles(0,0,angle or 0)
	end
	local primary=Color3.fromHex(crop.Color)
	local secondary=primary:Lerp(Color3.new(1,1,1),.34)
	local deep=primary:Lerp(wood,.45)
	local count=gateIndex(crop)
	local model=Instance.new("Model")
	model.Name="ActiveCropGate"
	model:SetAttribute("CropId",crop.Id)
	model:SetAttribute("Stars",tier)
	model:SetAttribute("HeightScale",heightScale)
	model.Parent=farm

	-- Repeating this timber-and-crop silhouette keeps the full opening walkable while
	-- giving every crop its own colour, fruit and crop-family ornament.
	for _,x in {-8.65,8.65} do
		makePart(model,"Gate colour inlay",scaledSize(.3,2.4,.76),scaledFrame(x,3.05,-.39),deep)
		makePart(model,"Gate fruit",scaledSize(.58,.58,.58),scaledFrame(x,4.7,-.5),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
	end
	makePart(model,"Crest rail",scaledSize(11.2,.3,.32),scaledFrame(0,7.15,-.42),deep)
	makePart(model,"Crest gem",scaledSize(.7,.7,.3),scaledFrame(0,7.7,-.44,math.rad(45)),secondary,Enum.Material.SmoothPlastic)

	if crop.Category=="Grains" then
		local stalks=3+count%3
		for index=1,stalks do
			local x=(index-(stalks+1)/2)*1.65
			local height=1.25+(index+count)%3*.2
			makePart(model,"Grain stalk",scaledSize(.13,height,.13),scaledFrame(x,7.65+height/2,-.35,math.rad((index%2==0 and 1 or -1)*8)),leaf,Enum.Material.Wood)
			for _,side in {-1,1} do
				makePart(model,"Grain leaf",scaledSize(.55,.13,.16),scaledFrame(x+side*.24,7.9+height*.34,-.38,math.rad(side*28)),secondary,Enum.Material.Grass)
			end
			makePart(model,"Grain head",scaledSize(.43,.56,.43),scaledFrame(x,7.65+height,-.38),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
		end
	elseif crop.Category=="Bushes" then
		local leaves=5+count%4
		for index=1,leaves do
			local x=(index-(leaves+1)/2)*1.55
			makePart(model,"Vine leaf",scaledSize(.8,.55,.3),scaledFrame(x,7.65+(index%2)*.22,-.4,math.rad((index%2==0 and 1 or -1)*20)),index%2==0 and leaf or secondary,Enum.Material.Grass,Enum.PartType.Ball)
			if index%2==count%2 then
				makePart(model,"Hanging fruit",scaledSize(.38,.42,.38),scaledFrame(x,7.05,-.46),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
			end
		end
	else
		local branches=2+count%3
		for index=1,branches do
			local x=(index-(branches+1)/2)*1.55
			makePart(model,"Branch",scaledSize(.2,1.2,.2),scaledFrame(x,7.7,-.38,math.rad((index%2==0 and 1 or -1)*25)),wood)
			makePart(model,"Tree canopy",scaledSize(1.05,1,.6),scaledFrame(x,8.35,-.42),index%2==0 and leaf or secondary,Enum.Material.Grass,Enum.PartType.Ball)
			makePart(model,"Tree fruit",scaledSize(.36,.36,.36),scaledFrame(x+.22,8.1,-.76),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
		end
	end
end

return Gates
