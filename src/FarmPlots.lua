local Plots = {Start = 81, LayoutVersion = 3, Size = 5.5, Step = .8, Tiles = {}, Index = {}, UnlockOrder = {}}
local widths = {5,7,9,9,11,11,13,13,15,15,15}
Plots.Depth = #widths*3

local function add(x, row, terrace)
	local id = #Plots.Tiles+1
	Plots.Tiles[id] = {X=x, Row=row, Height=(terrace-1)*Plots.Step, UnlockRank=id}
	Plots.Index[row..":"..x] = id
	Plots.UnlockOrder[id] = id
end

for row=1,Plots.Depth do
	local terrace=math.ceil(row/3)
	add(0,row,terrace)
	for x=1,(widths[terrace]-1)/2 do
		add(-x,row,terrace)
		add(x,row,terrace)
	end
end

function Plots.Cost(owned)
	return math.round(20 * 1.065 ^ (owned - Plots.Start))
end

function Plots.Footprint(id, tree)
	local tile = Plots.Tiles[id]
	if not tile then return end
	if not tree then return {id} end
	local cells = {}
	for row = tile.Row - 4, tile.Row + 4 do
		for x = tile.X - 4, tile.X + 4 do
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
	if tile and tile.Name=="PlotSurface" then tile=tile.Parent end
	if tile and tile.Parent==farm and Plots.Tiles[tile:GetAttribute("PlotId")] then return tile end
end

return Plots
