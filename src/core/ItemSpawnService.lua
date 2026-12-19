-- Generic server scheduler and claim flow for configured world item spawn points.
local Rules=require(script.Parent.ItemSpawnRules)
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")

local Service={}
Service.__index=Service

local function pointCount(world,spawnPointId)
	local count=0
	for _,item in world:GetChildren() do
		if item:GetAttribute("SpawnPointId")==spawnPointId then count+=1 end
	end
	return count
end

local function randomDelay(state)
	return Rules.Delay(state.Config.AverageSeconds,state.Random:NextNumber())
end

local function uprightFrame(position,forward)
	local horizontal=Vector3.new(forward.X,0,forward.Z)
	if horizontal.Magnitude<.001 then horizontal=Vector3.new(0,0,-1) end
	return CFrame.lookAt(position,position+horizontal.Unit,Vector3.yAxis)
end

local function itemSpawnFrame(state,model)
	local attachment=state.Attachment
	local area=attachment.Parent
	local boundsFrame,boundsSize=model:GetBoundingBox()
	local pivot=model:GetPivot()
	local boundsOffset=pivot:PointToObjectSpace(boundsFrame.Position)
	local bottomOffset=boundsOffset.Y-boundsSize.Y/2
	local forward=attachment.WorldCFrame.LookVector
	local function at(position)
		local upright=uprightFrame(position,forward)
		local pivotPosition=position+Vector3.new(0,.12-bottomOffset,0)
			-upright:VectorToWorldSpace(Vector3.new(boundsOffset.X,0,boundsOffset.Z))
		return upright+(pivotPosition-position)
	end

	if area and area:IsA("BasePart") then
		local padding=math.sqrt(boundsSize.X*boundsSize.X+boundsSize.Z*boundsSize.Z)/2+.65
		local params=RaycastParams.new()
		params.FilterType=Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances={area}
		params.IgnoreWater=true
		for _=1,32 do
			local x,z=Rules.AreaOffset(area.Size.X,area.Size.Z,boundsSize.X,boundsSize.Z,
				state.Random:NextNumber(),state.Random:NextNumber(),padding)
			local origin=area.CFrame:PointToWorldSpace(Vector3.new(x,area.Size.Y/2+4,z))
			local hit=workspace:Raycast(origin,-area.CFrame.UpVector*8,params)
			if hit then return at(hit.Position) end
		end
	end

	return at(attachment.WorldPosition)
end

function Service.new(configuration,dependencies)
	assert(type(configuration)=="table" and type(configuration.Points)=="table","Item spawn Points are required")
	assert(type(dependencies)=="table" and type(dependencies.CreateVisual)=="function","CreateVisual is required")
	assert(type(dependencies.Grant)=="function","Grant is required")
	local self=setmetatable({Configuration=configuration,Dependencies=dependencies,States={},Started=false,Heartbeat=nil,Spawned={}},Service)
	for _,point in configuration.Points do
		assert(Rules.ValidPoint(point),"Invalid item spawn point configuration")
		assert(not self.States[point.SpawnPointId],"Duplicate item spawn point id")
		self.States[point.SpawnPointId]={Config=point,NextAt=nil,Attachment=nil,Random=Random.new()}
	end
	return self
end

