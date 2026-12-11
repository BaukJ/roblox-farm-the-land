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
local stormCloudEmitter
local stormSnowEmitter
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
	local ceiling=data.FieldCenter.Y+6
	local cloudFrame=CFrame.new(data.FieldCenter.X,ceiling,data.FieldCenter.Z)*farmFrame.Rotation
	local width,depth=data.FieldSize.X,data.FieldSize.Y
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
	cloudEmitter.Rate=0
	cloudEmitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,18),NumberSequenceKeypoint.new(.55,36),NumberSequenceKeypoint.new(1,52)})
	cloudEmitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.95),NumberSequenceKeypoint.new(.2,.54),NumberSequenceKeypoint.new(.8,.6),NumberSequenceKeypoint.new(1,1)})
	cloudEmitter.Color=ColorSequence.new(Color3.fromRGB(223,236,249))
	cloudEmitter.LightInfluence=0
	cloudEmitter.Parent=emitterPart
	stormCloudEmitter=cloudEmitter
	local now=workspace:GetServerTimeNow()
	local snowfallStart=(data.StartedAt or now)+(data.TravelSeconds or 7)
	local snowfallEnd=snowfallStart+(data.SnowSeconds or 7)
	if now<snowfallEnd then
		TweenService:Create(cloudEmitter,TweenInfo.new(1.4,Enum.EasingStyle.Sine,Enum.EasingDirection.Out),{Rate=60}):Play()
	else cloudEmitter.Enabled=false end
	local emitter=Instance.new("ParticleEmitter")
	emitter.Name="Heavy snow"
	emitter.Texture="rbxasset://textures/particles/sparkles_main.dds"
	emitter.EmissionDirection=Enum.NormalId.Bottom
	emitter.SpreadAngle=Vector2.new(8,8)
	emitter.Speed=NumberRange.new(17,25)
	emitter.Acceleration=Vector3.new(0,-3,0)
	emitter.Lifetime=NumberRange.new(4,5.5)
	emitter.Rate=3200
	emitter.Rotation=NumberRange.new(0,360)
	emitter.RotSpeed=NumberRange.new(-50,50)
	emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.58),NumberSequenceKeypoint.new(.7,.48),NumberSequenceKeypoint.new(1,.2)})
	emitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.02),NumberSequenceKeypoint.new(.8,.12),NumberSequenceKeypoint.new(1,.96)})
	emitter.Color=ColorSequence.new(Color3.fromRGB(246,250,255),Color3.fromRGB(221,237,250))
	emitter.LightInfluence=.15
	emitter.Enabled=false
	emitter.Parent=emitterPart
	stormSnowEmitter=emitter
end

local function startSnowfall(startAt,duration)
	local folder=stormFolder
	local emitter=stormSnowEmitter
	if not folder or not emitter or not emitter.Parent then return end
	startAt=startAt or workspace:GetServerTimeNow()
	duration=duration or 7
	task.delay(math.max(0,startAt-workspace:GetServerTimeNow()),function()
		if stormFolder~=folder then return end
		if workspace:GetServerTimeNow()<startAt+duration then emitter.Enabled=true end
	end)
	task.delay(math.max(0,startAt+duration-workspace:GetServerTimeNow()),function()
		if stormFolder~=folder then return end
		emitter.Enabled=false
		local clouds=stormCloudEmitter
		if clouds and clouds.Parent then
			TweenService:Create(clouds,TweenInfo.new(1.6,Enum.EasingStyle.Sine,Enum.EasingDirection.In),{Rate=0}):Play()
			task.delay(1.7,function() if stormFolder==folder and clouds.Parent then clouds.Enabled=false end end)
		end
		task.delay(math.max(0,startAt+duration+7-workspace:GetServerTimeNow()),function()
			if stormFolder==folder then clearStorm() end
		end)
	end)
end

