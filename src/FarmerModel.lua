local Farmers={Tag="FarmWorker"}
local outfits={
	Hand={Skin="B98158",Pants="594D39",Hat="DBC17D",Style="Straw",Trim="EEE0A3"},
	Grower={Skin="865532",Pants="495838",Hat="668250",Style="Hood",Trim="C5C66C"},
	Harvester={Skin="E2A97F",Pants="334A68",Hat="375979",Style="Cap",Trim="E4B669"},
	Foreman={Skin="AE754E",Pants="513F3B",Hat="653E30",Style="Wide",Trim="E79B72"},
	Steward={Skin="784B39",Pants="3D304E",Hat="5A4074",Style="Beret",Trim="D2AFE7"},
	Master={Skin="D2976D",Pants="3C3930",Hat="35362D",Style="Tall",Trim="F2CF73"},
}

function Farmers.Create(offer)
	local outfit=outfits[offer.Id]
	local model=Instance.new("Model")
	model.Name=offer.Name
	local rig={Model=model,Limbs={},PartCount=0}
	local function part(name,size,x,y,z,color)
		local p=Instance.new("Part")
		p.Name=name
		p.Size=Vector3.new(table.unpack(size))
		p.CFrame=CFrame.new(x,y,z)
		p.Color=Color3.fromHex(color)
		p.Anchored=true
		p.CanCollide=false
		p.CanQuery=false
		p.CanTouch=false
		p.Parent=model
		rig.PartCount+=1
		return p
	end
	local root=part("Root",{.2,.2,.2},0,0,0,"FFFFFF")
	root.Transparency=1
	model.PrimaryPart=root
	part("Coat",{1.12,.94,.65},0,1.49,0,offer.Color)
	part("Belt",{1.14,.16,.67},0,1.09,0,outfit.Pants)
	part("Buckle",{.24,.15,.06},0,1.09,-.35,outfit.Trim)
	part("Head",{.69,.65,.63},0,2.27,0,outfit.Skin)
	part("Hair",{.71,.42,.17},0,2.33,.25,outfit.Pants)
	for _,x in {-.15,.15} do
		part("Eye",{.065,.077,.025},x,2.31,-.32,"302820")
	end
	part("Smile",{.13,.026,.022},0,2.16,-.32,"633C2B")
	if outfit.Style=="Straw" or outfit.Style=="Wide" or outfit.Style=="Tall" then
		local width=outfit.Style=="Wide" and 1.39 or 1.12
		local height=outfit.Style=="Tall" and .5 or .26
		part("Brim",{width,.1,.92},0,2.61,0,outfit.Hat)
		part("Crown",{.72,height,.64},0,2.66+height/2,0,outfit.Hat)
		part("Hat band",{.74,.09,.66},0,2.71,0,outfit.Trim)
	elseif outfit.Style=="Cap" then
		part("Cap",{.78,.24,.71},0,2.67,0,outfit.Hat)
		part("Visor",{.73,.085,.39},0,2.58,-.4,outfit.Trim)
	elseif outfit.Style=="Hood" then
		part("Hood",{.8,.23,.73},0,2.66,0,outfit.Hat)
		for _,x in {-.36,.36} do part("Hood side",{.13,.42,.65},x,2.42,.04,outfit.Hat) end
	else
		part("Beret",{.9,.19,.74},.09,2.65,.01,outfit.Hat).CFrame*=CFrame.Angles(0,0,-.16)
		part("Beret pin",{.12,.1,.06},.22,2.65,-.36,outfit.Trim)
	end
	if outfit.Style=="Straw" or outfit.Style=="Cap" then
		for _,x in {-.31,.31} do part("Overall strap",{.13,.82,.07},x,1.57,-.34,outfit.Trim) end
		part("Bib",{.58,.38,.08},0,1.43,-.35,outfit.Pants)
	else
		part("Neckerchief",{.75,.15,.68},0,1.94,0,outfit.Trim)
		part("Scarf knot",{.18,.25,.075},.16,1.82,-.36,outfit.Trim).CFrame*=CFrame.Angles(0,0,-.2)
	end
	local function limb(name,x,y,first,second)
		local joint=CFrame.new(x,y,0)
		table.insert(rig.Limbs,{
			Joint=joint,
			Parts={{Part=first,Offset=joint:ToObjectSpace(first.CFrame)},
				{Part=second,Offset=joint:ToObjectSpace(second.CFrame)}},
			Side=math.sign(x),
			Arm=name=="Arm",
		})
	end
	for _,side in {-1,1} do
		local x=side*.29
		limb("Leg",x,1.02,
			part("Trouser",{.43,.74,.44},x,.64,0,outfit.Pants),
			part("Boot",{.47,.27,.64},x,.14,-.08,"45382C"))
		x=side*.69
		limb("Arm",x,1.87,
			part("Sleeve",{.28,.53,.41},x,1.6,0,offer.Color),
			part("Hand",{.24,.35,.32},x,1.19,0,outfit.Skin))
	end
	rig.Sack=part("Produce sack",{.76,.82,.59},0,1.49,.49,"B99860")
	rig.Tie=part("Sack tie",{.32,.14,.32},0,1.95,.5,"DDC78D")
	rig.SackFrame=rig.Sack.CFrame
	rig.TieFrame=rig.Tie.CFrame
	rig.SackSize=rig.Sack.Size
	Farmers.Carry(rig,false)
	return rig
end

