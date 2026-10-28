-- SERVER command bar in Studio Play/Run. Synthetic instances only; never touches a real profile.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsRunning(),"Studio preview only")
local S=game.ServerScriptService
local C=require(game.ReplicatedStorage.Mining.Config);local P=require(game.ReplicatedStorage.Mining.Progression);local R=require(game.ReplicatedStorage.Mining.Rules)
local E=require(S.Economy);local M=require(S.MinersService)
local fixture=Instance.new("Folder");fixture.Name="MinerReworkFixture";fixture.Parent=workspace
local p={Name="SyntheticMiner",UserId=-1,Parent=fixture}
function p:GetAttribute(k)return fixture:GetAttribute(k)end
function p:SetAttribute(k,v)fixture:SetAttribute(k,v)end
function p:FindFirstChild(k)return fixture:FindFirstChild(k)end
for _,name in {"Inventory","Warehouse","Pickaxes","Miners","Placements","leaderstats"} do local f=Instance.new("Folder");f.Name=name;f.Parent=fixture;p[name]=f end
local cash=Instance.new("IntValue");cash.Name="Cash";cash.Value=1000000;cash.Parent=p.leaderstats
for ore in C.Ores do for _,f in {p.Inventory,p.Warehouse} do local v=Instance.new("IntValue");v.Name=ore;v.Value=f==p.Warehouse and 10000 or 0;v.Parent=f end end
local character=Instance.new("Model");character.Parent=fixture;p.Character=character
local hum=Instance.new("Humanoid");hum.Parent=character
local root=Instance.new("Part");root.Name="HumanoidRootPart";root.Anchored=true;root.CanCollide=false;root.CanTouch=false;root.CanQuery=false;root.Transparency=1;root.Parent=character
p:SetAttribute("XP",P.XPForLevel(100));p:SetAttribute("ProfileReady",true)
local ok,err=xpcall(function()
 E.BuySpanner(p);assert(p:GetAttribute("SpannerUses")==10)
 p:SetAttribute("DoubleFrames",1)
 local _,item=E.PurchaseMiner(p,"H1|E1|B1|F2");assert(item and p:GetAttribute("DoubleFrames")==0)
 local id=item.Name;local spot=workspace.MiningValley.MinerSpots.MudTest_1
 root.CFrame=spot.CFrame*CFrame.new(0,3,0);assert(M.Swap(p,"MudTest_1",id)=="Miner installed.")
 local record=p.Placements.MudTest_1;M.Tick(p,4)
 assert(record:GetAttribute("Stored")+p.Inventory.Mud.Value==2,"Twin drill production")
 record:SetAttribute("HeadDurability",0);local clay=p.Warehouse.Clay.Value
 M.Repair(p,"MudTest_1");assert(p:GetAttribute("SpannerUses")==9 and p.Warehouse.Clay.Value==clay-12)
 local uses=p:GetAttribute("SpannerUses");M.Repair(p,"MudTest_1");assert(p:GetAttribute("SpannerUses")==uses,"Full head charged")
 assert(M.Swap(p,"MudTest_1","")=="Miner returned to bag.")
 item=p.Miners:FindFirstChild(id);assert(R.Resale(item)==337)
 item:SetAttribute("HeadDurability",0);assert(R.Resale(item)==337,"Wear reduced cash refund")
 local before=cash.Value;E.SellMiner(p,id);assert(cash.Value==before+337 and not p.Miners:FindFirstChild(id))
 E.SellMiner(p,id);assert(cash.Value==before+337,"Duplicate sale")
 print("PASS NATIVE MINER REWORK: paid frame, twin production, one-charge/twice-ore repair, retrieval, wear-independent resale and duplicate protection")
end,debug.traceback)
fixture:Destroy();assert(ok,err)
