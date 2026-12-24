local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Mining.Config)
local Rules=require(ReplicatedStorage.Mining.Rules)
local Progression=require(ReplicatedStorage.Mining.Progression)
local Shop=require(script.Parent.ShopService)
local PurchaseRate=require(script.Parent.PurchaseRate)
local RequestBudget=require(script.Parent.RequestBudget)
local Farm=require(script.Parent.FarmService)
local FarmCatalog=require(ReplicatedStorage.Mining.FarmCatalog)
local Mining=require(script.Parent.MiningService)
local Controller=require(script.Parent.MiningController)
local Pickups=require(script.Parent.Pickups)
local Chests=require(script.Parent.DeathChests)
local Economy=require(script.Parent.Economy)
local Miners=require(script.Parent.MinersService)
local Profiles=require(script.Parent.ProfileStore)
local Sprint=require(script.Parent.SprintService)
local Debug=require(script.Parent.DebugService)
local HipBags=require(script.Parent.HipBags)
local SecondBag=require(script.Parent.SecondBagService)
local Commerce=require(script.Parent.CommerceService)
local Merchants=require(script.Parent.MerchantsService)
local Drinks=require(script.Parent.DrinkTools)
local PurchaseEquip=require(script.Parent.PurchaseEquip)
local function recordItemShopPurchase(player)
 Farm.RecordExtraQuest(player,"ItemShopGems")
end
-- The merchant uses the same first-purchase behavior as the item stall.
local merchantCommerce=table.clone(Commerce)
merchantCommerce.RequestBread=function(player,pedlar)
 return PurchaseEquip.Run(player,"Bread","BreadTool",Commerce.RequestBread,pedlar)
end
merchantCommerce.BuyWithGems=function(player,kind,amount)
 if kind=="PedlarEnergyDrink" then
  return PurchaseEquip.Run(player,"EnergyDrinks","EnergyDrinkTool",Commerce.BuyWithGems,kind,amount)
 elseif kind=="PedlarTeleportCrystal" then
  return PurchaseEquip.Run(player,"TeleportCrystals","TeleportCrystalTool",Commerce.BuyWithGems,kind,amount)
 end
 return Commerce.BuyWithGems(player,kind,amount)
end
local Snowballs=require(script.Parent.SnowballService)
local Torches=require(script.Parent.TorchesService)
local Positions=require(script.Parent.PlayerPosition)
local Daily=require(script.Parent.DailyService)
local dailyEnabled=require(ReplicatedStorage.Mining.HudOptions).FiveMinuteGift
local Quests=require(script.Parent.QuestService)
local Onboarding=require(script.Parent.OnboardingAnalytics)
local Checklist=require(script.Parent.ChecklistService)
local LevelAnalytics=require(script.Parent.LevelAnalytics)
local Minecart=require(script.Parent.MinecartService)
local SharedBin=require(script.Parent.SharedBinService)
local Santa=require(script.Parent.SantaService)
local feedback=ReplicatedStorage.Mining.Feedback
local function deliverTutorialPrize(player)
 if Checklist.DeliverNovice(player) then
  Shop.Give(player,true)
  feedback:FireClient(player,"Novice Pickaxe added to your bag!")
  task.spawn(Profiles.Save,player,false)
 end
end
Progression.OnLevelAdvanced(LevelAnalytics.Advance)
Commerce.Start(Merchants)
-- The Farm world keeps the shop, spawn and seat contracts used by the shared UI.
local market=require(script.Parent.FarmMarket)
local map=workspace:FindFirstChild(Config.WorldName)
if not map or not map:GetAttribute("FarmMarket") then
 map=map or Instance.new("Model")
 map.Name=Config.WorldName
 market.Build(map,require(ReplicatedStorage.Mining.FarmPlots),require(script.Parent.SharedBinWorld),{
  Instance=Instance,Vector3=Vector3,CFrame=CFrame,Color3=Color3,Enum=Enum,UDim2=UDim2,Vector2=Vector2,
 })
 map.Parent=workspace
else
 market.AddPrompts(map,{Instance=Instance,Vector3=Vector3})
 -- A place baked before the farms grew still gets the new ground, wall and plots.
 market.Extend(map,require(ReplicatedStorage.Mining.FarmPlots),{
  Instance=Instance,Vector3=Vector3,CFrame=CFrame,Color3=Color3,Enum=Enum,UDim2=UDim2,Vector2=Vector2,
 })
 market.AddShopPads(map,{Instance=Instance,Vector3=Vector3,CFrame=CFrame,Color3=Color3,Enum=Enum})
