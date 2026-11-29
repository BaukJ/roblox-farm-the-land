local shared=game.ReplicatedStorage:WaitForChild("Mining")
local Audio=require(shared.Audio)
local cans=require(shared.Config).FarmWateringCans
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local TweenService=game:GetService("TweenService")
local world=workspace:WaitForChild("MiningValley")
local effects={}
local rng=Random.new()
local ground=RaycastParams.new()
ground.FilterType=Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances={world}
ground.RespectCanCollide=true

local function soundAt(center,cue)
	local anchor=Instance.new("Part")
	anchor.Name="Harvest audio"
	anchor.Size=Vector3.one*.2
	anchor.Position=center
	anchor.Anchored=true
	anchor.Transparency=1
	anchor.CanCollide=false
	anchor.CanTouch=false
	anchor.CanQuery=false
	anchor.Parent=workspace
	Audio.Play(cue,anchor)
	Debris:AddItem(anchor,2)
end

shared:WaitForChild("FarmPlantFX").OnClientEvent:Connect(function(position)
	local camera=workspace.CurrentCamera
	if camera and (camera.CFrame.Position-position).Magnitude<50 then
		soundAt(position,"FarmPlant")
	end
end)

-- Harvested candy canes are released and topple over where they stood, then melt away.
local toppling={}
local function topple(center,parts)
	soundAt(center,"FarmCut")
	local groups={}
	for _,spec in parts do
		local frame,size,color,shape,group,pivot=table.unpack(spec)
		local key=group or #groups+1
		local record=groups[key]
		if not record then
			local base=typeof(pivot)=="Vector3" and pivot or frame.Position
			local outward=Vector3.new(base.X-center.X,0,base.Z-center.Z)
			if outward.Magnitude<.05 then outward=Vector3.new(rng:NextNumber(-1,1),0,rng:NextNumber(-1,1)) end
			if outward.Magnitude<.05 then outward=Vector3.xAxis end
			record={Pivot=base,Axis=Vector3.yAxis:Cross(outward.Unit).Unit,Parts={},Delay=rng:NextNumber(0,.25)}
			groups[key]=record
		end
		local part=Instance.new("Part")
		part.Name="Falling candy cane"
		part.Shape=shape and Enum.PartType[shape] or Enum.PartType.Ball
		part.Size=size
		part.Color=color
		part.CFrame=frame
		part.Anchored=true
		part.CanCollide=false
		part.CanTouch=false
		part.CanQuery=false
		part.CastShadow=false
		part.Parent=workspace
		table.insert(record.Parts,{Part=part,Offset=CFrame.new(record.Pivot):ToObjectSpace(frame)})
	end
	for _,record in groups do
		record.Age=-record.Delay
		table.insert(toppling,record)
	end
	task.delay(.75,function() soundAt(center,"FarmFruitFall") end)
end

Run.RenderStepped:Connect(function(dt)
	for i=#toppling,1,-1 do
		local record=toppling[i]
		record.Age+=dt
		local age=math.max(record.Age,0)
		if age>=2.6 then
			for _,piece in record.Parts do piece.Part:Destroy() end
			table.remove(toppling,i)
			continue
		end
		-- Falls with accelerating speed, then gives a small bounce on the ground.
		local fall=math.clamp(age/.8,0,1)
		local angle=fall^2*math.rad(88)
		if fall>=1 then angle=math.rad(88)-math.abs(math.sin(math.min((age-.8)/.35,1)*math.pi))*math.rad(6) end
		local frame=CFrame.new(record.Pivot)*CFrame.fromAxisAngle(record.Axis,angle)
		local fade=math.clamp((age-1.9)/.7,0,1)
		for _,piece in record.Parts do
			piece.Part.CFrame=frame*piece.Offset
			piece.Part.Transparency=fade
		end
	end
end)

local gui=Instance.new("ScreenGui")
gui.Name="CandyHarvest"
gui.ResetOnSpawn=false
gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
shared:WaitForChild("FarmCandyHarvest").OnClientEvent:Connect(function(position,amount)
	local anchor=Instance.new("Part")
	anchor.Name="Candy harvest label"
	anchor.Size=Vector3.one*.2
	anchor.Position=position+Vector3.yAxis*2.5
	anchor.Anchored=true
	anchor.Transparency=1
	anchor.CanCollide=false
	anchor.CanTouch=false
	anchor.CanQuery=false
	anchor.Parent=workspace
	local board=Instance.new("BillboardGui")
	board.Adornee=anchor
	board.Size=UDim2.fromOffset(170,36)
	board.AlwaysOnTop=true
	board.MaxDistance=80
	board.Parent=gui
	local label=Instance.new("TextLabel")
	label.Size=UDim2.fromScale(1,1)
	label.BackgroundTransparency=1
	label.Font=Enum.Font.GothamBold
	label.TextScaled=true
	label.TextColor3=Color3.fromHex("FFE3E6")
	label.TextStrokeColor3=Color3.fromHex("8E1B28")
	label.TextStrokeTransparency=0
	label.Text="+"..require(shared.NumberFormat).Compact(amount).." candy canes"
	label.Parent=board
	local started=os.clock()
	local connection
	connection=Run.RenderStepped:Connect(function()
		local t=os.clock()-started
		if t>=1.8 or not anchor.Parent then
			connection:Disconnect()
			board:Destroy()
			anchor:Destroy()
			return
		end
		anchor.Position=position+Vector3.yAxis*(2.5+t*1.4)
		label.TextTransparency=math.clamp((t-1.2)/.6,0,1)
		label.TextStrokeTransparency=label.TextTransparency
	end)
end)

