-- Server command bar during Play. Restores the original profile after transactional checks.
local p=game.Players:GetPlayers()[1];assert(p and p:GetAttribute("ProfileReady"))
local s=game.ServerScriptService;local Items=require(s.BagItems);local Miners=require(s.MinersService);local Economy=require(s.Economy);local Codec=require(s.ProfileCodec)
local C=require(game.ReplicatedStorage.Mining.Config);local R=require(game.ReplicatedStorage.Mining.Rules)
local snapshot=Codec.Capture(p);local root=p.Character.HumanoidRootPart;local original=root.CFrame
local map=workspace.MiningValley
local ok,err=pcall(function()
 for _,name in ipairs({"Miners","Placements"}) do p[name]:ClearAllChildren() end
 for ore in pairs(C.Ores) do p.Inventory[ore].Value=0;p.Warehouse[ore].Value=0 end
 p.leaderstats.Cash.Value=10000
 local miner=Items.Miner(p,"H1|E1|B1|F1",nil,0);local id=miner.Name
 root.CFrame=map.MinerSpots.WorkshopRepair_1.CFrame*CFrame.new(0,3,0)
 Miners.Swap(p,"WorkshopRepair_1",id);local record=p.Placements.WorkshopRepair_1
 assert(record:GetAttribute("HeadDurability")==0,"Placement healed drill")
 p.Inventory.Clay.Value=1;Miners.Repair(p,"WorkshopRepair_1")
 assert(record:GetAttribute("HeadDurability")==200 and p.Inventory.Clay.Value==0,"Partial repair/cost")
 p.Warehouse.Clay.Value=1;Miners.Repair(p,"WorkshopRepair_1")
 assert(record:GetAttribute("HeadDurability")==400 and p.Warehouse.Clay.Value==0,"Warehouse repair")
 record:SetAttribute("HeadDurability",320);p.Inventory.Clay.Value=1;Miners.Repair(p,"WorkshopRepair_1")
 assert(record:GetAttribute("HeadDurability")==400 and p.Inventory.Clay.Value==0,"80 percent top-up rounding")
 p.Inventory.Clay.Value=5;Miners.Repair(p,"WorkshopRepair_1");assert(p.Inventory.Clay.Value==5,"Over-repair charged")
 Miners.Tick(p,50);assert(record:GetAttribute("Stored")==0 and record:GetAttribute("HeadDurability")==400,"Repair bay must stay idle")
 Miners.Swap(p,"WorkshopRepair_1","");assert(p.Miners[id]:GetAttribute("HeadDurability")==400)
 p.Miners[id]:SetAttribute("HeadDurability",2)
 root.CFrame=map.MinerSpots.MudTest_1.CFrame*CFrame.new(0,3,5)
 Miners.Swap(p,"MudTest_1",id);record=p.Placements.MudTest_1
 Miners.Tick(p,4);assert(record:GetAttribute("HeadDurability")==0,"Mud wear")
 local produced=record:GetAttribute("Stored")+p.Inventory.Mud.Value;assert(produced==1)
 Miners.Tick(p,40);assert(record:GetAttribute("Stored")+p.Inventory.Mud.Value==produced,"Broken miner kept drilling")
 Miners.Repair(p,"MudTest_1");Miners.Tick(p,4)
 assert(record:GetAttribute("HeadDurability")==398 and record:GetAttribute("Stored")+p.Inventory.Mud.Value==produced+1,"Repair did not resume drilling")
 record:SetAttribute("HeadDurability",0)
 local saved=Codec.Capture(p);p.Miners:ClearAllChildren();p.Placements:ClearAllChildren();p.Pickaxes:ClearAllChildren();Codec.Apply(p,saved)
 assert(p.Placements.MudTest_1:GetAttribute("HeadDurability")==0,"Save healed broken miner")
 root.CFrame=map.MinerSpots.MudTest_1.CFrame*CFrame.new(0,3,0);Miners.Swap(p,"MudTest_1","")
 assert(p.Miners[id]:GetAttribute("HeadDurability")==0,"Returning healed miner")
 p.Inventory.Copper.Value=4;p.Inventory.Coal.Value=1
 local cash=p.leaderstats.Cash.Value;Economy.EditMiner(p,id,"H1|E2|B1|F1")
 assert(p.leaderstats.Cash.Value==cash-C.Engines.E2.Price,"Engine edit must charge full component cost")
 assert(p.Miners[id]:GetAttribute("HeadDurability")==0,"Engine edit healed drill")
 p.Inventory.Clay.Value=5;Economy.EditMiner(p,id,"H2|E2|B1|F1")
 assert(p.Miners[id]:GetAttribute("HeadDurability")==C.Heads.H2.Durability,"New head not fresh")
 root.CFrame=map.SellShop.CFrame*CFrame.new(0,3,-5);p.Inventory.Mud.Value=3
 local result=require(s.MiningService).Sell(p,map.SellShop,{Mud=3});assert(p.Inventory.Mud.Value==0,"Zero-value mud cannot be emptied")
 print("PASS MINER REPAIRS: partial/full/rounded repairs, bag/warehouse payment, idle bays, mud wear, broken stop/save/return, full-price edits, head replacement and zero-value sale")
end)
for _,name in ipairs({"Miners","Placements","Pickaxes"}) do p[name]:ClearAllChildren() end
Codec.Apply(p,snapshot);require(s.ShopService).Give(p);root.CFrame=original
assert(ok,err)
