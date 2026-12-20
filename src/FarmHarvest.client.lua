local shared=game.ReplicatedStorage:WaitForChild("Mining")
local Audio=require(shared.Audio)
local cans=require(shared.Config).FarmWateringCans
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local TweenService=game:GetService("TweenService")
local world=workspace:WaitForChild("MiningValley")
local effects={}
local rng=Random.new()
local harvestShakes={}
local shakeFolder
local harvestCueVolume=.75

local function clearShake(shake)
	for _,piece in shake.Parts do
		if piece.Source and piece.Source.Parent then
			piece.Source.LocalTransparencyModifier=piece.Transparency
		end
		if piece.Art then piece.Art:Destroy() end
	end
end

local function shakePlant(center,model,structure,woody)
	if not structure and (typeof(model)~="Instance" or not model:IsDescendantOf(workspace)) then return end
	if not shakeFolder then
		shakeFolder=Instance.new("Folder")
		shakeFolder.Name="Local harvest shakes"
		shakeFolder.Parent=workspace
	end
	-- Replace an existing shake before hiding its parts again.
	for index=#harvestShakes,1,-1 do
		if model and harvestShakes[index].Model==model or #harvestShakes>=8 and index==1 then
			clearShake(harvestShakes[index]);table.remove(harvestShakes,index)
		end
	end
	local angle=rng:NextNumber(0,math.pi*2)
	local shake={Model=model,Center=center,Start=os.clock(),Parts={},Axis=Vector3.new(math.cos(angle),0,math.sin(angle))}
	local function add(art,source)
		art.Anchored=true;art.CanCollide=false;art.CanTouch=false;art.CanQuery=false
		art.Parent=shakeFolder
		table.insert(shake.Parts,{Art=art,Source=source,Transparency=source and source.LocalTransparencyModifier or 0,Frame=art.CFrame})
		if source then source.LocalTransparencyModifier=1 end
	end
	if structure then
		for _,spec in structure do
			local art=Instance.new("Part")
			art.CFrame=spec[1];art.Size=spec[2];art.Color=spec[3]
			art.Shape=Enum.PartType[spec[4]];art.Material=Enum.Material[spec[5]];art.Transparency=spec[6]
			add(art,nil)
		end
		-- The server may still be removing the original model on this client.
		if typeof(model)=="Instance" and model.Parent then
			for _,source in model:GetChildren() do
				if source:IsA("BasePart") and source.Name~="Fruit" and source.Transparency<1 then
					table.insert(shake.Parts,{Source=source,Transparency=source.LocalTransparencyModifier})
					source.LocalTransparencyModifier=1
				end
			end
		end
	else
		for _,source in model:GetChildren() do
			if source:IsA("BasePart") and source.Transparency<1 and (not woody or source.Name~="Fruit") then
				local art=source:Clone()
				if art then
					for _,child in art:GetChildren() do child:Destroy() end
					add(art,source)
				end
			end
		end
	end
	table.insert(harvestShakes,shake)
end

Run.Heartbeat:Connect(function()
	local moving,frames={},{}
	for index=#harvestShakes,1,-1 do
		local shake=harvestShakes[index]
		local age=os.clock()-shake.Start
		if age>=.6 then
			clearShake(shake);table.remove(harvestShakes,index)
		else
			local decay=(1-age/.6)^1.5
			local angle=math.sin(age*39)*math.rad(5)*decay
			local transform=CFrame.new(shake.Center)*CFrame.fromAxisAngle(shake.Axis,angle)*CFrame.new(-shake.Center)
			for _,piece in shake.Parts do
				if piece.Art then
					table.insert(moving,piece.Art)
					table.insert(frames,transform*piece.Frame)
				end
			end
		end
	end
	if #moving>0 then workspace:BulkMoveTo(moving,frames,Enum.BulkMoveMode.FireCFrameChanged) end
	if #harvestShakes==0 and shakeFolder then shakeFolder:Destroy();shakeFolder=nil end
end)
local swingTweens={}
local swingVersions={}
local ground=RaycastParams.new()
ground.FilterType=Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances={world}
ground.RespectCanCollide=true

