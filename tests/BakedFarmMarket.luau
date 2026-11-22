local r=require("@lune/roblox")
local fs=require("@lune/fs")
local map=r.deserializePlace(fs.readFile("FarmTheLand.rbxlx")):GetService("Workspace").MiningValley
local plots=require("../src/FarmPlots")
assert(map:GetAttribute("FarmMarket") and not map:FindFirstChild("ExplorationRooms"))
assert(#map.Farms:GetChildren()==8 and map:FindFirstChild("Crops"))
for _,farm in map.Farms:GetChildren() do
	for id,tile in plots.Tiles do
		local part=farm["Plot "..id]
		assert(part:GetAttribute("PlotId")==id)
		local surface=part.PlotSurface
		assert(surface:GetAttribute("PlotId")==id and surface.CanCollide and part.CanCollide)
		assert(math.abs(surface.CFrame.Position.Y+surface.Size.Y/2-tile.Height)<.001)
		assert(surface.Size.X<part.Size.X and surface.Size.Z<part.Size.Z)
		assert(math.abs(part.CFrame.Position.Y+part.Size.Y/2-(tile.Height-.16))<.001)
		assert((part:FindFirstChild("Furrow")~=nil) == (tile.UnlockRank<=plots.Start))
	end
end
for _,id in {"BinLeft","BinRight"} do
	local bin=map.SharedBins[id]
	assert(math.abs(bin.Size.Y-2.904)<.002)
	for _,counter in {"PickaxeShop","TempleShop","SellShop"} do
		assert((bin.CFrame.Position-map[counter].CFrame.Position).Magnitude>17)
	end
end
local signs={}
for _,descendant in map:GetDescendants() do
	if descendant:IsA("TextLabel") and descendant.Name=="Caption" then signs[descendant.Text]=true end
end
assert(signs.Shop and signs.Upgrades and signs.Sell and signs.Farmers and not signs.Items and not signs.Temple)
assert(map.CampSpawn and map.PickaxeShop and map.TempleShop and map.SellShop and map.PedlarSpot)
assert(map.FarmersShop and not map.FarmersShop.CanCollide and map.FarmerHome and map.FarmerExit)
local door=map["Octagonal Market"].Farmers.Doorway
assert(door.CanCollide and door.Size.Y>=5)
print("PASS: eight baked farms, unlocked furrows, smaller bins and Farmers doorway")
