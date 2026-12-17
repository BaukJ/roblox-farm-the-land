local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local Model=require(Shared.FarmerModel)
local Catalog=require(Shared.FarmerCatalog)
local Journey=require(Shared.FarmerJourney)
local Config=require(Shared.FarmerPerformance)
local HttpService=game:GetService("HttpService")
local settings=Config.Rendering
local player=game:GetService("Players").LocalPlayer
local known={}
local farmers={}
local pooled={}
local pooledCount=0
local ordered={}
local dirty=true
local scanIndex=1
local scanActive=false
local scanCandidates={}
local scanElapsed=0
local scanPosition=Vector3.zero
local fullRendered=0
local rendered=0
local animationUpdates=0
local transformWrites=0
local debugElapsed=0
local debugFrameSamples=0
local debugAnimationSamples=0
local debugTransformSamples=0
local debugFrameSeconds=0

local function poolFor(id)
	local list=pooled[id]
	if not list then list={};pooled[id]=list end
	return list
end

local function release(marker)
	local farmer=farmers[marker]
	if not farmer then return end
	farmers[marker]=nil
	local model=farmer.Rig.Model
	model.Parent=nil
	local list=poolFor(farmer.Type)
	if #list<settings.PoolPerType and pooledCount<settings.MaxPool then
		table.insert(list,farmer.Rig)
		pooledCount+=1
	else
		model:Destroy()
	end
end

local function remove(marker)
	local data=known[marker]
	if data and data.JourneyConnection then data.JourneyConnection:Disconnect() end
	known[marker]=nil
	dirty=true
	release(marker)
end

local function updateJourney(marker,data)
	local raw=marker:GetAttribute("Journey")
	if raw==data.JourneyRaw then return end
	data.JourneyRaw=raw
	data.Journey=nil
	data.JourneyStartedAt=nil
	data.JourneySpeed=nil
	if type(raw)=="string" then
		local ok,encoded=pcall(HttpService.JSONDecode,HttpService,raw)
		if ok and type(encoded)=="table" and type(encoded.p)=="table"
			and type(encoded.t)=="number" and type(encoded.v)=="number" then
			local decodedOk,route=pcall(Journey.Decode,encoded)
			if decodedOk then
				data.Journey=route
				data.JourneyStartedAt=encoded.t
				data.JourneySpeed=encoded.v
			end
		end
	end
end

local function add(marker)
	if not marker:IsA("BasePart") or known[marker] then return end
	local offer=Catalog.ById[marker:GetAttribute("FarmerType")]
	if not offer then return end
	local data={Offer=offer,Owner=marker:GetAttribute("FarmOwner")}
	known[marker]=data
	updateJourney(marker,data)
	data.JourneyConnection=marker:GetAttributeChangedSignal("Journey"):Connect(function()
		if known[marker]==data then updateJourney(marker,data) end
	end)
	dirty=true
end

local function checkout(offer,frame)
	local list=poolFor(offer.Id)
	local rig=table.remove(list)
	if rig then pooledCount-=1 else rig=Model.Create(offer) end
	Model.Reset(rig,frame)
	rig.Model.Parent=workspace
	return rig
end

local addedConnection=CollectionService:GetInstanceAddedSignal(Model.Tag):Connect(add)
local removedConnection=CollectionService:GetInstanceRemovedSignal(Model.Tag):Connect(remove)
for _,marker in CollectionService:GetTagged(Model.Tag) do add(marker) end

local function refreshKnown()
	table.clear(ordered)
	for marker in known do
		if marker.Parent then
			table.insert(ordered,marker)
		else
			local data=known[marker]
			if data and data.JourneyConnection then data.JourneyConnection:Disconnect() end
			known[marker]=nil
		end
	end
	scanIndex=1
	dirty=false
	scanActive=true
	table.clear(scanCandidates)
end

local function journeyFrame(marker,data)
	local route=data and data.Journey
	if not route or type(data.JourneyStartedAt)~="number" or type(data.JourneySpeed)~="number" then return marker.CFrame end
	local point,facing,_,arrived=Journey.At(route,workspace:GetServerTimeNow()-data.JourneyStartedAt,data.JourneySpeed)
	if arrived then return CFrame.lookAt(Vector3.new(point[1],point[2],point[3]),Vector3.new(point[1]+facing[1],point[2],point[3]+facing[3])) end
	local position=Vector3.new(point[1],point[2],point[3])
	local direction=Vector3.new(facing[1],0,facing[3])
	if direction.Magnitude<.001 then direction=marker.CFrame.LookVector end
	return CFrame.lookAt(position,position+direction)
