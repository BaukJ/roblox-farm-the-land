-- Server command bar during Play. Exercises actual death and heartbeat walk-over pickup.
local p=game.Players:GetPlayers()[1];assert(p:GetAttribute("ProfileReady"))
local server=game.ServerScriptService;local Chests=require(server.DeathChests);local Items=require(server.BagItems);local Codec=require(server.ProfileCodec);local Shop=require(server.ShopService);local P=require(game.ReplicatedStorage.Mining.Progression)
local saved=Codec.Capture(p);local origin=p.Character.HumanoidRootPart.CFrame;local chest
local ok,err=pcall(function()
 Items.LoseCarried(p);p:SetAttribute("XP",0);p:SetAttribute("Level",1)
 local wood=Items.Pickaxe(p,"Wooden",175);local copper=Items.Pickaxe(p,"Copper",512);local miner=Items.Miner(p,"H1|E1|B1|F1",nil,73)
 p.Inventory.Clay.Value=4;p.Inventory.Copper.Value=6
 local cash=p.leaderstats.Cash.Value;local warehouse=p.Warehouse.Copper.Value
 p.Character.HumanoidRootPart.CFrame=CFrame.new(10,6,24);p.Character.Humanoid.Health=0;task.wait(.4)
 for _,item in workspace.DroppedItems:GetChildren() do if item:GetAttribute("OwnerUserId")==p.UserId then chest=item end end
 assert(chest and chest:GetAttribute("DroppedAt"),"Shared timed death chest missing")
 assert(#p.Pickaxes:GetChildren()==0 and #p.Miners:GetChildren()==0 and p.Inventory.Clay.Value==0)
 assert(p.leaderstats.Cash.Value==cash and p.Warehouse.Copper.Value==warehouse)
 local deadline=os.clock()+12
 repeat task.wait(.2) until p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChildOfClass("Humanoid") and p.Character.Humanoid.Health>0 or os.clock()>deadline
 assert(p.Character.Humanoid.Health>0)
 p.Character.HumanoidRootPart.CFrame=chest.CFrame*CFrame.new(0,2,0);task.wait(.6)
 assert(chest.Parent and p.Inventory.Clay.Value==4 and p.Inventory.Copper.Value==0 and #p.Pickaxes:GetChildren()==1)
 assert(p.Pickaxes:FindFirstChild(wood.Name):GetAttribute("Durability")==175)
 p:SetAttribute("XP",P.XPForLevel(4));p:SetAttribute("Level",4);task.wait(.6)
 assert(chest.Parent and p.Inventory.Copper.Value==0 and #p.Pickaxes:GetChildren()==2,"The pickaxe unlock precedes the Copper ore unlock")
 p:SetAttribute("XP",P.XPForLevel(5));p:SetAttribute("Level",5);task.wait(.6)
 assert(chest.Parent and p.Inventory.Copper.Value==6 and #p.Pickaxes:GetChildren()==2 and #p.Miners:GetChildren()==0)
 assert(p.Pickaxes:FindFirstChild(copper.Name):GetAttribute("Durability")==512)
 p:SetAttribute("XP",P.XPForLevel(15));p:SetAttribute("Level",15);task.wait(.6)
 assert(not chest.Parent and p.Miners:FindFirstChild(miner.Name):GetAttribute("HeadDurability")==73)
 assert(Chests.Collect(p,chest)==0)
 print("PASS LIVE shared death chest, real walk-over partial pickup, ore/tool/miner level gates, preserved wear, no duplicate claims")
end)
if chest and chest.Parent then chest:Destroy() end
for _,name in {"Pickaxes","Miners","Placements"} do p[name]:ClearAllChildren() end
Codec.Apply(p,saved);Shop.Give(p)
if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then p.Character.HumanoidRootPart.CFrame=origin end
assert(ok,err)
