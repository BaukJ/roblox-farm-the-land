-- Solid candy-cane posts and warm, coloured bulbs along the farm entrance.
local Plots=require(game.ReplicatedStorage.Mining.FarmPlots)
local Lights={}
local colors={"FF5259","FFD467","61DBA3","6CB9FF","F88BCB"}
local white=Color3.fromHex("FFF1D9")
local red=Color3.fromHex("C92E40")
local cable=Color3.fromHex("25553C")

function Lights.Build(folder,variant)
	local frame=folder:GetAttribute("FarmFrame")
	if typeof(frame)~="CFrame" then return end
	local model=Instance.new("Model")
	model.Name="Christmas lights"
	local large=variant=="LargeChristmasLights"
	local function part(name,size,cf,color,shape,material,solid)
		local p=Instance.new("Part")
		p.Name=name;p.Size=size;p.CFrame=frame*cf;p.Color=color
		p.Shape=shape or Enum.PartType.Block
		p.Material=material or Enum.Material.SmoothPlastic
		p.Anchored=true;p.CanCollide=solid==true;p.CanTouch=false
		p.Parent=model
		return p
	end
	local function rod(name,a,b,diameter,color,solid)
		local delta=b-a
		return part(name,Vector3.new(delta.Magnitude+.025,diameter,diameter),
			CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.pi/2,0),color,Enum.PartType.Cylinder,nil,solid)
	end
	local function post(x,z,side)
		local y=Plots.GroundY
		local base=Vector3.new(x,y,z)
		part("Foot",Vector3.new(.22,.65,.65),CFrame.new(base+Vector3.yAxis*.11)*CFrame.Angles(0,0,math.pi/2),
			Color3.fromHex("BDA56E"),Enum.PartType.Cylinder,Enum.Material.Metal,true)
		rod("Candy cane",base+Vector3.yAxis*.18,base+Vector3.yAxis*3.1,.25,white,true)
		for i=1,7 do
			local centre=base+Vector3.yAxis*(.25+i*.37)
			part("Red stripe",Vector3.new(.115,.263,.263),
				CFrame.new(centre)*CFrame.Angles(0,0,math.pi/2+.19),red,Enum.PartType.Cylinder,nil,false)
		end
		local prev=base+Vector3.yAxis*3.1
		for i=1,12 do
			local angle=math.pi*i/12
			local nextPoint=base+Vector3.new(side*.48*(1-math.cos(angle)),3.1+.48*math.sin(angle),0)
			rod("Hook",prev,nextPoint,.25,i%4==0 and red or white,true)
			prev=nextPoint
		end
		part("Tip",Vector3.one*.25,CFrame.new(prev),white,Enum.PartType.Ball,nil,true)
	end
	local start=Plots.PathStartZ+2
	local finish=Plots.SecondGateZ-2
	local spans=6
	for _,side in {-1,1} do
		local x=side*7.5
		for i=0,spans do post(x,start+(finish-start)*i/spans,side) end
		for i=0,spans-1 do
			local z0=start+(finish-start)*i/spans
			local z1=start+(finish-start)*(i+1)/spans
			local function point(t)
				return Vector3.new(x,Plots.GroundY+3.13-.65*4*t*(1-t),z0+(z1-z0)*t)
			end
			for j=1,8 do rod("Green cord",point((j-1)/8),point(j/8),.065,cable,true) end
			for j=1,3 do
				local p=point(j/4)
				local color=Color3.fromHex(colors[(i*3+j-1)%#colors+1])
				local scale=large and 1.6 or 1
				rod("Socket",p,p-Vector3.yAxis*.19,.14*scale,cable,false)
				rod("Brass rim",p-Vector3.yAxis*.16,p-Vector3.yAxis*.21,.17*scale,Color3.fromHex("C3A45D"),false)
				local centre=p-Vector3.yAxis*(.19+.18*scale)
				local bulb=part("Light core",Vector3.new(.19,.34,.19)*scale,
					CFrame.new(centre),color,Enum.PartType.Ball,Enum.Material.Neon,false)
				local glass=part("Glass bulb",Vector3.new(.27,.43,.27)*scale,
					CFrame.new(centre),color,Enum.PartType.Ball,Enum.Material.Glass,true)
				glass.Transparency=.38
				local glint=part("Glass glint",Vector3.new(.045,.13,.045)*scale,
					CFrame.new(centre+Vector3.new(-.08,.07,-.09)*scale),white,Enum.PartType.Ball,Enum.Material.Neon,false)
				if j==2 then
					local light=Instance.new("PointLight")
					light.Color=color;light.Brightness=large and 2 or 1.2
					light.Range=large and 15 or 11;light.Shadows=false;light.Parent=bulb
				end
			end
		end
	end
	model.Parent=folder
	return model
end

return Lights