function Service:_spawn(state,world)
	local point=state.Config
	if not Rules.CanSpawn(pointCount(world,point.SpawnPointId),point.Limit) then return false,"full" end
	local itemId=Rules.ChooseWeighted(point.Items,point.ItemWeights,state.Random:NextNumber())
	local ok,model,root=pcall(self.Dependencies.CreateVisual,itemId,state.Attachment.WorldCFrame)
	if not ok then warn("Item spawn visual failed: "..tostring(model));return false,"failed" end
	if not model or not root or not root:IsA("BasePart") then
		if model then model:Destroy() end
		return false,"failed"
	end
	model:PivotTo(itemSpawnFrame(state,model))
	model:SetAttribute("SpawnPointId",point.SpawnPointId)
	model:SetAttribute("SpawnedItemId",itemId)
	model.Parent=world
	local displayName=self.Dependencies.DisplayName and self.Dependencies.DisplayName(itemId) or tostring(itemId)
	local prompt=Instance.new("ProximityPrompt")
	prompt.Name="ClaimSpawnedItem"
	prompt.ActionText="Claim"
	prompt.ObjectText=displayName
	prompt.HoldDuration=.3
	prompt.MaxActivationDistance=9
	prompt.RequiresLineOfSight=false
	prompt.UIOffset=Vector2.new(76,-18)
	prompt.Parent=root
	local claimed=false
	local claimConnection=prompt.Triggered:Connect(function(player)
		if claimed or not player or player:GetAttribute("ProfileReady")~=true then return end
		local character=player.Character
		local humanoid=character and character:FindFirstChildOfClass("Humanoid")
		local playerRoot=character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health<=0 or not playerRoot or (playerRoot.Position-root.Position).Magnitude>prompt.MaxActivationDistance+2 then return end
		local ok,granted,message=pcall(self.Dependencies.Grant,player,itemId)
		if not ok then warn("Item spawn claim failed: "..tostring(granted));return end
		if type(message)=="string" and message~="" and self.Dependencies.Notify then
			local notified,problem=pcall(self.Dependencies.Notify,player,message)
			if not notified then warn("Item spawn notification failed: "..tostring(problem)) end
		end
		if granted~=true then return end
		claimed=true
		model:Destroy()
	end)
	model.Destroying:Connect(function()
		claimConnection:Disconnect()
		prompt:Destroy()
		self.Spawned[model]=nil
	end)
	self.Spawned[model]=true
	local base=root.CFrame
	local rise=TweenService:Create(root,TweenInfo.new(2.4,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{CFrame=base+Vector3.new(0,.35,0)})
	rise:Play()
	return true
end

function Service:Start(world)
	if self.Started then return end
	assert(world and world:IsA("Instance"),"An item spawn world is required")
	self.Started=true
	self.World=world
	local now=workspace:GetServerTimeNow()
	for id,state in self.States do
		local attachment
		for _,descendant in world:GetDescendants() do
			if descendant:IsA("Attachment") and descendant:GetAttribute("SpawnPointId")==id then attachment=descendant break end
		end
		state.Attachment=attachment
		if not attachment then
			warn("Missing item spawn attachment: "..id)
		else
			state.NextAt=now+Rules.Delay(state.Config.AverageSeconds,state.Random:NextNumber())
			-- Roll once per point on startup. The regular arrival timer remains independent.
			if Rules.BootSpawn(state.Config.BootSpawnChance,state.Random:NextNumber()) then
				self:_spawn(state,world)
			end
		end
	end
	self.Heartbeat=RunService.Heartbeat:Connect(function()
		local tick=workspace:GetServerTimeNow()
		for _,state in self.States do
			if state.Attachment and tick>=state.NextAt then
				self:_spawn(state,world)
				state.NextAt=tick+randomDelay(state)
			end
		end
	end)
end

-- Admin and event tools can request one immediate attempt at every configured point.
-- Scheduled next-arrival times stay unchanged, and a full point is skipped.
function Service:ForceSpawnAll()
	if not self.Started or not self.World then return nil end
	return Rules.ForceSpawn(self.Configuration.Points,
		function(id)
			local state=self.States[id]
			if not state or not state.Attachment then return nil end
			return pointCount(self.World,id)
		end,
		function(point)
			return self:_spawn(self.States[point.SpawnPointId],self.World)==true
		end)
end

function Service:Stop()
	if self.Heartbeat then self.Heartbeat:Disconnect();self.Heartbeat=nil end
	for model in table.clone(self.Spawned) do model:Destroy() end
	self.World=nil
	self.Started=false
end

return Service
