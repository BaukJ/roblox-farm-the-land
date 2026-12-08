local Grain=require(game.ReplicatedStorage.Mining.GrainModel)
local Field={}

-- The shared heads keep their species silhouettes; Farm uses a denser, taller field layout
-- and its own color palette so neighboring grain tiers stay easy to tell apart.
local profiles={
	Wheat={Stalks=3,Height=1.52,Radius=.68,HeadScale=.68,StemWidth=.07,HeadColor="D9B565",StemColor="77964C"},
	Barley={Stalks=3,Height=1.72,Radius=.7,HeadScale=.7,StemWidth=.065,HeadColor="AEB153",StemColor="879847"},
	Oats={Stalks=4,Height=1.46,Radius=.77,HeadScale=.63,StemWidth=.055,HeadColor="DED0A5",StemColor="77975F"},
	Rye={Stalks=3,Height=1.94,Radius=.66,HeadScale=.67,StemWidth=.07,HeadColor="986C49",StemColor="536F49"},
	Rice={Stalks=4,Height=1.4,Radius=.72,HeadScale=.59,StemWidth=.055,HeadColor="D1DDA8",StemColor="4E9254"},
	Millet={Stalks=4,Height=1.18,Radius=.56,HeadScale=.49,StemWidth=.05,HeadColor="C88749",StemColor="87964D"},
	Corn={Stalks=2,Height=3.1,Radius=.52,HeadScale=.62,StemWidth=.13,HeadColor="FFC82E",StemColor="3E713A",Ears=1,Leaves=2},
	Sorghum={Stalks=3,Height=1.78,Radius=.7,HeadScale=.68,StemWidth=.075,HeadColor="B66552",StemColor="658047"},
	Teff={Stalks=4,Height=1.24,Radius=.74,HeadScale=.5,StemWidth=.048,HeadColor="B9A46B",StemColor="96935D"},
	Quinoa={Stalks=3,Height=1.57,Radius=.7,HeadScale=.68,StemWidth=.06,HeadColor="D1808B",StemColor="6D8D65"},
	Amaranth={Stalks=2,Height=1.88,Radius=.64,HeadScale=.76,StemWidth=.08,HeadColor="A64F72",StemColor="79515A"},
	GoldenCorn={Stalks=2,Height=3.28,Radius=.53,HeadScale=.64,StemWidth=.14,HeadColor="FFD94C",StemColor="7B713E",Ears=2,Leaves=3},
	SunRice={Stalks=4,Height=1.74,Radius=.74,HeadScale=.65,StemWidth=.055,HeadColor="E7BE62",StemColor="A78D3D"},
	MoonMillet={Stalks=3,Height=1.5,Radius=.6,HeadScale=.62,StemWidth=.055,HeadColor="8D9BDB",StemColor="567C7B"},
	CrimsonSpelt={Stalks=3,Height=2.05,Radius=.7,HeadScale=.7,StemWidth=.07,HeadColor="BD5A55",StemColor="6E7E4A"},
	OpalSorghum={Stalks=3,Height=1.86,Radius=.67,HeadScale=.7,StemWidth=.07,HeadColor="9AD6CC",StemColor="5D8985"},
	DragonAmaranth={Stalks=2,Height=2.22,Radius=.64,HeadScale=.78,StemWidth=.085,HeadColor="C15A9A",StemColor="78516A"},
}

local function decorativePart(parent,name,size,frame,color,shape)
	local piece=Instance.new("Part")
	piece.Name=name
	piece.Size=size
	piece.CFrame=frame
	piece.Shape=shape or Enum.PartType.Block
	piece.Color=color
	piece.Material=Enum.Material.SmoothPlastic
	piece.Anchored=true
	piece.CanCollide=false
	piece.CanQuery=false
	piece.CanTouch=false
	piece.CastShadow=false
	piece.Parent=parent
	return piece
end

local function cornDetails(parent,base,angle,height,profile)
	local leafColor=Color3.fromHex(profile.StemColor)
	for leafIndex=1,profile.Leaves do
		local side=leafIndex%2==0 and -1 or 1
		local reach=Vector3.new(math.cos(angle+side*.82),0,math.sin(angle+side*.82))
		local leafLength=1.05+(leafIndex%2)*.18
		local root=base+Vector3.yAxis*(height*(.19+leafIndex*.13))
		local center=root+reach*(leafLength*.36)+Vector3.yAxis*.13
		decorativePart(parent,"Corn leaf",Vector3.new(.11,leafLength,.22),
			CFrame.new(center)*CFrame.Angles(0,angle+side*.82,side*.7),leafColor,Enum.PartType.Wedge)
	end
	for ear=1,profile.Ears do
		local side=ear%2==0 and -1 or 1
		local heightFraction=profile.Ears==1 and .48 or (.36+ear*.2)
		local direction=Vector3.new(math.cos(angle+side*.78),0,math.sin(angle+side*.78))
		local center=base+Vector3.yAxis*(height*heightFraction)+direction*.18
		local frame=CFrame.new(center)*CFrame.Angles(0,angle+side*.78,side*.38)
		decorativePart(parent,"Fruit",Vector3.new(.25,.68,.25),frame,Color3.fromHex(profile.HeadColor),Enum.PartType.Ball)
		for huskSide=-1,1,2 do
			decorativePart(parent,"Corn husk",Vector3.new(.13,.76,.09),
				frame*CFrame.new(huskSide*.08,-.05,0)*CFrame.Angles(0,0,huskSide*-.28),leafColor,Enum.PartType.Wedge)
		end
	end
end

function Field.Plant(parent,crop,position)
	local profile=profiles[crop.Id]
	if not profile then
		Grain.Field(parent,crop,position)
		return
	end
	local fieldCrop=table.clone(crop)
	fieldCrop.Color=profile.HeadColor
	for index=1,profile.Stalks do
		local angle=index*2.4
		local radius=profile.Radius*(.92+(index%2)*.08)
		local base=position+Vector3.new(math.cos(angle)*radius,0,math.sin(angle)*radius)
		local tall=profile.Height*(.94+index*.035)
		decorativePart(parent,"Growth",Vector3.new(profile.StemWidth,tall,profile.StemWidth),
			CFrame.new(base+Vector3.yAxis*(tall/2)),Color3.fromHex(profile.StemColor))
		Grain.Add(parent,fieldCrop,CFrame.new(base+Vector3.yAxis*tall)*CFrame.Angles(0,angle,0),profile.HeadScale)
		if profile.Ears then cornDetails(parent,base,angle,tall,profile) end
	end
end

return Field
