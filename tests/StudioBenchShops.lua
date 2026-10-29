-- SERVER disposable Play: seat preview, synthetic transaction data only.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players:GetPlayers()[1];local map=workspace.MiningValley
local seat;for _,v in map:GetDescendants() do if v:IsA("Seat") and v:GetAttribute("EnergyRestBench") then seat=v;break end end
assert(seat);_G.BenchOriginalPivot=p.Character:GetPivot();_G.BenchSeat=seat
p.Character:PivotTo(seat.CFrame*CFrame.new(0,2,0));seat:Sit(p.Character:FindFirstChildOfClass("Humanoid"));task.wait(.5)
local A=require(game.ServerScriptService.BenchAccess);local S=require(game.ServerScriptService.ShopService)
for _,name in {"PickaxeShop","UpgradeShop","SellShop","WarehouseShop"} do assert(A.Allows(p,map,name) and S.Near(p,name),name) end
assert(not A.Allows(p,map,"TempleShop") and not A.Allows(p,map,"MinersShop"))
assert(p:GetAttribute("Resting"),"Bench rest remains active")
local board=p.Character.Head:WaitForChild("PlayerLevel");assert(board.Enabled and board.Level.Text=="Level "..require(game.ReplicatedStorage.Mining.Progression).PlayerLevel(p))
local values={TutorialStep=3};local fake={Character=p.Character}
function fake:GetAttribute(n) if values[n]~=nil then return values[n] end;return p:GetAttribute(n) end
function fake:SetAttribute(n,v) values[n]=v end
function fake:FindFirstChild(n) return self[n] end
fake.Inventory=p.Inventory:Clone();fake.Warehouse=p.Warehouse:Clone();fake.leaderstats=p.leaderstats:Clone()
fake.Inventory.Clay.Value=3;fake.leaderstats.Cash.Value=0
assert(S.Sell(fake,{Clay=2},"Bag"):find("Sold ore",1,true));assert(fake.Inventory.Clay.Value==1 and fake.leaderstats.Cash.Value>0)
fake.Inventory:Destroy();fake.Warehouse:Destroy();fake.leaderstats:Destroy()
print("PASS actual bench rest, four server shop permissions, temple/workshop exclusion, synthetic sale and replicated player level")
