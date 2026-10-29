-- CLIENT in disposable Studio Play with item shop open. Local changes only; Stop discards.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer;assert(p and p:GetAttribute("LocalMenuMode")=="Upgrades")
local M=game.ReplicatedStorage.Mining;local R=require(M.Rules);local P=require(M.Progression)
local h=p.PlayerGui.GameInterface.MainPanel.ShopHeading
local function check()
 task.wait(.1);assert(h.Text:find("Bag "..R.BagUsed(p).."/"..P.Capacity(p),1,true),"Bag header stale")
 assert(h.TextFits,"Header clips")
end
check();local clay=p.Inventory.Clay.Value;local bread=p:GetAttribute("Bread");local cash=p.leaderstats.Cash.Value
p.Inventory.Clay.Value=clay+3;check();p:SetAttribute("Bread",(bread or 0)+1);check()
p.leaderstats.Cash.Value=cash+123;check();assert(h.Text:find(tostring(cash+123),1,true),"Money header stale")
p.Inventory.Clay.Value=clay;p:SetAttribute("Bread",bread);p.leaderstats.Cash.Value=cash;check()
local fill=p.PlayerGui.EnergyHUD.EnergyBar.Fill;local original=p:GetAttribute("Energy");local max=P.MaxEnergy(p)
for _,sample in {{1,Color3.fromRGB(97,174,123)},{.5,Color3.fromRGB(97,174,123)},{.25,Color3.fromRGB(153.5,119.5,91.5)},{0,Color3.fromRGB(210,65,60)}} do
 local connection=game:GetService("RunService").Heartbeat:Connect(function()p:SetAttribute("Energy",sample[1]*max)end)
 task.wait(.7);local c=fill.BackgroundColor3;connection:Disconnect()
 assert(math.abs(c.R-sample[2].R)<.015 and math.abs(c.G-sample[2].G)<.015 and math.abs(c.B-sample[2].B)<.015,"Incorrect energy gradient")
end
p:SetAttribute("Energy",original)
print("PASS shop money/bag live refresh, TextFits, energy 100/50/25/0 percent")