shared:WaitForChild("FarmHarvestFX").OnClientEvent:Connect(function(center,parts,tree)
	if tree=="Candy" then topple(center,parts) return end
	if not tree then soundAt(center,"FarmCut") end
	local landed=false
	for _,spec in parts do
		local frame,size,color=table.unpack(spec)
		if #effects>=180 then break end
		local part=Instance.new("Part")
		part.Name=tree and "Falling fruit" or "Falling grain"
		part.Shape=Enum.PartType.Ball
		part.Size=size
		part.Color=color
		part.CFrame=frame
		part.Anchored=true
		part.CanCollide=false
		part.CanTouch=false
		part.CanQuery=false
		part.CastShadow=false
		part.Parent=workspace
		local direction=Vector3.new(frame.X-center.X,0,frame.Z-center.Z)
		local sideways=direction.Magnitude>.01 and direction.Unit or Vector3.xAxis
		table.insert(effects,{
			Part=part,Position=frame.Position,Rotation=frame.Rotation,
			Velocity=sideways*rng:NextNumber(1.3,3.3)+Vector3.yAxis*rng:NextNumber(.2,1.8),
			Spin=Vector3.new(rng:NextNumber(-5,5),rng:NextNumber(-4,4),rng:NextNumber(-6,6)),
			Radius=math.min(size.X,size.Y,size.Z)*.5,Age=0,
			Land=function()
				if landed then return end
				landed=true
				soundAt(center,tree and "FarmFruitFall" or "OreScatter")
			end,
		})
	end
end)

Run.RenderStepped:Connect(function(dt)
	dt=math.min(dt,.05)
	for i=#effects,1,-1 do
		local effect=effects[i]
		effect.Age+=dt
		if effect.Age>=1.65 then
			effect.Part:Destroy()
			table.remove(effects,i)
			continue
		end
		if not effect.Resting then
			effect.Velocity-=Vector3.yAxis*(32*dt)
			local move=effect.Velocity*dt
			local position=effect.Position+move
			local hit=workspace:Raycast(effect.Position,move-Vector3.yAxis*effect.Radius,ground)
			if hit and effect.Velocity.Y<0 then
				position=hit.Position+hit.Normal*effect.Radius
				effect.Land()
				if effect.Bounced then
					effect.Resting=true
					effect.Rotation*=CFrame.Angles(0,0,.7)
				else
					effect.Bounced=true
					local flat=Vector3.new(effect.Velocity.X,0,effect.Velocity.Z)
					effect.Velocity=flat*.45+Vector3.yAxis*math.max(1,-effect.Velocity.Y*.25)
				end
			end
			effect.Position=position
			effect.Rotation*=CFrame.Angles(effect.Spin.X*dt,effect.Spin.Y*dt,effect.Spin.Z*dt)
			effect.Part.CFrame=CFrame.new(position)*effect.Rotation
		end
		effect.Part.Transparency=math.clamp((effect.Age-1.05)/.6,0,1)
	end
end)
-- Water leaves the rose in an arc. Fancier cans add a shimmer at the spout, and every
-- drop that lands sends out a small ripple.
local pourLead,pourFlow,pourEnd=.2,.85,2.1
local glowing={Forge=true,Sun=true,Coil=true,Aurora=true}
local plain={Classic=true,Reservoir=true}

