-- Server command bar during Play. Uses temporary state and restores the profile after respawn.
local p=game.Players:GetPlayers()[1];assert(p:GetAttribute("ProfileReady"))
local s=game.ServerScriptService;local Codec=require(s.ProfileCodec);local Shop=require(s.ShopService);local Sprint=require(s.SprintService);local Items=require(s.BagItems);local Miners=require(s.MinersService);local Pickups=require(s.Pickups)
local C=require(game.ReplicatedStorage.Mining.Config);local P=require(game.ReplicatedStorage.Mining.Progression)
local saved=Codec.Capture(p);local original=p.Character.HumanoidRootPart.CFrame
local ok,err=pcall(function()
 p:SetAttribute("XP",P.XPForLevel(C.MaxPlayerLevel));p:SetAttribute("Level",C.MaxPlayerLevel)
 local map=workspace.MiningValley;local root=p.Character.HumanoidRootPart
 assert(not map:FindFirstChild("TestCoinPile"),"Old coin pile remains")
 p:SetAttribute("Run",0);Sprint.Reset(p);Sprint.Request(p,true);Sprint.Step(p,0);assert(p.Character.Humanoid.WalkSpeed==16 and not p:GetAttribute("Sprinting"))
 root.CFrame=map.TempleShop.CFrame*CFrame.new(0,3,-5)
 p.leaderstats.Cash.Value=1000;p.Inventory.Clay.Value=4;p.Warehouse.Clay.Value=5
 Shop.BuyUpgrade(p,"Run");assert(p:GetAttribute("Run")==1 and p.Inventory.Clay.Value==4 and p.Warehouse.Clay.Value==5 and p.leaderstats.Cash.Value==900)
 Sprint.Request(p,true);Sprint.Step(p,0);assert(p.Character.Humanoid.WalkSpeed==18)
 p:SetAttribute("Run",29);p.leaderstats.Cash.Value=1e9;p.Warehouse.Diamond.Value=0;p.Inventory.Diamond.Value=0
 Shop.BuyUpgrade(p,"Run");assert(p:GetAttribute("Run")==29)
 p.Warehouse.Diamond.Value=P.UpgradeQuote(p,"Run").Ores.Diamond;Shop.BuyUpgrade(p,"Run");Sprint.Step(p,0);assert(p:GetAttribute("Run")==30 and p.Character.Humanoid.WalkSpeed==81)
 p:SetAttribute("Endurance",20);p:SetAttribute("Recovery",20);Sprint.Reset(p);assert(p:GetAttribute("Energy")==1000)
 root.CFrame=map.SellShop.CFrame*CFrame.new(0,3,-5);p.Inventory.Copper.Value=7;p.Warehouse.Copper.Value=11
 Shop.Sell(p,{Copper=3},"Warehouse");assert(p.Inventory.Copper.Value==7 and p.Warehouse.Copper.Value==8)
 local coin=Pickups.SpawnVillageCoin();assert(coin and coin:GetAttribute("CoinValue")==1)
 root.CFrame=coin.CFrame*CFrame.new(0,3,0);local cash=p.leaderstats.Cash.Value
 assert(Pickups.Collect(p,coin));assert(p.leaderstats.Cash.Value==cash+1 and not Pickups.Collect(p,coin))
 root.CFrame=map.MinerSpots.WorkshopRepair_1.CFrame*CFrame.new(0,3,0)
 local installed=Items.Miner(p,"H1|E1|B1|F1");Miners.Swap(p,"WorkshopRepair_1",installed.Name)
 Items.Pickaxe(p,"Wooden");Items.Miner(p,"H1|E1|B1|F1");p.Inventory.Clay.Value=9
 local bank=p.Warehouse.Copper.Value;cash=p.leaderstats.Cash.Value;p.Character.Humanoid.Health=0;task.wait(.3)
 assert(#p.Pickaxes:GetChildren()==0 and #p.Miners:GetChildren()==0 and p.Inventory.Clay.Value==0)
 assert(p.Warehouse.Copper.Value==bank and p.leaderstats.Cash.Value==cash and p.Placements:FindFirstChild("WorkshopRepair_1"))
 print("PASS LIVE PROGRESSION: running lock/purchase/speed, Diamond gate, energy cap, warehouse sale, shared coin and actual death loss")
end)
local deadline=os.clock()+12
while (not p.Character or not p.Character:FindFirstChildOfClass("Humanoid") or p.Character.Humanoid.Health<=0) and os.clock()<deadline do task.wait(.2) end
for _,name in {"Pickaxes","Miners","Placements"} do p[name]:ClearAllChildren() end
Codec.Apply(p,saved);Shop.Give(p);Sprint.Reset(p)
if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then p.Character.HumanoidRootPart.CFrame=original end
assert(ok,err)
