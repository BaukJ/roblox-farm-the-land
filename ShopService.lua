local ChecklistService = require(script.Parent.ChecklistService)
local Config = require(game.ReplicatedStorage.Mining.Config)
local Progression = require(game.ReplicatedStorage.Mining.Progression)
local Mining = require(script.Parent.MiningService)
local Economy = require(script.Parent.Economy)
local Items = require(script.Parent.BagItems)
local Rules = require(game.ReplicatedStorage.Mining.Rules)
local BenchAccess=require(script.Parent.BenchAccess)
local Access=require(game.ReplicatedStorage.Mining.AccessRules)
local Shop = {}
local template = game.ServerStorage:WaitForChild("PickaxeTemplate")

local repeatable={
 Bread=true,Cake=true,EnergyFudge=true,EnergyDrink=true,Torch=true,Spanner=true,DoubleFrame=true,
 TeleportCrystal=true,TeleportCrystalPack=true,
}
local gameRepeatable=Config.RepeatableShopPurchases or {}
function Shop.RepeatablePurchase(category)
 return repeatable[category]==true or gameRepeatable[category]==true
end

-- Persistent Tools remain real Roblox tools; custom shortcuts select a type stack.
function Shop.Give(player, keepEquipped)
 local backpack=player:FindFirstChildOfClass("Backpack")
 if not backpack then return end
 local existing={}
 for _,container in {backpack,player.Character} do
  if container then for _,tool in container:GetChildren() do
   if tool:IsA("Tool") and tool:GetAttribute("PickaxeId") then
    local id=tool:GetAttribute("ItemId")
    if not id or not player.Pickaxes:FindFirstChild(id) or existing[id] then tool:Destroy()
    else existing[id]=tool end
   end
  end end
 end
 local selected=player.Pickaxes:FindFirstChild(player:GetAttribute("EquippedPickaxeItem") or "")
 for _,kind in Config.CarriedPickaxeOrder do
  local ordered={}
  for _,item in player.Pickaxes:GetChildren() do if item:GetAttribute("Kind")==kind and (item:GetAttribute("Durability") or 0)>0 then table.insert(ordered,item) end end
  table.sort(ordered,function(a,b) return a.Name<b.Name end)
  for _,item in ordered do
   local definition=Config.Pickaxes[kind]
   local tool=existing[item.Name]
   if not tool then
    tool=template:Clone();tool.Name=definition.Name.." Pickaxe";tool.CanBeDropped=false
    tool:SetAttribute("PickaxeId",kind);tool:SetAttribute("ItemId",item.Name)
    tool.PickHead.Color=definition.Color;tool.Grip=CFrame.identity
    tool.Equipped:Connect(function()
     if item.Parent~=player.Pickaxes then return end
     player:SetAttribute("EquippedPickaxeItem",item.Name);player:SetAttribute("EquippedPickaxe",kind)
    end)
    local changed,removed
    local function describe()
     if tool.Parent then tool.ToolTip=definition.Name.." pickaxe • "..math.floor((item:GetAttribute("Durability") or 0)/definition.Durability*100).."% condition" end
    end
    changed=item:GetAttributeChangedSignal("Durability"):Connect(describe)
    removed=item.AncestryChanged:Connect(function() if item.Parent~=player.Pickaxes then tool:Destroy() end end)
    tool.Destroying:Connect(function() changed:Disconnect();removed:Disconnect() end)
    tool.Parent=backpack;describe();existing[item.Name]=tool
   end
   if not selected then selected=item end
  end
 end
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local tool=selected and existing[selected.Name]
 if not keepEquipped and humanoid and humanoid.Health>0 and tool then humanoid:EquipTool(tool) end
end

function Shop.Equip(player,itemId)
 if typeof(itemId)~="string" then return end
 local kind=itemId:match("^PickaxeStack:(.+)$")
 local item=kind and Items.Best(player,kind) or player.Pickaxes:FindFirstChild(itemId)
 if item then item=Items.Best(player,item:GetAttribute("Kind")) end
 if not item or (item:GetAttribute("Durability") or 0)<=0 then return "That pickaxe is not available in your bag." end
 player:SetAttribute("EquippedPickaxeItem",item.Name); Shop.Give(player)
 return Config.Pickaxes[item:GetAttribute("Kind")].Name.." pickaxe equipped."
end

