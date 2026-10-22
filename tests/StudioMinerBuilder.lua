-- Server command bar in Play. Checks delivery clearance and frame-bearing miner purchases.
local p=game.Players:GetPlayers()[1];assert(p and p:GetAttribute("ProfileReady"))
local map=workspace.MiningValley
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local to=map.WarehouseDelivery.Position;to=Vector3.new(to.X,3,to.Z)
for _,offset in ipairs({-3,0,3}) do
 local from=Vector3.new(0,3,43+offset)
 local target=to+Vector3.new(0,0,offset)
 local hit=workspace:Raycast(from,target-from,params)
 assert(not hit,"Delivery approach blocked by "..(hit and hit.Instance:GetFullName() or ""))
 for i=0,20 do assert(workspace:Raycast(from:Lerp(target,i/20),Vector3.new(0,-8,0),params),"Delivery path floor gap") end
end
local codec=require(game.ServerScriptService.ProfileCodec);local snapshot=codec.Capture(p)
local economy=require(game.ServerScriptService.Economy)
local rules=require(game.ReplicatedStorage.Mining.Rules)
local ok,err=pcall(function()
 p.leaderstats.Cash.Value=10000;p.Inventory.Clay.Value=8;p.Inventory.Copper.Value=2
 local count=#p.Miners:GetChildren();economy.PurchaseMiner(p,"H1|E1|B1|F1")
 assert(#p.Miners:GetChildren()==count+1,"Frame-bearing miner purchase failed")
 local saved=codec.Capture(p);local found=false
 for _,record in pairs(saved.Miners) do if record.Build=="H1|E1|B1|F1" then found=true;assert(rules.Build(record.Build).Frame=="F1") end end
 assert(found,"Frame lost on save")
end)
p.Pickaxes:ClearAllChildren();p.Miners:ClearAllChildren();p.Placements:ClearAllChildren();codec.Apply(p,snapshot);require(game.ServerScriptService.ShopService).Give(p)
assert(ok,err)
p.Character.HumanoidRootPart.CFrame=map.MinersShop.CFrame*CFrame.new(0,3,-5)
print("PASS MINER BUILDER: clear delivery route and floors, explicit basic-frame purchase and save compatibility")
