-- Server command bar during Play; restores profile and location.
task.spawn(function()
 local p=game.Players:GetPlayers()[1]; local S=game.ServerScriptService;local C=require(game.ReplicatedStorage.Mining.Config)
 local codec=require(S.ProfileCodec);local shop=require(S.ShopService);local energy=require(S.SprintService);local debugTools=require(S.DebugService)
 local saved=codec.Capture(p);local root=p.Character.HumanoidRootPart;local start=root.CFrame
 local ok,err=xpcall(function()
  for _,folder in ipairs({p.Inventory,p.Warehouse}) do for _,v in ipairs(folder:GetChildren()) do v.Value=0 end end
  p.leaderstats.Cash.Value=1000;p.OwnedPickaxes:SetAttribute('Copper',false)
  root.CFrame=workspace.MiningValley.PickaxeShop.CFrame*CFrame.new(0,3,0)
  local price=C.Pickaxes.Copper.Price;local cost=C.Pickaxes.Copper.Costs.Clay
  shop.BuyOrEquip(p,'Copper');assert(p.leaderstats.Cash.Value==1000 and not p.OwnedPickaxes:GetAttribute('Copper'),'Missing ore purchase must not consume money')
  p.Inventory.Clay.Value=2;p.Warehouse.Clay.Value=cost
  shop.BuyOrEquip(p,'Copper')
  assert(p.leaderstats.Cash.Value==1000-price and p.Inventory.Clay.Value==0 and p.Warehouse.Clay.Value==2 and p.OwnedPickaxes:GetAttribute('Copper'),'Bag-first mixed payment')
  local cash=p.leaderstats.Cash.Value;shop.BuyOrEquip(p,'Copper');assert(p.leaderstats.Cash.Value==cash and p.Warehouse.Clay.Value==2,'Re-equip charged twice')
  p.OwnedPickaxes:SetAttribute('Iron',false);p.Inventory.Copper.Value=1;p.Warehouse.Copper.Value=0
  local before=codec.Capture(p);shop.BuyOrEquip(p,'Iron');assert(p.leaderstats.Cash.Value==cash and p.Inventory.Copper.Value==1 and p.Warehouse.Clay.Value==before.Warehouse.Clay,'Failed composite purchase not atomic')
  root.CFrame=start;energy.SpendMining(p,50);local beforeEnergy=p:GetAttribute('Energy');debugTools.Execute(p,'Energy');assert(p:GetAttribute('Energy')==beforeEnergy+10000,'Debug energy addition');energy.Step(p,1);assert(p:GetAttribute('Energy')>10000,'Bonus energy was capped')
  cash=p.leaderstats.Cash.Value;debugTools.Execute(p,'Money');assert(p.leaderstats.Cash.Value==cash+1000000,'Debug money')
  debugTools.Execute(p,'Pickaxe');local best=C.PickaxeOrder[#C.PickaxeOrder];assert(p:GetAttribute('EquippedPickaxe')==best and p.OwnedPickaxes:GetAttribute(best),'Debug pickaxe')
  cash=p.leaderstats.Cash.Value;debugTools.Execute(p,'unknown');assert(p.leaderstats.Cash.Value==cash,'Unknown debug action')
  print('PASS PICKAXE PAYMENTS: cash + ores, bag before warehouse, atomic failures, free re-equip; all three Studio debug actions')
 end,debug.traceback)
 p.Miners:ClearAllChildren();p.Placements:ClearAllChildren();codec.Apply(p,saved);root.CFrame=start;root.AssemblyLinearVelocity=Vector3.zero;shop.Give(p);energy.Reset(p)
 if not ok then warn(err) end
end)
