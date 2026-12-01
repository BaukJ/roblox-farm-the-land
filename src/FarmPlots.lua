local Plots = {Start = 5, LayoutVersion = 4, Size = 8, FirstRise = 1.05, SecondRise = 1.4, ThirdRise = 2, FourthRise = 2.5, UpperRise = 3, Tiles = {}, Index = {}, UnlockOrder = {}, Terraces = {}}
Plots.CenterFirstRow = 13
Plots.CenterLastRow = 19
local originalWidths = {5,7,9,9,11,11,13,13,15,15,15}
local extraPerSide = {0,0,0,1,1,1,1,2,2,2,3}
local legacyRows = #originalWidths*3
-- Ledges added after launch. Their plots are appended last so every existing plot keeps its ID.
local ledgeCount = #originalWidths+1
Plots.Depth = ledgeCount*3

function Plots.Rise(terrace)
	if terrace<=1 then return 0 end
	if terrace==2 then return Plots.FirstRise end
	if terrace==3 then return Plots.SecondRise end
	if terrace==4 then return Plots.ThirdRise end
	if terrace==5 then return Plots.FourthRise end
	return Plots.UpperRise
end

local function add(x, row, terrace, height)
	local id = #Plots.Tiles+1
	Plots.Tiles[id] = {X=x, Row=row, Height=height, Terrace=terrace, UnlockRank=id}
	Plots.Index[row..":"..x] = id
	Plots.UnlockOrder[id] = id
	table.insert(Plots.Terraces[terrace],id)
end

for index=1,ledgeCount do Plots.Terraces[index]={} end
local heights={0}
for terrace=2,ledgeCount do heights[terrace]=heights[terrace-1]+Plots.Rise(terrace) end
local function addColumn(x,row,terrace)
	-- Keep the center at fourth-terrace height through the first row of the seventh ledge.
	local inCenter=row>=Plots.CenterFirstRow and row<=Plots.CenterLastRow and math.abs(x)<=1
	local level=inCenter and 4 or terrace
	add(x,row,level,heights[level])
end
for row=1,legacyRows do
	local terrace=math.ceil(row/3)
	addColumn(0,row,terrace)
	for x=1,(originalWidths[terrace]-1)/2 do
		addColumn(-x,row,terrace)
		addColumn(x,row,terrace)
	end
end

-- Append the new edge tiles so existing crops and ownership keep their plot IDs.
for row=1,legacyRows do
	local terrace=math.ceil(row/3)
	local originalEdge=(originalWidths[terrace]-1)/2
	for offset=1,extraPerSide[terrace] do
		addColumn(-originalEdge-offset,row,terrace)
		addColumn(originalEdge+offset,row,terrace)
	end
end

-- Add another column per side relative to the ledge immediately below.
for row=1,legacyRows do
	local terrace=math.ceil(row/3)
	local previousEdge=(originalWidths[terrace]-1)/2+extraPerSide[terrace]
	local edge=(Plots.Start-1)/2+terrace-1
	for x=previousEdge+1,edge do
		addColumn(-x,row,terrace)
		addColumn(x,row,terrace)
	end
end

-- The twelfth ledge: three rows, one column wider each side than the ledge below.
for row=legacyRows+1,Plots.Depth do
	local terrace=math.ceil(row/3)
	local edge=(Plots.Start-1)/2+terrace-1
	addColumn(0,row,terrace)
	for x=1,edge do
		addColumn(-x,row,terrace)
		addColumn(x,row,terrace)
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
	Plots.AdminTiles[id]={X=x,Row=row,Height=0,Terrace=0,UnlockRank=0,Neighbors={},Admin=true}
	Plots.Index[key]=id
	return id
end

function Plots.Owns(data,id)
	if Plots.AdminTiles[id] then return data.AdminFarm==true end
	return id<=data.Owned or data.ExtraPlots[tostring(id)]==true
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

function Plots.Cost(terrace,purchasedOnTerrace)
	local base=4*10^(terrace-1)
	return math.min(1e12,math.max(base+purchasedOnTerrace,math.round(base*1.065^purchasedOnTerrace)))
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
			if not cell or (bush and Plots.Tiles[cell].Height~=tile.Height) then return end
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
end

return Plots