local function finishTrip()
	if not trip then return end
	trip=nil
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
		local now=workspace:GetServerTimeNow()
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
			local elapsed=now-trip.StartedAt
			local arrivalAt=trip.StartedAt+trip.TravelSeconds
			local snowfallEnd=arrivalAt+trip.SnowSeconds
			if now<arrivalAt then
				trip.Stage="Travel"
				local progress=math.clamp(elapsed/trip.TravelSeconds,0,1)
				local distance=trip.TotalDistance*progress
				if distance<=trip.ArcDistance and trip.ArcDistance>0 then
					routeAngle=trip.StartAngle+trip.Direction*distance/routeRadius
					currentPosition=Vector3.new(math.cos(routeAngle)*routeRadius,-.12,math.sin(routeAngle)*routeRadius)
					direction=Vector3.new(-math.sin(routeAngle)*trip.Direction,0,math.cos(routeAngle)*trip.Direction)
				else
					routeAngle=trip.EndAngle
					local pathProgress=trip.PathDistance>0 and math.clamp((distance-trip.ArcDistance)/trip.PathDistance,0,1) or 1
					currentPosition=trip.ArcEnd:Lerp(trip.Target,pathProgress)
					local flat=Vector3.new(trip.Target.X-trip.ArcEnd.X,0,trip.Target.Z-trip.ArcEnd.Z)
					direction=flat.Magnitude>.001 and flat.Unit or direction
				end
				walking=true
			else
				local saluteElapsed=now-arrivalAt
				if now<snowfallEnd then
					trip.Stage=saluteElapsed<.55 and "Salute" or "Snowfall"
					currentPosition=trip.Target
					direction=trip.Face
					if not trip.SalutePlayed then
						trip.SalutePlayed=true
						if saluteElapsed<.8 then
							local sound=model:FindFirstChild("Santa Ho Ho Ho",true)
							if sound and sound:IsA("Sound") then sound:Play() end
						end
					end
				else
					trip.Stage="Return"
					local returnElapsed=now-snowfallEnd
					local progress=math.clamp(returnElapsed/trip.ReturnSeconds,0,1)
					local distance=trip.TotalDistance*progress
					if distance<trip.PathDistance and trip.PathDistance>0 then
						currentPosition=trip.Target:Lerp(trip.ArcEnd,distance/trip.PathDistance)
						local flat=Vector3.new(trip.ArcEnd.X-trip.Target.X,0,trip.ArcEnd.Z-trip.Target.Z)
						direction=flat.Magnitude>.001 and flat.Unit or trip.Face
					else
						local arcDistance=math.max(0,distance-trip.PathDistance)
						routeAngle=trip.EndAngle-trip.Direction*arcDistance/routeRadius
						currentPosition=Vector3.new(math.cos(routeAngle)*routeRadius,-.12,math.sin(routeAngle)*routeRadius)
						direction=Vector3.new(math.sin(routeAngle)*trip.Direction,0,-math.cos(routeAngle)*trip.Direction)
					end
					walking=progress<1
					if progress>=1 then
						routeAngle=trip.StartAngle
						currentPosition=Vector3.new(math.cos(routeAngle)*routeRadius,-.12,math.sin(routeAngle)*routeRadius)
						finishTrip()
					end
				end
			end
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
		local raise=trip and (trip.Stage=="Salute" or trip.Stage=="Snowfall")
			and math.clamp((now-(trip.StartedAt+trip.TravelSeconds))/.55,0,1) or 0
		currentPosition=groundPosition(currentPosition)
		pose(groundFrame(currentPosition,direction),phase,walking,dt,raise)
	end)
end

local function clear()
	RunService:UnbindFromRenderStep(renderKey)
	clearStorm()
	if model then model:Destroy();model=nil end
	torso=nil;prompt=nil;trip=nil;paused=false;talking=false;saluteBlend=0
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
		local endAngle=routeAngle+difference
		local arcEnd=Vector3.new(math.cos(endAngle)*routeRadius,-.12,math.sin(endAngle)*routeRadius)
		local flatPath=Vector3.new(target.X-arcEnd.X,0,target.Z-arcEnd.Z)
		local arcDistance=math.abs(difference)*routeRadius
		local pathDistance=flatPath.Magnitude
		local startedAt=payload.StartedAt or workspace:GetServerTimeNow()
		local travelSeconds=payload.TravelSeconds or 7
		local snowSeconds=payload.SnowSeconds or 7
		trip={Stage="Travel",JobId=payload.JobId,Target=target,Face=payload.Target.LookVector,Data=payload,
			StartAngle=routeAngle,EndAngle=endAngle,Direction=direction,ArcEnd=arcEnd,
			ArcDistance=arcDistance,PathDistance=pathDistance,TotalDistance=arcDistance+pathDistance,
			StartedAt=startedAt,TravelSeconds=travelSeconds,SnowSeconds=snowSeconds,
			ReturnSeconds=payload.ReturnSeconds or 7}
		makeSnowstorm(payload)
		startSnowfall(startedAt+travelSeconds,snowSeconds)
	elseif payload.Phase=="Error" and trip and payload.JobId==trip.JobId then
		routeAngle=trip.StartAngle
		trip=nil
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
