-- CLIENT, disposable Studio preview; restores all client-only storage values/attributes.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert((p:GetAttribute("SaveStatus") or ""):lower():find("preview"))
local saved={};for _,v in p.Warehouse:GetChildren() do saved[v]=v.Value end
local rank,shelves=p:GetAttribute("WarehouseCapacity"),p:GetAttribute("DoubleShelvesOwned")
local welcome=p.PlayerGui.Welcome;local enabled=welcome.Enabled;welcome.Enabled=false
local bar=p.PlayerGui.MiningHUD.WarehouseBar
task.spawn(function()
 local ok,message=xpcall(function()
  p:SetAttribute("WarehouseCapacity",0);p:SetAttribute("DoubleShelvesOwned",false)
  for v in saved do v.Value=0 end
  local clay=p.Warehouse.Clay
  for _,test in {{0,Color3.fromRGB(76,157,103)},{33,Color3.fromRGB(76,157,103)},{80,Color3.fromRGB(76,157,103)},{81,Color3.fromRGB(222,147,55)},{100,Color3.fromRGB(202,74,69)},{110,Color3.fromRGB(202,74,69)}} do
   clay.Value=test[1];task.wait(.05)
   assert(bar.Capacity.Text=="Warehouse "..test[1].."/100","Wrong capacity label")
   assert(bar.Fill.BackgroundColor3==test[2] and math.abs(bar.Fill.Size.X.Scale-math.min(1,test[1]/100))<.001,"Wrong threshold/fill")
  end
  p:SetAttribute("DoubleShelvesOwned",true);task.wait(.05)
  assert(bar.Capacity.Text=="Warehouse 110/200" and bar.Fill.BackgroundColor3==Color3.fromRGB(76,157,103),"Paid capacity did not update")
  p:SetAttribute("WarehouseCapacity",1);task.wait(.05);assert(bar.Capacity.Text=="Warehouse 110/400","Coin capacity did not update")
  p:SetAttribute("WarehouseCapacity",0);p:SetAttribute("DoubleShelvesOwned",false);clay.Value=81
  print("PASS WAREHOUSE HUD: empty/33/80/81/full/overflow, doubled and upgraded capacity; visual preview then restore")
  task.wait(8)
 end,debug.traceback)
 for v,value in saved do v.Value=value end
 p:SetAttribute("WarehouseCapacity",rank);p:SetAttribute("DoubleShelvesOwned",shelves);welcome.Enabled=enabled
 assert(ok,message)
end)
