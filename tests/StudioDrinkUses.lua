-- EDIT only. Synthetic character and isolated service; no player grants or saves.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local mining=game.ReplicatedStorage.Mining
local function fresh(module)
 local copy=module:Clone();copy.Parent=module.Parent;local result=require(copy);copy:Destroy();return result
end
local rulesModule=mining.Rules:Clone();rulesModule.Name="DrinkUsesRules";rulesModule.Parent=mining
local Rules=require(rulesModule);local P=require(mining.Progression);local UI=fresh(mining.UI)
local Sprint=require(game.ServerScriptService.SprintService)
local rig=Instance.new("Model");local human=Instance.new("Humanoid");human.Parent=rig
local tool=Instance.new("Tool");tool:SetAttribute("EnergyDrinkTool",true);tool.Parent=rig
local attrs={ProfileReady=true,Endurance=45,EnergyDrinks=1}
local p={Character=rig};function p:GetAttribute(k)return attrs[k]end;function p:SetAttribute(k,v)attrs[k]=v end
local module=game.ServerScriptService.CommerceService:Clone()
module.Source=module.Source:gsub('local Profiles=require%(script.Parent.ProfileStore%)','local Profiles={Save=function()end}')
module.Source=module.Source:gsub("require%(game.ReplicatedStorage.Mining.Rules%)","require(game.ReplicatedStorage.Mining.DrinkUsesRules)")
module.Parent=game.ServerScriptService;local Service=require(module)
assert(P.MaxEnergy(p)==1000)
for remaining=3,0,-1 do
 Sprint.Reset(p,0,true);assert(Service.UseDrink(p)=="Energy fully restored.")
 assert(attrs.Energy==1000 and Rules.DrinkCharges(p)==remaining)
 local sequence=attrs.ConsumedSequence;Service.UseDrink(p);assert(attrs.ConsumedSequence==sequence,"Full energy spent a use")
end
assert(attrs.EnergyDrinks==0 and attrs.ConsumedSequence==4)
Sprint.Cleanup(p);rig:Destroy();module:Destroy();rulesModule:Destroy()
local old=game.CoreGui:FindFirstChild("DrinkUsesReview");if old then old:Destroy() end
local gui=Instance.new("ScreenGui");gui.Name="DrinkUsesReview";gui.IgnoreGuiInset=true;gui.Parent=game.CoreGui
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(600,370);panel.Position=UDim2.fromOffset(20,4);panel.BackgroundColor3=UI.Colors.Panel;panel.Parent=gui
for column,width in {280,180} do
 local card,name,cost=UI.ShopTile(panel,"Drink"..width,"EnergyDrink")
 card.Size=UDim2.fromOffset(width,100);card.Position=UDim2.fromOffset(column==1 and 12 or 310,12)
 name.Text="Energy drink (4 full energy refills)";cost.Text="\u{E002} 50"
 task.wait(.1);assert(name.TextFits and cost.TextFits,"Drink offer text clipped at "..width)
 for uses=1,4 do
  local item=UI.ShopTile(panel,"Uses"..width..uses,"EnergyDrink")
  item.Size=UDim2.fromOffset(64,54);item.Position=UDim2.fromOffset((column==1 and 12 or 310)+(uses-1)%2*72,130+math.floor((uses-1)/2)*80)
  UI.Durability(item,uses/4)
  assert(item.DurabilityBar.Remaining.Size.X.Scale==uses/4)
 end
end
print("PASS native four full refills to1000, no full-energy spend, last-can removal and desktop/phone-width offer/bars")
-- Remove CoreGui.DrinkUsesReview after visual review.