function Shop.BuyOrEquip(player, id)
	if not Shop.Near(player, "PickaxeShop") then return "Visit the pickaxe shop to buy or equip tools." end
	if typeof(id) ~= "string" or not Config.Pickaxes[id] or not Config.Pickaxes[id].Costs then return "Unknown pickaxe." end
	local stats = player:FindFirstChild("leaderstats")
	if not stats then return "Shop is loading." end
	local definition = Config.Pickaxes[id]
 if Progression.PlayerLevel(player)<(definition.RequiredLevel or 1) then return "Requires level "..definition.RequiredLevel.."." end
 local quote={Cash=definition.Price,Ores=definition.Costs}
 local affordable,reason=Economy.Afford(player,quote)
 if not affordable then return reason end
 local spent=0; for ore,n in pairs(definition.Costs) do spent+=math.min(n,player.Inventory[ore].Value) end
 if Rules.BagUsed(player)-spent+1>Progression.Capacity(player) then return "Free one bag space for this pickaxe." end
 local paid,paymentError=Economy.Spend(player,quote)
 if not paid then return paymentError end
 local currentlyEquipped=Items.Equipped(player)
 local alreadyEquipped=currentlyEquipped and currentlyEquipped:GetAttribute("Kind")==id
 local item=Items.Pickaxe(player,id)
 if not alreadyEquipped then Shop.Equip(player,item.Name) end
 player:SetAttribute("QuestBought_"..id,(player:GetAttribute("QuestBought_"..id) or 0)+1)
 local tutorialPickaxePurchase=id=="Wooden" and player:GetAttribute("ChecklistStep")==1
 if (player:GetAttribute("TutorialStep") or 0)<1 then player:SetAttribute("TutorialStep",1) end
 ChecklistService.Record(player,id)
 return definition.Name.." pickaxe bought and equipped!",tutorialPickaxePurchase
end

function Shop.Near(player, name)
 if name=="WarehouseShop" and not Access.Allowed(Progression.PlayerLevel(player),"Warehouse") then return false end
	local map = workspace:FindFirstChild(Config.WorldName)
	local counter = map and map:FindFirstChild(Config.CounterAliases[name] or name)
	if counter and BenchAccess.Allows(player,map,name) then return true end
	return counter and Mining.Near(player, counter, Config.ShopRange) or false
end

function Shop.BuyOreDropOff(player)
 if not player:GetAttribute("ProfileReady") or not Shop.Near(player,"WarehouseShop") then return false,"Visit the warehouse." end
 if not Access.Allowed(Progression.PlayerLevel(player),"OreDropOff") then return false,"Requires level "..Access.Levels.OreDropOff.."." end
 if player:GetAttribute("OreDropOffOwned")==true then return false,"Ore drop-off is already owned." end
 local paid,reason=Economy.Spend(player,{Cash=Access.OreDropOffPrice,Ores={},RequiredLevel=Access.Levels.OreDropOff})
 if not paid then return false,reason end
 player:SetAttribute("OreDropOffOwned",true)
 return true,"Ore drop-off purchased!"
end

function Shop.BuyUpgrade(player, id)
	if not player:GetAttribute("ProfileReady") then return "Your progress is still loading." end
	if Config.UpgradeStall and not table.find(Config.UpgradeOrder,id) then return "Unknown upgrade." end
	local shopName=Config.UpgradeStall and Config.UpgradeStall.Shop or id=="WarehouseCapacity" and "WarehouseShop" or Config.PersonalUpgrades[id] and "TempleShop" or "UpgradeShop"
	if not Shop.Near(player, shopName) then return "Visit "..(Config.UpgradeStall and Config.UpgradeStall.Text or shopName=="TempleShop" and "the temple priest." or shopName=="WarehouseShop" and "the warehouse." or "the item shop.") end
	if typeof(id) ~= "string" or not Config.Upgrades[id] then return "Unknown upgrade." end
	local definition = Config.Upgrades[id]
	local level = Progression.Level(player, id)
	if level >= definition.MaxLevel then
		return definition.Name .. " is fully upgraded."
	end
	local requiredRebirths=definition.RebirthUnlocks and definition.RebirthUnlocks[math.min(level+1,definition.MaxLevel)] or 0
	if (player:GetAttribute("Rebirths") or 0)<requiredRebirths then return "Requires "..requiredRebirths.." rebirth"..(requiredRebirths==1 and "" or "s").."." end
 if Progression.PlayerLevel(player)<Progression.UpgradeRequiredLevel(player,id) then return "Requires level "..Progression.UpgradeRequiredLevel(player,id).."." end
 if definition.Requires and Progression.Level(player,definition.Requires)==0 then return "Buy "..Config.Upgrades[definition.Requires].Name.." at the temple first." end
 if definition.Hidden then return "This upgrade is not currently for sale." end
	local cash = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Cash")
	if not cash then return "Shop is loading." end
 local paid,reason=Economy.Spend(player,Progression.UpgradeQuote(player,id))
 if not paid then return reason end
	player:SetAttribute(id, level + 1)
 if Config.PersonalUpgrades[id] then player:SetAttribute("QuestTemple",(player:GetAttribute("QuestTemple") or 0)+1) end
 local checklistStep=player:GetAttribute("ChecklistStep")
 ChecklistService.Record(player,id)
 local tutorialUpgrade=(id=="ContinuousMining" and checklistStep==4 or id=="Run" and checklistStep==7)
  and player:GetAttribute("ChecklistStep")~=checklistStep
	return definition.Name .. " upgraded to level " .. (level + 1) .. "!",nil,tutorialUpgrade
end

function Shop.Sell(player, selection, source)
	local map = workspace:FindFirstChild(Config.WorldName)
	local counter = map and map:FindFirstChild("SellShop")
	if not counter then return "Sell shop is loading." end
	return Mining.Sell(player, counter, selection, source)
end
return Shop
