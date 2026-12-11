local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")

local player=Players.LocalPlayer
local mining=ReplicatedStorage:WaitForChild("Mining")
local gameRequest=mining:WaitForChild("GameRequest")
local feedback=mining:WaitForChild("Feedback")
local renderKey="FarmSanta_"..player.UserId
local routeRadius,walkSpeed=52,7.2
local model,torso,prompt
local limbs={}
local footOffset=0
local routeAngle=math.random()*math.pi*2
local routeDirection=math.random(0,1)==0 and -1 or 1
local paused=false
local talking=false
local trip
local saluteBlend=0
local stormFolder
local stormClouds={}
local stormCloudEmitter
local stormSnowEmitter
local currentJobId
local groundParams=RaycastParams.new()
groundParams.FilterType=Enum.RaycastFilterType.Include
groundParams.RespectCanCollide=true

local function groundFrame(position,direction)
	local flat=Vector3.new(direction.X,0,direction.Z)
	if flat.Magnitude<.001 then flat=Vector3.new(0,0,-1) end
	flat=flat.Unit
	local torsoPosition=position-Vector3.new(0,footOffset,0)
	return CFrame.lookAt(torsoPosition,torsoPosition+flat)
end

local function pose(frame,phase,walking,dt,raiseTarget)
	saluteBlend+= (raiseTarget-saluteBlend)*math.min(1,dt*6)
	local stride=walking and math.sin(phase)*.56 or 0
	local bob=walking and math.abs(math.sin(phase))*.075 or 0
	local torsoFrame=frame*CFrame.new(0,bob,0)
	model:PivotTo(torsoFrame)
	for part,limb in limbs do
		if not part.Parent then continue end
		local angle
		if limb.Arm then
			local swing=walking and -limb.Sign*stride*.58 or 0
			local lift=limb.Sign*2.62*saluteBlend
			angle=CFrame.Angles(swing,0,lift)
		else
			angle=CFrame.Angles(stride*limb.Sign,0,0)
		end
		part.CFrame=torsoFrame*CFrame.new(limb.Joint)*angle*limb.Offset
	end
end

local function clearStorm()
	if stormFolder then stormFolder:Destroy();stormFolder=nil end
	table.clear(stormClouds)
	stormCloudEmitter=nil
	stormSnowEmitter=nil
end

local function groundPosition(position)
	if not groundParams.FilterDescendantsInstances[1] then return position end
	local origin=Vector3.new(position.X,math.max(position.Y+80,40),position.Z)
	local hit=workspace:Raycast(origin,Vector3.new(0,-320,0),groundParams)
	if not hit then return position end
	return Vector3.new(position.X,hit.Position.Y,position.Z)
end