end
market.AddBoundary(map,{Instance=Instance,Vector3=Vector3,CFrame=CFrame})
Farm.StartWorkers()
Farm.StartItemSpawns(map)
local eventWorld=false
local EventTravel=require(script.Parent.EventTravel)
require(script.Parent.DepositService).Start(map)
SharedBin.Start()
task.spawn(require(script.Parent.FarmLeaderboard).Start)
Torches.Start()
Chests.Start()
Pickups.Start(function(player) Farm.RecordExtraQuest(player,"FloorCoins") end)
require(script.Parent.TeleportCrystals).Start()
require(script.Parent.SnowCover).Start()
local Jingles=require(script.Parent.JinglesService)
Jingles.Start()
Santa.StartFarm()

local assigned={}
Positions.SetOwnedArea(function(player)
 local farm=assigned[player]
 if not farm or farm.Parent~=map.Farms or farm:GetAttribute("Owner")~=player.UserId then return end
 local frame=farm:GetAttribute("FarmFrame")
 if typeof(frame)=="CFrame" then return farm,frame end
end)
local function setFarmName(farm, text)
 for _,sign in {farm:FindFirstChild("Entrance sign"),farm:FindFirstChild("ActiveCropGate"),farm:FindFirstChild("ActiveSecondCropGate")} do
  if sign then
   for _,descendant in sign:GetDescendants() do
    if descendant:IsA("TextLabel") and descendant.Name=="Caption" then descendant.Text=text end
   end
  end
 end
 local waiting=farm:FindFirstChild("Awaiting farmer")
 if waiting then
  for _,item in waiting:GetDescendants() do
   if item:IsA("BasePart") then item.Transparency=text=="" and 0 or 1
   elseif item:IsA("SurfaceGui") then item.Enabled=text=="" end
  end
 end
end
local function assignFarm(player)
 for _,farm in map.Farms:GetChildren() do
  if not farm:GetAttribute("Owner") then
   assigned[player]=farm
   farm:SetAttribute("Owner",player.UserId)
   setFarmName(farm,player.Name .. "'s Farm")
   return true
  end
 end
end
local function releaseFarm(player)
 local farm=assigned[player]
 if not farm then return end
 Farm.Release(player)
 assigned[player]=nil
 farm:SetAttribute("Owner",nil)
 setFarmName(farm,"")
