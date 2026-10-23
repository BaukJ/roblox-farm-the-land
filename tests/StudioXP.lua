-- Server command bar in Studio Play. Restores the profile and position afterwards.
local p=game.Players:GetPlayers()[1];assert(p:GetAttribute("ProfileReady"))
local s=game.ServerScriptService;local R=game.ReplicatedStorage.Mining
local C=require(R.Config);local P=require(R.Progression);local Rules=require(R.Rules)
local Items=require(s.BagItems);local Shop=require(s.ShopService);local Mine=require(s.MiningService);local E=require(s.Economy);local Codec=require(s.ProfileCodec)
local saved=Codec.Capture(p);local location=p.Character.HumanoidRootPart.CFrame
local ok,err=pcall(function()
 local map=workspace.MiningValley
 assert(not map.MinerSpots:FindFirstChild("Copper_1") and not map.MinerSpots:FindFirstChild("Copper_2"))
 assert(map.MinerSpots:FindFirstChild("Coal_1") and not map.MinerSpots:FindFirstChild("Coal_2"))
 p:SetAttribute("XP",0);p:SetAttribute("Level",1);p.leaderstats.Cash.Value=10000
 p.Character.HumanoidRootPart.CFrame=map.PickaxeShop.CFrame*CFrame.new(0,2,-5)
 Shop.BuyOrEquip(p,"Copper");assert(p.leaderstats.Cash.Value==10000,"Level bypass")
 p:SetAttribute("XP",P.XPForLevel(4));p:SetAttribute("Level",4)
 Shop.BuyOrEquip(p,"Copper");assert(p.leaderstats.Cash.Value==9500,"Copper should cost only cash")
 assert(E.PurchaseMiner(p,"H1|E1|B1|F1"):find("Requires level"))
 for _,ore in p.Inventory:GetChildren() do ore.Value=0 end
 local item=Items.Pickaxe(p,"Titanium");p:SetAttribute("EquippedPickaxeItem",item.Name);Shop.Give(p)
 local wall=map:FindFirstChild("ClayWall");assert(wall)
 p.Character.HumanoidRootPart.CFrame=wall.CFrame*CFrame.new(0,0,-6)
 Mine.Cleanup(p);local xp=p:GetAttribute("XP");local _,success=Mine.Mine(p,wall)
 assert(success and p.Inventory.Clay.Value==5 and p:GetAttribute("XP")==xp+2,"Multi-yield XP")
 assert(Codec.Capture(p).XP==xp+2)
 p:SetAttribute("XP",P.XPForLevel(C.MinersLevel));p:SetAttribute("Level",C.MinersLevel)
 p.Inventory.Clay.Value=8;p.Inventory.Copper.Value=2
 local _,miner=E.PurchaseMiner(p,"H1|E1|B1|F1");assert(miner and p.Inventory.Clay.Value==0 and p.Inventory.Copper.Value==0)
 assert(P.BuildRequiredLevel("H1|E10|B1|F1")==100)
 print("PASS live XP award, purchase/workshop gates, sparse early stations, miner payment and XP capture")
end)
for _,name in {"Pickaxes","Miners","Placements"} do p[name]:ClearAllChildren() end
Codec.Apply(p,saved);Shop.Give(p);Mine.Cleanup(p);p.Character.HumanoidRootPart.CFrame=location
assert(ok,err)
