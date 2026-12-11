local Players=game:GetService("Players")
local RunService=game:GetService("RunService")

local player=Players.LocalPlayer
local renderKey="FarmSanta_"..player.UserId
local sourceModel
local visualModel
local sourceTorso
local visualTorso
local savedParts={}
local savedDecals={}
local savedPrompts={}
local sourceSound
local soundConnection
local ancestryConnection
local previousFrame
local targetFrame
local sampleAt=0
local sampleInterval=1/20
local saluteBlend=0
local limbs={}
local heldFrame
local wasNear=false
local releaseFrame
local releaseAt=0

local function restoreSource()
	for part,transparency in savedParts do
		if part.Parent then part.LocalTransparencyModifier=transparency end
	end
	for decal,transparency in savedDecals do
		if decal.Parent then decal.Transparency=transparency end
	end
	for prompt,enabled in savedPrompts do
		if prompt.Parent then prompt.Enabled=enabled end
	end
	if sourceSound and sourceSound.Parent then sourceSound.Volume=sourceSound:GetAttribute("FarmSantaSavedVolume") or .8 end
end

local function clear()
	RunService:UnbindFromRenderStep(renderKey)
	if soundConnection then soundConnection:Disconnect();soundConnection=nil end
	if ancestryConnection then ancestryConnection:Disconnect();ancestryConnection=nil end
	if visualModel then visualModel:Destroy();visualModel=nil end
	restoreSource()
	sourceModel=nil;sourceTorso=nil;visualTorso=nil;sourceSound=nil
	previousFrame=nil;targetFrame=nil;saluteBlend=0;heldFrame=nil;wasNear=false;releaseFrame=nil;table.clear(limbs)
	table.clear(savedParts);table.clear(savedDecals);table.clear(savedPrompts)
end

local function hideSource(model)
	for _,item in model:GetDescendants() do
		if item:IsA("BasePart") then
			savedParts[item]=item.LocalTransparencyModifier
			item.LocalTransparencyModifier=1
		elseif item:IsA("Decal") or item:IsA("Texture") then
			savedDecals[item]=item.Transparency
			item.Transparency=1
		elseif item:IsA("ProximityPrompt") then
			savedPrompts[item]=item.Enabled
			item.Enabled=false
		end
	end
	local sound=model:FindFirstChild("Santa Ho Ho Ho",true)
	if sound and sound:IsA("Sound") then
		sourceSound=sound
		sound:SetAttribute("FarmSantaSavedVolume",sound.Volume)
		sound.Volume=0
	end
end

