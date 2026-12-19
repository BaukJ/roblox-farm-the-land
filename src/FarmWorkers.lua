local Shared=game.ReplicatedStorage.Mining
local Catalog=require(Shared.FarmerCatalog)
local Plots=require(Shared.FarmPlots)
local Journey=require(Shared.FarmerJourney)
local Routes=require(script.Parent.FarmWorkerRoutes)
local Config=require(Shared.Config)
local HttpService=game:GetService("HttpService")
local groundProbe=2.2
local Visual=require(script.Parent.FarmVisuals)
local Workers={}
local function speedFor(runtime,worker)
	local lights=workspace:GetServerTimeNow()<(runtime.Data.ChristmasLightsUntil or 0)
		and Config.ChristmasLights[runtime.Data.ChristmasLights]
	return worker.Definition.Speed*(worker.Destination=="Sell" and .5 or 1)*(lights and lights.SpeedMultiplier or 1)
end
local boardFrame=require(script.Parent.FarmMarket).LeaderboardPlacement({CFrame=CFrame,Vector3=Vector3})
local leaderboardZ=boardFrame.Position.Z

local function workerMarker(runtime,definition,home)
	local marker=Instance.new("Part")
	marker.Name=definition.Name
	marker.Size=Vector3.one*.2
	marker.Anchored=true
	marker.CanCollide=false
	marker.CanQuery=false
	marker.CanTouch=false
	marker.Transparency=1
	marker.CFrame=CFrame.new(home)
	marker:SetAttribute("FarmOwner",runtime.Owner.UserId)
	marker:SetAttribute("FarmerType",definition.Id)
	marker:AddTag("FarmWorker")
	marker.Parent=runtime.Map
	return marker
end

local function hide(worker,runtime,id)
	if runtime and id then
		if runtime.CancelWorker then runtime.CancelWorker(id) end
		if runtime.CancelWorkerPause then runtime.CancelWorkerPause(id) end
		if worker.Target and runtime.ReleaseFarmerPlot then runtime.ReleaseFarmerPlot(worker.Target,id) end
	end
	worker.JourneyRevision=(worker.JourneyRevision or 0)+1
	if worker.Marker then worker.Marker:Destroy();worker.Marker=nil end
	worker.Position=nil
	worker.Route=nil
	worker.Journey=nil
	worker.ArrivalAt=nil
	worker.PauseUntil=nil
	worker.Target=nil
	worker.Stop="Home"
	worker.Destination=nil
	worker.RouteOrigin=nil
	worker.RouteOriginStop=nil
	worker.ReturningToPool=nil
	worker.RouteRejected=nil
	worker.FarmPathStart=nil
	worker.RouteHistory=nil
end

function Workers.Remove(runtime,id)
	local worker=runtime.Workers[id]
	if not worker then return end
	hide(worker,runtime,id)
	runtime.Workers[id]=nil
end

function Workers.Clear(runtime)
	for id,worker in runtime.Workers do hide(worker,runtime,id) end
	table.clear(runtime.Workers)
	table.clear(runtime.ReservedPlots or {})
	runtime.WorkerRoster=nil
end

local function farmPath(runtime,id)
	local cache=runtime.WorkerPathCache
	local cached=cache and cache[id]
	if cached then runtime.RouteCacheHits=(runtime.RouteCacheHits or 0)+1;return cached end
	runtime.RouteCacheMisses=(runtime.RouteCacheMisses or 0)+1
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
	if cache then cache[id]=path end
	return path
end

local function stairPath(map,ascending)
	local market=map:FindFirstChild("Octagonal Market")
	local stairs=market and market:FindFirstChild("Farmers")
	if not stairs then return {} end
	local path={}
	local first,last,increment=ascending and 8 or 1,ascending and 1 or 8,ascending and -1 or 1
	local x=map.FarmerStairs.Position.X
	for index=first,last,increment do
		local tread=stairs:FindFirstChild("Farmers stair "..index)
		if tread and tread:IsA("BasePart") then
			table.insert(path,Vector3.new(x,tread.Position.Y+tread.Size.Y/2,tread.Position.Z))
		end
	end
	return path
