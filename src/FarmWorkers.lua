local Shared=game.ReplicatedStorage.Mining
local Catalog=require(Shared.FarmerCatalog)
local Plots=require(Shared.FarmPlots)
local groundProbe=math.max(2,Plots.Rise(#Plots.Terraces)+.2)
-- Server movement stays at 12.5 Hz; only the streamed visual marker is sent at 8 Hz.
local MARKER_REPLICATION_INTERVAL=.12
local Visual=require(script.Parent.FarmVisuals)
local Workers={}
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

local function hide(worker)
	if worker.Marker then worker.Marker:Destroy();worker.Marker=nil end
	worker.Position=nil
	worker.Route=nil
	worker.Target=nil
	worker.Stop="Home"
	worker.Destination=nil
	worker.RouteOrigin=nil
	worker.RouteOriginStop=nil
	worker.ReturningToPool=nil
	worker.RouteRejected=nil
	worker.FarmPathStart=nil
	worker.RouteHistory=nil
	worker.MarkerElapsed=0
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

local function startRoute(runtime,worker,stop,target)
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
	worker.Marker:SetAttribute("Carrying",stop=="Sell")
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
	worker.Marker:SetAttribute("Carrying",false)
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

local function walk(runtime,worker,dt)
	worker.MarkerElapsed=(worker.MarkerElapsed or 0)+dt
	local publishMarker=worker.MarkerElapsed>=MARKER_REPLICATION_INTERVAL
	if publishMarker then worker.MarkerElapsed%=MARKER_REPLICATION_INTERVAL end
	local markerMoved=false
	local facing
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
			local farmFrame=runtime.Folder:GetAttribute("FarmFrame")
			local farmPosition=farmFrame:PointToObjectSpace(flat)
			local firstPlotZ=Plots.EntryZ
			local lastPlotZ=firstPlotZ+Plots.Depth*Plots.Size
			local ray=farmPosition.Z>=firstPlotZ and farmPosition.Z<=lastPlotZ
				and runtime.WorkerPlotRay or runtime.WorkerRay
			local hit=workspace:Raycast(flat+Vector3.yAxis*groundProbe,-Vector3.yAxis*9,ray)
			local y=hit and hit.Position.Y or current.Y
			worker.Position=Vector3.new(flat.X,y,flat.Z)
			facing=delta.Unit
			markerMoved=true
		end
		if travel+.001<delta.Magnitude then
			if markerMoved and publishMarker then worker.Marker.CFrame=CFrame.lookAt(worker.Position,worker.Position+facing) end
			return false
		end
		worker.Index+=1
		local history=worker.RouteHistory
		if history and (not history[#history] or (history[#history]-point).Magnitude>.05) then
			table.insert(history,point)
		end
		budget-=travel
	end
	-- Keep the final waypoint exact, even when the normal visual update interval has not elapsed.
	if markerMoved then worker.Marker.CFrame=CFrame.lookAt(worker.Position,worker.Position+facing) end
	worker.Stop=worker.Destination
	if worker.Stop=="Plot" and worker.Target then worker.LastPlot=worker.Target end
	worker.Route=nil
	worker.RouteOrigin=nil
	worker.RouteOriginStop=nil
	worker.FarmPathStart=nil
	worker.RouteHistory=nil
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

function Workers.Step(runtime,dt,now,find,harvest,sell,striking,targetValid)
	if not runtime.Map:FindFirstChild("FarmerHub") then return end
	if not runtime.WorkerRay then
		local ray=RaycastParams.new()
		ray.FilterType=Enum.RaycastFilterType.Include
		ray.FilterDescendantsInstances={runtime.Map}
		ray.RespectCanCollide=true
		runtime.WorkerRay=ray
		-- The plot's deep visual fill has a walkable face beneath the visible terraces.
		-- Workers use only marked top pieces while travelling within the farm grid.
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
	end
	if striking then
		for id,worker in runtime.Workers do
			if worker.Route then
				if worker.Destination=="Sell" then
					if walk(runtime,worker,dt) then sell(runtime,id) end
				elseif worker.Destination=="Home" then
					if walk(runtime,worker,dt) then hide(worker) end
				else
					worker.Route=nil
					worker.Target=nil
					worker.Destination=nil
					startRoute(runtime,worker,"Home")
				end
			elseif worker.Stop~="Home" then
				startRoute(runtime,worker,"Home")
			else
				hide(worker)
			end
		end
		return
	end
	for _,worker in runtime.Workers do
		if worker.Route and worker.Destination=="Plot" and worker.Target and targetValid
			and not targetValid(runtime,worker.Target,now) then
			worker.Target=nil
			worker.RouteRejected=true
		end
	end
	for id,worker in runtime.Workers do
		if worker.Route and not worker.RouteRejected and walk(runtime,worker,dt) then
			if worker.ReturningToPool then
				worker.ReturningToPool=nil
				worker.Destination=nil
				if worker.Stop=="Home" then hide(worker) end
			elseif worker.Stop=="Plot" then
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
		if worker.RouteRejected then
			local target=find(runtime,now)
			if not target or not redirectToPlot(runtime,worker,target) then
				returnToPool(worker)
			end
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
