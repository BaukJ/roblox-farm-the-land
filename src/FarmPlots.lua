local Plots = {Start = 5, LayoutVersion = 4, Size = 8, FirstRise = 1.05, SecondRise = 1.4, RiseIncrease = .15, Tiles = {}, Index = {}, UnlockOrder = {}, Terraces = {}}
local widths = {5,7,9,9,11,11,13,13,15,15,15}
Plots.Depth = #widths*3

function Plots.Rise(terrace)
	if terrace<=1 then return 0 end
	if terrace==2 then return Plots.FirstRise end
	return Plots.SecondRise+(terrace-3)*Plots.RiseIncrease
end

local function add(x, row, terrace, height)
	local id = #Plots.Tiles+1
	Plots.Tiles[id] = {X=x, Row=row, Height=height, Terrace=terrace, UnlockRank=id}
	Plots.Index[row..":"..x] = id
	Plots.UnlockOrder[id] = id
	table.insert(Plots.Terraces[terrace],id)
end

for index in widths do Plots.Terraces[index]={} end
local height=0
for row=1,Plots.Depth do
	local terrace=math.ceil(row/3)
	if row%3==1 then height+=Plots.Rise(terrace) end
	add(0,row,terrace,height)
	for x=1,(widths[terrace]-1)/2 do
		add(-x,row,terrace,height)
		add(x,row,terrace,height)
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

function Plots.Owns(data,id)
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
	return math.max(base+purchasedOnTerrace,math.round(base*1.065^purchasedOnTerrace))
end

function Plots.Footprint(id, tree)
	local tile = Plots.Tiles[id]
	if not tile then return end
	if not tree then return {id} end
	local cells = {}
	for row = tile.Row - 1, tile.Row + 1 do
		for x = tile.X - 1, tile.X + 1 do
			local cell = Plots.Index[row .. ":" .. x]
			if not cell then return end
			table.insert(cells, cell)
		end
	end
	return cells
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
