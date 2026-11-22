local Plots = {Start = 81, LayoutVersion = 2, Size = 5, Depth = 25, Radius = 33, Step = .8, Tiles = {}, Index = {}}

local function add(x, row)
	local id = #Plots.Tiles + 1
	Plots.Tiles[id] = {X = x, Row = row, Height = math.floor((row - 1) / 3) * Plots.Step}
	Plots.Index[row .. ":" .. x] = id
end

for row = 1, Plots.Depth do
	local halfWidth = math.min(9, 1 + math.max(0, math.floor((row - 3) / 2)))
	add(0, row)
	for x = 1, halfWidth do
		add(-x, row)
		add(x, row)
	end
end

-- Keep existing plot IDs stable for planted crops and harvest drops.
local legacyPlotCount = #Plots.Tiles
Plots.UnlockOrder = {}
local function unlock(id)
	table.insert(Plots.UnlockOrder,id)
	Plots.Tiles[id].UnlockRank=#Plots.UnlockOrder
end
for row = 1, 9 do
	for _, x in {0,-1,1,-2,2,-3,3,-4,4} do
		local key=row..":"..x
		if not Plots.Index[key] then add(x,row) end
		unlock(Plots.Index[key])
	end
end
for id = 1, legacyPlotCount do
	if not Plots.Tiles[id].UnlockRank then unlock(id) end
end

function Plots.LoadOwned(owned,layoutVersion)
	if layoutVersion == Plots.LayoutVersion then
		return math.clamp(owned,Plots.Start,#Plots.Tiles)
	end
	local legacyStart = 10
	local purchased = math.clamp(owned,legacyStart,legacyPlotCount) - legacyStart
	return math.min(Plots.Start+purchased,#Plots.Tiles)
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