end

local function coordinates(point)
	return {point.X,point.Y,point.Z}
end

local function groundPosition(runtime,position)
	if not runtime.WorkerRay then
		local ray=RaycastParams.new()
		ray.FilterType=Enum.RaycastFilterType.Include
		ray.FilterDescendantsInstances={runtime.Map}
		ray.RespectCanCollide=true
		runtime.WorkerRay=ray

		local plotRay=RaycastParams.new()
		plotRay.FilterType=Enum.RaycastFilterType.Include
		plotRay.RespectCanCollide=true
		local surfaces={}
		for _,item in runtime.Folder:GetDescendants() do
			if item:IsA("BasePart") and item:GetAttribute("PlotTop") then
				table.insert(surfaces,item)
			end
		end
		plotRay.FilterDescendantsInstances=surfaces
		runtime.WorkerPlotRay=plotRay
		runtime.WorkerPlotMinY=math.huge
		runtime.WorkerPlotMaxY=-math.huge
		for _,surface in surfaces do
			local top=surface.Position.Y+surface.Size.Y/2
			runtime.WorkerPlotMinY=math.min(runtime.WorkerPlotMinY,top)
			runtime.WorkerPlotMaxY=math.max(runtime.WorkerPlotMaxY,top)
		end
	end

	local farmFrame=runtime.Folder:GetAttribute("FarmFrame")
	local farmPosition=farmFrame:PointToObjectSpace(position)
	local firstPlotZ=Plots.EntryZ
	local lastPlotZ=firstPlotZ+Plots.Depth*Plots.Size
	local ray=farmPosition.Z>=firstPlotZ and farmPosition.Z<=lastPlotZ
		and runtime.WorkerPlotRay or runtime.WorkerRay
	local origin=position+Vector3.yAxis*groundProbe
	local direction=-Vector3.yAxis*9
	if ray==runtime.WorkerPlotRay and runtime.WorkerPlotMaxY>-math.huge then
		-- Farm plots span many terrace heights. Start above the highest field and
		-- cast through the whole field so interpolated route samples still find it.
		origin=Vector3.new(position.X,runtime.WorkerPlotMaxY+1,position.Z)
		direction=Vector3.new(0,runtime.WorkerPlotMinY-runtime.WorkerPlotMaxY-2,0)
	end
	local hit=workspace:Raycast(origin,direction,ray)
	return hit and Vector3.new(position.X,hit.Position.Y,position.Z) or position
end

local function beginJourney(runtime,worker,id,now)
	if not worker.Marker then
		worker.Marker=workerMarker(runtime,worker.Definition,worker.Position)
	end
	worker.Position=groundPosition(runtime,worker.Position)
	worker.Marker.CFrame=CFrame.new(worker.Position)
	-- Sample long legs against the actual walkable surface. Sampling only at
	-- route endpoints made farmers cut across terraces as airborne ramps.
	local waypoints={worker.Position}
	for index=worker.Index,#worker.Route do
		table.insert(waypoints,worker.Route[index])
	end
	local points={coordinates(waypoints[1])}
	for index=2,#waypoints do
		local a,b=waypoints[index-1],waypoints[index]
		local distance=(Vector3.new(b.X-a.X,0,b.Z-a.Z)).Magnitude
		local steps=math.max(1,math.ceil(distance/2))
		for step=1,steps do
			local sample=groundPosition(runtime,a:Lerp(b,step/steps))
			table.insert(points,coordinates(sample))
		end
	end
	worker.Journey=Journey.Build(points)
	worker.JourneyStartedAt=now
	worker.JourneySpeed=speedFor(runtime,worker)
	worker.ArrivalAt=now+Journey.Duration(worker.Journey,worker.JourneySpeed)
	worker.JourneyRevision=(worker.JourneyRevision or 0)+1
	local routeDirection=worker.Route[worker.Index]-worker.Position
	routeDirection=Vector3.new(routeDirection.X,0,routeDirection.Z)
	if routeDirection.Magnitude<.001 then routeDirection=Vector3.zAxis end
	worker.Marker.CFrame=CFrame.lookAt(worker.Position,worker.Position+routeDirection)
	local sale=runtime.Data.FarmerSales[id]
	local bagCount=sale and 1+#(sale.Extra or {}) or 0
	worker.Marker:SetAttribute("Carrying",bagCount>0)
	worker.Marker:SetAttribute("BagCount",bagCount)
	worker.Marker:SetAttribute("Journey",HttpService:JSONEncode(Journey.Encode(
		worker.Journey,worker.JourneyRevision,worker.JourneyStartedAt,worker.JourneySpeed,
		worker.Destination=="Sell",worker.Destination
	)))
	if runtime.ScheduleWorker then runtime.ScheduleWorker(id,worker.ArrivalAt,worker.JourneyRevision) end
