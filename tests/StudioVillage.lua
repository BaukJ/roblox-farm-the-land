-- Server command bar during Play. Restores all test inventory and player position.
local p=game.Players:GetPlayers()[1]; assert(p and p:GetAttribute("ProfileReady"))
local map=workspace.MiningValley; local zone=map.WarehouseDelivery
local root=p.Character.HumanoidRootPart; local saved=root.CFrame
local bag,stored={},{}; local economy=require(game.ServerScriptService.Economy)
local config=require(game.ReplicatedStorage.Mining.Config)
local capacity=require(game.ReplicatedStorage.Mining.Progression).WarehouseCapacity(p)
for _,ore in ipairs(config.OreOrder) do bag[ore]=p.Inventory[ore].Value; stored[ore]=p.Warehouse[ore].Value end
local function clear() for _,ore in ipairs(config.OreOrder) do p.Inventory[ore].Value=0; p.Warehouse[ore].Value=0 end end
local ok,err=pcall(function()
 assert(map:GetAttribute("VillageVersion")==2)
 assert(#map.ShopWorkers:GetChildren()==5,"All shops have workers")
 clear(); p.Inventory.Clay.Value=20; p.Inventory.Copper.Value=10
 assert(economy.DepositAll(p)==30); assert(p.Inventory.Clay.Value==0 and p.Warehouse.Copper.Value==10)
 assert(economy.DepositAll(p)==0,"No repeated transfer")
 clear(); p.Warehouse.Clay.Value=capacity-3; p.Inventory.Clay.Value=10; p.Inventory.Copper.Value=5
 assert(economy.DepositAll(p)==3); assert(p.Inventory.Clay.Value==7 and p.Inventory.Copper.Value==5,"Overflow stays in bag")
 clear(); p.Inventory.Clay.Value=7; root.CFrame=zone.CFrame; task.wait(.5)
 assert(p.Inventory.Clay.Value==0 and p.Warehouse.Clay.Value==7,"Walk-in delivery did not fire")
 clear(); root.CFrame=saved; p.Inventory.Clay.Value=9; task.wait(.5)
 assert(p.Inventory.Clay.Value==9,"Deposit fired outside delivery bay")
 local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Include; params.FilterDescendantsInstances={map}; params.RespectCanCollide=true
 -- Delivery bay crosses the split side wall without an invisible obstruction.
 local side=zone.CFrame.RightVector
 assert(not workspace:Raycast(zone.Position-side*7,side*15,params),"Delivery doorway blocked")
 print("PASS VILLAGE: five workers, full/partial/repeated deposits, automatic walk-in delivery, distance guard, clear side doorway")
end)
root.CFrame=saved
for _,ore in ipairs(config.OreOrder) do p.Inventory[ore].Value=bag[ore]; p.Warehouse[ore].Value=stored[ore] end
assert(ok,err)
