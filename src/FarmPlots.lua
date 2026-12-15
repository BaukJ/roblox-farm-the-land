local Plots = {Start = 5, LayoutVersion = 7, Size = 8, GroundY = -.12, FirstRise = 1.05, SecondRise = 1.4, ThirdRise = 1.5, FourthRise = 2, NinthRise = 1.5, UpperRise = 2, Tiles = {}, Index = {}, UnlockOrder = {}, Terraces = {}, Count = 0}
Plots.EntryZ = 12+5*Plots.Size
Plots.EntryJoinOverlap = .25
Plots.LandingDepth = 13.8+5*Plots.Size+Plots.EntryJoinOverlap
Plots.PathStartZ = Plots.EntryZ-Plots.LandingDepth+Plots.EntryJoinOverlap
Plots.SecondGateZ = Plots.EntryZ-1.5*Plots.Size
Plots.CenterFirstRow = 11
Plots.CenterLastRow = 17
local originalWidths = {5,7,9,9,11,11,13,13,15,15,15}
local extraPerSide = {0,0,0,1,1,1,1,2,2,2,3}
local legacyRows = #originalWidths*3-3
-- The first two ledges are two rows deep. Later ledges preserve their former shape, shifted two rows forward.
-- Current ledges 10-13 are subdivided into eleven stepped sections in a serpentine pattern; the final three bands are four rows deep.
-- Tile IDs use terrace*1000+the tile's number on that terrace; UnlockRank remains the purchase order.
local baseLedgeCount = #originalWidths+2
local ledgeCount = baseLedgeCount+7
Plots.Depth = (#originalWidths+1)*3-3+3
local function baseLedgeOf(row)
	if row<=2 then return 1 end
	if row<=4 then return 2 end
	local oldRow=row+2
	if oldRow<=12 then return math.ceil(oldRow/3) end
	if oldRow<=18 then return 5+math.floor((oldRow-13)/2) end
	if oldRow<=20 then return 8 end
	if row<=21 then return 9 end
	if row<=24 then return 10 end
	if row<=28 then return 11 end
	if row<=32 then return 12 end
	return 13
end
local function ledgeOf(row,x)
	local base=baseLedgeOf(row)
	if base<10 or x==nil then return base end
	if base==10 then return x<0 and 10 or 11 end
	if base==11 then return x<=-4 and 18 or x>=4 and 12 or 17 end
	if base==12 then return x<=-4 and 19 or x>=4 and 13 or 16 end
	if base==13 then return x<=-4 and 20 or x>=4 and 14 or 15 end
	return base+7
end
Plots.LedgeOf = ledgeOf
-- Plots per row are laid out in rows of widening groups; old row 15 (new row 13) joins the wider group below it.
local function widthGroup(row)
	local oldRow=row+2
	if oldRow==15 then return 6 end
	-- The eighth ledge has one row fewer than its width group, so later rows sit one row earlier.
	if row<=2 then return 1 end
	if row<=4 then return 2 end
	-- Keep each four-row upper band at one width; widen at its first row.
	if row>=22 and row<=24 then return 9 end
	if row>=25 and row<=28 then return 10 end
	if row>=29 and row<=32 then return 11 end
	if row>=33 and row<=Plots.Depth then return 12 end
	if oldRow>=21 then return math.ceil((oldRow+1)/3) end
	return math.ceil(oldRow/3)
end

function Plots.Rise(terrace)
	if terrace<=1 then return 0 end
	if terrace==2 then return Plots.FirstRise end
	if terrace==3 then return Plots.SecondRise end
	if terrace==4 then return Plots.ThirdRise end
	if terrace==5 then return Plots.FourthRise end
	if terrace==9 then return Plots.NinthRise end
	return Plots.UpperRise
end

local function add(x, row, terrace, height)
	local rank=Plots.Count+1
	local id=terrace*1000+#Plots.Terraces[terrace]+1
	assert(#Plots.Terraces[terrace]<999,"farm terrace exceeds 999 plots")
	Plots.Count=rank
	Plots.Tiles[id] = {X=x, Row=row, Height=height, Terrace=terrace, Level=terrace-1, UnlockRank=rank}
	Plots.Index[row..":"..x] = id
	Plots.UnlockOrder[rank] = id
	table.insert(Plots.Terraces[terrace],id)
end

for index=1,ledgeCount do Plots.Terraces[index]={} end
local heights={0}
for terrace=2,ledgeCount do heights[terrace]=heights[terrace-1]+Plots.Rise(terrace) end
local function addColumn(x,row)
	local inLane=row>=Plots.CenterFirstRow and row<=Plots.CenterLastRow and math.abs(x)<=1
	local level=inLane and 4 or ledgeOf(row,x)
	add(x,row,level,heights[level])
end
for row=1,legacyRows do
	local terrace=widthGroup(row)
	addColumn(0,row)
	for x=1,(originalWidths[terrace]-1)/2 do
		addColumn(-x,row)
		addColumn(x,row)
	end
end

-- Append the new edge tiles so existing crops and ownership keep their plot IDs.
for row=1,legacyRows do
	local terrace=widthGroup(row)
	local originalEdge=(originalWidths[terrace]-1)/2
	for offset=1,extraPerSide[terrace] do
		addColumn(-originalEdge-offset,row)
		addColumn(originalEdge+offset,row)
	end
end

-- Add another column per side relative to the ledge immediately below.
for row=1,legacyRows do
	local terrace=widthGroup(row)
	local previousEdge=(originalWidths[terrace]-1)/2+extraPerSide[terrace]
	local edge=(Plots.Start-1)/2+terrace-1
	for x=previousEdge+1,edge do
		addColumn(-x,row)
		addColumn(x,row)
	end
end

-- Extend the last bands at the width assigned to their level.
for row=legacyRows+1,Plots.Depth do
	local edge=(Plots.Start-1)/2+widthGroup(row)-1
	addColumn(0,row)
	for x=1,edge do
		addColumn(-x,row)
		addColumn(x,row)
	end
end

for _,tile in Plots.Tiles do
	local x,row=tile.X,tile.Row
	tile.Neighbors={}
	for _,key in {row..":"..(x-1),row..":"..(x+1),(row-1)..":"..x,(row+1)..":"..x} do
		local neighbor=Plots.Index[key]
		if neighbor then table.insert(tile.Neighbors,neighbor) end
	end
end

-- Plots of the admin Farm view. They live apart from the farms' tiles, which keep their IDs and count,
-- but answer to Plots.Tiles[id]. A profile owns them only while data.AdminFarm is set for the session.
Plots.AdminStart = 100001
Plots.AdminTiles = {}
setmetatable(Plots.Tiles,{__index=Plots.AdminTiles})
local adminCount = 0
function Plots.AddAdminTile(x,row)
	local key=row..":"..x
	if Plots.Index[key] then return Plots.Index[key] end
	adminCount+=1
	local id=Plots.AdminStart+adminCount-1
	Plots.AdminTiles[id]={X=x,Row=row,Height=0,Terrace=0,Level=0,UnlockRank=0,Neighbors={},Admin=true}
	Plots.Index[key]=id
	return id
end

function Plots.Owns(data,id)
	if Plots.AdminTiles[id] then return data.AdminFarm==true end
	local tile=Plots.Tiles[id]
	return tile and (tile.UnlockRank<=data.Owned or data.ExtraPlots[tostring(id)]==true) or false
end

function Plots.ActiveTerrace(data)
	for terrace,ids in Plots.Terraces do
		local owned=0
		for _,id in ids do if Plots.Owns(data,id) then owned+=1 end end
		if owned<#ids then return terrace,owned-(terrace==1 and Plots.Start or 0) end
	end
end

function Plots.CanBuy(data,id,terrace)
	if Plots.Tiles[id].Terrace~=terrace or Plots.Owns(data,id) then return false end
	for _,neighbor in Plots.Tiles[id].Neighbors do
		if Plots.Owns(data,neighbor) then return true end
	end
	return false
end

-- First plot on each terrace, from level 0 through level 19. The upper
-- The first raised terrace starts at 500 coins. Higher bases retain their
-- previous relative spacing at half their former prices.
Plots.PriceBases={100,500,5000,50000,500000,2500000,10000000,50000000,
	250000000,5000000000,50000000000,250000000000,1250000000000,
	2500000000000,5000000000000,10000000000000,15000000000000,
	20000000000000,25000000000000,30000000000000}

function Plots.Cost(terrace,purchasedOnTerrace)
	local base=Plots.PriceBases[terrace]
	local startingOwned=terrace==1 and Plots.Start or 0
	local purchaseSteps=math.max(1,#Plots.Terraces[terrace]-startingOwned-1)
	local nextBase=Plots.PriceBases[terrace+1] or base*10
	local previousGrowth=math.min(1.065,(nextBase/base*.95)^(1/purchaseSteps))
	-- Halve the increase between tiles, including on wide terraces.
	local growth=1+(previousGrowth-1)/2
	return math.min(1e33,math.max(base+purchasedOnTerrace,math.round(base*growth^purchasedOnTerrace)))
end

function Plots.Footprint(id,category,footprintSize)
	local tile=Plots.Tiles[id]
	if not tile then return end
	if category~="Saplings" and category~="Bushes" then return {id} end
	local bush=category=="Bushes"
	-- Facing uphill (+Z), the tile to the player's left is +X.
	local size=footprintSize or (bush and 2 or 3)
	local near=-math.floor((size-1)/2)
	local cells={}
	for row=tile.Row+near,tile.Row+near+size-1 do
		for x=tile.X+near,tile.X+near+size-1 do
			local cell=Plots.Index[row..":"..x]
			local target=cell and Plots.Tiles[cell]
			if not target or bush and target.Height~=tile.Height
				or not bush and math.abs(target.Terrace-tile.Terrace)>1 then return end
			table.insert(cells,cell)
		end
	end
	return cells
end

function Plots.FootprintEdges(footprint,id)
	local plot=Plots.Tiles[id]
	local function contains(row,x)
		return table.find(footprint,Plots.Index[row..":"..x])~=nil
	end
	return contains(plot.Row,plot.X-1),contains(plot.Row,plot.X+1),
		contains(plot.Row-1,plot.X),contains(plot.Row+1,plot.X)
end

function Plots.JumpAhead(id,x,z,dx,dz)
	local tile=Plots.Tiles[id]
	local half=Plots.Size/2
	local xStep=dx<0 and -1 or 1
	local zStep=dz<0 and -1 or 1
	local toX=math.abs(dx)>.01 and (xStep*half-x)/dx or math.huge
	local toZ=math.abs(dz)>.01 and (zStep*half-z)/dz or math.huge
	local nextX,nextRow=tile.X,tile.Row
	local distance
	if toX<toZ then nextX+=xStep;distance=toX else nextRow+=zStep;distance=toZ end
	if distance<0 or distance==math.huge then return end
	local nextTile=Plots.Tiles[Plots.Index[nextRow..":"..nextX]]
	if not nextTile then return end
	local rise=nextTile.Height-tile.Height
	if rise<=Plots.SecondRise+.001 or rise>Plots.UpperRise+.001 then return end
	return distance,rise
end

function Plots.CropAnchor(tile,farm)
	local id=tile and tile:GetAttribute("CropAnchor")
	return id and farm:FindFirstChild("Plot "..id),id
end

function Plots.HarvestReady(tile,farm,now)
	local anchor=Plots.CropAnchor(tile,farm)
	local ready=anchor and anchor:GetAttribute("HarvestReadyAt")
	return ready~=nil and ready<=now
end

function Plots.WaterTarget(tile,farm,now)
	if not tile or (tile:GetAttribute("FarmWetUntil") or 0)>now then return end
	local anchor,id=Plots.CropAnchor(tile,farm)
	local ready=anchor and anchor:GetAttribute("HarvestReadyAt")
	if ready and now<ready then return id,anchor:GetAttribute("FarmCropCategory") end
end

local groundRay
function Plots.StandingTile(character,farm)
	if not character or not farm then return end
	local root=character:FindFirstChild("HumanoidRootPart")
	local humanoid=character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health<=0 or humanoid.Sit then return end
	if not groundRay then
		groundRay=RaycastParams.new()
		groundRay.RespectCanCollide=true
	end
	groundRay.FilterDescendantsInstances={character}
	local reach=humanoid.HipHeight+root.Size.Y/2+(humanoid.RigType==Enum.HumanoidRigType.R6 and 2 or 0)+.5
	local hit=workspace:Raycast(root.Position,-Vector3.yAxis*reach,groundRay)
	local tile=hit and hit.Instance
	if tile and (tile:GetAttribute("PlotTop") or tile.Name=="PlotSurface") then tile=tile.Parent end
	if tile and tile.Parent==farm and Plots.Tiles[tile:GetAttribute("PlotId")] then return tile end
	-- On top of a rock the ray finds the stone (or nothing), not a plot. Work out the plot from where the
	-- character stands in the farm's grid instead: a rock-covered plot counts while the character is on or
	-- just above the rock.
	do
		local frame=farm:GetAttribute("FarmFrame")
		if typeof(frame)=="CFrame" then
			local at=frame:PointToObjectSpace(root.Position)
			local x=math.round(at.X/Plots.Size)
			local row=math.floor((at.Z-Plots.EntryZ)/Plots.Size)+1
			local id=Plots.Index[row..":"..x]
			local plot=id and Plots.Tiles[id]
			local square=plot and farm:FindFirstChild("Plot "..id)
			local above=plot and at.Y-plot.Height
			if square and square:GetAttribute("FarmRock") and above>=0 and above<=16 then return square end
		end
	end
end

-- Accept a just-crossed plot from a held-action queue while keeping requests near the player.
function Plots.ActionTile(character,farm,id)
	if id==nil then return Plots.StandingTile(character,farm) end
	if type(id)~="number" or id%1~=0 then return end
	local plot=Plots.Tiles[id]
	local tile=plot and farm and farm:FindFirstChild("Plot "..id)
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	local frame=farm and farm:GetAttribute("FarmFrame")
	if not tile or not root or not humanoid or humanoid.Health<=0 or humanoid.Sit or typeof(frame)~="CFrame" then return end
	local at=frame:PointToObjectSpace(root.Position)
	local centreX=plot.X*Plots.Size
	local centreZ=Plots.EntryZ+(plot.Row-1)*Plots.Size+Plots.Size/2
	local dx,dz=at.X-centreX,at.Z-centreZ
	local tolerance=Plots.Size/2
	if math.abs(dx)>Plots.Size/2+tolerance or math.abs(dz)>Plots.Size/2+tolerance
		or dx*dx+dz*dz>(Plots.Size+tolerance)^2 then return end
	local above=at.Y-plot.Height
	if above < -1 or above > 12 then return end
	return tile
end

return Plots
