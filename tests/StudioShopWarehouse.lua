-- CLIENT disposable Studio preview. No purchase prompts, grants or reset.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer;assert((p:GetAttribute("SaveStatus") or ""):lower():find("preview"))
local P=require(game.ReplicatedStorage.Mining.Progression)
local keys={"XP","Level","ProfileReady","TutorialSeenStep","EnergyTipSeen","DailyTipSeen","WarehouseCapacity","DoubleShelvesOwned"}
local old={};for _,k in keys do old[k]=p:GetAttribute(k) end
local root=p.Character.HumanoidRootPart;local origin=root.CFrame
local camera=workspace.CurrentCamera;local cf,ct=camera.CFrame,camera.CameraType
local map=workspace.MiningValley
local function text(row) local out="";for _,v in row:GetDescendants() do if v:IsA("TextLabel") then out..=v.Text.." " end end;return out end
local function move(shop) root.CFrame=map[shop].CFrame*CFrame.new(0,3,-5);task.wait(.5) end
task.spawn(function()
 local ok,err=xpcall(function()
  p:SetAttribute("ProfileReady",false);p:SetAttribute("XP",P.XPForLevel(100));p:SetAttribute("Level",100);p:SetAttribute("ProfileReady",true)
  p:SetAttribute("TutorialSeenStep",p:GetAttribute("TutorialStep"));p:SetAttribute("EnergyTipSeen",true);p:SetAttribute("DailyTipSeen",true)
  for _,name in {"WarehouseFrontShelf","WarehouseBackShelf"} do
   local n=0;for _,v in map[name]:GetChildren() do if name=="WarehouseBackShelf" and v:IsA("BasePart") then assert(game:GetService("CollectionService"):HasTag(v,"DoubleWarehouseShelf"),"Back shelf must respect paid visibility") end;assert(v.Name~="Supply crate" and v.Name~="Crate band","Baked boxes must start empty");if v.Name=="Warehouse storage shelf" then n+=1 end end;assert(n==4,"Four shelf rows required")
  end
  for _,double in {false,true} do
   p:SetAttribute("DoubleShelvesOwned",double)
   for rank=0,20 do
    p:SetAttribute("WarehouseCapacity",rank);task.wait(.03)
    local boxes=workspace:FindFirstChild("MyWarehouseBoxes")
    assert(rank==0 and not boxes or boxes and #boxes:GetChildren()==rank*(double and 2 or 1),"Wrong personal box count")
    assert(not workspace:FindFirstChild("MyWarehouseExtension"),"Building extension remains")
    if boxes then for i=1,rank do
     local a=boxes["Box_1_"..i];assert(a)
     for _,v in a:GetChildren() do assert(not v.CanCollide and not v.CanQuery,"Cosmetic boxes must not block delivery") end
     if double then local b=boxes["Box_2_"..i];assert(b);local delta=b["Storage box"].Position-a["Storage box"].Position;assert(math.abs(delta.Magnitude-10)<.01,"Back boxes must mirror front positions") end
    end end
   end
  end
  move("UpgradeShop")
  local panel=p.PlayerGui.GameInterface.MainPanel
  assert(panel.Visible and panel:FindFirstChild("BuySmallCoinChest",true) and panel:FindFirstChild("BuyLargeCoinChest",true),"Missing item shop chests")
  assert(text(panel:FindFirstChild("Upgrade_WarehouseCapacity",true)):find("20/20",1,true),"Warehouse cap not visible")
  print("PASS SHOP WAREHOUSE: empty shelves; all21 ranks, mirrored back boxes, fixed building,20-rank card and both chest cards")
  task.wait(8)
  move("TempleShop")
  assert(panel:FindFirstChild("DoubleXPPurchase",true),"Missing XP pass in temple")
  print("PASS TEMPLE: permanent Double XP card")
  task.wait(8)
  move("WarehouseShop")
  camera.CameraType=Enum.CameraType.Scriptable
  local frame=map.WarehouseShop:GetAttribute("WarehouseFrame")
  camera.CFrame=CFrame.lookAt(frame:PointToWorldSpace(Vector3.new(9,7,-27)),frame:PointToWorldSpace(Vector3.new(0,7,10)))
  task.wait(8)
 end,debug.traceback)
 p:SetAttribute("ProfileReady",false);for _,k in keys do if k~="ProfileReady" then p:SetAttribute(k,old[k]) end end
 root.CFrame=origin;camera.CameraType=ct;camera.CFrame=cf;p:SetAttribute("ProfileReady",old.ProfileReady)
 assert(ok,err)
end)
