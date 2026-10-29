-- SERVER disposable Play. Synthetic player only, no admin grant to a real profile.
assert(game:GetService("RunService"):IsStudio())
local C=require(game.ReplicatedStorage.Mining.Config);local D=require(game.ServerScriptService.DebugService)
local f=Instance.new("Folder");f.Name="AdminSupplyAcceptance";f.Parent=workspace
local p={Parent=f,UserId=-3};function p:GetAttribute(k)return f:GetAttribute(k)end;function p:SetAttribute(k,v)f:SetAttribute(k,v)end
function p:FindFirstChild(k)return f:FindFirstChild(k)end
for _,name in {"Inventory","Pickaxes","Miners"} do local v=Instance.new("Folder");v.Name=name;v.Parent=f;p[name]=v end
for ore in C.Ores do local v=Instance.new("IntValue");v.Name=ore;v.Parent=p.Inventory end
p.Character=Instance.new("Model");p.Character.Parent=f;local h=Instance.new("Humanoid");h.Parent=p.Character
local ok,err=xpcall(function()
 p:SetAttribute("ProfileReady",true)
 D.Execute(p,"EnergyDrink");assert(p:GetAttribute("EnergyDrinks")==1 and p:GetAttribute("PendingEnergyDrinks")==0)
 p.Inventory.Clay.Value=29;D.Execute(p,"EnergyDrink");assert(p:GetAttribute("EnergyDrinks")==1 and p:GetAttribute("PendingEnergyDrinks")==1,"Full bag must retain drink at shop")
 p:SetAttribute("ProfileReady",false);D.Execute(p,"EnergyDrink");assert(p:GetAttribute("PendingEnergyDrinks")==1)
 p:SetAttribute("ProfileReady",true);p.Inventory.Clay.Value=0
 require(game.ServerScriptService.DrinkTools).Deliver(p,{EnergyDrinks=1});assert(p:GetAttribute("EnergyDrinks")==2 and p:GetAttribute("PendingEnergyDrinks")==0)
 print("PASS ADMIN ENERGY DRINK: exact one, full-bag shop backlog, unready guard and later delivery")
end,debug.traceback)
f:Destroy();assert(ok,err)