local function makeSnowstorm(data)
	clearStorm()
	if typeof(data.FieldCenter)~="Vector3" or typeof(data.FieldSize)~="Vector2" then return end
	local folder=Instance.new("Folder")
	folder.Name="Local Santa Snowstorm"
	stormFolder=folder
	folder.Parent=workspace
	local farmFrame=typeof(data.FieldFrame)=="CFrame" and data.FieldFrame or CFrame.new(data.FieldCenter)
	local ceiling=data.FieldCenter.Y+42
	local cloudFrame=CFrame.new(data.FieldCenter.X,ceiling,data.FieldCenter.Z)*farmFrame.Rotation
	local width,depth=data.FieldSize.X,data.FieldSize.Y
	local cloudRows,cloudColumns=math.max(2,math.ceil(depth/72)),math.max(2,math.ceil(width/72))
	for row=1,cloudRows do
		for column=1,cloudColumns do
			local x=((column-.5)/cloudColumns-.5)*width
			local z=((row-.5)/cloudRows-.5)*depth
			local center=cloudFrame:PointToWorldSpace(Vector3.new(x,0,z))
			local puffs=3
			for puff=1,puffs do
				local cloud=Instance.new("Part")
				cloud.Name="Snow cloud"
				cloud.Shape=Enum.PartType.Ball
				local scale=Vector3.new(28+math.random()*14,8+math.random()*5,25+math.random()*12)
				cloud.Size=scale
				cloud.CFrame=CFrame.new(center+Vector3.new((puff-2)*9,math.random()*3,(puff%2==0 and 5 or -5)))
				cloud.Anchored=true;cloud.CanCollide=false;cloud.CanTouch=false;cloud.CanQuery=false;cloud.CastShadow=false
				cloud.Material=Enum.Material.SmoothPlastic
				cloud.Color=Color3.fromRGB(238,246,255)
				cloud.Transparency=1
				cloud.Parent=folder
				table.insert(stormClouds,cloud)
				TweenService:Create(cloud,TweenInfo.new(1.1,Enum.EasingStyle.Sine,Enum.EasingDirection.Out),{Transparency=.08}):Play()
			end
		end
	end
	local emitterPart=Instance.new("Part")
	emitterPart.Name="Snowfall canopy"
	emitterPart.Size=Vector3.new(width,1,depth)
	emitterPart.CFrame=cloudFrame
	emitterPart.Anchored=true;emitterPart.Transparency=1;emitterPart.CanCollide=false;emitterPart.CanTouch=false;emitterPart.CanQuery=false
	emitterPart.Parent=folder
	local cloudEmitter=Instance.new("ParticleEmitter")
	cloudEmitter.Name="Rolling snow clouds"
	cloudEmitter.Texture="rbxasset://textures/particles/smoke_main.dds"
	cloudEmitter.EmissionDirection=Enum.NormalId.Top
	cloudEmitter.Speed=NumberRange.new(.15,.45)
	cloudEmitter.SpreadAngle=Vector2.new(180,180)
	cloudEmitter.Lifetime=NumberRange.new(5,7)
	cloudEmitter.Rate=28
	cloudEmitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,22),NumberSequenceKeypoint.new(.55,48),NumberSequenceKeypoint.new(1,68)})
	cloudEmitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.9),NumberSequenceKeypoint.new(.18,.48),NumberSequenceKeypoint.new(.8,.52),NumberSequenceKeypoint.new(1,.95)})
	cloudEmitter.Color=ColorSequence.new(Color3.fromRGB(241,247,255))
	cloudEmitter.LightInfluence=0
	cloudEmitter.Parent=emitterPart
	stormCloudEmitter=cloudEmitter
	local emitter=Instance.new("ParticleEmitter")
	emitter.Name="Heavy snow"
	emitter.Texture="rbxasset://textures/particles/sparkles_main.dds"
	emitter.EmissionDirection=Enum.NormalId.Bottom
	emitter.SpreadAngle=Vector2.new(8,8)
	emitter.Speed=NumberRange.new(17,25)
	emitter.Acceleration=Vector3.new(0,-3,0)
	emitter.Lifetime=NumberRange.new(4,5.5)
	emitter.Rate=1450
	emitter.Rotation=NumberRange.new(0,360)
	emitter.RotSpeed=NumberRange.new(-50,50)
	emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.42),NumberSequenceKeypoint.new(.7,.34),NumberSequenceKeypoint.new(1,.16)})
	emitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.02),NumberSequenceKeypoint.new(.8,.12),NumberSequenceKeypoint.new(1,.96)})
	emitter.Color=ColorSequence.new(Color3.fromRGB(246,250,255),Color3.fromRGB(221,237,250))
	emitter.LightInfluence=.15
	emitter.Enabled=false
	emitter.Parent=emitterPart
	stormSnowEmitter=emitter
end

local function startSnowfall()
	local folder=stormFolder
	local emitter=stormSnowEmitter
	if not folder or not emitter or not emitter.Parent then return end
	emitter.Enabled=true
	task.delay(7,function()
		if stormFolder~=folder then return end
		emitter.Enabled=false
		if stormCloudEmitter and stormCloudEmitter.Parent then stormCloudEmitter.Enabled=false end
		for _,cloud in stormClouds do
			if cloud.Parent then TweenService:Create(cloud,TweenInfo.new(1.3,Enum.EasingStyle.Sine,Enum.EasingDirection.In),{Transparency=1}):Play() end
		end
		task.delay(7.1,function() if stormFolder==folder then clearStorm() end end)
	end)
end