local function soundAt(center,cue,volume)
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
	local sound=Audio.Play(cue,anchor)
	if sound and volume then sound.Volume=volume end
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
local function topple(center,parts,clearing,playSound)
	if playSound~=false then soundAt(center,clearing and "FarmSwing" or "FarmCut",not clearing and harvestCueVolume or nil) end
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
			local floor=workspace:Raycast(base+Vector3.yAxis*12,-Vector3.yAxis*60,ground)
			local resting=Vector3.new(base.X,floor and floor.Position.Y or center.Y,base.Z)
			record={Pivot=base,RestingPivot=resting,Axis=Vector3.yAxis:Cross(outward.Unit).Unit,Parts={},Delay=rng:NextNumber(0,.25)}
			groups[key]=record
		end
		local part=Instance.new("Part")
	part.Name=clearing and "Falling cleared crop" or "Falling candy cane"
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
		record.Clearance=math.max(record.Clearance or 0,math.min(size.Y,size.Z)*.5)
	end
	for _,record in groups do
		record.RestingPivot+=Vector3.yAxis*(record.Clearance or 0)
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
		local pivot=record.Pivot:Lerp(record.RestingPivot,fall^2)
		local frame=CFrame.new(pivot)*CFrame.fromAxisAngle(record.Axis,angle)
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

shared:WaitForChild("FarmHarvestFX").OnClientEvent:Connect(function(center,parts,tree,model,structure,finalHarvest)
	if tree=="Candy" then topple(center,parts) return end
	if tree=="Cleared" then
		local character=game.Players.LocalPlayer.Character
		local tool=character and character:FindFirstChildOfClass("Tool")
		if tool and tool:GetAttribute("FarmClearingTool") then
			local key=tool:GetAttribute("FarmClearingTool")
			local axe=key=="AxeUses"
			local count=axe and 3 or 2
			local version=(swingVersions[tool] or 0)+1
			swingVersions[tool]=version
			if swingTweens[tool] then swingTweens[tool]:Cancel() end
			task.spawn(function()
				local rest=tool.Grip
				for index=1,count do
					if swingVersions[tool]~=version or tool.Parent~=character then break end
					soundAt(center,"FarmSwing")
					local angle=axe and (index%2==1 and -.42 or .42) or (index==1 and .82 or -.82)
					local down=axe and -.95 or -.48
					local swing=TweenService:Create(tool,TweenInfo.new(axe and .105 or .13,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Grip=rest*CFrame.Angles(down,0,angle)})
					swingTweens[tool]=swing;swing:Play()
					if swing.Completed:Wait()~=Enum.PlaybackState.Completed then break end
					if swingVersions[tool]~=version then break end
					local returnTween=TweenService:Create(tool,TweenInfo.new(axe and .11 or .15,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Grip=rest})
					swingTweens[tool]=returnTween;returnTween:Play()
					if returnTween.Completed:Wait()~=Enum.PlaybackState.Completed then break end
					if index<count then task.wait(axe and .035 or .055) end
				end
				if swingVersions[tool]==version then swingTweens[tool]=nil end
			end)
		end
		topple(center,parts,true,false)
		return
	end
	soundAt(center,tree=="Gem" and "CoinPickup" or tree and "FarmFruitFall" or "FarmCut",harvestCueVolume)
	-- Grains disappear on their last harvest. Woody plants can finish their
	-- shake using the supplied structure even when the server removes them.
	if tree or not finalHarvest then shakePlant(center,model,structure,tree~=false) end
	local landed=false
	local function grainLand()
		if landed then return end
		landed=true
		soundAt(center,"OreScatter")
	end
	for _,spec in parts do
		local frame,size,color=table.unpack(spec)
		if #effects>=180 then break end
		local part=Instance.new("Part")
		local gem=tree=="Gem"
		part.Name=gem and "Falling gem" or tree and "Falling fruit" or "Falling grain"
		if gem then
			part.Material=Enum.Material.Glass
			part.Reflectance=.25
		else
			part.Shape=Enum.PartType.Ball
		end
		part.Size=size
		part.Color=color
		part.CFrame=frame
		part.Anchored=true
		part.CanCollide=false
		part.CanTouch=false
		part.CanQuery=false
		part.CastShadow=false
		part.Transparency=1
		part.Parent=workspace
		local direction=Vector3.new(frame.X-center.X,0,frame.Z-center.Z)
		local sideways=direction.Magnitude>.01 and direction.Unit or Vector3.xAxis
		table.insert(effects,{
			Part=part,Center=center,Position=frame.Position,Rotation=frame.Rotation,
			Velocity=sideways*(gem and rng:NextNumber(3,6) or rng:NextNumber(1.3,3.3))+Vector3.yAxis*rng:NextNumber(.2,1.8),
			Gem=gem,Life=gem and 3 or 1.65,Fade=gem and 2.2 or 1.05,
			Spin=Vector3.new(rng:NextNumber(-5,5),rng:NextNumber(-4,4),rng:NextNumber(-6,6)),
			Radius=math.min(size.X,size.Y,size.Z)*.5,Age=-rng:NextNumber(.025,.43),
			Land=not tree and grainLand or nil,
		})
	end
end)

