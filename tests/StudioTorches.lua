-- SERVER in disposable Studio Play. Synthetic instances only; no real profile grants.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsRunning())
local S=game.ServerScriptService;local C=require(game.ReplicatedStorage.Mining.Config)
local T=require(S.TorchesService);local R=require(game.ReplicatedStorage.Mining.Rules)
local D=require(S.DeathChests);local Model=require(game.ReplicatedStorage.Mining.TorchModel)
local fixture=Instance.new("Folder");fixture.Name="TorchAcceptance";fixture.Parent=workspace
local p={Name="SyntheticTorchMiner",UserId=-2,Parent=fixture}
function p:GetAttribute(k)return fixture:GetAttribute(k)end
function p:SetAttribute(k,v)fixture:SetAttribute(k,v)end
function p:FindFirstChild(k)return fixture:FindFirstChild(k)end
function p:FindFirstChildOfClass(k)return fixture:FindFirstChildOfClass(k)end
for _,name in {"Inventory","Warehouse","Pickaxes","Miners","leaderstats"} do local f=Instance.new("Folder");f.Name=name;f.Parent=fixture;p[name]=f end
for ore in C.Ores do for _,f in {p.Inventory,p.Warehouse} do local v=Instance.new("IntValue");v.Name=ore;v.Parent=f end end
local cash=Instance.new("IntValue");cash.Name="Cash";cash.Value=3000;cash.Parent=p.leaderstats
local character=Instance.new("Model");character.Parent=fixture;p.Character=character
local hum=Instance.new("Humanoid");hum.Parent=character
local root=Instance.new("Part");root.Name="HumanoidRootPart";root.Anchored=true;root.Transparency=1;root.CanCollide=false;root.Parent=character
local tool=Instance.new("Tool");tool.RequiresHandle=false;tool:SetAttribute("TorchTool",true);tool.Parent=character
local created={}
local ok,err=xpcall(function()
 p:SetAttribute("ProfileReady",true);p:SetAttribute("XP",0)
 root.CFrame=workspace.MiningValley.UpgradeShop.CFrame*CFrame.new(0,3,-4)
 p.Inventory.Coal.Value=4;p.Warehouse.Coal.Value=16
 T.Buy(p);assert(cash.Value==2000 and p:GetAttribute("Torches")==1 and p.Inventory.Coal.Value==0 and p.Warehouse.Coal.Value==10,"Exact gold/coal payment")
 T.Buy(p);assert(cash.Value==1000 and p:GetAttribute("Torches")==2 and p.Warehouse.Coal.Value==0)
 T.Buy(p);assert(cash.Value==1000 and p:GetAttribute("Torches")==2,"Missing coal charged")
 p.Inventory.Clay.Value=28;p.Warehouse.Coal.Value=10
 T.Buy(p);assert(cash.Value==1000 and p:GetAttribute("Torches")==2 and p.Warehouse.Coal.Value==10,"Full bag charged")
 p.Inventory.Clay.Value=0;p.Warehouse.Coal.Value=0
 root.CFrame=CFrame.new(0,500,0);T.Place(p);assert(p:GetAttribute("Torches")==2,"Invalid ground consumed torch")
 p.Warehouse.Coal.Value=10;T.Buy(p);assert(cash.Value==1000 and p:GetAttribute("Torches")==2,"Remote purchase charged");p.Warehouse.Coal.Value=0
 local room=workspace.MiningValley.ExplorationRooms:FindFirstChild("The Fossil Mouth");local c=room:GetAttribute("Center")
 root.CFrame=CFrame.new(c+Vector3.new(0,3,0))
 tool.Parent=fixture;T.Place(p);assert(p:GetAttribute("Torches")==2,"Unequipped placement consumed torch");tool.Parent=character
 local before={};for _,v in workspace.SharedTorches:GetChildren() do before[v]=true end
 R.TorchWrite(p,2,{150,210});T.Update(p)
 local placed=T.Place(p);assert(p:GetAttribute("Torches")==1,placed)
 local torch;for _,v in workspace.SharedTorches:GetChildren() do if not before[v] then torch=v;table.insert(created,v) end end
 assert(torch and torch.Parent==workspace.SharedTorches,"Torch must be server shared")
 assert(math.abs(torch:GetAttribute("ExpiresAt")-workspace:GetServerTimeNow()-750)<2)
 assert(math.abs(torch:FindFirstChild("Torch stake").Position.Y-c.Y-1.3)<.2,"Stake must sit on the floor")
 T.Place(p);assert(p:GetAttribute("Torches")==1,"Duplicate position consumed torch")
 for _,v in torch:GetDescendants() do if v:IsA("BasePart") then assert(v.Anchored and not v.CanCollide and not v.CanTouch and not v.CanQuery) end end
 local bag=D.Capture(p);assert(bag.Torches==1 and R.BagUsed(p)==1 and tonumber(bag.TorchWear)>209 and tonumber(bag.TorchWear)<=210)
 require(S.BagItems).LoseCarried(p);assert(p:GetAttribute("Torches")==0)
 assert(D.Transfer(p,bag)==1 and p:GetAttribute("Torches")==1 and D.Empty(bag));assert(R.TorchFraction(p)>.69 and R.TorchFraction(p)<=.7);assert(D.Transfer(p,bag)==0)
 tool:Destroy();local backpack=Instance.new("Backpack");backpack.Parent=fixture
 local drinks=require(S.DrinkTools);drinks.Sync(p)
 local native=backpack:FindFirstChildOfClass("Tool");assert(native and native:GetAttribute("TorchTool") and native:FindFirstChild("Handle"),"Native held torch graphic")
 drinks.Equip(p,"TorchTool");assert(drinks.Equipped(p,"TorchTool")==native)
 assert(native:FindFirstChild("Torch light",true).Enabled and native:FindFirstChild("Torch flame",true).Enabled,"Equipped torch must light")
 p:SetAttribute("TorchBurnUntil",workspace:GetServerTimeNow()+100);T.Update(p)
 native.Parent=backpack;T.Update(p)
 local _,_,stored=R.TorchRead(p);assert(stored>99 and stored<=100 and not native:FindFirstChild("Torch light",true).Enabled,"Unequip must pause burn")
 drinks.Equip(p,"TorchTool");T.Update(p);assert(p:GetAttribute("TorchBurnUntil"),"Re-equip must resume")
 p:SetAttribute("TorchBurnUntil",workspace:GetServerTimeNow()-1);T.Update(p)
 assert(p:GetAttribute("Torches")==0,"Held burnout must consume torch")
 drinks.Sync(p);assert(not native.Parent,"Depleted torch tool survived")
 for i=0,40 do assert(Model.Brightness(151,i*.15,7)==2 and Model.Brightness(31,i*.15,7,30)==2) end
 for _,threshold in {30,150} do
  local last=2
  for i=0,100 do
   local remaining=threshold*(1-i/101)
   local value=Model.Brightness(remaining,0,0,threshold)
   assert(value<=last and value>.4,"Smooth monotonic fade ending at20%")
   assert(value==Model.Brightness(remaining,100,77,threshold),"No time-based flicker")
   last=value
  end
  assert(math.abs(Model.Brightness(threshold/2,0,0,threshold)-1.2)<1e-6)
 end
 assert(Model.Brightness(0,0,0)==0,"Expired torch extinguishes")
 torch:SetAttribute("ExpiresAt",workspace:GetServerTimeNow()-1);T.Tick(workspace:GetServerTimeNow());assert(not torch.Parent,"Expired torch survived")
 root.CFrame=CFrame.new(0,500,0);cash.Value=1000;p.Inventory.Coal.Value=4;p.Warehouse.Coal.Value=6
 T.Buy(p,true);assert(cash.Value==500 and p:GetAttribute("Torches")==1 and p.Inventory.Coal.Value==0 and p.Warehouse.Coal.Value==5,"Pedlar must charge500 gold and5 Coal, bag first")
 T.Buy(p,true);assert(cash.Value==0 and p:GetAttribute("Torches")==2 and p.Warehouse.Coal.Value==0)
 cash.Value=500;p.Inventory.Clay.Value=28;p.Warehouse.Coal.Value=5
 T.Buy(p,true);assert(cash.Value==500 and p.Warehouse.Coal.Value==5 and p:GetAttribute("Torches")==2,"Pedlar full bag charged")
 p.Inventory.Clay.Value=0;cash.Value=499;T.Buy(p,true);assert(cash.Value==499 and p.Warehouse.Coal.Value==5,"Pedlar insufficient gold charged")
 print("PASS PEDLAR TORCH:500 gold +5 Coal, bag/warehouse split and full-bag/affordability guards")
 print("PASS TORCHES: exact payment, denied purchase/ground, shared floor placement, duplicate guard, bag/death transfer,preserved half-wear750s placement, held flame, pause/resume, burnout and smooth final10% fade")
end,debug.traceback)
for _,v in created do v:Destroy() end;fixture:Destroy();assert(ok,err)