local function finishTrip()
	if not trip then return end
	trip=nil
	currentJobId=nil
end

local function beginReturn()
	if not trip then return end
	trip={Stage="Return",Target=Vector3.new(math.cos(routeAngle)*routeRadius,-.12,math.sin(routeAngle)*routeRadius)}
end

local function build()
	if model or mining:GetAttribute("SnowSeason")~=true then return end
	local template=mining:FindFirstChild("FarmSantaTemplate")
	if not template or not template:IsA("Model") then return end
	model=template:Clone()
	model.Name="Local Farm Santa"
	torso=model:FindFirstChild("Torso")
	if not torso or not torso:IsA("BasePart") then model:Destroy();model=nil;return end
	model.PrimaryPart=torso
	local origin=torso.CFrame
	local bounds,size=model:GetBoundingBox()
	footOffset=(bounds.Position.Y-size.Y/2)-origin.Position.Y
	for _,item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored=true;item.CanCollide=false;item.CanTouch=false;item.CanQuery=false
		elseif item:IsA("JointInstance") or item:IsA("WeldConstraint") then
			item:Destroy()
		elseif item:IsA("ProximityPrompt") then
			item:Destroy()
		end
	end
	for _,entry in {{"Left Arm",-1,true},{"Right Arm",1,true},{"Left Leg",-1,false},{"Right Leg",1,false}} do
		local part=model:FindFirstChild(entry[1])
		if part and part:IsA("BasePart") then
			local joint=Vector3.new(entry[2]*(entry[3] and torso.Size.X/2 or torso.Size.X/4),entry[3] and torso.Size.Y/4 or -torso.Size.Y/2,0)
			local relative=origin:ToObjectSpace(part.CFrame)
			limbs[part]={Joint=joint,Offset=CFrame.new(joint):ToObjectSpace(relative),Sign=entry[2],Arm=entry[3]}
		end
	end
	prompt=Instance.new("ProximityPrompt")
	prompt.Name="TalkToSanta";prompt.ActionText="Talk";prompt.ObjectText="Santa Claus"
	prompt.MaxActivationDistance=10;prompt.RequiresLineOfSight=false;prompt.HoldDuration=0
	prompt.Parent=torso
	prompt.Triggered:Connect(function() gameRequest:FireServer("SantaFarmTalk") end)
	local position=Vector3.new(math.cos(routeAngle)*routeRadius,-.12,math.sin(routeAngle)*routeRadius)
	local tangent=Vector3.new(-math.sin(routeAngle)*routeDirection,0,math.cos(routeAngle)*routeDirection)
	model.Parent=workspace
	local map=workspace:FindFirstChild("MiningValley")
	groundParams.FilterDescendantsInstances=map and {map} or {}
	pose(groundFrame(position,tangent),0,false,0,0)
	RunService:BindToRenderStep(renderKey,Enum.RenderPriority.Character.Value+1,function(dt)
		if not model or not model.Parent then return end
		dt=math.min(dt,.1)
		local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local currentPosition
		if trip then
			currentPosition=torso.Position+Vector3.new(0,footOffset,0)
		else
			currentPosition=Vector3.new(math.cos(routeAngle)*routeRadius,-.12,math.sin(routeAngle)*routeRadius)
		end
		local localDistance=root and (root.Position-currentPosition).Magnitude or math.huge
		local nextPaused=(paused and localDistance<=16) or (not paused and localDistance<=12)
		paused=nextPaused and not trip
		local walking=false
		local direction=Vector3.new(-math.sin(routeAngle)*routeDirection,0,math.cos(routeAngle)*routeDirection)
		local phase=os.clock()*math.pi*3.4
		if trip then
			if trip.Stage=="Arc" then
				local remaining=(trip.TargetAngle-routeAngle)*trip.Direction
				local step=walkSpeed*dt/routeRadius
				if remaining<=step then
					routeAngle=trip.TargetAngle
					trip.Stage="Path"
				else routeAngle+=trip.Direction*step end
				currentPosition=Vector3.new(math.cos(routeAngle)*routeRadius,-.12,math.sin(routeAngle)*routeRadius)
				direction=Vector3.new(-math.sin(routeAngle)*trip.Direction,0,math.cos(routeAngle)*trip.Direction)
				walking=true
			elseif trip.Stage=="Path" or trip.Stage=="Return" then
				local target=trip.Target
				local offset=target-currentPosition
				local flat=Vector3.new(offset.X,0,offset.Z)
				if flat.Magnitude<=walkSpeed*dt then
					currentPosition=target
					if trip.Stage=="Path" then
						trip.Stage="Salute";trip.Elapsed=0
						currentJobId=trip.JobId
						direction=trip.Face
						local sound=model:FindFirstChild("Santa Ho Ho Ho",true)
						if sound and sound:IsA("Sound") then sound:Play() end
					else finishTrip() end
				else
					direction=flat.Unit
					currentPosition+=direction*math.min(walkSpeed*dt,flat.Magnitude)
					walking=true
				end
			elseif trip.Stage=="Salute" then
				currentPosition=trip.Target
				trip.Elapsed+=dt
				direction=trip.Face
				if trip.Elapsed>=2.2 then
					if currentJobId then gameRequest:FireServer("SantaFarmArrived",currentJobId) end
					beginReturn()
				end
			elseif trip.Stage=="Return" then end
		end
		if not trip and not paused and not talking then
			routeAngle+=routeDirection*walkSpeed*dt/routeRadius
			currentPosition=Vector3.new(math.cos(routeAngle)*routeRadius,-.12,math.sin(routeAngle)*routeRadius)
			direction=Vector3.new(-math.sin(routeAngle)*routeDirection,0,math.cos(routeAngle)*routeDirection)
			walking=true
		end
		if not trip then
			local distance=root and (root.Position-currentPosition).Magnitude or math.huge
			paused=(paused and distance<=16) or distance<=12
			if prompt then prompt.Enabled=not talking end
		else
			paused=false
			if prompt then prompt.Enabled=false end
		end
		local raise=trip and trip.Stage=="Salute" and math.clamp(trip.Elapsed/.55,0,1) or 0
		pose(groundFrame(currentPosition,direction),phase,walking,dt,raise)
		currentPosition=groundPosition(currentPosition)
		if trip and trip.Stage=="Salute" and trip.Elapsed>=.55 and not trip.EffectShown then
			trip.EffectShown=true
			startSnowfall()
		end
	end)