local function colorLine(colors)
	if #colors==1 then return ColorSequence.new(colors[1],colors[1]) end
	local keys={}
	for index,color in colors do keys[index]=ColorSequenceKeypoint.new((index-1)/(#colors-1),color) end
	return ColorSequence.new(keys)
end

shared:WaitForChild("FarmWaterFX").OnClientEvent:Connect(function(origin,tool,key)
	local can=cans[key]
	local camera=workspace.CurrentCamera
	if not can or not camera or (camera.CFrame.Position-origin).Magnitude>90 then return end
	soundAt(origin,"FarmPour")
	local effect=Instance.new("Folder")
	effect.Name="Watering"
	effect.Parent=workspace
	local palette=type(can.Water)=="table" and can.Water or {can.Water}
	local colors={}
	for _,hex in palette do table.insert(colors,Color3.fromHex(hex)) end
	local neon=glowing[can.Form]==true
	local droplets={}
	local nozzle=tool and tool:FindFirstChild("Nozzle",true)
	local direction=-Vector3.yAxis
	local gravity=Vector3.new(0,can.Snow and -30 or -55,0)
	local exitSpeed=5+can.Scale*3
	local elapsed,credit,landings,ripples=0,0,0,0
	local source=Instance.new("Part")
	source.Name="Pour source"
	source.Size=Vector3.one*.2
	source.Position=origin
	source.Transparency=1
	source.Anchored=true
	source.CanCollide=false
	source.CanTouch=false
	source.CanQuery=false
	source.CastShadow=false
	source.Parent=effect
	local shimmer
	if can.Snow or not plain[can.Form] then
		shimmer=Instance.new("ParticleEmitter")
		shimmer.Texture="rbxasset://textures/particles/sparkles_main.dds"
		shimmer.Color=colorLine(colors)
		shimmer.Rate=45
		shimmer.Lifetime=NumberRange.new(.4,.8)
		shimmer.Speed=NumberRange.new(1,2.8)
		shimmer.SpreadAngle=Vector2.new(60,60)
		shimmer.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.06),NumberSequenceKeypoint.new(.4,.22),NumberSequenceKeypoint.new(1,0)})
		shimmer.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(1,1)})
		shimmer.LightEmission=can.Snow and .2 or 1
		shimmer.LightInfluence=0
		shimmer.EmissionDirection=Enum.NormalId.Right
		shimmer.Enabled=false
		shimmer.Parent=source
	end
	local function ripple(position)
		local ring=Instance.new("Part")
		ring.Name="Ripple"
		ring.Shape=Enum.PartType.Cylinder
		ring.Size=Vector3.new(.02,.25,.25)
		ring.CFrame=CFrame.new(position)*CFrame.Angles(0,0,math.pi/2)
		ring.Color=colors[rng:NextInteger(1,#colors)]
		ring.Material=neon and Enum.Material.Neon or Enum.Material.Glass
		ring.Transparency=.35
		ring.Anchored=true
		ring.CanCollide=false
		ring.CanQuery=false
		ring.CanTouch=false
		ring.CastShadow=false
		ring.Parent=effect
		TweenService:Create(ring,TweenInfo.new(.5,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
			{Size=Vector3.new(.02,1.5,1.5),Transparency=1}):Play()
	end
	local function emit()
		local offset=Vector3.new(rng:NextNumber(-.05,.05),rng:NextNumber(-.04,.04),rng:NextNumber(-.05,.05))
		local spread=Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(-.6,.6),rng:NextNumber(-1,1))*.5
		local position=origin+offset
		local part=Instance.new("Part")
		part.Name=can.Snow and "Snowball" or "Water droplet"
		part.Size=Vector3.one*(can.Snow and rng:NextNumber(.11,.21) or rng:NextNumber(.045,.09))
		part.Shape=Enum.PartType.Ball
		part.Color=colors[rng:NextInteger(1,#colors)]
		part.Material=can.Snow and Enum.Material.Snow or (neon and Enum.Material.Neon or Enum.Material.Glass)
		part.Transparency=can.Snow and 0 or (neon and .05 or .10)
		part.Position=position
		part.Anchored=true
		part.CanCollide=false
		part.CanQuery=false
		part.CanTouch=false
		part.CastShadow=false
		part.Parent=effect
		table.insert(droplets,{
			Part=part,Position=position,Age=0,
			Velocity=direction*exitSpeed*rng:NextNumber(.8,1.15)+spread,
		})
	end
	local connection
	connection=Run.RenderStepped:Connect(function(dt)
		dt=math.min(dt,.05)
		elapsed+=dt
		if elapsed>=pourEnd then
			connection:Disconnect()
			effect:Destroy()
			return
		end
		if nozzle and nozzle:IsDescendantOf(workspace) then
			origin=nozzle.WorldPosition
			direction=nozzle.WorldCFrame.XVector
		end
		local flowing=elapsed>=pourLead and elapsed<pourFlow
		source.CFrame=CFrame.lookAt(origin,origin+direction)*CFrame.Angles(0,math.pi/2,0)
		if shimmer then shimmer.Enabled=flowing end
		for index=#droplets,1,-1 do
			local droplet=droplets[index]
			droplet.Age+=dt
			local velocity=droplet.Velocity+gravity*dt
			local position=droplet.Position+(droplet.Velocity+velocity)*.5*dt
			local hit=workspace:Raycast(droplet.Position,position-droplet.Position,ground)
			if hit or droplet.Age>1.6 then
				droplet.Part:Destroy()
				table.remove(droplets,index)
				if hit and not can.Snow then
					landings+=1
					if landings%3==1 and ripples<20 then
						ripples+=1
						ripple(hit.Position+hit.Normal*.03)
					end
				end
			else
				droplet.Velocity=velocity
				droplet.Position=position
				droplet.Part.Position=position
			end
		end
		if flowing then
			credit+=math.min(dt,.045)*(110+can.Scale*40)
			while credit>=1 do
				credit-=1
				emit()
			end
		end
	end)
end)