end
local function folder(parent,name) local f=Instance.new("Folder"); f.Name=name; f.Parent=parent; return f end
local function setup(player)
 if player:FindFirstChild("Inventory") then return end
 if not assignFarm(player) then player:Kick("All eight farms are occupied. Try another server.");return end
 local campSpawn=map:FindFirstChild("CampSpawn")
 if campSpawn and campSpawn:IsA("SpawnLocation") then player.RespawnLocation=campSpawn end
 Farm.Init(player)
 player:SetAttribute("AutoMineEnabled",false);player:SetAttribute("AutoRunEnabled",false)
 player:SetAttribute("ProfileReady",false)
 player:SetAttribute("ChecklistStep",1);player:SetAttribute("ChecklistCount",0)
 player:SetAttribute("SpannerUses",0);player:SetAttribute("DoubleFrames",0);player:SetAttribute("TutorialStep",0);player:SetAttribute("TutorialSeenStep",-1)
 for _,tip in {"Bread","Deposit","Break","Daily","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse","RubbishBin"} do player:SetAttribute(tip.."TipTriggered",false);player:SetAttribute(tip.."TipSeen",false) end
 player:SetAttribute("DailyCalendarDay",-1);player:SetAttribute("DailyClaimDay",-1);player:SetAttribute("DailySeconds",0);player:SetAttribute("DailyStreak",0);player:SetAttribute("FirstPlaySeconds",0);player:SetAttribute("PendingBread",0)
 player:SetAttribute("BenchVisits",0);player:SetAttribute("EnergyTipTriggered",false);player:SetAttribute("EnergyTipSeen",false);player:SetAttribute("BreadUntil",0);player:SetAttribute("CakeUntil",0)
 player:SetAttribute("AdminEnabled",Debug.Allowed(player))
 player:SetAttribute("SecondBagLevel",-1)
 player:SetAttribute("SecondPouchRank",0)
 player:SetAttribute("OreDropOffOwned",false)
 player:SetAttribute("SecondPouchOwned",false);player:SetAttribute("DoubleShelvesOwned",false)
 player:SetAttribute("Torches",0);player:SetAttribute("TeleportCrystals",0);player:SetAttribute("TeleportOrbOneCharge",0);player:SetAttribute("TeleportOrbTwoCharges",0);player:SetAttribute("PendingTeleportCrystals",0);player:SetAttribute("Teleporting",false);player:SetAttribute("Bread",0);player:SetAttribute("Cake",0);player:SetAttribute("CakeOneUse",0);player:SetAttribute("CakeTwoUses",0);player:SetAttribute("Snowballs",0);player:SetAttribute("EnergyDrinks",0);Rules.DrinkWrite(player,{0,0,0});player:SetAttribute("GoldCredit",0);player:SetAttribute("GoldOfferFloor",0)
 player:SetAttribute("PendingEnergyDrinks",0);Positions.Load(player,nil)
 player:SetAttribute("CandyCanes",0);player:SetAttribute("SuperBoosts",0);player:SetAttribute("JinglesMet",false)
 if Config.Features.EnergyFudge then player:SetAttribute("EnergyFudge",0) end
 player:SetAttribute("XP",0);player:SetAttribute("Level",1)
 for _,name in ipairs({"Inventory","Warehouse"}) do
  local container=folder(player,name)
  for id in pairs(Config.Ores) do local v=Instance.new("IntValue"); v.Name=id; v.Parent=container end
 end
 folder(player,"Miners"); folder(player,"Pickaxes"); folder(player,"Placements"); folder(player,"Shortcuts"); folder(player,"MinecartOres")
 local stats=folder(player,"leaderstats")
 local cash=Instance.new("NumberValue"); cash.Name="Cash"; cash.Parent=stats
 local primary=Instance.new("BoolValue");primary.Name="IsPrimary";primary.Value=true;primary.Parent=cash
 local boardLevel=Instance.new("IntValue");boardLevel.Name="Rebirths";boardLevel.Parent=stats
 local function updateLeaderboard()
  boardLevel.Value=player:GetAttribute("Rebirths") or 0
 end
 player:GetAttributeChangedSignal("Rebirths"):Connect(updateLeaderboard)
 updateLeaderboard()
 local owned=folder(player,"OwnedPickaxes"); owned:SetAttribute("Wooden",true)
 player:SetAttribute("EquippedPickaxe","Wooden")
 for id in pairs(Config.Upgrades) do player:SetAttribute(id,0) end
 local ok,isNew=Profiles.Load(player,EventTravel.Handoff(player))
 if not ok then player:Kick("Your saved progress could not be loaded safely. Please rejoin shortly."); return end
 if not player.Parent then Profiles.Save(player,true); return end
 Sprint.Reset(player,player:GetAttribute("Energy"),player:GetAttribute("EnergyExhausted"))
 -- New players can afford their first wooden tool; empty saved bags stay empty.
 if not player:GetAttribute("StarterGranted") then
  player.leaderstats.Cash.Value+=Config.FarmMode and Config.RebirthStartingCoins.Base or FarmCatalog.StartingCoins;player:SetAttribute("StarterGranted",true)
 end
 Farm.Bind(player,assigned[player],map,isNew)
 cash.Changed:Connect(function()
  local paid=player:GetAttribute("FarmPaidCoins") or 0
  if paid>cash.Value then player:SetAttribute("FarmPaidCoins",math.max(0,cash.Value)) end
 end)
 player:SetAttribute("ProfileReady",true)
 if dailyEnabled then Daily.Step(player,0,os.time()) end
 Quests.Bind(player)
 HipBags.Bind(player); task.spawn(SecondBag.Sync,player);task.spawn(Commerce.Sync,player)
 Drinks.Bind(player);require(script.Parent.ToolbeltService).Bind(player)
 local firstCharacter=true
 local function characterAdded(character)
  Controller.Stop(player);player:SetAttribute("StudioFlying",false)
  local humanoid=character:WaitForChild("Humanoid",10)
  local root=character:WaitForChild("HumanoidRootPart",10)
  if humanoid and root and character==player.Character then
   -- Height scales with power squared. Preserve either native jumping mode at half height.
   if not humanoid:GetAttribute("ValleyJumpScaled") then
    humanoid.JumpHeight*=.5;humanoid.JumpPower*=math.sqrt(.5);humanoid:SetAttribute("ValleyJumpScaled",true)
   end
   local handled=false
   local function died()
    if handled or character~=player.Character then return end;handled=true;firstCharacter=false
    Positions.Forget(player)
    Controller.Stop(player);player:SetAttribute("StudioFlying",false);require(script.Parent.MinerConstruction).Cancel(player)
    if Sprint.ClearTemporaryBoosts(player) then task.spawn(Profiles.Save,player,false) end

   end
   humanoid.Died:Once(died)
   if humanoid.Health<=0 then died();return end
   Positions.Restore(player,character,humanoid,root)
   if firstCharacter then EventTravel.Arrive(player,character,humanoid,root) end
   if character~=player.Character or humanoid.Health<=0 then return end
   local energy,exhausted=Sprint.Balance(player)
   Sprint.Reset(player,energy,exhausted)
   firstCharacter=false
   HipBags.Update(player)
  end
 end
 player.CharacterAdded:Connect(characterAdded)
 if player.Character then task.spawn(characterAdded,player.Character) end