local lastChime=0
Run.Heartbeat:Connect(function(dt)
	dt=math.min(dt,.05)
	for i=#effects,1,-1 do
		local effect=effects[i]
		effect.Age+=dt
		if effect.Age<0 then continue end
		if effect.Age>=effect.Life then
			effect.Part:Destroy()
			table.remove(effects,i)
			continue
		end
		if not effect.Resting then
			effect.Velocity-=Vector3.yAxis*(32*dt)
			local move=effect.Velocity*dt
			local position=effect.Position+move
			local hit=workspace:Raycast(effect.Position,move-Vector3.yAxis*effect.Radius,ground)
			-- Gems that meet the Christmas tree bounce off it, outwards, and carry on falling.
			if hit and hit.Instance:GetAttribute("GemTreeHull") then
				local normal=hit.Normal
				local reflected=effect.Velocity-2*effect.Velocity:Dot(normal)*normal
				local outward=Vector3.new(effect.Position.X-effect.Center.X,0,effect.Position.Z-effect.Center.Z)
				outward=outward.Magnitude>.01 and outward.Unit or Vector3.xAxis
				effect.Velocity=reflected*.45+outward*rng:NextNumber(3,5)+Vector3.yAxis*rng:NextNumber(1.5,3.5)
				effect.Position=hit.Position+normal*(effect.Radius+.05)
				effect.Part.CFrame=CFrame.new(effect.Position)*effect.Rotation
				if os.clock()-lastChime>.09 then lastChime=os.clock();soundAt(effect.Position,"CoinPickup") end
				continue
			end
			if hit and effect.Velocity.Y<0 then
				position=hit.Position+hit.Normal*effect.Radius
				if effect.Land then effect.Land() end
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
		effect.Part.Transparency=math.clamp((effect.Age-effect.Fade)/(effect.Life-effect.Fade),0,1)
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

-- Stone thumps: a rock is over in about a second, a boulder tumbles for two and a bit.
local function thump(center,delay,volume,speed,length,sample,filter)
	task.delay(delay,function()
		local anchor=Instance.new("Part")
		anchor.Name="Rock audio"
		anchor.Size=Vector3.one*.2
		anchor.Position=center
		anchor.Anchored=true
		anchor.Transparency=1
		anchor.CanCollide=false
		anchor.CanTouch=false
		anchor.CanQuery=false
		anchor.Parent=workspace
		local sound=Instance.new("Sound")
		sound.SoundId=sample or "rbxasset://sounds/action_jump_land.mp3"
		sound.Volume=volume
		sound.PlaybackSpeed=speed
		sound.RollOffMinDistance=14
		sound.RollOffMaxDistance=110
		local eq=Instance.new("EqualizerSoundEffect")
		eq.LowGain,eq.MidGain,eq.HighGain=table.unpack(filter or {5,-1,-9})
		eq.Parent=sound
		sound.Parent=anchor
		sound:Play()
		task.delay(length-.15,function()
			if sound.Parent then TweenService:Create(sound,TweenInfo.new(.15),{Volume=0}):Play() end
		end)
		Debris:AddItem(anchor,length+.3)
	end)
end
local rockHits={{0,1.2,.75},{.1,1,.6},{.28,.8,.85},{.5,.6,.7},{.75,.4,.9}}
local boulderHits={{0,1.5,.55},{.08,1.2,.45},{.2,1,.7},{.36,.85,.6},{.55,.7,.8},{.8,.6,.65},{1.1,.5,.9},{1.45,.4,.7},{1.85,.3,1}}
local function rockSound(center,boulder)
	for _,hit in boulder and boulderHits or rockHits do
		thump(center,hit[1],hit[2],hit[3],.6)
	end
	-- Under the thumps, a low rumble of settling stone.
	thump(center,0,boulder and .55 or .35,boulder and .5 or .65,boulder and 2.2 or 1,"rbxasset://sounds/action_falling.ogg",{7,-12,-30})
end

-- A cleared rock bursts into a cloud of dust and flying stones that fall, settle and fade.
local rubble={}
shared:WaitForChild("FarmRockBreak").OnClientEvent:Connect(function(center,pieces,boulder)
	local camera=workspace.CurrentCamera
	if not camera or (camera.CFrame.Position-center).Magnitude>130 then return end
	local scale=boulder and 2 or 1
	rockSound(center,boulder)
	local cloud=Instance.new("Part")
	cloud.Name="Rock dust"
	cloud.Size=Vector3.one*.2
	cloud.Position=center+Vector3.yAxis*(1.8*scale)
	cloud.Transparency=1
	cloud.Anchored=true
	cloud.CanCollide=false
	cloud.CanTouch=false
	cloud.CanQuery=false
	cloud.CastShadow=false
	cloud.Parent=workspace
	local function puff(texture,count,lifetime,speed,size,tint,transparency)
		local emitter=Instance.new("ParticleEmitter")
		emitter.Texture="rbxasset://textures/particles/smoke_main.dds"
		emitter.Rate=0
		emitter.Lifetime=NumberRange.new(lifetime[1],lifetime[2])
		emitter.Speed=NumberRange.new(speed[1],speed[2])
		emitter.SpreadAngle=Vector2.new(180,180)
		emitter.Acceleration=Vector3.new(0,3,0)
		emitter.Drag=2.5
		emitter.RotSpeed=NumberRange.new(-70,70)
		emitter.Rotation=NumberRange.new(0,360)
		emitter.LightEmission=0
		emitter.Color=ColorSequence.new(tint[1],tint[2])
		emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size[1]*scale),NumberSequenceKeypoint.new(1,size[2]*scale)})
		emitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,transparency),NumberSequenceKeypoint.new(.6,transparency+.2),NumberSequenceKeypoint.new(1,1)})
		emitter.Parent=cloud
		emitter:Emit(count)
	end
	-- A pale construction cloud that billows outwards, and a darker burst of grit.
	puff(nil,boulder and 34 or 18,{1.1,1.9},{5,13},{3,10},{Color3.fromRGB(214,204,184),Color3.fromRGB(170,164,152)},.3)
	puff(nil,boulder and 20 or 10,{.5,1},{9,18},{1.2,4},{Color3.fromRGB(120,112,100),Color3.fromRGB(150,144,134)},.45)
	Debris:AddItem(cloud,3.5)
	for _,spec in pieces do
		local frame,size,color=table.unpack(spec)
		for _=1,boulder and 3 or 2 do
			local fragment=Instance.new("Part")
			fragment.Name="Rock fragment"
			local shrink=rng:NextNumber(.22,.45)
			fragment.Size=Vector3.new(size.X*shrink,size.Y*shrink,size.Z*shrink)
			fragment.Color=color
			fragment.Material=Enum.Material.Slate
			local start=frame.Position+Vector3.new(rng:NextNumber(-.4,.4)*size.X,rng:NextNumber(-.3,.3)*size.Y,rng:NextNumber(-.4,.4)*size.Z)
			fragment.CFrame=CFrame.new(start)*CFrame.Angles(rng:NextNumber(0,6),rng:NextNumber(0,6),rng:NextNumber(0,6))
			fragment.Anchored=true
			fragment.CanCollide=false
			fragment.CanTouch=false
			fragment.CanQuery=false
			fragment.CastShadow=false
			fragment.Parent=workspace
			local outward=Vector3.new(start.X-center.X,0,start.Z-center.Z)
			outward=outward.Magnitude>.05 and outward.Unit or Vector3.new(rng:NextNumber(-1,1),0,rng:NextNumber(-1,1)).Unit
			table.insert(rubble,{
				Part=fragment,Position=start,Rotation=fragment.CFrame.Rotation,Age=0,Radius=math.min(fragment.Size.X,fragment.Size.Y,fragment.Size.Z)*.5,
				Velocity=outward*rng:NextNumber(3,9)*math.sqrt(scale)+Vector3.yAxis*rng:NextNumber(8,15),
				Spin=Vector3.new(rng:NextNumber(-7,7),rng:NextNumber(-7,7),rng:NextNumber(-7,7)),
			})
		end
	end
