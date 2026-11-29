local Model={}
local shapes={
 Classic={.98,1,3}, Reservoir={1.16,1.08,5}, Bloom={1.1,.95,6}, Crystal={.95,1.14,4},
 Lotus={1.12,.91,7}, Forge={1.05,1.08,6}, Mist={.98,1.16,4},
 Sun={1,1.14,8}, Coil={1.08,1.03,5}, Aurora={1.13,1.08,6},
}
-- The middle of the carrying handle, in the can's own upright frame (spout towards +X).
local gripPoint=Vector3.new(-.96,.04,0)

-- The Handle part is the body cylinder turned a quarter turn about Z, so a grip point
-- given in can space has to be moved into Handle space before it is used.
local handleTurn=CFrame.Angles(0,0,math.pi/2)

-- Grip that puts the handle bar in the hand with the spout pointing forward.
-- tilt (radians) dips the spout, turning the can about the hand to pour.
function Model.Grip(scale,tilt)
	local carry=CFrame.Angles(0,math.pi/2,0)*CFrame.Angles(0,0,-(tilt or 0))
	return handleTurn:Inverse()*CFrame.new(gripPoint*scale)*carry:Inverse()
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
	local shape=shapes[can.Form]
	local width,height=shape and shape[1] or 1,shape and shape[2] or 1
	local handle=piece("Handle",Vector3.new(.84*height,1.15*width,1.05*width),Vector3.zero,teal,cylinder,math.pi/2)
	piece("Base rim",Vector3.new(.12,1.23*width,1.12*width),Vector3.new(0,-.40*height,0),enamel,cylinder,math.pi/2)
	piece("Top rim",Vector3.new(.10,1.14*width,1.03*width),Vector3.new(0,.40*height,0),enamel,cylinder,math.pi/2)
	piece("Fill opening",Vector3.new(.09,.44,.44),Vector3.new(-.08,.46*height,0),Color3.fromHex("214846"),cylinder,math.pi/2)
	if shape then
		local aura=Color3.fromHex(can.Aura)
		local band=can.Form=="Crystal" or can.Form=="Mist" or can.Form=="Aurora"
		for i=1,shape[3] do
			local angle=i*2*math.pi/shape[3]
			local x,z=math.cos(angle)*.56*width,math.sin(angle)*.52*width
			local y=(can.Form=="Coil" and (i/shape[3]-.5)*.58 or can.Form=="Lotus" and -.22 or 0)
			local trim=piece("Body ornament",band and Vector3.new(.105,.55,.09) or Vector3.new(.12,.25,.13),
				Vector3.new(x,y,z),i%2==0 and enamel or aura,band and Enum.PartType.Block or Enum.PartType.Ball)
			trim.CFrame*=CFrame.Angles(0,-angle,band and .22 or 0)
			if band then trim.Material=Enum.Material.Glass end
			if can.Form=="Aurora" then trim.Color=Color3.fromHSV((i-1)/shape[3],.6,1) end
		end
		if can.Form=="Reservoir" or can.Form=="Forge" or can.Form=="Coil" then
			for _,y in {-.23,.23} do
				piece("Reinforcing band",Vector3.new(.055,1.18*width,1.08*width),Vector3.new(0,y,0),enamel,cylinder,math.pi/2)
			end
		end
		local seal=piece("Enamel seal",Vector3.new(.08,.27,.27),Vector3.new(0,.04,.56*width),aura,cylinder)
		seal.CFrame*=CFrame.Angles(0,math.pi/2,0)
		if can.Form=="Sun" or can.Form=="Aurora" then seal.Material=Enum.Material.Neon end
	end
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