end
ReplicatedStorage.Mining.MiningRequest.OnServerEvent:Connect(function(player,action,wall)
 if not player:GetAttribute("ProfileReady") then return end
 if action=="ThrowSnowball" then
  local message=Snowballs.Throw(player)
  if message then feedback:FireClient(player,message) end
  return
 end
 if action=="Stop" then Controller.Stop(player) elseif action=="Start" then Controller.Start(player,wall) elseif action=="AutoStart" then Controller.Start(player,wall,true) end
end)
local cooldown={}
local function allowed(player,delay,bucket)
 if not player:GetAttribute("ProfileReady") then return false end
 local now=os.clock()
	local playerCooldowns=cooldown[player]
	if not playerCooldowns then playerCooldowns={};cooldown[player]=playerCooldowns end
	bucket=bucket or "Actions"
	if now-(playerCooldowns[bucket] or -math.huge)<delay then return false end
	playerCooldowns[bucket]=now; return true
end
local allowFarmWork=RequestBudget.New(6,1/.08)
ReplicatedStorage.Mining.ShopRequest.OnServerEvent:Connect(function(player,category,id,key)
 -- Releases and cancellation must get through even just after a purchase or a burst of farm work.
 if category=="FarmTutorialCancelGoal" then
  Farm.CancelTutorialGoal(player)
  return
 elseif category=="FarmTutorialHold" then
  if id==false or allowed(player,.05,"TutorialHold") then Farm.TutorialHold(player,id) end
  return
 end
 local farmWork=category=="FarmPlant" or category=="FarmHarvest" or category=="FarmWater" or category=="FarmTutorialRowTile"
	local bucket=category=="FarmTutorialBuyShopOpened" and "TutorialAnalytics"
		or (category=="SmallCoinChest" or category=="LargeCoinChest" or category=="FarmCandyGemPurchase" or category=="FarmSecondGateUnlock") and "GemPurchases" or "Actions"
 local admitted
 if farmWork then admitted=allowFarmWork(player)
 elseif Shop.RepeatablePurchase(category) then admitted=PurchaseRate.Allow(player)
 else admitted=allowed(player,.2,bucket) end
 if not admitted then
  if category=="Miners" then ReplicatedStorage.Mining.MinerBuildStatus:FireClient(player,"Rejected") end
  return
 end
 if not Farm.TutorialAllows(player,category,id) then
  feedback:FireClient(player,"Finish the current tutorial step first.")
  return
 end
 Controller.Stop(player)
 local message,cue
 if category=="FarmCropUnlock" then message=Farm.UnlockCrop(player,id)
 elseif category=="FarmSeed" then
  local tutorialPurchase
  message,tutorialPurchase=Farm.Buy(player,id)
  if tutorialPurchase then cue="FarmTutorialSeedBought" end
 elseif category=="FarmSell" then message=Farm.Sell(player,id,key)
	elseif category=="FarmEntranceSelect" then message=Farm.ConfigureEntrance(player,id,key)
	elseif category=="FarmSecondGateUnlock" then message=Farm.UnlockSecondGate(player)
 elseif category=="FarmTutorialCollectCoins" then message=Farm.CollectTutorialCoins(player)
 elseif category=="FarmTutorialSelectGoal" then message=Farm.SelectTutorialGoal(player,id)
 elseif category=="FarmTutorialRowTile" then message=Farm.WorkTutorialRow(player,id)
 elseif category=="FarmTutorialSkipBasics" then Farm.SkipBasicTutorials(player)
	elseif category=="FarmTutorialBuyShopOpened" then Farm.BuyShopOpened(player)
 elseif category=="FarmWelcomeSeen" then Farm.WelcomeSeen(player)
 elseif category=="FarmPlot" then message=Farm.Plot(player,id)
 elseif category=="FarmEquip" then Farm.Equip(player,id,key=="Select")
 elseif category=="BuyWateringCan" then message=Farm.BuyWateringCan(player,id)
 elseif category=="BuyFarmClearingTool" then message=Farm.BuyClearingTool(player,id)
 elseif category=="JinglesBuy" then message=Jingles.Buy(player,id)
 elseif category=="FarmCandyGemPurchase" then message=Jingles.BuyCandyCanesWithGems(player,id)
 elseif category=="EquipSuperBoost" then message=Drinks.Equip(player,"SuperBoostTool")
 elseif category=="UseSuperBoost" then message=Jingles.UseBoost(player)
 elseif category=="FarmWater" then message=Farm.Water(player,id)
 elseif category=="FarmPlant" then message=Farm.Plant(player,id)
 elseif category=="FarmHarvest" then message=Farm.Harvest(player,id)
 elseif category=="FarmCropClear" then message=Farm.ClearCrop(player,id)
 elseif category=="FarmClear" then message=Farm.Clear(player,id)
 elseif category=="FarmFarmerBuy" then
  local firstFarmer
  message,firstFarmer=Farm.BuyFarmer(player,id)
  if firstFarmer then cue="FarmFirstFarmerHired" end
 elseif category=="FarmFarmerFire" then message=Farm.FireFarmer(player,id)
 elseif category=="FarmFarmerSlot" then
  message=Farm.BuyFarmerSlot(player)
  if message and message:match("^You can now") then task.spawn(Profiles.Save,player,false) end
 elseif category=="FarmFarmerUpgrade" then
  local changed
  message,changed=Farm.BuyFarmerUpgrade(player,id,key)
  if changed then task.spawn(Profiles.Save,player,false) end
 elseif category=="FarmFarmerPreference" then
  local changed
  message,changed=Farm.SetFarmerPreference(player,id)
  if changed then task.spawn(Profiles.Save,player,false) end
 elseif category=="FarmFarmerAssign" then message=Farm.AssignFarmer(player,id,key)
 elseif category=="FarmDrop" then message=Farm.Take(player,id)
 elseif category=="FarmBonus" then message=Farm.Bonus(player,id,key)
 elseif category=="FarmGlobalSale" then message=Farm.BuyGlobalSale(player)
 elseif category=="FarmBuyStall" then message=Farm.BuyBuyStall(player)
 elseif category=="FarmStartingCoins" then
  message=Farm.BuyStartingCoins(player)
  if message and message:match("^Starting coins increased") then task.spawn(Profiles.Save,player,false) end
 elseif category=="FarmGlobalCropSpeed" then
  message=Farm.BuyGlobalCropSpeed(player,id)
  if message and message:match(" speed increased to ") then task.spawn(Profiles.Save,player,false) end
 elseif category=="FarmRebirth" then
  message=Farm.Rebirth(player,id==true)
  if message and message:sub(1,7)=="Rebirth" then
   Positions.Forget(player);Positions.Capture(player);task.spawn(Profiles.Save,player,false)
  end
 elseif category=="ForestTrade" then message=require(script.Parent.ForestService).Trade(player,id)
 elseif category=="Pickaxes" then return
 elseif category=="EquipPickaxe" then return
 elseif category=="Upgrades" then
  local saveNow,tutorialUpgrade
  message,saveNow,tutorialUpgrade=Shop.BuyUpgrade(player,id)
  if saveNow then task.spawn(Profiles.Save,player,false) end
  if id=="Run" and Farm.AdvanceRunningTutorial(player) then cue="TutorialRunBought"
  elseif tutorialUpgrade then cue=id=="Run" and "TutorialRunBought" or "TutorialContinuousMiningBought" end
 elseif category=="SecondBag" then message=SecondBag.Request(player);task.spawn(Profiles.Save,player,false)
 elseif category=="GemPack" then message=Commerce.RequestGemPack(player,id)
 elseif category=="SpecialPickaxe" then message=Commerce.RequestPickaxe(player,id)
 elseif category=="SmallCoinChest" or category=="LargeCoinChest" then message=Commerce.RequestCoinChest(player,category)
 elseif category=="TeleportCrystal" or category=="TeleportCrystalPack" then message=PurchaseEquip.Run(player,"TeleportCrystals","TeleportCrystalTool",Commerce.RequestOrb,category)
 elseif category=="OreDropOff" then
  local bought;bought,message=Shop.BuyOreDropOff(player)
  if bought then task.spawn(Profiles.Save,player,false) end
 elseif category=="DoubleShelves" then message=Commerce.RequestShelves(player)
 elseif category=="Torch" then message=PurchaseEquip.Run(player,"Torches","TorchTool",Torches.Buy)
 elseif category=="UseTorch" then message=Torches.Place(player)
 elseif category=="EquipSpanner" then message=Drinks.Equip(player,"SpannerTool")
 elseif category=="EquipTorch" then message=Drinks.Equip(player,"TorchTool")
 elseif category=="Bread" then
  local before=player:GetAttribute("Bread") or 0
  message=merchantCommerce.RequestBread(player,false)
  if (player:GetAttribute("Bread") or 0)>before and Farm.AdvanceTutorialBread(player,"Buy") then cue="TutorialBreadBought" end
 elseif category=="Cake" then message=PurchaseEquip.Run(player,"Cake","CakeTool",Commerce.RequestCake)
 elseif category=="EnergyFudge" then message=PurchaseEquip.Run(player,"EnergyFudge","EnergyFudgeTool",Commerce.RequestEnergyFudge,recordItemShopPurchase)
 elseif category=="EnergyDrink" then message=PurchaseEquip.Run(player,"EnergyDrinks","EnergyDrinkTool",Commerce.RequestDrink,recordItemShopPurchase)
 elseif category=="UseTeleportCrystal" then if eventWorld then message=EventTravel.UseOrb(player) else message=require(script.Parent.TeleportCrystals).Use(player) end
 elseif category=="EquipTeleportCrystal" then message=Drinks.Equip(player,"TeleportCrystalTool")
 elseif category=="UseBread" then
  if not Farm.CanEatTutorialBread(player) then message="Sit on a bench to eat your bread."
  else
   local before=player:GetAttribute("Bread") or 0
   message=Commerce.UseBread(player)
   if (player:GetAttribute("Bread") or 0)<before then Farm.AdvanceTutorialBread(player,"Eat") end
  end
 elseif category=="EquipBread" then message=Drinks.Equip(player,"BreadTool")
 elseif category=="UseCake" then message=Commerce.UseCake(player)
 elseif category=="EquipCake" then message=Drinks.Equip(player,"CakeTool")
 elseif category=="UseEnergyFudge" then message=Commerce.UseEnergyFudge(player)
 elseif category=="EquipEnergyFudge" then message=Drinks.Equip(player,"EnergyFudgeTool")
 elseif category=="EquipHotChocolate" then message=Drinks.Equip(player,"HotChocolateTool")
 elseif category=="UseHotChocolate" then message=Commerce.UseHotChocolate(player)
 elseif category=="EquipSnowball" then message=Drinks.Equip(player,"SnowballTool")
 elseif category=="UseEnergyDrink" then message=Commerce.UseDrink(player)
 elseif category=="EquipEnergyDrink" then message=Drinks.Equip(player)
 elseif category=="Sell" then
  local tutorialSaleCompleted
  message,tutorialSaleCompleted=Shop.Sell(player,id,key)
  if tutorialSaleCompleted then tutorialCue="TutorialSaleCompleted" end
 elseif category=="Miners" then
  if Shop.Near(player,"MinersShop") then message=require(script.Parent.MinerConstruction).Start(player,id) else ReplicatedStorage.Mining.MinerBuildStatus:FireClient(player,"Rejected");message="Visit the miners shop." end
 elseif category=="Spanner" then
  if Shop.Near(player,"MinersShop") then message=Economy.BuySpanner(player) else message="Visit the miners shop." end
 elseif category=="DoubleFrame" then message=Commerce.RequestDoubleFrame(player)
 elseif category=="SellMiner" then
  if Shop.Near(player,"MinersShop") then message=Economy.SellMiner(player,id) else message="Visit the miners shop." end
 elseif category=="EditMiner" then
  if Shop.Near(player,"MinersShop") then message=Economy.EditMiner(player,id,key) else message="Visit the miners shop." end
 end
 if message then feedback:FireClient(player,message,cue) end
end)
local tutorialCompetingRequests={CollectSupply=true,ClaimDaily=true,ClaimQuest=true,StartExtraQuests=true,ClaimExtraQuest=true,SharedBin=true,Transfer=true,
 DepositAll=true,Place=true,RepairMiner=true,BuyMinecart=true,MountMinecart=true,ClaimSantaGift=true,
 AcceptHotChocolate=true,SantaSnowfall=true}
