local Shared=game.ReplicatedStorage.Mining
local Catalog=require(Shared.FarmerCatalog)
local Plots=require(Shared.FarmPlots)
local groundProbe=math.max(2,Plots.Rise(#Plots.Terraces)+.2)
local Visual=require(script.Parent.FarmVisuals)
local Workers={}
local boardFrame=require(script.Parent.FarmMarket).LeaderboardPlacement({CFrame=CFrame,Vector3=Vector3})
local leaderboardZ=boardFrame.Position.Z

local function workerModel(runtime,definition)
	local model=Instance.new("Model")
	model.Name=definition.Name
	model:SetAttribute("FarmOwner",runtime.Owner.UserId)
	local tint=Color3.fromHex(definition.Color)
	local skin=Color3.fromHex("D4A477")
	local boot=Color3.fromHex("58473B")
	local straw=Color3.fromHex("D8BA70")
	local function block(name,size,x,y,z,color)
		local part=Instance.new("Part")
		part.Name=name
		part.Size=size
		part.CFrame=CFrame.new(x,y,z)
		part.Color=color
		part.Anchored=true
		part.CanCollide=false
		part.CanQuery=false
		part.CanTouch=false
		part.Parent=model
		return part
	end
	model.PrimaryPart=block("Root",Vector3.one*.2,0,0,0,boot)
	model.PrimaryPart.Transparency=1
	block("Shirt",Vector3.new(1.1,1.05,.63),0,1.52,0,tint)
	block("Head",Vector3.new(.65,.65,.61),0,2.33,0,skin)
	block("Hat brim",Vector3.new(1.05,.12,.89),0,2.64,0,straw)
	block("Hat crown",Vector3.new(.68,.26,.6),0,2.8,0,straw)
	for _,x in {-.67,.67} do block("Arm",Vector3.new(.28,.87,.32),x,1.48,0,skin) end
	for _,x in {-.29,.29} do block(x<0 and "LeftLeg" or "RightLeg",Vector3.new(.43,.98,.49),x,.5,0,boot) end
	block("Produce sack",Vector3.new(.61,.63,.43),.42,1.29,.47,straw).Transparency=1
	model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
	return model
end

local function hide(worker)
	if worker.Model then worker.Model:Destroy();worker.Model=nil end
	worker.Position=nil
	worker.Route=nil
	worker.Target=nil
	worker.Stop="Home"
end

function Workers.Remove(runtime,id)
	local worker=runtime.Workers[id]
	if not worker then return end
	hide(worker)
	runtime.Workers[id]=nil
end

function Workers.Clear(runtime)
	for _,worker in runtime.Workers do hide(worker) end
	table.clear(runtime.Workers)
end

local function farmPath(runtime,id)
	local tile=Plots.Tiles[id]
	local position=Visual.Position(runtime,id)
	local path={}
	local function via(row,x)
		table.insert(path,Visual.Position(runtime,Plots.Index[row..":"..x]))
	end
	local column=0
	if tile.Row>Plots.CenterLastRow or (tile.Row>=Plots.CenterFirstRow and math.abs(tile.X)>1) then
		column=tile.X<0 and -2 or 2
		local approachRow=Plots.CenterFirstRow-1
		via(approachRow,0)
		via(approachRow,column)
	end
	via(tile.Row,column)
	table.insert(path,position)
	return path
end

local function startRoute(runtime,worker,stop,target)
	local map=runtime.Map
	local home=map.FarmerHome.Position
	local exit=map.FarmerExit.Position
	local sell=map.SellShop.Position
	local landing=runtime.Folder["Entry landing"].CFrame
	-- The two side entrances share an axis with the rest benches.
	local benchOffset=math.abs(landing.LookVector.X)>.99 and 6 or 0
	local approach=landing:PointToWorldSpace(Vector3.new(benchOffset,1,-24))
	local hub=map.FarmerHub.Position
	local stairs=map.FarmerStairs.Position
	local servingMarket=worker.Stop=="Sell" or stop=="Sell"
	local side=approach.X<0 and -1 or 1
	local sellFront=Vector3.new(sell.X,hub.Y,sell.Z-1.5)
	-- A north entrance can take the east rim straight to Sell.
	if servingMarket and approach.Z<leaderboardZ then side=1 end
	local sideFront=Vector3.new(hub.X+side*10.5,hub.Y,hub.Z)
	local sideBack=Vector3.new(sideFront.X,hub.Y,hub.Z-24)
	local boardBypass=Vector3.new(sideFront.X,hub.Y,leaderboardZ-2.5)
	local bypass=approach.Z<leaderboardZ and math.abs(approach.X)<math.abs(boardBypass.X)
	local route={}
	-- Only trips to the Farmers doorway need the center stair landing.
	local function marketPath()
		local path={approach}
		if bypass then table.insert(path,boardBypass) end
		if approach.Z<sideBack.Z then table.insert(path,sideBack) end
		if approach.Z<hub.Z and (not servingMarket or side<0 or approach.Z>=sideBack.Z) then
			table.insert(path,sideFront)
		end
		return path
	end
	if worker.Stop=="Home" then
		if not worker.Model then
			worker.Model=workerModel(runtime,worker.Definition)
			worker.Position=home
			worker.Model:PivotTo(CFrame.new(home))
			worker.Model.Parent=map
		end
		table.insert(route,exit)
		table.insert(route,stairs)
	elseif worker.Stop=="Plot" then
		local path=farmPath(runtime,worker.LastPlot)
		for i=#path-1,1,-1 do table.insert(route,path[i]) end
		table.insert(route,landing:PointToWorldSpace(Vector3.new(0,1,0)))
		for _,point in marketPath() do table.insert(route,point) end
	end
	if worker.Stop=="Home" or stop=="Home" then table.insert(route,hub) end
	if stop=="Plot" then
		local path=marketPath()
		for i=#path,1,-1 do table.insert(route,path[i]) end
		table.insert(route,landing:PointToWorldSpace(Vector3.new(0,1,0)))
		for _,point in farmPath(runtime,target) do table.insert(route,point) end
	elseif stop=="Sell" then
		table.insert(route,sellFront)
	else
		table.insert(route,stairs)
		table.insert(route,exit)
		table.insert(route,home)
	end
	worker.Route=route
	worker.Index=1
	worker.Destination=stop
	worker.Target=target
	worker.Model["Produce sack"].Transparency=stop=="Sell" and 0 or 1
end

local function walk(runtime,worker,dt)
	local speed=worker.Definition.Speed
	if worker.Destination=="Sell" then speed*=.5 end
	local budget=speed*dt
	while worker.Index<=#worker.Route do
		local point=worker.Route[worker.Index]
		local current=worker.Position
		local delta=Vector3.new(point.X-current.X,0,point.Z-current.Z)
		local travel=math.min(budget,delta.Magnitude)
		if travel>.001 then
			local flat=current+delta.Unit*travel
			local hit=workspace:Raycast(flat+Vector3.yAxis*groundProbe,-Vector3.yAxis*9,runtime.WorkerRay)
			local y=hit and hit.Position.Y or current.Y
			worker.Position=Vector3.new(flat.X,y,flat.Z)
			local frame=CFrame.lookAt(worker.Position,worker.Position+delta.Unit)
			worker.Model:PivotTo(frame)
			worker.Stride=(worker.Stride or 0)+travel*3
			local stride=math.sin(worker.Stride)*.46
			worker.Model.LeftLeg.CFrame=frame*CFrame.new(-.29,.5,0)*CFrame.Angles(stride,0,0)
			worker.Model.RightLeg.CFrame=frame*CFrame.new(.29,.5,0)*CFrame.Angles(-stride,0,0)
		end
		if travel+.001<delta.Magnitude then return false end
		worker.Index+=1
		budget-=travel
	end
	worker.Stop=worker.Destination
	if worker.Stop=="Plot" then worker.LastPlot=worker.Target end
	worker.Route=nil
	return true
end

local function roster(runtime)
	-- Finish claimed harvests and pending sales before replacing a worker.
	local data=runtime.Data
	local available=Catalog.Active(data.Farmers)
	local active,selected={},{}
	local limit=1+data.FarmerRank
	for _,hire in available do
		local worker=runtime.Workers[hire.Key]
		if data.FarmerSales[hire.Key] or worker and worker.Target then
			table.insert(active,hire)
			selected[hire.Key]=true
			if #active>=limit then break end
		end
	end
	for _,hire in available do
		if #active>=limit then break end
		if not selected[hire.Key] then
			table.insert(active,hire)
			selected[hire.Key]=true
		end
	end
	table.sort(active,function(a,b)
		if a.Definition.Speed==b.Definition.Speed then return a.Key<b.Key end
		return a.Definition.Speed>b.Definition.Speed
	end)
	return active,selected
end

function Workers.Step(runtime,dt,now,find,harvest,sell)
	if not runtime.Map:FindFirstChild("FarmerHub") then return end
	if not runtime.WorkerRay then
		local ray=RaycastParams.new()
		ray.FilterType=Enum.RaycastFilterType.Include
		ray.FilterDescendantsInstances={runtime.Map}
		ray.RespectCanCollide=true
		runtime.WorkerRay=ray
	end
	for id,worker in runtime.Workers do
		if worker.Route and walk(runtime,worker,dt) then
			if worker.Stop=="Plot" then
				harvest(runtime,id,worker.Target,now)
				worker.Target=nil
			elseif worker.Stop=="Sell" then
				sell(runtime,id)
			else
				hide(worker)
			end
		end
	end
	-- Resolve arrivals before handing out new claims in speed order.
	local active,selected=roster(runtime)
	for id in runtime.Workers do
		if not selected[id] then Workers.Remove(runtime,id) end
	end
	for _,hire in active do
		local id=hire.Key
		local definition=hire.Definition
		local worker=runtime.Workers[id]
		if not worker then
			worker={Definition=definition,Stop="Home"}
			runtime.Workers[id]=worker
		end
		if worker.Route then continue end
		if runtime.Data.FarmerSales[id] then
			startRoute(runtime,worker,"Sell")
		else
			local target=find(runtime,now)
			if target then startRoute(runtime,worker,"Plot",target)
			elseif worker.Stop~="Home" then startRoute(runtime,worker,"Home") end
		end
	end
end

return Workers
