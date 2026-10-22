-- Run in the server command bar during Play. Restores the player's original profile.
local p=game.Players:GetPlayers()[1];assert(p and p:GetAttribute("ProfileReady"))
local s=game.ServerScriptService;local Codec=require(s.ProfileCodec);local Construction=require(s.MinerConstruction)
local Miners=require(s.MinersService);local Economy=require(s.Economy)
local snapshot=Codec.Capture(p);local root=p.Character.HumanoidRootPart;local original=root.CFrame
local ok,err=pcall(function()
 p.Miners:ClearAllChildren();p.Placements:ClearAllChildren()
 for _,v in p.Inventory:GetChildren() do v.Value=0 end
 p.leaderstats.Cash.Value=10000;p.Warehouse.Clay.Value=100;p.Warehouse.Copper.Value=100
 local cash=p.leaderstats.Cash.Value
 Construction.Start(p,"H1|E1|B1|F1")
 local items=p.Miners:GetChildren();assert(#items==1 and items[1]:GetAttribute("Building"),"No reserved build")
 local item=items[1];local after=p.leaderstats.Cash.Value;assert(after<cash,"Build did not charge")
 Construction.Start(p,"H1|E1|B1|F1");assert(#p.Miners:GetChildren()==1 and p.leaderstats.Cash.Value==after,"Duplicate charge/build")
 root.CFrame=workspace.MiningValley.MinerSpots.WorkshopRepair_1.CFrame*CFrame.new(0,3,0)
 assert(Miners.Swap(p,"WorkshopRepair_1",item.Name)=="Wait for this miner to finish building.")
 assert(Economy.EditMiner(p,item.Name,"H2|E1|B1|F1")=="Wait for this miner to finish building.")
 assert(Codec.Capture(p).Miners[item.Name],"Paid build would be lost on disconnect")
 task.wait(3.2)
 assert(item.Parent==p.Miners and item:GetAttribute("Building")==false,"Build did not complete")
 assert(p.leaderstats.Cash.Value==after,"Completion charged twice")
 print("PASS MINER CONSTRUCTION: reservation, single charge, duplicate guard, install/edit lock, save safety and timed completion")
end)
for _,name in {"Miners","Placements","Pickaxes"} do p[name]:ClearAllChildren() end
Codec.Apply(p,snapshot);require(s.ShopService).Give(p);root.CFrame=original
assert(ok,err)
