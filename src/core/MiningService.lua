-- All inventory and money changes happen on the server. No client amounts are trusted.
local ChecklistService = require(script.Parent.ChecklistService)
local Config = require(game.ReplicatedStorage.Mining.Config)
local Progression = require(game.ReplicatedStorage.Mining.Progression)
local Rules = require(game.ReplicatedStorage.Mining.Rules)
local Items = require(script.Parent.BagItems)
local Energy = require(script.Parent.SprintService)
local BenchAccess=require(script.Parent.BenchAccess)
local Deposits=require(script.Parent.DepositService)
local Service = {}
local lastHit = {}

function Service.Count(player)
 return Rules.BagUsed(player)
end

function Service.Near(player, part, range)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then return false end
	local p = part.CFrame:PointToObjectSpace(root.Position)
	local half = part.Size / 2
	local closest = Vector3.new(math.clamp(p.X, -half.X, half.X), math.clamp(p.Y, -half.Y, half.Y), math.clamp(p.Z, -half.Z, half.Z))
	return (p - closest).Magnitude <= range
end

function Service.PickaxeLevelMessage(pick,level)
 if level<pick.RequiredLevel then
  return "You need to be level "..pick.RequiredLevel.." to use the "..pick.Name.." pickaxe."
 end
end

function Service.Check(player, wall)
	local snow=wall:GetAttribute("SnowMound")==true
	local oreName = snow and "Copper" or wall:GetAttribute("OreType")
	local ore = Config.Ores[oreName]
	if not ore or not Service.Near(player, wall, Config.MiningRange) then return false, "Move closer to an ore wall." end
 if snow then
  local map=workspace:FindFirstChild("MiningValley")
  local winter=map and map:FindFirstChild("Christmas valley")
  if not winter or wall.Parent~=winter:FindFirstChild("Snow mounds") then return false end
  local shared=game.ReplicatedStorage.Mining
  if not require(script.Parent.SeasonalService).Open("Christmas") then return false,"Christmas Valley is closed." end
  local position=player.Character.HumanoidRootPart.Position
  if (position-require(shared.SnowballModel).Surface(wall,position)).Magnitude>Config.MiningRange then return false,"Move closer to the snow mound." end
 end
 local level=Progression.PlayerLevel(player)
 if level<ore.RequiredLevel then
  return false,"You need to be level "..ore.RequiredLevel.." to mine "..(snow and "snow" or oreName).."."
 end
 if Deposits.Remaining(wall)<=0 then return false,snow and "This mound is out of snowballs. Come back later." or "There are no ores left at this deposit. Come back later" end
	local tool = player.Character:FindFirstChildOfClass("Tool")
	local pick = tool and Config.Pickaxes[tool:GetAttribute("PickaxeId")]
	if not pick then return false, "Equip a pickaxe from your toolbelt." end
 local locked=Service.PickaxeLevelMessage(pick,level)
 if locked then return false,locked end
	if not Items.CanHit(player,ore.WearCost) then return false,"This pickaxe is too worn for this ore. Choose another tool from your bag." end
	if Rules.Yield(pick.Strength, oreName) < 1 then return false, "This deposit needs a stronger pickaxe." end
	if Service.Count(player) >= Progression.Capacity(player) then return false, "Bag full! Return to the ore shop." end
 if not Energy.CanMine(player,pick.EnergyCost or pick.Strength) then return false,"Not enough energy to mine." end
	return true
end

-- Called only by the server after a full, validated mining cycle.
function Service.Mine(player, wall)
	local valid, reason = Service.Check(player, wall)
	if not valid then return reason end
	local snow=wall:GetAttribute("SnowMound")==true
	local oreName = snow and "Copper" or wall:GetAttribute("OreType")
	local tool = player.Character:FindFirstChildOfClass("Tool")
	local kind = tool:GetAttribute("PickaxeId")
	local pick = Config.Pickaxes[kind]
	local now = os.clock()
	if now - (lastHit[player] or -math.huge) < Progression.Duration(player,kind) * 0.95 then return end
	lastHit[player] = now
	local amount = math.min(Rules.Yield(pick.Strength, oreName), Progression.Capacity(player) - Service.Count(player))
	if amount <= 0 then return "Bag full! Return to the ore shop." end
 amount=Deposits.Take(wall,amount)
 if amount<=0 then return snow and "This mound is out of snowballs. Come back later." or "There are no ores left at this deposit. Come back later" end
 if snow then
  player:SetAttribute("Snowballs",(player:GetAttribute("Snowballs") or 0)+amount)
 else
  player.Inventory[oreName].Value += amount
  player:SetAttribute("QuestMined_"..oreName,(player:GetAttribute("QuestMined_"..oreName) or 0)+amount)
  if (player:GetAttribute("TutorialStep") or 0)<2 then player:SetAttribute("TutorialStep",2) end
 end
 local level=Progression.PlayerLevel(player)
 Progression.AddMiningXP(player,oreName,pick)
 if not snow then ChecklistService.Record(player,"Mine"..oreName,amount) end
	return "+" .. amount .. " " .. (snow and "Snowball" or oreName)..(Progression.PlayerLevel(player)>level and " • Level "..Progression.PlayerLevel(player).."!" or ""),true,amount
end

function Service.Sell(player, counter, selection, source)
	if not Service.Near(player, counter, Config.ShopRange) then
  local map=workspace:FindFirstChild("MiningValley")
  if not map or counter~=map:FindFirstChild("SellShop") or not BenchAccess.Allows(player,map,"SellShop") then return "Visit the sell shop to sell ore." end
 end
	if typeof(selection) ~= "table" or not player:FindFirstChild("Inventory") or not player:FindFirstChild("leaderstats") then return "Choose the ore amounts to sell." end
 if source~=nil and source~="Bag" and source~="Warehouse" then return "Invalid sale source." end
 local storage=source=="Warehouse" and player:FindFirstChild("Warehouse") or player.Inventory
 if not storage then return "Storage is loading." end
	local total,units = 0,0
	-- Validate the whole basket before changing anything. Client sends quantities, never prices.
	for name, amount in pairs(selection) do
		local ore = Config.Ores[name]
		if not ore or typeof(amount) ~= "number" or amount ~= amount or amount < 0 or amount % 1 ~= 0 then return "Invalid sale amounts." end
		if amount > storage[name].Value then return "Your ores changed. Check the amounts and try again." end
		total += amount * ore.Value; units+=amount
	end
	if units == 0 then return "Select some ore to sell." end
	for name, amount in pairs(selection) do
		storage[name].Value -= amount
	end
	player.leaderstats.Cash.Value += total
 player:SetAttribute("QuestSold",(player:GetAttribute("QuestSold") or 0)+units)
 if (player:GetAttribute("TutorialStep") or 0)<3 then player:SetAttribute("TutorialStep",3) end
 local tutorialSaleCompleted=false
 for name, amount in pairs(selection) do
  if amount > 0 then
   local checklistStep=player:GetAttribute("ChecklistStep")
   ChecklistService.Record(player,"Sell"..name,amount)
   if checklistStep==3 and player:GetAttribute("ChecklistStep")~=checklistStep then tutorialSaleCompleted=true end
  end
 end
	return "Sold ore for ◉ " .. total,tutorialSaleCompleted
end

function Service.Cleanup(player) lastHit[player] = nil end
return Service
