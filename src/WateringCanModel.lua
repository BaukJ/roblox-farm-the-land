local Model={}
local gripCenter=Vector3.new(-.96,.04,0)

function Model.Grip(scale,pouring)
	return CFrame.new(gripCenter*scale)
		*CFrame.Angles(0,0,pouring and .65 or -math.pi/2)
		*CFrame.Angles(0,-math.pi/2,0)
end

function Model.Build(parent,scale,anchored,can)
	local teal=Color3.fromHex(can.Body)
	local enamel=Color3.fromHex(can.Trim)
	local brass=Color3.fromHex("CFAB61")
	local function piece(name,size,position,color,shape,angle)
		local part=Instance.new("Part")
		part.Name=name
		part.Shape=shape or Enum.PartType.Block
		part.Size=size*scale
		part.CFrame=CFrame.new(position*scale)*CFrame.Angles(0,0,angle or 0)
		part.Color=color
		part.Material=Enum.Material.Metal
		part.Anchored=anchored
		part.Massless=true
		part.CanCollide=false
		part.CanTouch=false
		part.CanQuery=false
		part.Parent=parent
		return part
	end
	local cylinder=Enum.PartType.Cylinder
	local handle=piece("Handle",Vector3.new(.84,1.15,1.05),Vector3.zero,teal,cylinder,math.pi/2)
	piece("Base rim",Vector3.new(.12,1.23,1.12),Vector3.new(0,-.40,0),enamel,cylinder,math.pi/2)
	piece("Top rim",Vector3.new(.10,1.14,1.03),Vector3.new(0,.40,0),enamel,cylinder,math.pi/2)
	piece("Fill opening",Vector3.new(.09,.44,.44),Vector3.new(-.08,.46,0),Color3.fromHex("214846"),cylinder,math.pi/2)
	piece("Spout",Vector3.new(.96,.15,.15),Vector3.new(.77,.08,0),enamel,cylinder,.48)
	local rose=piece("Rose",Vector3.new(.13,.4,.4),Vector3.new(1.21,.32,0),brass,cylinder,.48)
	local nozzle=Instance.new("Attachment")
	nozzle.Name="Nozzle"
	nozzle.Position=Vector3.new(rose.Size.X/2,0,0)
	nozzle.Parent=rose
	for i=0,6 do
		local angle=-math.pi/2+i*math.pi/6
		local x=-.48-.48*math.cos(angle)
		local y=.04+.44*math.sin(angle)
		piece("Grip",Vector3.one*.19,Vector3.new(x,y,0),teal,Enum.PartType.Ball)
	end
	if not anchored then
		for _,part in parent:GetChildren() do
			if part==handle then continue end
			local weld=Instance.new("WeldConstraint",part)
			weld.Part0=handle
			weld.Part1=part
		end
	end
	return nozzle
end
return Model
