local Config = require(game.ReplicatedStorage.Mining.Config)
local Progression = require(game.ReplicatedStorage.Mining.Progression)
local Mining = require(script.Parent.MiningService)
local Economy = require(script.Parent.Economy)
local Items = require(script.Parent.BagItems)
local Rules = require(game.ReplicatedStorage.Mining.Rules)
local Shop = {}
local template = game.ServerStorage:WaitForChild("PickaxeTemplate")

function Shop.Give(player)
	local item=player.Pickaxes:FindFirstChild(player:GetAttribute("EquippedPickaxeItem") or "")
	if not item then
	 for _,kind in ipairs(Config.PickaxeOrder) do item=Items.Best(player,kind); if item then break end end
	end
	if not item then return end
	local id=item:GetAttribute("Kind"); local definition=Config.Pickaxes[id]
	player:SetAttribute("EquippedPickaxeItem",item.Name); player:SetAttribute("EquippedPickaxe",id)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then return end
	for _, container in ipairs({backpack, player.Character}) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") and item:GetAttribute("PickaxeId") then item:Destroy() end
			end
		end
	end
	local tool = template:Clone()
	tool.Name = definition.Name .. " Pickaxe"
	tool:SetAttribute("PickaxeId", id)
	tool:SetAttribute("ItemId",item.Name)
	tool.PickHead.Color = definition.Color
	-- The head points forward in the template; keep the swing axes unchanged.
	tool.Grip = CFrame.identity
	tool.Parent = backpack
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then humanoid:EquipTool(tool) end
end

function Shop.Equip(player,itemId)
 if typeof(itemId)~="string" then return end
 local item=player.Pickaxes:FindFirstChild(itemId)
 if not item or (item:GetAttribute("Durability") or 0)<=0 then return "That pickaxe is not available in your bag." end
 player:SetAttribute("EquippedPickaxeItem",item.Name); Shop.Give(player)
 return Config.Pickaxes[item:GetAttribute("Kind")].Name.." pickaxe equipped."
end

function Shop.BuyOrEquip(player, id)
	if not Shop.Near(player, "PickaxeShop") then return "Visit the pickaxe shop to buy or equip tools." end
	if typeof(id) ~= "string" or not Config.Pickaxes[id] then return "Unknown pickaxe." end
	local stats = player:FindFirstChild("leaderstats")
	if not stats then return "Shop is loading." end
	local definition = Config.Pickaxes[id]
 local spent=0; for ore,n in pairs(definition.Costs) do spent+=math.min(n,player.Inventory[ore].Value) end
 if Rules.BagUsed(player)-spent+1>Progression.Capacity(player) then return "Free one bag space for this pickaxe." end
 if id=="Wooden" and Items.Best(player,id) then return Shop.Equip(player,Items.Best(player,id).Name) end
 local paid,reason=Economy.Spend(player,{Cash=definition.Price,Ores=definition.Costs})
 if not paid then return reason end
 local item=Items.Pickaxe(player,id); Shop.Equip(player,item.Name)
 return definition.Name.." pickaxe bought and equipped!"
end

function Shop.Near(player, name)
	local map = workspace:FindFirstChild("MiningValley")
	local counter = map and map:FindFirstChild(name)
	return counter and Mining.Near(player, counter, Config.ShopRange) or false
end

function Shop.BuyUpgrade(player, id)
	if not Shop.Near(player, "UpgradeShop") then return "Visit the upgrade shop to buy upgrades." end
	if typeof(id) ~= "string" or not Config.Upgrades[id] then return "Unknown upgrade." end
	local definition = Config.Upgrades[id]
	local level = Progression.Level(player, id)
	if level >= definition.MaxLevel then return definition.Name .. " is fully upgraded." end
	local cash = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Cash")
	if not cash then return "Shop is loading." end
	local price = Progression.Price(player, id)
	if cash.Value < price then return "You need $" .. price .. " for " .. definition.Name .. "." end
	cash.Value -= price
	player:SetAttribute(id, level + 1)
	return definition.Name .. " upgraded to level " .. (level + 1) .. "!"
end

function Shop.Sell(player, selection)
	local map = workspace:FindFirstChild("MiningValley")
	local counter = map and map:FindFirstChild("SellShop")
	if not counter then return "Sell shop is loading." end
	return Mining.Sell(player, counter, selection)
end
return Shop