end)

Run.RenderStepped:Connect(function(dt)
	dt=math.min(dt,.05)
	for index=#rubble,1,-1 do
		local stone=rubble[index]
		stone.Age+=dt
		if stone.Age>=2.2 then
			stone.Part:Destroy()
			table.remove(rubble,index)
			continue
		end
		if not stone.Resting then
			stone.Velocity-=Vector3.yAxis*(48*dt)
			local move=stone.Velocity*dt
			local position=stone.Position+move
			local hit=workspace:Raycast(stone.Position,move-Vector3.yAxis*stone.Radius,ground)
			if hit and stone.Velocity.Y<0 then
				position=hit.Position+hit.Normal*stone.Radius
				if stone.Bounced then
					stone.Resting=true
				else
					stone.Bounced=true
					stone.Velocity=Vector3.new(stone.Velocity.X*.4,-stone.Velocity.Y*.3,stone.Velocity.Z*.4)
				end
			end
			stone.Position=position
			stone.Rotation*=CFrame.Angles(stone.Spin.X*dt,stone.Spin.Y*dt,stone.Spin.Z*dt)
			stone.Part.CFrame=CFrame.new(position)*stone.Rotation
		end
		stone.Part.Transparency=math.clamp((stone.Age-1.2)/1,0,1)
	end
end)
