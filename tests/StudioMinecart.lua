-- SERVER disposable Play: separate cloned rig, wallet and cargo; never real player grants.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsRunning())
local player=game.Players:GetPlayers()[1]
assert(player:WaitForChild("MinecartOres",5),"Cargo folder must exist even in a fresh Studio preview")
local original=player.Character;local flag=original.Archivable;original.Archivable=true;local rig=original:Clone();original.Archivable=flag
rig.Name="MinecartAcceptanceRig"
for _,v in rig:GetDescendants() do if v:IsA("LuaSourceContainer") or v:IsA("Tool") then v:Destroy() end end
local fixture=Instance.new("Folder");fixture.Name="MinecartAcceptance";fixture.Parent=workspace
local attrs=Instance.new("Folder");attrs.Parent=fixture;attrs:SetAttribute("ProfileReady",true);attrs:SetAttribute("Run",30);attrs:SetAttribute("WealthCrown",1)
local inventory=Instance.new("Folder");inventory.Parent=fixture;local warehouse=Instance.new("Folder");warehouse.Parent=fixture
local cargo=Instance.new("Folder");cargo.Parent=fixture
local Config=require(game.ReplicatedStorage.Mining.Config);local Cart=require(game.ReplicatedStorage.Mining.MinecartRules)
local P=require(game.ReplicatedStorage.Mining.Progression);local Service=require(game.ServerScriptService.MinecartService);local Sprint=require(game.ServerScriptService.SprintService)
for _,ore in Config.InventoryOreOrder do local a=Instance.new("IntValue");a.Name=ore;a.Parent=inventory;local b=a:Clone();b.Parent=warehouse end
local p={UserId=987654321,Name="Minecart test",Parent=true,Character=rig,Inventory=inventory,Warehouse=warehouse,leaderstats={Cash={Value=5000}}}
function p:GetAttribute(k)return attrs:GetAttribute(k)end
function p:SetAttribute(k,v)attrs:SetAttribute(k,v)end
function p:FindFirstChild(k)if k=="MinecartOres" then return cargo end end
local g=workspace.MiningValley.ExplorationRooms["Copper Cart Hollow"]["Hollow expansion"];local spawn=g:GetAttribute("MinecartSpawnFrame")
local collisionFixture
local ok,err=xpcall(function()
 rig.Parent=fixture;rig:PivotTo(spawn*CFrame.new(0,3,5));local root=rig.HumanoidRootPart;root:SetNetworkOwner(nil);local h=rig.Humanoid
 task.wait(.5)
 inventory.Bauxite.Value=20;assert(Service.NearDorin(p),"Dorin proximity")
 assert(Service.Buy(p)=="Your minecart is ready!" and p:GetAttribute("MinecartOwned") and inventory.Bauxite.Value==0 and p.leaderstats.Cash.Value==0)
 assert(Service.Buy(p)=="You already own a minecart.")
 inventory.Clay.Value=130;Service.Step(p,.1);assert(Cart.Count(cargo)==100 and inventory.Clay.Value==30,"Native range loading/capacity")
 assert(not p:GetAttribute("PushingMinecart"),"Proximity must not auto-mount")
 Service.Mount(p);assert(p:GetAttribute("PushingMinecart"),"Explicit mount")
 Service.Pause(p,true);Service.Step(p,.1);assert(not p:GetAttribute("PushingMinecart"),"Menu pauses grabbing")
 inventory.Clay.Value=0;cargo:SetAttribute("Clay",0);inventory.Copper.Value=7;inventory.Coal.Value=9
 Service.Step(p,.1);assert(inventory.Copper.Value==0 and inventory.Coal.Value==0 and Cart.Count(cargo)==16,"Menus must not prevent loading every ore kind")
 cargo:SetAttribute("Copper",0);cargo:SetAttribute("Coal",0);cargo:SetAttribute("Clay",100)
 Service.Pause(p,false);Service.Step(p,.1);assert(not p:GetAttribute("PushingMinecart"),"Closing menu requires explicit remount")
 Service.Mount(p);assert(p:GetAttribute("PushingMinecart"),"Remount at handle")
 Sprint.Reset(p);Sprint.Request(p,true);Sprint.Step(p,0);assert(math.abs(h.WalkSpeed-60.75)<.01,"Running while pushing must be halved")
 local before=Cart.Capture(p).Position
 local target=spawn:PointToWorldSpace(Vector3.new(0,3,-7));h:MoveTo(target)
 for i=1,20 do task.wait(.1);Sprint.Step(p,.1);Service.Step(p,.1) end
 local moved=Cart.Capture(p).Position
 assert((Vector3.new(moved.X,moved.Y,moved.Z)-Vector3.new(before.X,before.Y,before.Z)).Magnitude>5,"Cart did not follow walking rig")
 h:ChangeState(Enum.HumanoidStateType.Jumping);task.wait(.1);Service.Step(p,.1);assert(not p:GetAttribute("PushingMinecart"),"Jump must let go")
 local snapshot=Cart.Capture(p);Service.Cleanup(p);cargo:ClearAllChildren();for k in cargo:GetAttributes() do cargo:SetAttribute(k,nil) end
 Cart.Restore(p,snapshot,cargo);Service.Ensure(p);assert(Cart.Count(cargo)==100 and p:GetAttribute("MinecartX")==snapshot.Position.X,"Rejoin cargo/position")
 collisionFixture=Instance.new("Folder");collisionFixture.Name="Cart collision test";collisionFixture.Parent=workspace.MiningValley
 local function solid(size,frame)
  local part=Instance.new("Part");part.Size=size;part.CFrame=frame;part.Anchored=true;part.Parent=collisionFixture
  return part
 end
 local start=CFrame.new(spawn.Position+Vector3.new(0,100,0))
 solid(Vector3.new(40,2,40),start*CFrame.new(0,-1,0))
 local wall=solid(Vector3.new(.35,8,.2),start*CFrame.new(3.1,4,-5))
 local finish=start*CFrame.new(0,0,-10)
 local clearStart=Service.Resolve(start.Position,0)
 assert(clearStart and Service.Resolve(finish.Position,0),"Both endpoints clear the fixture wall")
 assert(not Service.Resolve(finish.Position,0,clearStart),"Sweep must catch a wall near the wheel outside the old centre rays")
 wall.CFrame=start*CFrame.new(3.1,4,0)
 assert(not Service.Resolve(start.Position,0),"A parked pose cannot overlap a wall")
 wall.CFrame=start*CFrame.new(4.5,4,0)
 assert(Service.Resolve(start.Position,math.pi/2),"Turn endpoint clears the wall")
 assert(not Service.Resolve(start.Position,math.pi/2,clearStart),"Rotating corner must clear the wall throughout the turn")
 collisionFixture:Destroy();collisionFixture=nil
 local zone=workspace.MiningValley.WarehouseDelivery;local ground=Service.Resolve(zone.Position,0);assert(ground,"Drop-off cart footprint")
 Service.Cleanup(p);Cart.Restore(p,{Owned=true,Position={X=ground.X,Y=ground.Y,Z=ground.Z,Yaw=0},Ores={Clay=100}},cargo)
 warehouse.Clay.Value=80;Service.Step(p,.1);assert(Cart.Count(cargo)==100 and warehouse.Clay.Value==80,"Unowned drop-off must retain cargo")
 p:SetAttribute("OreDropOffOwned",true);Service.Step(p,.1);assert(Cart.Count(cargo)==80 and warehouse.Clay.Value==100,"Full warehouse retains remainder")
 warehouse.Clay.Value=0;Service.Step(p,.1);assert(Cart.Count(cargo)==0 and warehouse.Clay.Value==80,"Drop-off empties remaining cargo")
 assert(p:GetAttribute("QuestDeposited")==100,"Only deposited cargo counts")
 print("PASS native minecart: Dorin payment/repeat guard, walk-up loading/100 cap, running push/follow, jump release, rejoin position/cargo, wall rejection and drop-off overflow")
end,debug.traceback)
Service.Cleanup(p);Sprint.Cleanup(p);fixture:Destroy()
if collisionFixture then collisionFixture:Destroy() end
assert(ok,err)