end

local function clear()
	RunService:UnbindFromRenderStep(renderKey)
	clearStorm()
	if model then model:Destroy();model=nil end
	torso=nil;prompt=nil;trip=nil;currentJobId=nil;paused=false;talking=false;saluteBlend=0
	table.clear(limbs)
end

feedback.OnClientEvent:Connect(function(message,cue,payload)
	if cue~="SantaFarm" or typeof(payload)~="table" then return end
	if payload.Phase=="Open" then talking=true
	elseif payload.Phase=="Close" then talking=false
	elseif payload.Phase=="Traveling" and typeof(payload.Target)=="CFrame" then
		talking=false
		local target=payload.Target.Position
		local targetAngle=math.atan2(target.Z,target.X)
		local difference=(targetAngle-routeAngle+math.pi)%(math.pi*2)-math.pi
		local direction=difference>=0 and 1 or -1
		trip={Stage="Arc",TargetAngle=routeAngle+difference,Direction=direction,JobId=payload.JobId,Target=target,Face=payload.Target.LookVector,Data=payload}
		makeSnowstorm(payload)
	elseif payload.Phase=="Error" and trip and (payload.JobId==nil or payload.JobId==trip.JobId) then
		trip=nil;currentJobId=nil
		clearStorm()
	end
end)

local function seasonChanged()
	if mining:GetAttribute("SnowSeason")==true then
		task.spawn(function()
			while not model and mining:GetAttribute("SnowSeason")==true do
				build()
				if not model then task.wait(.5) end
			end
		end)
	else clear() end
end
mining:GetAttributeChangedSignal("SnowSeason"):Connect(seasonChanged)
player.CharacterRemoving:Connect(function()
	if talking then
		talking=false
		gameRequest:FireServer("SantaFarmClose")
	end
end)
seasonChanged()
