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

function Gates.Apply(farm,cropId,tier,slot,secondUnlocked)
	if not farm then return end
	slot=slot=="Second" and "Second" or "First"
	local second=slot=="Second"
	local old=farm:FindFirstChild(second and "ActiveSecondCropGate" or "ActiveCropGate")
	if old then old:Destroy() end
	local snow=cropId=="SnowGate"
	local crop=Catalog.Crops[cropId]
	if not eligible(crop) then crop=nil end
	tier=(crop or snow) and math.clamp(math.floor(tonumber(tier) or 0),1,5) or 0
	local farmFrame=farm:GetAttribute("FarmFrame")
	if typeof(farmFrame)~="CFrame" then return end
	if second and not secondUnlocked then return end
	local groundY=Plots.GroundY
	local heightScale=Config.FarmEntranceGate.HeightScaleFor(tier)
	local detailScale=tier==0 and .8 or 1+.15*(tier-1)
	local legScale=Config.FarmEntranceGate.LegScaleFor(tier)
	local entranceZ=second and (Plots.EntryZ-Plots.Size/2) or Plots.PathStartZ
	local name="Farm"
	local entranceSign=farm:FindFirstChild("Entrance sign")
	if entranceSign then
		for _,descendant in entranceSign:GetDescendants() do
			if descendant.Name=="Caption" and descendant:IsA("TextLabel") and descendant.Text~="" then name=descendant.Text;break end
		end
	end
	if not second then
		-- The baked first gate remains a name source for older maps. Hide its static
		-- parts and build both entrances from the same replaceable gate model below.
		for _,item in farm:GetChildren() do
			if (item.Name=="Entrance sign" or item.Name=="Entrance post") and item:IsA("BasePart") then
				item.Transparency=1
				item.CanCollide=false
				item.CanTouch=false
				item.CanQuery=false
				item.CastShadow=false
				for _,descendant in item:GetDescendants() do
					if descendant:IsA("SurfaceGui") then descendant.Enabled=false end
					if descendant:IsA("ProximityPrompt") then descendant.Enabled=false end
				end
			end
		end
	end
	local frame=farmFrame*CFrame.new(0,groundY,entranceZ)
	local function scaledSize(x,y,z)
		return Vector3.new(x*detailScale,y*heightScale,z*detailScale)
	end
	local function scaledFrame(x,y,z,angle)
		return frame*CFrame.new(x*detailScale,y*heightScale,z*detailScale)*CFrame.Angles(0,0,angle or 0)
	end
	local primary=snow and Color3.fromHex("DDF4FF") or (crop and Color3.fromHex(crop.Color)) or wood
	local secondary=primary:Lerp(Color3.new(1,1,1),.34)
	local deep=snow and Color3.fromHex("6EABC5") or primary:Lerp(wood,.45)
	local count=crop and gateIndex(crop) or 0
	local model=Instance.new("Model")
	model.Name=second and "ActiveSecondCropGate" or "ActiveCropGate"
	model:SetAttribute("CropId",crop and crop.Id or (snow and "SnowGate" or ""))
	model:SetAttribute("GateSlot",slot)
	model:SetAttribute("Stars",tier)
	model:SetAttribute("HeightScale",heightScale)
	model.Parent=farm
	if second then
		for _,spot in farm:GetChildren() do
			if spot.Name:match("^Second gate spot ") then
				local prompt=spot:FindFirstChild("ConfigureSecondFarmGate",true)
				if prompt then prompt.Enabled=false end
			end
		end
	end
	for _,side in {-1,1} do
		local post=makePart(model,"Gate post",Vector3.new(1.05*legScale,10.5*heightScale,1.05*legScale),
			farmFrame*CFrame.new(side*9.075,groundY+5.25*heightScale,entranceZ),
			snow and Color3.fromHex("A9DDF1") or wood,snow and Enum.Material.Ice or Enum.Material.Wood)
		makePart(model,"Gate footing",Vector3.new(1.55*legScale,.7,1.55*legScale),
			farmFrame*CFrame.new(side*9.075,groundY+.35,entranceZ),snow and Color3.fromHex("A9DDF1") or deep,
			snow and Enum.Material.Ice or Enum.Material.WoodPlanks)
		makePart(model,"Gate post cap",Vector3.new(1.48*legScale,.62,1.48*legScale),
			farmFrame*CFrame.new(side*9.075,groundY+10.35*heightScale,entranceZ),snow and Color3.fromHex("A9DDF1") or deep,
			snow and Enum.Material.Ice or Enum.Material.WoodPlanks)
		makePart(model,"Gate brace",Vector3.new(.48*legScale,3.25*heightScale,.46),
			farmFrame*CFrame.new(side*7.55,groundY+8.55*heightScale,entranceZ-.05)*CFrame.Angles(0,0,math.rad(side*34)),
			snow and Color3.fromHex("A9DDF1") or deep,snow and Enum.Material.Ice or Enum.Material.WoodPlanks)
		local anchor=Instance.new("Attachment")
		anchor.Name="EntrancePromptPoint"
		anchor.Position=Vector3.new(0,-post.Size.Y/2+2.5,0)
		anchor.Parent=post
		local prompt=Instance.new("ProximityPrompt")
		prompt.Name=second and "ConfigureSecondFarmGate" or "ConfigureFarmEntrance"
		prompt.ActionText=second and "Second gate" or "Configure Entrance"
		prompt.ObjectText=second and "Second gate" or "Farm Gate"
		prompt.KeyboardKeyCode=Enum.KeyCode.E
		prompt.MaxActivationDistance=8
		prompt.RequiresLineOfSight=false
		prompt.Parent=anchor
	end
	makePart(model,"Gate lintel",Vector3.new(19.3+legScale,1.05*heightScale,.72),
		farmFrame*CFrame.new(0,groundY+9.42*heightScale,entranceZ),snow and Color3.fromHex("A9DDF1") or deep,
		snow and Enum.Material.Ice or Enum.Material.WoodPlanks)
	local board=makePart(model,"Gate name sign",Vector3.new(20.1,3.125*heightScale,.99),
		farmFrame*CFrame.new(0,groundY+11.5*heightScale,entranceZ),
		snow and Color3.fromHex("A9DDF1") or wood,snow and Enum.Material.Ice or Enum.Material.WoodPlanks)
	for _,face in {Enum.NormalId.Front,Enum.NormalId.Back} do
		local gui=Instance.new("SurfaceGui")
		gui.Name="Gate name"
		gui.Face=face
		gui.CanvasSize=Vector2.new(840,130)
		gui.Parent=board
		local caption=Instance.new("TextLabel")
		caption.Name="Caption"
		caption.Size=UDim2.fromScale(.94,.88)
		caption.Position=UDim2.fromScale(.03,.06)
		caption.BackgroundTransparency=1
		caption.Text=name
		caption.Font=Enum.Font.GothamBold
		caption.TextColor3=snow and Color3.fromHex("264452") or Color3.fromHex("FFF0CF")
		caption.TextScaled=true
		caption.Parent=gui
	end
	if not crop and not snow then
		return
	end

	-- Crop crests use distinct silhouettes: upright heads, a low fruiting bush, or orchard trees.
	for _,x in {-8.65,8.65} do
		makePart(model,"Gate colour inlay",scaledSize(.3,2.4,.76),scaledFrame(x,3.05,-.39),deep)
		makePart(model,"Gate fruit",scaledSize(.58,.58,.58),scaledFrame(x,4.7,-.5),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
	end
	makePart(model,"Crest rail",scaledSize(11.2,.3,.32),scaledFrame(0,7.15,-.42),deep)

	if snow then
		makePart(model,"Snowflake upright",scaledSize(.34,2.7,.28),scaledFrame(0,8.25,-1.25),secondary,Enum.Material.Ice)
		makePart(model,"Snowflake crossbar",scaledSize(2.5,.34,.28),scaledFrame(0,8.25,-1.25),secondary,Enum.Material.Ice)
		for _,side in {-1,1} do
			makePart(model,"Snowflake branch",scaledSize(1.3,.27,.28),scaledFrame(side*.58,8.62,-1.25,math.rad(side*38)),secondary,Enum.Material.Ice)
			makePart(model,"Snowflake branch",scaledSize(1.3,.27,.28),scaledFrame(side*.58,7.88,-1.25,math.rad(-side*38)),secondary,Enum.Material.Ice)
		end
		for _,x in {-5.2,5.2} do
			makePart(model,"Snow gate crystal",scaledSize(.95,1.22,.8),scaledFrame(x,7.8,-1.25),primary,Enum.Material.Ice,Enum.PartType.Ball)
		end
	elseif crop.Category=="Grains" then
		local grainId=string.lower(crop.Id)
		local isCorn=grainId:find("corn",1,true)~=nil
		local isOat=grainId:find("oat",1,true)~=nil
		local isRice=grainId:find("rice",1,true)~=nil
		local isMillet=grainId:find("millet",1,true)~=nil or grainId:find("teff",1,true)~=nil
		local isSorghum=grainId:find("sorghum",1,true)~=nil
		local isQuinoa=grainId:find("quinoa",1,true)~=nil or grainId:find("amaranth",1,true)~=nil
		local stalks=isCorn and 3 or 3+count%3
		for index=1,stalks do
			local x=(index-(stalks+1)/2)*(isCorn and 2.55 or 2.05)
			local height=isCorn and (2.65+(index%2)*.35) or isRice and 1.65 or 1.45+(index+count)%3*.22
			makePart(model,isCorn and "Corn stalk" or "Grain stalk",scaledSize(isCorn and .24 or .16,height,.16),scaledFrame(x,7.35+height/2,-1.15,math.rad((index%2==0 and 1 or -1)*7)),leaf,Enum.Material.Wood)
			local leafHeight=isCorn and .48 or .32
			for _,side in {-1,1} do
				local leafWidth=isCorn and 1.45 or .78
				makePart(model,isCorn and "Corn leaf" or "Grain leaf",scaledSize(leafWidth,.16,.18),scaledFrame(x+side*(isCorn and .46 or .29),7.72+height*leafHeight,-1.27,math.rad(side*(isCorn and 34 or 27))),secondary,Enum.Material.Grass)
			end
			local headY=7.35+height
			if isCorn then
				for _,side in {-1,1} do
					local cob=scaledFrame(x+side*.3,8.22+(index%2)*.28,-.88,math.rad(90))
					makePart(model,"Corn cob",scaledSize(.48,.3,.34),cob,primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
					makePart(model,"Corn husk",scaledSize(.2,.82,.18),scaledFrame(x+side*.3,8.22+(index%2)*.28,-.7,math.rad(side*24)),leaf,Enum.Material.Grass)
				end
			elseif isOat or isRice then
				local droop=isRice and .48 or .28
				for branch=1,3 do
					local side=branch-2
					local branchX=x+side*.42
					local branchY=headY-.2-math.abs(side)*droop
					makePart(model,isRice and "Rice panicle" or "Oat panicle",scaledSize(.12,.8,.12),scaledFrame((x+branchX)/2,headY-.08,-1.35,math.rad(side*22)),secondary,Enum.Material.Grass)
					for grain=1,3 do
						local gy=branchY-(grain-1)*.14
						makePart(model,isRice and "Rice grain" or "Oat seed",scaledSize(.22,.29,.22),scaledFrame(branchX+side*.1,gy,-1.48),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
					end
				end
			elseif isMillet or isSorghum or isQuinoa then
				local clusterCount=isMillet and 9 or isSorghum and 7 or 6
				for seed=1,clusterCount do
					local angle=(seed/clusterCount)*math.pi*2
					local radius=isQuinoa and .42 or .34
					local y=headY-.15-math.abs(math.sin(angle))*.45
					local seedColor=isQuinoa and primary:Lerp(Color3.new(1,1,1),.22) or primary
					makePart(model,isMillet and "Millet seed" or isSorghum and "Sorghum seed" or "Quinoa seed",scaledSize(isMillet and .22 or .28,isMillet and .24 or .3,.24),scaledFrame(x+math.cos(angle)*radius,y,-1.48),seedColor,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
				end
			else
				local headSize=grainId:find("barley",1,true) and Vector3.new(.45,1.05,.42) or Vector3.new(.48,.72,.46)
				makePart(model,"Grain head",scaledSize(headSize.X,headSize.Y,headSize.Z),scaledFrame(x,headY,-1.4),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
				if grainId:find("barley",1,true) then
					for side=-1,1,2 do
						makePart(model,"Barley awn",scaledSize(.12,.9,.12),scaledFrame(x+side*.18,headY+.42,-1.4,math.rad(side*9)),secondary,Enum.Material.Grass)
					end
				end
			end
		end
	elseif crop.Category=="Bushes" then
		local clusters=5+count%3
		for index=1,clusters do
			local x=(index-(clusters+1)/2)*1.45
			local y=7.95+(index%2)*.36+(index==math.ceil(clusters/2) and .16 or 0)
			local foliage=index%2==0 and leaf or leaf:Lerp(Color3.fromHex("B3CB72"),.24)
			makePart(model,"Bush canopy",scaledSize(1.65,1.12,1.02),scaledFrame(x,y,-1.25),foliage,Enum.Material.Grass,Enum.PartType.Ball)
			if index%2==count%2 or index==1 or index==clusters then
				local fruitAt=scaledFrame(x,y-.2,-1.02)
				makePart(model,"Berry cluster stem",scaledSize(.11,.56,.1),fruitAt*CFrame.new(0,.16,0),deep,Enum.Material.Wood)
				for _,offset in {Vector3.new(-.19,-.07,0),Vector3.new(.19,-.07,0),Vector3.new(0,-.28,0)} do
					makePart(model,"Attached berry",scaledSize(.34,.36,.34),fruitAt*CFrame.new(offset),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
				end
			end
		end
	else
		local trees=3
		for index=1,trees do
			local x=(index-(trees+1)/2)*2.85
			local shape=count%3
			local isPear=string.lower(crop.Id):find("pear",1,true)~=nil
			local top=8.82+(index==2 and .16 or 0)
			makePart(model,"Orchard trunk",scaledSize(.42,2.05,.38),scaledFrame(x,8.1,-1.05,math.rad((index%2==0 and 1 or -1)*4)),wood,Enum.Material.Wood)
			for _,side in {-1,1} do
				makePart(model,"Orchard branch",scaledSize(.24,1.1,.24),scaledFrame(x+side*.48,8.5,-1.25,math.rad(side*30)),deep,Enum.Material.Wood)
			end
			local canopySize=isPear and Vector3.new(1.72,1.95,1.12)
				or shape==0 and Vector3.new(2.25,1.55,1.2)
				or shape==1 and Vector3.new(1.75,1.88,1.16)
				or Vector3.new(2.55,1.32,1.08)
			local foliage=index%2==0 and leaf or leaf:Lerp(secondary,.22)
			makePart(model,"Tree crown",scaledSize(canopySize.X,canopySize.Y,canopySize.Z),scaledFrame(x,top,-1.3),foliage,Enum.Material.Grass,Enum.PartType.Ball)
			for _,side in {-1,1} do
				makePart(model,"Tree crown cluster",scaledSize(.95,1.02,.9),scaledFrame(x+side*.63,top-.22,-1.5),foliage,Enum.Material.Grass,Enum.PartType.Ball)
			end
			for fruitIndex=1,3 do
				local side=fruitIndex-2
				local fruitX=x+side*.48
				local fruitY=top-.2-math.abs(side)*.1
				makePart(model,"Tree fruit stem",scaledSize(.08,.2,.08),scaledFrame(fruitX,fruitY+.12,-1.6),deep,Enum.Material.Wood)
				makePart(model,"Attached tree fruit",scaledSize(.4,.44,.38),scaledFrame(fruitX,fruitY,-1.65),primary,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
			end
		end
	end
end

function Gates.Preview(cropId,tier)
	local carrier=Instance.new("Folder")
	carrier:SetAttribute("FarmFrame",CFrame.new())
	Gates.Apply(carrier,cropId,math.max(1,math.floor(tonumber(tier) or 1)),"First",true)
	local preview=carrier:FindFirstChild("ActiveCropGate")
	if preview then
		for _,item in preview:GetDescendants() do
			if item:IsA("ProximityPrompt") or item:IsA("SurfaceGui") then item:Destroy() end
		end
		preview.Parent=nil
	end
	carrier:Destroy()
	return preview
end

return Gates