function Farmers.Carry(rig,carrying,count)
	count=carrying and math.clamp(count or 1,1,5) or 1
	if rig.Carrying==carrying and rig.BagCount==count then return false end
	local root=rig.Model:GetPivot()
	-- The sack grows out from the farmer's back as it fills.
	local depth=rig.SackSize.Z*count
	local shift=(depth-rig.SackSize.Z)/2
	rig.Sack.Size=Vector3.new(rig.SackSize.X,rig.SackSize.Y,depth)
	rig.Sack.CFrame=root*rig.SackFrame*CFrame.new(0,0,shift)
	rig.Tie.CFrame=root*rig.TieFrame*CFrame.new(0,0,shift)
	rig.Sack.Transparency=carrying and 0 or 1
	rig.Tie.Transparency=rig.Sack.Transparency
	rig.Carrying=carrying
	rig.BagCount=count
	return true
end

-- A small tied harvest sack for the Rebirth Shop.
function Farmers.BagPreview(parent)
	local view=Instance.new("ViewportFrame")
	view.Name="HarvestBagIcon"
	view.BackgroundTransparency=1
	view.Ambient=Color3.fromHex("E9DDC8")
	view.LightColor=Color3.fromHex("FFF8E8")
	view.LightDirection=Vector3.new(-1,-1,2)
	local model=Instance.new("Model",view)
	local function piece(size,frame,color,shape)
		local p=Instance.new("Part")
		p.Size=size;p.CFrame=frame;p.Color=Color3.fromHex(color)
		p.Shape=shape or Enum.PartType.Ball
		p.Material=Enum.Material.SmoothPlastic
		p.Anchored=true;p.Parent=model
		return p
	end
	local function link(a,b,width,color)
		return piece(Vector3.new(width,width,(b-a).Magnitude),
			CFrame.lookAt((a+b)/2,b),color,Enum.PartType.Block)
	end
	piece(Vector3.new(1.42,1.38,1.08),CFrame.new(0,.76,0),"B98A48")
	piece(Vector3.new(1.25,.72,.97),CFrame.new(0,1.24,0),"C69A55")
	piece(Vector3.new(.68,.56,.62),CFrame.new(0,1.56,0),"A7783D")
	piece(Vector3.new(.8,.34,.66),CFrame.new(0,1.8,0),"D2A962")
	-- Twine around the neck and two loose ends.
	for i=0,15 do
		local a=i*math.pi/8
		local b=(i+1)*math.pi/8
		link(Vector3.new(.33*math.cos(a),1.58,.3*math.sin(a)),
			Vector3.new(.33*math.cos(b),1.58,.3*math.sin(b)),.09,"704B27")
	end
	link(Vector3.new(0,1.58,-.3),Vector3.new(-.23,1.3,-.48),.075,"704B27")
	link(Vector3.new(0,1.58,-.3),Vector3.new(.22,1.37,-.47),.075,"704B27")
	-- A wheat sprig stitched onto the front.
	link(Vector3.new(-.12,.39,-.51),Vector3.new(.08,1.14,-.51),.045,"76512A")
	for i=0,2 do
		for _,side in {-1,1} do
			local frame=CFrame.new(side*.13,.67+i*.17,-.53)*CFrame.Angles(0,0,side*-.65)
			piece(Vector3.new(.12,.25,.08),frame,"F0CE79")
		end
	end
	local camera=Instance.new("Camera",view)
	camera.CFrame=CFrame.lookAt(Vector3.new(2.1,1.85,-4.5),Vector3.new(0,.98,0))
	camera.FieldOfView=26
	view.CurrentCamera=camera
	view.Parent=parent
	return view
end

function Farmers.Pose(rig,frame,phase,gait,carrying)
	local previous=rig.LastPose
	if previous and previous.Frame==frame and previous.Phase==phase and previous.Gait==gait and previous.Carrying==carrying then return false end
	rig.LastPose={Frame=frame,Phase=phase,Gait=gait,Carrying=carrying}
	rig.Model:PivotTo(frame*CFrame.new(0,(1-math.cos(2*phase))*.035*gait,0))
	local root=rig.Model:GetPivot()
	for _,limb in rig.Limbs do
		local swing=math.sin(phase)*gait*limb.Side
		local angle=limb.Arm and -swing*(carrying and .18 or .48) or swing*.62
		local joint=root*limb.Joint*CFrame.Angles(angle,0,0)
		for _,piece in limb.Parts do piece.Part.CFrame=joint*piece.Offset end
	end
	return true
end

function Farmers.Reset(rig,frame)
	rig.Carrying=nil
	rig.LastPose=nil
	Farmers.Carry(rig,false)
	Farmers.Pose(rig,frame,0,0,false)
end

function Farmers.Portrait(parent,offer)
	local view=Instance.new("ViewportFrame")
	view.Name="Portrait_"..offer.Id
	view.BackgroundColor3=Color3.fromHex(offer.Color):Lerp(Color3.fromHex("1D2524"),.68)
	view.Ambient=Color3.fromHex("D8D8D0")
	view.LightColor=Color3.fromHex("FFF0D5")
	view.LightDirection=Vector3.new(-1,-2,3)
	Instance.new("UICorner",view).CornerRadius=UDim.new(0,7)
	local rig=Farmers.Create(offer)
	rig.Model.Parent=view
	local camera=Instance.new("Camera")
	camera.FieldOfView=33
	camera.CFrame=CFrame.lookAt(Vector3.new(1.35,2.55,-3.45),Vector3.new(0,2.15,0))
	camera.Parent=view
	view.CurrentCamera=camera
	view.Parent=parent
	return view
end

return Farmers