end

-- Retain the remaining sampled route when lights turn on or expire mid-walk.
function Workers.RefreshSpeed(runtime,now)
	for id,worker in runtime.Workers do
		if not worker.Journey then continue end
		local speed=speedFor(runtime,worker)
		if speed==worker.JourneySpeed then continue end
		local elapsed=math.max(0,now-worker.JourneyStartedAt)
		local point,_,segment,arrived=Journey.At(worker.Journey,elapsed,worker.JourneySpeed)
		if arrived then continue end
		local points={point}
		for i=segment+1,#worker.Journey.Points do table.insert(points,worker.Journey.Points[i]) end
		worker.Journey=Journey.Build(points)
		worker.JourneyStartedAt=math.max(now,worker.JourneyStartedAt)
		worker.JourneySpeed=speed
		worker.ArrivalAt=worker.JourneyStartedAt+Journey.Duration(worker.Journey,speed)
		worker.JourneyRevision+=1
		worker.Marker:SetAttribute("Journey",HttpService:JSONEncode(Journey.Encode(
			worker.Journey,worker.JourneyRevision,worker.JourneyStartedAt,speed,worker.Destination=="Sell",worker.Destination)))
		if runtime.ScheduleWorker then runtime.ScheduleWorker(id,worker.ArrivalAt,worker.JourneyRevision) end
	end
end