local function bindModel(model)
	if sourceModel==model or not model:IsA("Model") or not model:IsDescendantOf(workspace) then return end
	clear()
	local torso=model:FindFirstChild("Torso")
	if not torso or not torso:IsA("BasePart") then return end
	local clone=model:Clone()
	local cloneTorso=clone:FindFirstChild("Torso")
	if not cloneTorso then clone:Destroy();return end
	clone.Name="Local Farm Santa"
	clone.PrimaryPart=cloneTorso
	for _,item in clone:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored=true;item.CanCollide=false;item.CanTouch=false;item.CanQuery=false
		elseif item:IsA("ProximityPrompt") then
			item.Enabled=false
		end
	end
	clone.Parent=workspace
	sourceModel=model;sourceTorso=torso;visualModel=clone;visualTorso=cloneTorso
	local initial=torso.CFrame
	for _,entry in {{"Left Arm",-1,true},{"Right Arm",1,true},{"Left Leg",-1,false},{"Right Leg",1,false}} do
		local part=clone:FindFirstChild(entry[1])
		if part and part:IsA("BasePart") then
			local isArm=entry[3]
			local joint=Vector3.new(entry[2]*(isArm and torso.Size.X/2 or torso.Size.X/4),isArm and torso.Size.Y/4 or -torso.Size.Y/2,0)
			local relative=initial:ToObjectSpace(part.CFrame)
			limbs[part]={Joint=joint,Offset=CFrame.new(joint):ToObjectSpace(relative),Sign=entry[2],Arm=isArm}
		end
	end
	hideSource(model)
	local cloneSound=clone:FindFirstChild("Santa Ho Ho Ho",true)
	if sourceSound and cloneSound and cloneSound:IsA("Sound") then
		soundConnection=sourceSound.Played:Connect(function()
			if cloneSound.Parent then cloneSound:Play() end
		end)
	end
	local clonePrompt=clone:FindFirstChild("TalkToSanta",true)
	if clonePrompt and clonePrompt:IsA("ProximityPrompt") then
		clonePrompt.ActionText="Talk"
		clonePrompt.MaxActivationDistance=10
		clonePrompt.Enabled=true
		clonePrompt.Triggered:Connect(function()
			game.ReplicatedStorage.Mining.GameRequest:FireServer("SantaFarmTalk")
		end)
	end
	previousFrame=torso.CFrame;targetFrame=previousFrame;sampleAt=os.clock()
	ancestryConnection=model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(workspace) then clear() end
	end)
	RunService:BindToRenderStep(renderKey,Enum.RenderPriority.Character.Value+1,function(dt)
		if not sourceModel or not sourceModel:IsDescendantOf(workspace) or not sourceTorso.Parent or not visualModel.Parent then return end
		local now=os.clock()
		local received=sourceTorso.CFrame
		if received~=targetFrame then
			local gap=math.clamp(now-sampleAt,1/60,.18)
			sampleInterval=math.clamp(sampleInterval*.7+gap*.3,1/60,.18)
			previousFrame=targetFrame;targetFrame=received;sampleAt=now
		end
		local alpha=math.clamp((now-sampleAt)/sampleInterval,0,1)
		local rootFrame=previousFrame:Lerp(targetFrame,alpha)
		local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local proximityFrame=(wasNear and heldFrame) or rootFrame
		local distance=root and (root.Position-proximityFrame.Position).Magnitude or math.huge
		local working=sourceModel:GetAttribute("SantaWorking")==true
		local near=not working and (distance<=12 or (wasNear and distance<=16))
		if near and not wasNear then heldFrame=rootFrame;releaseFrame=nil end
		if not near and wasNear then releaseFrame=heldFrame;releaseAt=now end
		if near and heldFrame then
			rootFrame=heldFrame
		elseif releaseFrame then
			local release=math.clamp((now-releaseAt)/.45,0,1)
			rootFrame=releaseFrame:Lerp(rootFrame,release*release*(3-2*release))
			if release>=1 then releaseFrame=nil;heldFrame=nil end
		end
		wasNear=near
		local saluting=sourceModel:GetAttribute("SantaSaluting")==true
		local sampleAge=now-sampleAt
		local moving=(targetFrame.Position-previousFrame.Position).Magnitude>.04 and sampleAge<=sampleInterval*1.5
		local walking=moving and not near and not working and not saluting
		local targetSalute=saluting and 1 or 0
		saluteBlend+= (targetSalute-saluteBlend)*math.min(1,dt*7)
		local phase=now*math.pi*3.6
		local stride=walking and math.sin(phase)*.5 or 0
		local bob=walking and math.abs(math.sin(phase))*.055 or 0
		local torsoFrame=rootFrame*CFrame.new(0,bob,0)
		visualModel:PivotTo(torsoFrame)
		for part,limb in limbs do
			local angle
			if limb.Arm then
				local swing=walking and -limb.Sign*stride*.55 or 0
				local lift=-limb.Sign*1.92*saluteBlend
				angle=CFrame.Angles(swing,0,lift)
			else
				angle=CFrame.Angles(stride*limb.Sign,0,0)
			end
			part.CFrame=torsoFrame*CFrame.new(limb.Joint)*angle*limb.Offset
		end
	end)
end

local function findSanta()
	local map=workspace:FindFirstChild("MiningValley")
	local model=map and map:FindFirstChild("Farm Santa")
	if model and model:IsA("Model") then bindModel(model) end
end

workspace.DescendantAdded:Connect(function(item)
	if item.Name=="Farm Santa" and item:IsA("Model") then bindModel(item) end
end)
findSanta()
task.spawn(function()
	while not sourceModel do
		task.wait(.5)
		findSanta()
	end
end)
