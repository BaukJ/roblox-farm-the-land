local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Mining.Config)
local Rules=require(ReplicatedStorage.Mining.Rules)
local Progression=require(ReplicatedStorage.Mining.Progression)
local Shop=require(script.Parent.ShopService)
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
-- Use the editable world, including any changes made in Studio. Old places can
-- still generate a world when they do not yet contain the baked map.
if not workspace:FindFirstChild("MiningValley") then require(script.Parent.World).Build() end
require(script.Parent.FirstRoom).Upgrade(workspace.MiningValley)
require(script.Parent.CopperHollow).Upgrade(workspace.MiningValley)
require(script.Parent.DepositService).Start(workspace.MiningValley)
local eventWorld=workspace.MiningValley:GetAttribute("EventWorld")==true
if not eventWorld then
 local map=workspace.MiningValley
 require(script.Parent.Temple).RefreshBrand(map)
 local passageFloors=require(script.Parent.PassageFloors)
 if passageFloors.Upgrade(map) then require(script.Parent.RoomScenery).ConnectPassage(map) end
 passageFloors.TrimRoomMouths(map)
end
if not eventWorld then require(script.Parent.SharedBinWorld).Upgrade(workspace.MiningValley);SharedBin.Start() end
local EventTravel=require(script.Parent.EventTravel)
if not eventWorld then require(script.Parent.WealthLeaderboard).Start() end
if not eventWorld then require(script.Parent.EventForest).Integrate(workspace.MiningValley) end
local winter=require(script.Parent.ChristmasWorld).Upgrade(workspace.MiningValley)
local santaScene=require(script.Parent.SantaWorld).Install(winter,game.ServerStorage:FindFirstChild("Santa and sleigh"))
require(script.Parent.EventEntranceStatus).Upgrade(workspace.MiningValley)
require(script.Parent.WorldCollision).Apply(workspace.MiningValley)
EventTravel.Start()
require(script.Parent.ForestService).Start()
require(script.Parent.AdventService).Bind(workspace.MiningValley['Christmas valley'])
require(script.Parent.SeasonalService).Start()
Santa.Start(santaScene,winter)
Snowballs.WalkElves(winter)
Torches.Start();Chests.Start()
if not eventWorld then Pickups.Start();require(script.Parent.TeleportCrystals).Start() end
if not eventWorld then require(script.Parent.WarehouseDelivery).Bind(workspace.MiningValley.WarehouseDelivery) end
local function folder(parent,name) local f=Instance.new("Folder"); f.Name=name; f.Parent=parent; return f end
local function setup(player)
 if player:FindFirstChild("Inventory") then return end
 player:SetAttribute("AutoMineEnabled",false);player:SetAttribute("AutoRunEnabled",false)
 player:SetAttribute("ProfileReady",false)
 player:SetAttribute("ChecklistStep",1);player:SetAttribute("ChecklistCount",0)
 player:SetAttribute("SpannerUses",0);player:SetAttribute("DoubleFrames",0);player:SetAttribute("TutorialStep",0);player:SetAttribute("TutorialSeenStep",-1)
 for _,tip in {"Bread","Deposit","Break","Daily","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse","RubbishBin"} do player:SetAttribute(tip.."TipTriggered",false);player:SetAttribute(tip.."TipSeen",false) end
 player:SetAttribute("DailyCalendarDay",-1);player:SetAttribute("DailyClaimDay",-1);player:SetAttribute("DailySeconds",0);player:SetAttribute("DailyStreak",0);player:SetAttribute("FirstPlaySeconds",0);player:SetAttribute("PendingBread",0)
 player:SetAttribute("BenchVisits",0);player:SetAttribute("EnergyTipTriggered",false);player:SetAttribute("EnergyTipSeen",false);player:SetAttribute("BreadUntil",0)
 player:SetAttribute("AdminEnabled",Debug.Allowed(player))
 player:SetAttribute("SecondBagLevel",-1)
 player:SetAttribute("SecondPouchRank",0)
 player:SetAttribute("OreDropOffOwned",false)
 player:SetAttribute("SecondPouchOwned",false);player:SetAttribute("DoubleShelvesOwned",false)
 player:SetAttribute("Torches",0);player:SetAttribute("TeleportCrystals",0);player:SetAttribute("TeleportOrbOneCharge",0);player:SetAttribute("TeleportOrbTwoCharges",0);player:SetAttribute("PendingTeleportCrystals",0);player:SetAttribute("Teleporting",false);player:SetAttribute("Bread",0);player:SetAttribute("Snowballs",0);player:SetAttribute("EnergyDrinks",0);Rules.DrinkWrite(player,{0,0,0});player:SetAttribute("GoldCredit",0);player:SetAttribute("GoldOfferFloor",0)
 player:SetAttribute("PendingEnergyDrinks",0);Positions.Load(player,nil)
 player:SetAttribute("XP",0);player:SetAttribute("Level",1)
 for _,name in ipairs({"Inventory","Warehouse"}) do
  local container=folder(player,name)
  for id in pairs(Config.Ores) do local v=Instance.new("IntValue"); v.Name=id; v.Parent=container end
 end
 folder(player,"Miners"); folder(player,"Pickaxes"); folder(player,"Placements"); folder(player,"Shortcuts"); folder(player,"MinecartOres")
 local stats=folder(player,"leaderstats")
 local cash=Instance.new("IntValue"); cash.Name="Cash"; cash.Parent=stats
 local primary=Instance.new("BoolValue");primary.Name="IsPrimary";primary.Value=true;primary.Parent=cash
 local boardLevel=Instance.new("IntValue");boardLevel.Name="Level";boardLevel.Parent=stats
 local boardXP=Instance.new("IntValue");boardXP.Name="XP";boardXP.Parent=stats
 local function updateLeaderboard()
  boardLevel.Value=Progression.PlayerLevel(player);boardXP.Value=player:GetAttribute("XP") or 0
 end
 player:GetAttributeChangedSignal("XP"):Connect(updateLeaderboard)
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
  player.leaderstats.Cash.Value+=5;player:SetAttribute("StarterGranted",true)
 end
 player:SetAttribute("ProfileReady",true)
 Checklist.Resume(player)
 player:GetAttributeChangedSignal("ChecklistStep"):Connect(function()
  task.defer(deliverTutorialPrize,player)
 end)
 LevelAnalytics.Bind(player,isNew)
 Onboarding.Bind(player)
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
    local dropped=Chests.Drop(player,root.Position)
    require(script.Parent.BagItems).LoseCarried(player)
    feedback:FireClient(player,dropped and "Your lost bag will stay in a chest for five minutes. Gold coins, warehouse and placed miners are safe." or "Your bag was empty. Gold coins, warehouse and placed miners are safe.")
   end
   humanoid.Died:Once(died)
   if humanoid.Health<=0 then died();return end
   Positions.Restore(player,character,humanoid,root)
   if firstCharacter then EventTravel.Arrive(player,character,humanoid,root) end
   if character~=player.Character or humanoid.Health<=0 then return end
   if firstCharacter then Sprint.Reset(player,Sprint.Balance(player));firstCharacter=false else Sprint.Reset(player) end
   task.defer(Shop.Give,player);HipBags.Update(player)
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
local function allowed(player,delay)
 if not player:GetAttribute("ProfileReady") then return false end
 local now=os.clock()
 if now-(cooldown[player] or -math.huge)<delay then return false end
 cooldown[player]=now; return true
