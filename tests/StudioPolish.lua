-- Server command bar in Play; restores carried/profile state and leaves Studio flight on for the client check.
local p=game.Players:GetPlayers()[1];assert(p:GetAttribute("ProfileReady"))
local s=game.ServerScriptService;local C=require(game.ReplicatedStorage.Mining.Config)
local Codec=require(s.ProfileCodec);local Shop=require(s.ShopService);local Items=require(s.BagItems);local Energy=require(s.SprintService);local Controller=require(s.MiningController);local Debug=require(s.DebugService)
local saved=Codec.Capture(p);local origin=p.Character.HumanoidRootPart.CFrame
local ok,err=pcall(function()
 local map=workspace.MiningValley;local counter=map.WarehouseShop
 assert(counter.Size.X==12 and math.abs(counter.Position.X-33)<.01)
 assert(counter.Position.X-counter.Size.X/2>=-42 and counter.Position.X+counter.Size.X/2<=42,"Warehouse hatch outside square width")
 assert(map.MinersShop.CFrame.LookVector.X<-.6 and map.MinersShop.CFrame.LookVector.X>-.7)
 assert(not map:FindFirstChild("WarehouseShopSign",true):GetAttribute("FadeOnApproach"))
 assert(map:FindFirstChild("VillageWelcome",true):GetAttribute("FadeOnApproach"))
 for _,ore in p.Inventory:GetChildren() do ore.Value=0 end
 local item=Items.Pickaxe(p,"Titanium");p:SetAttribute("EquippedPickaxeItem",item.Name);p:SetAttribute("ContinuousMining",0);p:SetAttribute("Endurance",0);p:SetAttribute("Recovery",0);Shop.Give(p);Energy.Reset(p)
 local wall=map.ClayWall;p.Character.HumanoidRootPart.CFrame=wall.CFrame*CFrame.new(0,0,-6)
 task.wait(.3);local xp=p:GetAttribute("XP");Controller.Start(p,wall);task.wait(.9)
 assert(p.Inventory.Clay.Value==5 and p:GetAttribute("XP")==xp+2 and Energy.CanMine(p,90) and not Energy.CanMine(p,91),"Mining result: clay="..p.Inventory.Clay.Value.." XP="..p:GetAttribute("XP").." energy="..p:GetAttribute("Energy"))
 Energy.SpendMining(p,10000);local wear=item:GetAttribute("Durability");Controller.Start(p,wall);task.wait(.9)
 assert(p.Inventory.Clay.Value==5 and p:GetAttribute("XP")==xp+2 and item:GetAttribute("Durability")==wear,"Exhausted mining paid rewards or spent wear")
 Energy.Reset(p);local gate=map.Shortcuts.Road1;p.Shortcuts:SetAttribute("Road1",false);p.Shortcuts:SetAttribute("Road1Hits",0)
 p.Character.HumanoidRootPart.CFrame=gate.CFrame*CFrame.new(0,0,8)
 for i=1,5 do Controller.Start(p,gate);task.wait(.9);assert(p.Shortcuts:GetAttribute("Road1Hits")==i);assert((p.Shortcuts:GetAttribute("Road1")==true)==(i==5)) end
 assert(Debug.Execute(p,"Fly") and p:GetAttribute("StudioFlying"));task.wait(.3)
 p.Character.HumanoidRootPart.CFrame=CFrame.new(600,150,110);Energy.Step(p,0);assert(p.Character.HumanoidRootPart.Position.X>550,"Fly containment bypass failed")
 Debug.Execute(p,"Fly");Energy.Step(p,0);assert(p.Character.HumanoidRootPart.Position.X==0,"Normal containment not restored")
 print("PASS LIVE small square-side warehouse hatch, workshop angle, mining energy rejection, five real passage cycles, Studio-only flight/bounds toggle")
end)
Controller.Stop(p);p:SetAttribute("StudioFlying",false)
for _,name in {"Pickaxes","Miners","Placements"} do p[name]:ClearAllChildren() end
Codec.Apply(p,saved);Shop.Give(p);Energy.Reset(p);p.Character.HumanoidRootPart.CFrame=origin
assert(ok,err)
Debug.Execute(p,"Fly")