end

local function isVisible(camera,position)
	local point,onScreen=camera:WorldToViewportPoint(position)
	return onScreen and point.Z>0
end

local function animationLevel(farmer,distance,allowFull)
	local margin=settings.LodHysteresis
	local level=farmer.Level
	if not level then
		level=distance<=settings.FullDistance and allowFull and "Full"
			or distance<=settings.NearDistance and "Near"
			or distance<=settings.MidDistance and "Mid" or "Far"
	elseif level=="Full" then
		if not allowFull or distance>settings.FullDistance+margin then level="Near" end
	elseif level=="Near" then
		if allowFull and distance<settings.FullDistance-margin then level="Full"
		elseif distance>settings.NearDistance+margin then level="Mid" end
	elseif level=="Mid" then
		if distance<settings.NearDistance-margin then level="Near"
		elseif distance>settings.MidDistance+margin then level="Far" end
	elseif distance<settings.MidDistance-margin then level="Mid" end
	farmer.Level=level
	return level
end

local function applyBudget()
	table.sort(scanCandidates,function(a,b)
		if a.Visible~=b.Visible then return a.Visible end
		if a.Owner~=b.Owner then return a.Owner end
		if a.DistanceSquared~=b.DistanceSquared then return a.DistanceSquared<b.DistanceSquared end
		return a.Type<b.Type
	end)
	local wanted={}
	local full=0
	for index,candidate in scanCandidates do
		if index>settings.MaxRendered then break end
		local marker=candidate.Marker
		local farmer=farmers[marker]
		if not farmer then
			local initial=candidate.Frame
			local data=known[marker]
			farmer={Rig=checkout(candidate.Offer,initial),Frame=initial,Goal=initial,Phase=0,Gait=0,Speed=candidate.Offer.Speed,
				Idle=0,Type=candidate.Type,Owner=candidate.Owner,RenderAccum=0}
			if data then
				farmer.Journey=data.Journey
				farmer.JourneyStartedAt=data.JourneyStartedAt
				farmer.JourneySpeed=data.JourneySpeed
			end
			farmers[marker]=farmer
		end
		farmer.Frame=candidate.Frame
		farmer.Goal=candidate.Frame
		wanted[marker]=true
		farmer.Distance=math.sqrt(candidate.DistanceSquared)
		farmer.OnScreen=candidate.Visible
		if index<=settings.MaxFullDetail then full+=1;farmer.FullDetail=true else farmer.FullDetail=false end
		local level=animationLevel(farmer,farmer.Distance,farmer.FullDetail)
		farmer.AnimationHz=level=="Full" and settings.FullAnimationHz
			or level=="Near" and settings.NearAnimationHz
			or level=="Mid" and settings.MidAnimationHz or settings.FarAnimationHz
	end
	for marker in farmers do if not wanted[marker] then release(marker) end end
	fullRendered=full
	rendered=math.min(#scanCandidates,settings.MaxRendered)
end

local function startScan(cameraPosition)
	scanPosition=cameraPosition
	scanIndex=1
	scanActive=true
	table.clear(scanCandidates)
end

local function checkOne(marker)
	local data=known[marker]
	if not data or not marker.Parent then return end
	local old=farmers[marker]
	local frame=journeyFrame(marker,data)
	local delta=frame.Position-scanPosition
	local squared=delta:Dot(delta)
	local limit=old and settings.ExitDistance or settings.EnterDistance
	if squared>limit*limit then return end
	table.insert(scanCandidates,{Marker=marker,Offer=data.Offer,Type=data.Offer.Id,Owner=data.Owner==player.UserId,
		DistanceSquared=squared,Frame=frame,Visible=isVisible(workspace.CurrentCamera,frame.Position)})
end

local function updateFarmer(marker,farmer,dt,instrument)
	farmer.RenderAccum+=dt
	local interval=1/math.max(1,farmer.AnimationHz)
	if farmer.RenderAccum<interval then return end
	local elapsed=farmer.RenderAccum
	farmer.RenderAccum=0
	local data=known[marker]
	if not data then return end
	local goal=journeyFrame(marker,data)
	farmer.Journey=data.Journey
	farmer.JourneyStartedAt=data.JourneyStartedAt
	farmer.JourneySpeed=data.JourneySpeed
	if (goal.Position-farmer.Goal.Position).Magnitude>.001 then farmer.Idle=0 else farmer.Idle+=elapsed end
	farmer.Goal=goal
	local carrying=marker:GetAttribute("Carrying")==true
	local bagCount=marker:GetAttribute("BagCount") or 0
	if carrying~=farmer.Carry or bagCount~=farmer.BagCount then
		farmer.Carry=carrying
		farmer.BagCount=bagCount
		Model.Carry(farmer.Rig,carrying,bagCount)
	end
	local frame=farmer.Frame:Lerp(goal,1-math.exp(-18*elapsed))
	farmer.Frame=frame
	local speed=farmer.Speed*(carrying and .5 or 1)
	local moving=farmer.Journey~=nil
	farmer.Gait+=((moving and 1 or 0)-farmer.Gait)*(1-math.exp(-14*elapsed))
	if farmer.Gait<.002 then farmer.Gait=0 end
	if moving or farmer.Gait>0 or (frame.Position-goal.Position).Magnitude>.018 then
		farmer.Phase=moving and ((workspace:GetServerTimeNow()-farmer.JourneyStartedAt)*math.pi*2*math.clamp(1.05+speed*.052,1.2,2.35))%(2*math.pi) or farmer.Phase
		local changed=Model.Pose(farmer.Rig,frame,farmer.Phase,farmer.Gait,carrying)
		if instrument and changed then
			animationUpdates+=1
			transformWrites+=farmer.Rig.PartCount+#farmer.Rig.Limbs*2
		end
	end
end

local renderConnection=RunService.PreRender:Connect(function(dt)
	local instrument=Config.Debug.Enabled
	local frameStarted=instrument and os.clock() or nil
	if instrument then animationUpdates=0;transformWrites=0 end
	local camera=workspace.CurrentCamera
	if not camera then return end
	if dirty then refreshKnown() end
	scanElapsed+=dt
	if not scanActive and scanElapsed>=settings.CheckInterval then
		scanElapsed%=settings.CheckInterval
		startScan(camera.CFrame.Position)
	end
	if scanActive then
		local last=math.min(#ordered,scanIndex+settings.ChecksPerFrame-1)
		for index=scanIndex,last do checkOne(ordered[index]) end
		scanIndex=last+1
		if scanIndex>#ordered then scanActive=false;applyBudget() end
	end
	for marker,farmer in farmers do updateFarmer(marker,farmer,dt,instrument) end
	if instrument then
		debugElapsed+=dt
		debugFrameSamples+=1
		debugAnimationSamples+=animationUpdates
		debugTransformSamples+=transformWrites
		debugFrameSeconds+=os.clock()-frameStarted
		if debugElapsed>=.5 then
			debugElapsed=0
			local levels={Full=0,Near=0,Mid=0,Far=0}
			for _,farmer in farmers do
				local bucket=farmer.Distance<=settings.FullDistance and farmer.FullDetail and "Full"
					or farmer.Distance<=settings.NearDistance and "Near"
					or farmer.Distance<=settings.MidDistance and "Mid" or "Far"
				levels[bucket]+=1
			end
			local samples=math.max(1,debugFrameSamples)
			local frameMilliseconds=debugFrameSeconds/samples*1000
			Config.Debug.Client={Known=#ordered,Rendered=rendered,Full=fullRendered,Pooled=pooledCount,LOD=levels,
				AnimationUpdates=debugAnimationSamples/samples,TransformWrites=debugTransformSamples/samples,FrameSeconds=frameMilliseconds/1000}
			player:SetAttribute("FarmerDebugKnown",#ordered)
			player:SetAttribute("FarmerDebugRendered",rendered)
			player:SetAttribute("FarmerDebugFull",fullRendered)
			player:SetAttribute("FarmerDebugPooled",pooledCount)
			player:SetAttribute("FarmerDebugAnimationsPerFrame",debugAnimationSamples/samples)
			player:SetAttribute("FarmerDebugTransformsPerFrame",debugTransformSamples/samples)
			player:SetAttribute("FarmerDebugFrameMilliseconds",frameMilliseconds)
			for level,count in levels do player:SetAttribute("FarmerDebugLOD_"..level,count) end
			debugFrameSamples,debugAnimationSamples,debugTransformSamples,debugFrameSeconds=0,0,0,0
		end
	end
end)

script.Destroying:Connect(function()
	addedConnection:Disconnect()
	removedConnection:Disconnect()
	renderConnection:Disconnect()
	for marker in farmers do release(marker) end
	for _,list in pooled do for _,rig in list do rig.Model:Destroy() end end
	table.clear(pooled)
	table.clear(known)
	table.clear(ordered)
	pooledCount=0
end)