ReplicatedStorage.Mining.GameRequest.OnServerEvent:Connect(function(player,action,a,b,c)
 if not allowed(player,.08,"Actions") then return end
 local message
 if tutorialCompetingRequests[action] and not Farm.TutorialAllows(player,action) then
  feedback:FireClient(player,"Finish the current tutorial step first.")
  return
 end
 if action=="Toolbelt" then
  if require(script.Parent.ToolbeltService).Edit(player,a) then task.spawn(Profiles.Save,player,false) end
 elseif action=="CollectSupply" then message=Commerce.CollectSupply(player,a)
 elseif action=="AcceptHotChocolate" then
  local reason=Santa.Exchange(player,a)
  if reason and player.Parent then feedback:FireClient(player,reason,"MrsClaus",{Phase="Error",Year=a}) end
 elseif action=="ClaimSantaGift" then
  local reason=Santa.Claim(player,a)
  if reason and player.Parent then feedback:FireClient(player,reason,"SantaGift",{Phase="Error",Year=a}) end
	elseif action=="SantaSnowfall" then
		local reason=Santa.BuySnowfall(player,a)
		if reason and player.Parent then feedback:FireClient(player,reason,"SantaFarm",{Phase="Error",Balance=player:GetAttribute("CandyCanes") or 0}) end
	elseif action=="SantaFarmTalk" then Santa.TalkFarm(player)
	elseif action=="SantaFarmReturnOpen" then Santa.OpenReturn(player)
	elseif action=="SantaFarmClose" then Santa.CloseFarm(player)
 elseif action=="Setting" then
  if require(script.Parent.SettingsService).Set(player,a,b) then
   Controller.Stop(player);task.spawn(Profiles.Save,player,false)
  end
 elseif action=="Debug" then
  if not table.find({"Crown","Fly","Money","Gems","CandyCanes","Orb","SummonPedlar","Warp","FarmView","BuyLedge","FarmGateStar","ItemSpawn","CompleteTutorial","ResetProgress","ResetConfirm","God","RebirthPlusOne","RebirthTokens","SetRebirth","SetEarnings","CompleteQuests","CompleteNextQuest"},a) then return end
  local editor=a=="SetRebirth" or a=="SetEarnings"
  local changed
  message,changed=Debug.Execute(player,a,b)
  if ((a=="CompleteNextQuest" or editor) and changed)
    or (message and (a=="Gems" or a=="CandyCanes" or a=="God" or a=="RebirthPlusOne" or a=="RebirthTokens" or a=="CompleteQuests")) then
   task.spawn(Profiles.Save,player,false)
  end
  if editor and message then feedback:FireClient(player,message,a);return end
 elseif action=="TutorialSeen" then
  if typeof(a)=="number" and a==(player:GetAttribute("TutorialStep") or 0) and a>(player:GetAttribute("TutorialSeenStep") or -1) then
   player:SetAttribute("TutorialSeenStep",a);task.spawn(Profiles.Save,player,false)
  end
 elseif action=="OpenLeaderboard" then
  local map=workspace:FindFirstChild(Config.WorldName)
  local board=map and map:FindFirstChild("Village leaderboard")
  local heading=board and board:FindFirstChild("Leaderboard heading")
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local nearby=root and heading and (root.Position-heading.Position).Magnitude<30
  if nearby or Checklist.OnBench(player) then require(script.Parent.WealthLeaderboard).Opened(player) end
 elseif action=="VisitTutorial" then
  local shops={Workshop="MinersShop",Warehouse="WarehouseShop",Temple="TempleShop"}
  local valid=typeof(a)=="string" and ((shops[a] and Shop.Near(player,shops[a])) or a=="Bag" or a=="RubbishBin" and SharedBin.Near(player))
  if valid and (a~="Workshop" or Progression.PlayerLevel(player)>=Config.MinersLevel) and not player:GetAttribute(a.."TipTriggered") then
   player:SetAttribute(a.."TipTriggered",true);task.spawn(Profiles.Save,player,false)
  end
 elseif action=="SideTipSeen" then
  if (a=="Bread" or a=="Deposit" or a=="Break" or a=="Daily" or a=="Workshop" or a=="MinerBuilt" or a=="MinerPlaced" or a=="MinerCare" or a=="Spanner" or a=="Pedlar" or a=="Warehouse" or a=="Temple" or a=="Bag" or a=="Leaderboard" or a=="Crown" or a=="Minecart" or a=="BenchBrowse" or a=="RubbishBin") and player:GetAttribute(a.."TipTriggered")==true and player:GetAttribute(a.."TipSeen")~=true then
   player:SetAttribute(a.."TipSeen",true);task.spawn(Profiles.Save,player,false)
  end
 elseif action=="EnergyTipSeen" then
  if player:GetAttribute("EnergyTipTriggered")==true and player:GetAttribute("EnergyTipSeen")~=true then
   player:SetAttribute("EnergyTipSeen",true);task.spawn(Profiles.Save,player,false)
  end
 elseif action=="BuyMinecart" then message=Minecart.Buy(player)
 elseif action=="MountMinecart" then Minecart.Mount(player)
 elseif action=="ReleaseMinecart" then
  if a=="Menu" then Minecart.Pause(player,true) elseif a=="Resume" then Minecart.Pause(player,false) else Minecart.Release(player) end
 elseif action=="ClaimQuest" then
  local reward,gems
  if typeof(b)=="number" then message,reward,gems=Quests.Claim(player,a,nil,b) else message="Open your quest journal again." end
  if reward then feedback:FireClient(player,message,"QuestGift",reward);return end
  if gems then feedback:FireClient(player,message,"GemsAwarded",gems);return end
 elseif action=="StartExtraQuests" then
  message=Farm.StartExtraQuests(player,a)
 elseif action=="ClaimExtraQuest" then
  local gems
  message,gems=Farm.ClaimExtraQuest(player,a,b)
  if gems and a=="Finale" then
   feedback:FireClient(player,message,"QuestGift",{Kind="Gems",Gems=gems,XP=0,Coins=0,Orbs=0,Drinks=0,Bread=0});return
  end
  if gems then feedback:FireClient(player,message,"GemsAwarded",gems);return end
 elseif action=="ClaimDaily" and dailyEnabled then
  local reward;message,reward=Daily.Claim(player)
  if reward then feedback:FireClient(player,message,"DailyGift",reward);return end
 elseif action=="SharedBin" then
  local moved,deposited;message,moved,deposited=SharedBin.Transfer(player,a,b,c)
  if deposited and deposited>0 then Farm.RecordExtraQuest(player,"BinDeposit",deposited) end
  if moved then Shop.Give(player);Drinks.Sync(player);Torches.Update(player);task.spawn(Profiles.Save,player,false) end
 elseif action=="Transfer" then
  if Shop.Near(player,"WarehouseShop") then message=Economy.Transfer(player,a,b) else message="Visit the warehouse." end
 elseif action=="DepositAll" then
  if Shop.Near(player,"WarehouseShop") then
   local count,warning=Economy.DepositAll(player);message=warning or "Deposited "..count.." ores."
  else message="Visit the warehouse." end
 elseif action=="Place" then message=Miners.Swap(player,a,b)
 elseif action=="RepairMiner" then message=Miners.Repair(player,a) end
 if message then feedback:FireClient(player,message) end
end)
Players.PlayerAdded:Connect(setup)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(setup,p) end
Players.PlayerRemoving:Connect(function(player)
 Onboarding.Cleanup(player)
 Minecart.Release(player)
 Santa.Cleanup(player)
 -- Capture the final position before clearing farm ownership or changing its geometry.
 Positions.Finish(player)
 player:SetAttribute("ProfileReady",false)
 releaseFarm(player)
 Controller.Stop(player); Profiles.Save(player,true)
 Mining.Cleanup(player); Controller.Cleanup(player); Sprint.Cleanup(player); Debug.Cleanup(player); cooldown[player]=nil
 Drinks.Cleanup(player);Positions.Cleanup(player)
 Daily.Cleanup(player);Quests.Cleanup(player);Minecart.Cleanup(player)
end)
Profiles.Start(); Sprint.Start()

SecondBag.Start()

Positions.Start()
if dailyEnabled then Daily.Start() end
Quests.Start();Merchants.Start(merchantCommerce,Farm)
-- Retry completed tutorials whose reward is waiting for a free bag slot.
task.spawn(function()
 while task.wait(1) do
  for _,player in Players:GetPlayers() do
   deliverTutorialPrize(player)
   if player:GetAttribute("ProfileReady") then Farm.RefreshExtraQuests(player) end
   task.spawn(Farm.DeliverTutorialItems,player)
  end
 end
end)
task.spawn(function()
 while task.wait(.2) do
  for _,player in Players:GetPlayers() do Farm.AdvanceRunningTutorial(player) end
 end
end)
