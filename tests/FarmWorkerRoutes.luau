local Plots=require("../src/FarmPlots")
local Routes=require("../src/FarmWorkerRoutes")

local function id(row,x) return Plots.Index[row..":"..x] end
local a,b=id(1,0),id(1,1)
local path=Routes.Between(Plots.Tiles,a,b,Plots.Index)
assert(#path==1 and path[1]==b,"neighboring crops are reached directly")
path=Routes.Between(Plots.Tiles,id(2,-1),id(2,1),Plots.Index)
assert(#path==1 and path[1]==id(2,1),"clear field routes take a straight line")
assert(#Routes.Between(Plots.Tiles,a,a,Plots.Index)==0,"same plot needs no travel")
assert(Routes.Between(Plots.Tiles,a,-1,Plots.Index)==nil,"unknown plots are rejected")

local isolated={
	[1]={X=0,Row=1,Height=0,Neighbors={2}},
	[2]={X=1,Row=1,Height=5,Neighbors={1}},
}
assert(Routes.Between(isolated,1,2)==nil,"unsafe drops use the authored route")

for from=1,Plots.Count,17 do
	local first=Plots.UnlockOrder[from]
	for to=1,Plots.Count,31 do
		local target=Plots.UnlockOrder[to]
		local route=Routes.Between(Plots.Tiles,first,target,Plots.Index)
		if route and first~=target then
			assert(route[#route]==target,"route ends at the requested crop")
		end
	end
end
print("PASS: farmer routes between crops, straight paths and unsafe drops")
