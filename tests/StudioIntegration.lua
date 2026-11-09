-- Paste into Studio SERVER command bar during Play. Restores player state, even on failure.
task.spawn(function()
 local p=game.Players:GetPlayers()[1]; assert(p and p:GetAttribute("ProfileReady"),"Profile not ready")
 local S=game.ServerScriptService; local C=require(game.ReplicatedStorage.Mining.Config)
 local R=require(game.ReplicatedStorage.Mining.Rules); local P=require(game.ReplicatedStorage.Mining.Progression)
 local M=require(S.MiningService); local E=require(S.Economy); local N=require(S.MinersService)
 local Codec=require(S.ProfileCodec); local Shop=require(S.ShopService); local Controller=require(S.MiningController)
 local map=workspace.MiningValley; local root=p.Character.HumanoidRootPart
 local saved=Codec.Capture(p); local start=root.CFrame
 local function clear() for _,folder in ipairs({p.Inventory,p.Warehouse}) do for _,v in ipairs(folder:GetChildren()) do v.Value=0 end end; p.Miners:ClearAllChildren(); p.Placements:ClearAllChildren(); M.Cleanup(p) end
 local function at(part) root.CFrame=part.CFrame*CFrame.new(0,2,0) end
 local ok,err=xpcall(function()
  assert(#C.OreOrder>=20 and #C.PickaxeOrder>=10 and #C.HeadOrder>=10 and #C.EngineOrder>=10 and #C.BasketOrder>=10)
  assert(#map.MinerSpots:GetChildren()==#C.OreOrder*2)
  local tool=p.Character:FindFirstChildOfClass("Tool"); assert(tool and tool:GetAttribute("PickaxeId")=="Wooden","Initial equip")
  local grip=p.Character:FindFirstChild("RightGrip",true); assert(grip and grip.Part1==tool.Handle,"Initial grip")
  clear(); for id in pairs(C.Upgrades) do p:SetAttribute(id,0) end
  at(map.ClayWall); assert(M.Check(p,map.ClayWall)); M.Mine(p,map.ClayWall); assert(p.Inventory.Clay.Value==1)
  at(map.CopperWall); assert(M.Check(p,map.CopperWall),"Wood can mine the willow-side clay")
  at(map.ClayOutcrop1_3); assert(not M.Check(p,map.ClayOutcrop1_3),"Wood cannot mine copper")
  p:SetAttribute("EquippedPickaxe",C.PickaxeOrder[5]); Shop.Give(p); at(map.ClayWall)
  clear(); M.Mine(p,map.ClayWall); assert(p.Inventory.Clay.Value==3,"Strength 6 / clay 2")
  p.Inventory.Clay.Value=29; M.Cleanup(p); M.Mine(p,map.ClayWall); assert(p.Inventory.Clay.Value==30,"Clamped yield")
  print("PASS catalog, first equip and strength-based yield")
  clear(); p.Inventory.Clay.Value=30; E.Transfer(p,"Clay",100); assert(p.Warehouse.Clay.Value==30 and p.Inventory.Clay.Value==0)
  p.Warehouse.Clay.Value=100; p.Inventory.Copper.Value=29; E.Transfer(p,"Clay",-100); assert(p.Inventory.Clay.Value==1 and p.Warehouse.Clay.Value==99)
  E.Transfer(p,"Clay",100); assert(p.Warehouse.Clay.Value==100); E.Transfer(p,"Copper",100); assert(p.Inventory.Copper.Value==29)
  local before=p.Warehouse.Clay.Value; E.Transfer(p,"Clay",0/0); assert(p.Warehouse.Clay.Value==before)
  at(map.UpgradeShop); p.leaderstats.Cash.Value=10000; Shop.BuyUpgrade(p,"WarehouseCapacity"); Shop.BuyUpgrade(p,"WarehouseCapacity"); assert(P.WarehouseCapacity(p)==300)
  print("PASS bidirectional warehouse, capacity and repeatable storage upgrades")
  clear(); p.leaderstats.Cash.Value=1000; p.Inventory.Clay.Value=5; p.Inventory.Copper.Value=1; p.Warehouse.Clay.Value=20; p.Warehouse.Copper.Value=10
  local key="H1|E1|B1"; E.PurchaseMiner(p,key)
  assert(p.leaderstats.Cash.Value==900 and p.Inventory.Clay.Value==0 and p.Inventory.Copper.Value==0 and p.Warehouse.Clay.Value==17 and p.Warehouse.Copper.Value==9,"Bag-first payment")
  E.PurchaseMiner(p,key); assert(p.Miners[key].Value==2 and #p.Miners:GetChildren()==1 and R.BagUsed(p)==2,"Identical build stack")
  local money=p.leaderstats.Cash.Value; p.Warehouse:ClearAllChildren(); for _,ore in ipairs(C.OreOrder) do local v=Instance.new("IntValue"); v.Name=ore; v.Parent=p.Warehouse end
  E.PurchaseMiner(p,key); assert(p.leaderstats.Cash.Value==money and p.Miners[key].Value==2,"Failed purchase atomicity")
  at(map.MinerSpots.Clay_1); N.Swap(p,"Clay_1",key); assert(p.Placements.Clay_1 and p.Miners[key].Value==1)
  root.CFrame=CFrame.new(0,4,110); local record=p.Placements.Clay_1; N.Tick(p,4); assert(record:GetAttribute("Stored")==1)
  N.Tick(p,100); assert(record:GetAttribute("Stored")==10 and record:GetAttribute("Progress")==0,"Basket cap/pause")
  p.Inventory.Coal.Value=28; at(map.MinerSpots.Clay_1); N.Tick(p,0); assert(p.Inventory.Clay.Value==1 and record:GetAttribute("Stored")==9,"Partial automatic collection")
  N.Swap(p,"Clay_1",""); assert(record.Parent,"Full-bag removal must fail without deleting miner")
  p.Inventory.Coal.Value=0; N.Swap(p,"Clay_1",""); assert(not record.Parent and p.Miners[key].Value==2 and p.Inventory.Clay.Value==10,"Retrieve preserves ore/build")
  at(map.MinerSpots.Copper_1); N.Swap(p,"Copper_1",key); assert(not p.Placements:FindFirstChild("Copper_1"),"Weak head installed")
  print("PASS miner payments, stacking, placement, live production, basket pause, collection and safe removal")
  -- Round-trip into a separate schema, leaving the live player's snapshot untouched.
  local data=Codec.Capture(p); local fake=Instance.new("Folder")
  for _,name in ipairs({"leaderstats","OwnedPickaxes","Inventory","Warehouse","Miners","Placements"}) do local f=Instance.new("Folder"); f.Name=name; f.Parent=fake end
  local cash=Instance.new("IntValue"); cash.Name="Cash"; cash.Parent=fake.leaderstats
  for _,ore in ipairs(C.OreOrder) do for _,f in ipairs({fake.Inventory,fake.Warehouse}) do local v=Instance.new("IntValue"); v.Name=ore; v.Parent=f end end
  assert(Codec.Apply(fake,data)); local copy=Codec.Capture(fake)
  assert(copy.Cash==data.Cash and copy.Miners[key]==2 and copy.Inventory.Clay==10 and copy.Upgrades.WarehouseCapacity==2)
  assert(not Codec.Apply(fake,{Version=999})); fake:Destroy()
  clear(); p:SetAttribute("EquippedPickaxe","Wooden"); Shop.Give(p); p:SetAttribute("ContinuousMining",0); at(map.ClayWall)
  Controller.Start(p,map.ClayWall); task.wait(.2); assert(p.Inventory.Clay.Value==0); Controller.Stop(p); task.wait(.6); assert(p.Inventory.Clay.Value==0)
  Controller.Start(p,map.ClayWall); task.wait(.85); assert(p.Inventory.Clay.Value==1); task.wait(.8); assert(p.Inventory.Clay.Value==1)
  p:SetAttribute("ContinuousMining",1); p:SetAttribute("MiningSpeed",5); M.Cleanup(p); local n=p.Inventory.Clay.Value; Controller.Start(p,map.ClayWall); task.wait(.8); Controller.Stop(p); assert(p.Inventory.Clay.Value>=n+2)
  print("PASS profile round-trip, cancellation, single/continuous mining and accelerated awards")
 end,debug.traceback)
 Controller.Stop(p); clear(); Codec.Apply(p,saved); root.CFrame=start; Shop.Give(p)
 if not ok then warn("INTEGRATION FAILED: "..err) else print("ALL INTEGRATION CHECKS PASSED; player restored") end
end)
