local Migration={}
local legacyStarter=81

-- Layouts 1 and 2 assigned the same IDs to the original tapered rows.
local oldTiles,oldIndex={},{}
local function original(x,row)
	local key=row..":"..x
	if oldIndex[key] then return end
	oldTiles[#oldTiles+1]={X=x,Row=row}
	oldIndex[key]=true
end
for row=1,25 do
	original(0,row)
	for x=1,math.min(9,1+math.max(0,math.floor((row-3)/2))) do
		original(-x,row)
		original(x,row)
	end
end
local oldPlotCount=#oldTiles
for row=1,9 do
	for _,x in {0,-1,1,-2,2,-3,3,-4,4} do original(x,row) end
end

local function nearestTile(Plots,old,limit,occupied)
	local best,bestDistance
	for rank=1,limit do
		local id=Plots.UnlockOrder[rank]
		if occupied and occupied[id] then continue end
		local tile=Plots.Tiles[id]
		local distance=(tile.Row-old.Row)^2+(tile.X-old.X)^2
		if not bestDistance or distance<bestDistance then
			best,bestDistance=id,distance
		end
	end
	return best
end

function Migration.Apply(data,Plots,Catalog)
	local version=data.LayoutVersion
	local owned=math.floor(tonumber(data.Owned) or 0)
	if version==Plots.LayoutVersion then
		data.Owned=math.clamp(owned,Plots.Start,#Plots.Tiles)
		local extras={}
		for key,value in data.ExtraPlots do
			local id=tonumber(key)
			if value==true and Plots.Tiles[id] and id>data.Owned then extras[tostring(id)]=true end
		end
		data.ExtraPlots=extras
		data.PlotPurchases=math.clamp(math.floor(tonumber(data.PlotPurchases) or 0),0,#Plots.Tiles-Plots.Start)
		return
	end
	data.ExtraPlots={}
	if version==3 then
		data.Owned=math.clamp(owned,legacyStarter,#Plots.Tiles)
		data.PlotPurchases=data.Owned-legacyStarter
		data.LayoutVersion=Plots.LayoutVersion
		return
	end
	if version==2 then
		data.Owned=math.clamp(owned,legacyStarter,#oldTiles)
	else
		data.Owned=legacyStarter+math.clamp(owned,10,oldPlotCount)-10
	end
	data.PlotPurchases=data.Owned-legacyStarter
	local crops,assignments,occupied,relocated={},{},{},{}
	local deferred={}
	local keys={}
	for key in data.Crops do
		local id=tonumber(key)
		if oldTiles[id] then table.insert(keys,id) end
	end
	table.sort(keys)

	local function place(oldId,id,entry,footprint)
		crops[tostring(id)]=entry
		relocated[oldId]=id
		for _,cell in footprint do occupied[cell]=true end
		if data.FarmerPlots[tostring(oldId)] then assignments[tostring(id)]=true end
		data.Owned=math.max(data.Owned,Plots.Tiles[id].UnlockRank)
	end

	-- Reserve full tree footprints before moving the individual grain plots.
	for _,oldId in keys do
		local entry=data.Crops[tostring(oldId)]
		local crop=type(entry)=="table" and Catalog.Crops[entry.Kind]
		if not crop or type(entry.Started)~="number" or type(entry.GrowAt)~="number" or type(entry.ReadyAt)~="number"
			or type(entry.Left)~="number" or entry.Left<1 or entry.Left>crop.Harvests or entry.Left%1~=0 then continue end
		if crop.Category=="Grains" then
			table.insert(deferred,oldId)
		else
			for _,id in Plots.UnlockOrder do
				local footprint=Plots.Footprint(id,true)
				if not footprint then continue end
				local available=true
				for _,cell in footprint do if occupied[cell] then available=false;break end end
				if not available then continue end
				place(oldId,id,entry,footprint)
				for _,cell in footprint do data.Owned=math.max(data.Owned,Plots.Tiles[cell].UnlockRank) end
				break
			end
		end
	end

	-- Keep grains in place where possible, then move those from narrower edges.
	local displaced={}
	for _,oldId in deferred do
		local old=oldTiles[oldId]
		local id=Plots.Index[old.Row..":"..old.X]
		if id and Plots.Tiles[id].UnlockRank<=data.Owned and not occupied[id] then
			place(oldId,id,data.Crops[tostring(oldId)],{id})
		else
			table.insert(displaced,oldId)
		end
	end
	for _,oldId in displaced do
		local id=nearestTile(Plots,oldTiles[oldId],data.Owned,occupied) or nearestTile(Plots,oldTiles[oldId],#Plots.Tiles,occupied)
		if id then place(oldId,id,data.Crops[tostring(oldId)],{id}) end
	end
	for _,drop in data.Drops do
		if type(drop)~="table" then continue end
		local old=oldTiles[drop.Plot]
		if old then drop.Plot=relocated[drop.Plot] or nearestTile(Plots,old,data.Owned) end
	end
	data.Crops=crops
	data.FarmerPlots=assignments
	data.LayoutVersion=Plots.LayoutVersion
end

return Migration
