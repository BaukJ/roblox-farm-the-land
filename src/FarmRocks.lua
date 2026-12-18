-- Rocks and boulders that cover some farm squares. A square must be bought as usual, then its rock
-- cleared (for Gems) before anything can be planted on it. The layout is fixed, so cleared rocks are
-- saved by key and stay cleared through rebirths.
local Rocks = {
	GemsPerSquare = 20,
	-- A boulder covers two by two squares and can only appear from this ledge up.
	BoulderFirstLedge = 5,
	BoulderSize = 2,
	Seed = 20261130,
}

-- Rocks on a ledge cover one square for every six plots it has, rounded up.
Rocks.SquaresPerRock = 6
Rocks.MovedCornerKey = "2:1"
function Rocks.Budget(plotCount)
	return math.ceil(plotCount/Rocks.SquaresPerRock)
end

-- Gems to clear a rock: ledge number x 20 per square, so a boulder costs four times a single rock.
function Rocks.Cost(ledge,size)
	return ledge*Rocks.GemsPerSquare*size*size
end

local function generator(seed)
	local state=seed%2147483646+1
	return function()
		state=state*16807%2147483647
		return state/2147483647
	end
end

function Rocks.Build(Plots)
	local list,byTile,byKey={},{},{}
	for _,corner in {{X=-2,Key=Rocks.MovedCornerKey},{X=2,Key="2:2"}} do
		local id=Plots.Index["2:"..corner.X]
		local rock={Key=corner.Key,Ledge=1,Size=1,Cells={id},Cost=Rocks.Cost(1,1)}
		table.insert(list,rock)
		byTile[id],byKey[rock.Key]=rock,rock
	end
	for ledge=2,#Plots.Terraces do
		local random=generator(Rocks.Seed+ledge*104729)
		local tiles={}
		for _,id in Plots.Terraces[ledge] do
			if Plots.Tiles[id].UnlockRank>Plots.Start then table.insert(tiles,id) end
		end
		table.sort(tiles)
		for index=#tiles,2,-1 do
			local other=1+math.floor(random()*index)
			tiles[index],tiles[other]=tiles[other],tiles[index]
		end
		local function free(id)
			local tile=id and Plots.Tiles[id]
			return tile~=nil and not byTile[id] and tile.Terrace==ledge and tile.UnlockRank>Plots.Start
		end
		local function place(cells,size)
			local anchor=Plots.Tiles[cells[1]]
			local rock={Key=anchor.Row..":"..anchor.X,Ledge=ledge,Size=size,Cells=cells,Cost=Rocks.Cost(ledge,size)}
			table.insert(list,rock)
			byKey[rock.Key]=rock
			for _,id in cells do byTile[id]=rock end
		end
		local remaining=Rocks.Budget(#Plots.Terraces[ledge])
		while remaining>0 do
			local placed=false
			if ledge>=Rocks.BoulderFirstLedge and remaining>=Rocks.BoulderSize^2 and random()<.5 then
				for _,id in tiles do
					local tile=Plots.Tiles[id]
					local cells={id,Plots.Index[tile.Row..":"..(tile.X+1)],Plots.Index[(tile.Row+1)..":"..tile.X],Plots.Index[(tile.Row+1)..":"..(tile.X+1)]}
					if free(cells[1]) and free(cells[2]) and free(cells[3]) and free(cells[4]) then
						place(cells,Rocks.BoulderSize)
						remaining-=Rocks.BoulderSize^2
						placed=true
						break
					end
				end
			end
			if not placed then
				for _,id in tiles do
					if free(id) then
						place({id},1)
						remaining-=1
						placed=true
						break
					end
				end
			end
			if not placed then break end
		end
	end
	return {List=list,ByTile=byTile,ByKey=byKey}
end

return Rocks
