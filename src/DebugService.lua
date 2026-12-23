local RunService=game:GetService("RunService")
local Config=require(game.ReplicatedStorage.Mining.Config)
local Shop=require(script.Parent.ShopService)
local Sprint=require(script.Parent.SprintService)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Drinks=require(script.Parent.DrinkTools)
local Debug={}
local resetRequests={}
function Debug.Allowed(player)
 return RunService:IsStudio() or Config.AdminUserIds[player.UserId]==true
end
local function execute(player,action,value)
 if action=="God" and Config.FarmMode then
  local farm=require(script.Parent.FarmService)
  if not farm.GrantRebirth(player,10,0) then return "No farm is available." end
  player:SetAttribute("Run",Config.Upgrades.Run.MaxLevel)
  for _,grant in {"RebirthTokens","Gems","Orb","Money","CompleteTutorial"} do
   execute(player,grant)
  end
  for _=1,4 do execute(player,"BuyLedge") end
  return "God grants applied."
 elseif action=="RebirthPlusOne" and Config.FarmMode then
  local granted=require(script.Parent.FarmService).GrantRebirth(player,1,0)
  return granted and "Added 1 rebirth." or "No farm is available."
 elseif action=="SetRebirth" and Config.FarmMode and typeof(value)=="table" then
  return require(script.Parent.FarmService).SetAdminRebirth(player,value.Level,value.Tokens)
 elseif action=="SetEarnings" and Config.FarmMode and typeof(value)=="table" then
  return require(script.Parent.FarmService).SetAdminEarnings(player,value.AllTime,value.Current,value.Coins)
 elseif action=="CompleteQuests" and Config.FarmMode then
  return require(script.Parent.QuestService).CompleteAll(player)
 elseif action=="CompleteNextQuest" and Config.FarmMode then
  if require(script.Parent.QuestService).CompleteNext(player) then return "Next daily quest is ready to claim.",true end
  return require(script.Parent.FarmService).CompleteNextExtraQuest(player)
 elseif action=="CandyCanes" and Config.FarmMode then
  local balance=player:GetAttribute("CandyCanes") or 0
  if balance+1000000>1e15 then return "Candy cane balance limit reached." end
  player:SetAttribute("CandyCanes",balance+1000000)
  return "Added 1,000,000 Candy Canes."
 elseif action=="RebirthTokens" and Config.FarmMode then
  local granted=require(script.Parent.FarmService).GrantRebirth(player,0,1000)
  return granted and "Added 1,000 Rebirth Tokens." or "No farm is available."
 elseif action=="God" then
  for _,grant in {"CompleteTutorial","MaxLevel","TempleUpgrades","ItemUpgrades","WarehouseUpgrades","Energy","Money","Ores","Pickaxe","Orb","EnergyDrink"} do
   execute(player,grant)
  end
  player:SetAttribute("Torches",(player:GetAttribute("Torches") or 0)+10)
  player:SetAttribute("MinecartOwned",true)
  return "God grants applied."
 elseif action=="EventDate" then
  local clock=require(game.ReplicatedStorage.Mining.EventClock)
  if not clock.ValidDays(value) then return "Enter a whole number of days between -36525 and 36525." end
  require(script.Parent.SeasonalService).SetDays(value)
  return value==0 and "Date reset." or ("Date offset saved: "..(value>0 and "+" or "")..value..(math.abs(value)==1 and " day." or " days."))
 elseif action=="Crown" then
  -- Try a crown and its boosts for this session (0 for none). The leaderboard keeps it until you rejoin.
  if value~=0 and value~=1 and value~=2 and value~=3 then return "Choose gold, silver, bronze or none." end
  player:SetAttribute("AdminCrown",value)
  player:SetAttribute("WealthCrown",value)
  return value==0 and "Crown removed." or ({"Gold","Silver","Bronze"})[value].." crown on."
 elseif action=="BuyLedge" and Config.FarmMode then
  return require(script.Parent.FarmService).BuyLedge(player)
 elseif action=="FarmGateStar" and Config.FarmMode then
  return require(script.Parent.FarmService).AdvanceFarmGateStar(player)
	elseif action=="ItemSpawn" and Config.Features.ItemSpawnPoints then
		local spawned,full=require(script.Parent.FarmService).ForceItemSpawn()
		if spawned==nil then return "Item spawn points are not ready." end
		if full>0 then
			local points=full==1 and "spawn point is" or "spawn points are"
			return string.format("Spawned %d items; %d %s full.",spawned,full,points)
		end
		return string.format("Spawned %d items.",spawned)
 elseif action=="FarmView" and Config.FarmMode then
  return require(script.Parent.FarmService).FarmView(player)
 elseif action=="Warp" and Config.FarmMode then
  return require(script.Parent.FarmService).Warp(player)
 elseif action=="CompleteTutorial" then
  if Config.FarmMode then return require(script.Parent.FarmService).SkipTutorial(player) end
  -- Energy step 5 skips the recovery tutorial without playing its completion effect.
  player:SetAttribute("EnergyChecklistStep",5)
  player:SetAttribute("ChecklistStep",0)
  player:SetAttribute("ChecklistCount",0)
  player:SetAttribute("ChecklistSold",0)
  player:SetAttribute("EnergyTipSeen",true)
  player:SetAttribute("TutorialStep",3)
  player:SetAttribute("TutorialSeenStep",3)
  return "Tutorial closed."
 elseif action=="ResetProgress" then
  resetRequests[player]=os.clock()+8
  if Config.FarmMode then return "Tap Confirm reset within 8 seconds to erase farm progress, coins, Gems and Gem purchases." end
  return "Tap Confirm reset within 8 seconds to erase your gameplay progress."
 elseif action=="ResetConfirm" then
  local deadline=resetRequests[player];resetRequests[player]=nil
  if not deadline or os.clock()>deadline then return "Reset expired. Tap Reset progress again." end
  local characterReady=require(script.Parent.ProgressReset).Execute(player)
  if Config.FarmMode then
   if characterReady==nil then return "No farm is available. Rejoin and try again." end
   if characterReady==false then return "Progress reset. Rejoin to respawn." end
   return "Progress reset. Your starter plots are ready."
  end
  return characterReady==false and "Progress reset. Character reload was unavailable; please rejoin to respawn. Gems and permanent unlocks are retained." or "Progress reset. You have ◉ 5 for a wooden pickaxe. Gems and permanent unlocks are retained."
 elseif action=="Fly" then player:SetAttribute("StudioFlying",player:GetAttribute("StudioFlying")~=true);return player:GetAttribute("StudioFlying") and "Fly on: WASD, Space/Ctrl, Shift for boost." or "Fly off."
 elseif action=="SummonPedlar" or action=="SummonDwarf" then
  local kind=action=="SummonPedlar" and "Pedlar" or "Dwarf"
  local actor=require(script.Parent.MerchantsService).Spawn(kind)
  return actor and (kind.." has arrived.") or (kind.." is already here.")
 elseif action=="LevelUp" then
  local level=Progression.PlayerLevel(player)
  if level>=Config.MaxPlayerLevel then return "You are already at the maximum level." end
  local target=Progression.XPForLevel(level+1)
  local gained=target-(player:GetAttribute("XP") or 0)
  player:SetAttribute("XP",target);player:SetAttribute("Level",level+1)
  return "Added "..gained.." XP. Reached level "..(level+1).."."
 elseif action=="MaxLevel" then
  if Progression.PlayerLevel(player)>=Config.MaxPlayerLevel then return "You are already at the maximum level." end
  local target=Progression.XPForLevel(Config.MaxPlayerLevel)
  player:SetAttribute("XP",target);player:SetAttribute("Level",Config.MaxPlayerLevel)
  return "Reached level "..Config.MaxPlayerLevel.."."
 elseif action=="TempleUpgrades" then
  for id in pairs(Config.PersonalUpgrades) do player:SetAttribute(id,Config.Upgrades[id].MaxLevel) end
  return "All temple upgrades mastered."
 elseif action=="ItemUpgrades" then
  local maxRank=Config.Upgrades.BagCapacity.MaxLevel
  player:SetAttribute("BagCapacity",maxRank)
  if player:GetAttribute("SecondPouchOwned")==true then player:SetAttribute("SecondPouchRank",maxRank) end
  return "Item shop upgrades maxed."
 elseif action=="WarehouseUpgrades" then
  player:SetAttribute("WarehouseCapacity",Config.Upgrades.WarehouseCapacity.MaxLevel)
  player:SetAttribute("OreDropOffOwned",true)
  return "Warehouse upgrades maxed."
 elseif action=="Orb" then
  player:SetAttribute("PendingTeleportCrystals",(player:GetAttribute("PendingTeleportCrystals") or 0)+1)
  Drinks.Deliver(player,{TeleportCrystals=1})
  return (player:GetAttribute("PendingTeleportCrystals") or 0)>0 and "Your bag is full. Your village teleport orb is at the item shop for pickup." or "Village teleport orb added to your bag."
 elseif action=="EnergyDrink" then
  player:SetAttribute("PendingEnergyDrinks",(player:GetAttribute("PendingEnergyDrinks") or 0)+1)
  Drinks.Deliver(player,{EnergyDrinks=1})
  return (player:GetAttribute("PendingEnergyDrinks") or 0)>0 and "Your energy drink is at the item shop for pickup." or "Energy drink added to your bag."
 elseif action=="Energy" then Sprint.AddEnergy(player,10000); return "Added 10,000 energy."
 elseif action=="Gems" then
  player:SetAttribute("Gems",(player:GetAttribute("Gems") or 0)+10000)
  return "Added 10,000 Gems."
 elseif action=="Money" then
  local FarmCatalog=Config.FarmMode and require(game.ReplicatedStorage.Mining.FarmCatalog)
  local amount=Config.FarmMode and FarmCatalog.AdminCoins() or 100000000
  if Config.FarmMode then
   if not require(script.Parent.FarmService).GrantAdminEarnings(player,amount) then return "No farm is available." end
  else
   player.leaderstats.Cash.Value+=amount
  end
  return Config.FarmMode and "Added ◉ "..FarmCatalog.FormatCoins(amount).."." or "Added ◉ 100,000,000."
 elseif action=="Ores" then
  for ore in pairs(Config.Ores) do player.Warehouse[ore].Value+=1000 end
  return "Added 1,000 of every ore to the warehouse."
 elseif action=="Pickaxe" then
  local id=Config.PickaxeOrder[#Config.PickaxeOrder]
  local items=require(script.Parent.BagItems)
  local item=items.Best(player,id) or items.Pickaxe(player,id)
  item:SetAttribute("Durability",Config.Pickaxes[id].Durability)
  player:SetAttribute("EquippedPickaxeItem",item.Name); player:SetAttribute("EquippedPickaxe",id); Shop.Give(player)
  return "Best pickaxe equipped."
 end
end
function Debug.Execute(player,action,value)
 -- The server enforces this, even if a live client manually sends a debug request.
 if not Debug.Allowed(player) or not player:GetAttribute("ProfileReady") then return end
 return execute(player,action,value)
end
function Debug.Cleanup(player) resetRequests[player]=nil end
return Debug