local function startRoute(runtime,worker,id,stop,target,now)
	if worker.Stop=="Plot" and stop=="Plot" and worker.LastPlot then
		local direct=Routes.Between(Plots.Tiles,worker.LastPlot,target,Plots.Index)
		if direct and #direct>0 then
			local route={}
			for _,plotId in direct do table.insert(route,Visual.Position(runtime,plotId)) end
			worker.Route=route;worker.Index=1;worker.RouteOrigin=worker.Position
			worker.RouteOriginStop="Plot";worker.RouteHistory={worker.Position}
			worker.FarmPathStart=1;worker.Destination=stop;worker.Target=target
			worker.ReturningToPool=nil;worker.RouteRejected=nil
			beginJourney(runtime,worker,id,now)
			return
		end
		local old,new=farmPath(runtime,worker.LastPlot),farmPath(runtime,target)
		local common=0
		for i=1,math.min(#old,#new) do
			if (old[i]-new[i]).Magnitude>.05 then break end
			common=i
		end
		local route={}
		for i=#old-1,math.max(1,common),-1 do table.insert(route,old[i]) end
		if common==0 then table.insert(route,runtime.Folder["Entry landing"].Position) end
		local start=#route+1
		for i=common+1,#new do table.insert(route,new[i]) end
		worker.Route=route;worker.Index=1;worker.RouteOrigin=worker.Position
		worker.RouteOriginStop="Plot";worker.RouteHistory={worker.Position}
		worker.FarmPathStart=start;worker.Destination=stop;worker.Target=target
		worker.ReturningToPool=nil;worker.RouteRejected=nil
		beginJourney(runtime,worker,id,now)
		return
	end
	local map=runtime.Map
	local home=map.FarmerHome.Position
	local exit=map.FarmerExit.Position
	local sell=map.SellShopPad.Position
	local landing=runtime.Folder["Entry landing"].CFrame
	-- The two side entrances share an axis with the rest benches.
	local benchOffset=math.abs(landing.LookVector.X)>.99 and 6 or 0
	local approach=landing:PointToWorldSpace(Vector3.new(benchOffset,1,-24))
	local hub=map.FarmerHub.Position
	local stairs=map.FarmerStairs.Position
	local servingMarket=worker.Stop=="Sell" or stop=="Sell"
	local side=approach.X<0 and -1 or 1
	local sellFront=Vector3.new(sell.X,hub.Y,sell.Z)
	-- A north entrance can take the east rim straight to Sell.
	if servingMarket and approach.Z<leaderboardZ then side=1 end
	local sideFront=Vector3.new(hub.X+side*10.5,hub.Y,hub.Z)
	local sideBack=Vector3.new(sideFront.X,hub.Y,hub.Z-24)
	local boardBypass=Vector3.new(sideFront.X,hub.Y,leaderboardZ-2.5)
	local bypass=approach.Z<leaderboardZ and math.abs(approach.X)<math.abs(boardBypass.X)
	local route={}
	local farmPathStart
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
		if not worker.Marker then
			worker.Marker=workerMarker(runtime,worker.Definition,home)
			worker.Position=home
		end
		table.insert(route,exit)
		for _,point in stairPath(map,true) do table.insert(route,point) end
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
		local fieldPath=farmPath(runtime,target)
		farmPathStart=#route+1
		for _,point in fieldPath do table.insert(route,point) end
	elseif stop=="Sell" then
		table.insert(route,sellFront)
	else
		table.insert(route,stairs)
		for _,point in stairPath(map,false) do table.insert(route,point) end
		table.insert(route,exit)
		table.insert(route,home)
	end
	worker.Route=route
	worker.Index=1
	worker.RouteOrigin=worker.Position
	worker.RouteOriginStop=worker.Stop
	worker.RouteHistory={worker.Position}
	worker.FarmPathStart=farmPathStart
	worker.Destination=stop
	worker.Target=target
	worker.ReturningToPool=nil
	worker.RouteRejected=nil
	local departureDelay=0
	local departureOrder=runtime.InitialDepartureStaggerOrder and runtime.InitialDepartureStaggerOrder[id]
	if worker.Stop=="Home" and departureOrder and not worker.InitialDepartureScheduled then
		worker.InitialDepartureScheduled=true
		departureDelay=(departureOrder-1)*.5
	end
	beginJourney(runtime,worker,id,now+departureDelay)
end

local function redirectToPlot(runtime,worker,target)
	local route,start=worker.Route,worker.FarmPathStart
	if not route or not start or start>#route then return false end
	local newPath=farmPath(runtime,target)
	local common=0
	local limit=math.min(#route-start+1,#newPath)
	for index=1,limit do
		if (route[start+index-1]-newPath[index]).Magnitude>.05 then break end
		common=index
	end
	local reached=worker.Index-start
	local redirected={}
	local newPathStart
	if common>0 and reached<common then
		local through=start+common-1
		for index=1,through do table.insert(redirected,route[index]) end
		for index=common+1,#newPath do table.insert(redirected,newPath[index]) end
		newPathStart=start
	elseif common>0 then
		for index=math.min(worker.Index-1,#route),start+common-1,-1 do
			table.insert(redirected,route[index])
		end
		for index=common+1,#newPath do table.insert(redirected,newPath[index]) end
		newPathStart=#redirected-(#newPath-common)+1
	elseif reached==0 then
		for index=1,start-1 do table.insert(redirected,route[index]) end
		for _,point in newPath do table.insert(redirected,point) end
		newPathStart=start
	else
		-- No shared field-route waypoint: backtrack only to the farm entrance, not through the market.
		for index=math.min(worker.Index-1,#route),start-1,-1 do
			table.insert(redirected,route[index])
		end
		for _,point in newPath do table.insert(redirected,point) end
		newPathStart=#redirected-#newPath+1
	end
	worker.Route=redirected
	local canKeepCurrentRoute=(common>0 and reached<common) or reached==0
	worker.Index=canKeepCurrentRoute and worker.Index or 1
	worker.FarmPathStart=newPathStart
	worker.Target=target
	worker.Destination="Plot"
	worker.RouteRejected=nil
	return true
end

local function returnToPool(worker)
	if not worker.Route or worker.Destination~="Plot" then return end
	local reverse={}
	local origin=worker.RouteOrigin
	local position=worker.Position
	if position then table.insert(reverse,position) end
	local history=worker.RouteHistory or {}
	for index=#history,1,-1 do
		local point=history[index]
		if not reverse[#reverse] or (reverse[#reverse]-point).Magnitude>.05 then
			table.insert(reverse,point)
		end
	end
	if origin and (not reverse[#reverse] or (reverse[#reverse]-origin).Magnitude>.05) then
		table.insert(reverse,origin)
	end
	worker.Route=reverse
	worker.Index=1
	worker.Target=nil
	worker.Destination=worker.RouteOriginStop or worker.Stop
	worker.ReturningToPool=true
	worker.RouteRejected=nil
	worker.FarmPathStart=nil
end

local function currentJourneyPosition(worker,now)
	local point,_,segment,arrived=Journey.At(worker.Journey,now-worker.JourneyStartedAt,worker.JourneySpeed)
	worker.Position=Vector3.new(point[1],point[2],point[3])
	worker.Index=arrived and (#worker.Route+1) or math.clamp(segment,1,#worker.Route)
	local history={worker.RouteOrigin}
	for index=1,worker.Index-1 do
		local prior=worker.Route[index]
		if prior and (not history[#history] or (history[#history]-prior).Magnitude>.05) then table.insert(history,prior) end
	end
	worker.RouteHistory=history
	return worker.Position,arrived
end

local function clearJourney(runtime,worker,id)
	if runtime.CancelWorker then runtime.CancelWorker(id) end
	worker.JourneyRevision=(worker.JourneyRevision or 0)+1
	worker.Journey=nil
	worker.ArrivalAt=nil
	worker.JourneyStartedAt=nil
	worker.JourneySpeed=nil
	if worker.Marker then worker.Marker:SetAttribute("Journey",nil) end
end

local function roster(runtime)
	local data=runtime.Data
	local available=runtime.WorkerRoster
	if not available then
		available=Catalog.Active(data.Farmers)
		table.sort(available,function(a,b)
			if a.Definition.Speed==b.Definition.Speed then return a.Key<b.Key end
			return a.Definition.Speed>b.Definition.Speed
		end)
		runtime.WorkerRoster=available
	end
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
	return active,selected
end

function Workers.InvalidateRoster(runtime)
	runtime.WorkerRoster=nil
end

function Workers.Wake(runtime,now,find,harvest,sell,targetValid)
	if not runtime.Map:FindFirstChild("FarmerHub") then return end
	if runtime.FarmerStrike then
		for id,worker in runtime.Workers do
			if worker.Destination=="Sell" or worker.Destination=="Home" then continue end
			if worker.Journey then
				currentJourneyPosition(worker,now)
				clearJourney(runtime,worker,id)
				if worker.Target and runtime.ReleaseFarmerPlot then runtime.ReleaseFarmerPlot(worker.Target,id) end
				worker.Target=nil
				returnToPool(worker)
				if worker.Route then beginJourney(runtime,worker,id,now) end
			elseif worker.Stop~="Home" then
				startRoute(runtime,worker,id,"Home",nil,now)
			else
				hide(worker,runtime,id)
			end
		end
		return
	end

	-- A manual harvest or reassignment can invalidate a reserved crop mid-route.
	-- Rebuild from the interpolated position and only republish a changed route.
	for id,worker in runtime.Workers do
		if worker.Journey and worker.Destination=="Plot" and worker.Target and targetValid
			and not targetValid(runtime,worker.Target,now) then
			currentJourneyPosition(worker,now)
			clearJourney(runtime,worker,id)
			if runtime.ReleaseFarmerPlot then runtime.ReleaseFarmerPlot(worker.Target,id) end
			worker.Target=nil
			local target=find(runtime,now,id)
			if not target or not redirectToPlot(runtime,worker,target) then returnToPool(worker) end
			if worker.Route then beginJourney(runtime,worker,id,now) end
		end
	end

	local active,selected=roster(runtime)
	for id in runtime.Workers do
		if not selected[id] then Workers.Remove(runtime,id) end
	end
	if not runtime.InitialDepartureStaggerOrder then
		runtime.InitialDepartureStaggerOrder={}
		for index,hire in active do runtime.InitialDepartureStaggerOrder[hire.Key]=index end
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
		if worker.PauseUntil then
			if now<worker.PauseUntil then continue end
			worker.PauseUntil=nil
		end
		if runtime.Data.FarmerSales[id] then
			local sale=runtime.Data.FarmerSales[id]
			local size=Catalog.BagSize(runtime.Data.FarmerUpgrades.Bag,definition.Id)
			local count=1+#(sale.Extra or {})
			local target=worker.Stop=="Plot" and count<size and find(runtime,now,id,worker.Position)
			if target then startRoute(runtime,worker,id,"Plot",target,now)
			else startRoute(runtime,worker,id,"Sell",nil,now) end
		else
			local target=find(runtime,now,id)
			if target then
				startRoute(runtime,worker,id,"Plot",target,now)
			elseif worker.Stop~="Home" then startRoute(runtime,worker,id,"Home",nil,now) end
		end
	end
end

function Workers.Arrive(runtime,id,revision,now,harvest,sell,targetValid)
	local worker=runtime.Workers[id]
	if not worker or not worker.Route or revision~=worker.JourneyRevision then return false end
	local journey=worker.Journey
	local endpointData=journey and journey.Points[#journey.Points]
	if not endpointData then return false end
	local endpoint=Vector3.new(endpointData[1],endpointData[2],endpointData[3])
	worker.Position=endpoint
	worker.Index=#worker.Route+1
	worker.Stop=worker.Destination
	if worker.Marker then
		local prior=worker.Route[#worker.Route-1] or endpoint-Vector3.zAxis
		local direction=endpoint-prior
		direction=Vector3.new(direction.X,0,direction.Z)
		if direction.Magnitude<.001 then direction=Vector3.zAxis end
		worker.Marker.CFrame=CFrame.lookAt(endpoint,endpoint+direction)
		worker.Marker:SetAttribute("Journey",nil)
	end
	if runtime.CancelWorker then runtime.CancelWorker(id) end
	worker.Journey=nil
	worker.ArrivalAt=nil
	worker.JourneyStartedAt=nil
	worker.JourneySpeed=nil
	if worker.ReturningToPool then
		worker.ReturningToPool=nil
		worker.Destination=nil
		worker.Route=nil
		worker.RouteOrigin=nil
		worker.RouteOriginStop=nil
		worker.FarmPathStart=nil
		worker.RouteHistory=nil
		if worker.Stop=="Home" then hide(worker,runtime,id) end
		return true
	end
	local shouldPause=false
	if worker.Stop=="Plot" then
		local target=worker.Target
		if target and (not targetValid or targetValid(runtime,target,now)) then
			shouldPause=harvest(runtime,id,target,now)==true
		end
		if worker.Marker then
			local sale=runtime.Data.FarmerSales[id]
			local count=sale and 1+#(sale.Extra or {}) or 0
			worker.Marker:SetAttribute("Carrying",count>0)
			worker.Marker:SetAttribute("BagCount",count)
		end
		if target and runtime.ReleaseFarmerPlot then runtime.ReleaseFarmerPlot(target,id) end
		worker.Target=nil
		worker.LastPlot=target or worker.LastPlot
	elseif worker.Stop=="Sell" then
		shouldPause=sell(runtime,id)==true
	elseif worker.Stop=="Home" then
		hide(worker,runtime,id)
		return true
	end
	worker.Route=nil
	worker.RouteOrigin=nil
	worker.RouteOriginStop=nil
	worker.FarmPathStart=nil
	worker.RouteHistory=nil
	if shouldPause then
		worker.PauseUntil=now+1
		if runtime.ScheduleWorkerPause then runtime.ScheduleWorkerPause(id,worker.PauseUntil)
		elseif runtime.ScheduleWake then runtime.ScheduleWake(worker.PauseUntil) end
	end
	return true
end

return Workers