end
ReplicatedStorage.Mining.ShopRequest.OnServerEvent:Connect(function(player,category,id,key)
 if not allowed(player,.2) then
  if category=="Miners" then ReplicatedStorage.Mining.MinerBuildStatus:FireClient(player,"Rejected") end
  return
 end
 Controller.Stop(player)
 local message;local tutorialCue
 if category=="ForestTrade" then message=require(script.Parent.ForestService).Trade(player,id)
 elseif category=="Pickaxes" then
  local tutorialPickaxePurchase
  message,tutorialPickaxePurchase=Shop.BuyOrEquip(player,id)
  if tutorialPickaxePurchase then tutorialCue="TutorialPickaxeBought" end
 elseif category=="EquipPickaxe" then message=Shop.Equip(player,id)
 elseif category=="Upgrades" then
  local saveNow,tutorialUpgrade
  message,saveNow,tutorialUpgrade=Shop.BuyUpgrade(player,id)
  if saveNow then task.spawn(Profiles.Save,player,false) end
  if tutorialUpgrade then tutorialCue=id=="Run" and "TutorialRunBought" or "TutorialContinuousMiningBought" end
 elseif category=="SecondBag" then message=SecondBag.Request(player);task.spawn(Profiles.Save,player,false)
 elseif category=="GemPack" then message=Commerce.RequestGemPack(player,id)
 elseif category=="SpecialPickaxe" then message=Commerce.RequestPickaxe(player,id)
 elseif category=="SmallCoinChest" or category=="LargeCoinChest" then message=Commerce.RequestCoinChest(player,category)
 elseif category=="TeleportCrystal" or category=="TeleportCrystalPack" then message=Commerce.RequestOrb(player,category)
 elseif category=="OreDropOff" then
  local bought;bought,message=Shop.BuyOreDropOff(player)
  if bought then task.spawn(Profiles.Save,player,false) end
 elseif category=="DoubleShelves" then message=Commerce.RequestShelves(player)
 elseif category=="Torch" then message=Torches.Buy(player)
 elseif category=="UseTorch" then message=Torches.Place(player)
 elseif category=="EquipSpanner" then message=Drinks.Equip(player,"SpannerTool")
 elseif category=="EquipTorch" then message=Drinks.Equip(player,"TorchTool")
 elseif category=="Bread" then message=Commerce.RequestBread(player,false)
 elseif category=="EnergyDrink" then message=Commerce.RequestDrink(player)
 elseif category=="UseTeleportCrystal" then if eventWorld then message=EventTravel.UseOrb(player) else message=require(script.Parent.TeleportCrystals).Use(player) end
 elseif category=="EquipTeleportCrystal" then message=Drinks.Equip(player,"TeleportCrystalTool")
 elseif category=="UseBread" then message=Commerce.UseBread(player)
 elseif category=="EquipBread" then message=Drinks.Equip(player,"BreadTool")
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
 if message then feedback:FireClient(player,message,tutorialCue) end
end)
ReplicatedStorage.Mining.GameRequest.OnServerEvent:Connect(function(player,action,a,b,c)
 if not allowed(player,.08) then return end
 local message
 if action=="Toolbelt" then
  if require(script.Parent.ToolbeltService).Edit(player,a) then task.spawn(Profiles.Save,player,false) end
 elseif action=="CollectSupply" then message=Commerce.CollectSupply(player,a)
 elseif action=="AcceptHotChocolate" then
  local reason=Santa.Exchange(player,a)
  if reason and player.Parent then feedback:FireClient(player,reason,"MrsClaus",{Phase="Error",Year=a}) end
 elseif action=="ClaimSantaGift" then
  local reason=Santa.Claim(player,a)
  if reason and player.Parent then feedback:FireClient(player,reason,"SantaGift",{Phase="Error",Year=a}) end
 elseif action=="Setting" then
  if require(script.Parent.SettingsService).Set(player,a,b) then
   Controller.Stop(player);task.spawn(Profiles.Save,player,false)
  end
 elseif action=="Debug" then
  message=Debug.Execute(player,a,b)
  if a=="Gems" and message then task.spawn(Profiles.Save,player,false) end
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
 elseif action=="ClaimDaily" and dailyEnabled then
  local reward;message,reward=Daily.Claim(player)
  if reward then feedback:FireClient(player,message,"DailyGift",reward);return end
 elseif action=="SharedBin" then
  local moved;message,moved=SharedBin.Transfer(player,a,b,c)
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
 player:SetAttribute("ProfileReady",false)
 Controller.Stop(player); Profiles.Save(player,true)
 Mining.Cleanup(player); Controller.Cleanup(player); Sprint.Cleanup(player); Debug.Cleanup(player); cooldown[player]=nil
 Drinks.Cleanup(player);Positions.Cleanup(player)
 Daily.Cleanup(player);Quests.Cleanup(player);Minecart.Cleanup(player)
end)
Profiles.Start(); Sprint.Start()
if not eventWorld then Miners.Start() end
SecondBag.Start()
if not eventWorld then Merchants.Start(Commerce) end
Positions.Start()
if dailyEnabled then Daily.Start() end
Quests.Start();if not eventWorld then Minecart.Start() end
-- Retry completed tutorials whose reward is waiting for a free bag slot.
task.spawn(function()
 while task.wait(1) do
  for _,player in Players:GetPlayers() do deliverTutorialPrize(player) end
 end
end)
