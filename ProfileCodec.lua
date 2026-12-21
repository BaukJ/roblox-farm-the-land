local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Items=require(script.Parent.BagItems)
local Positions=require(script.Parent.PlayerPosition)
local Sprint=require(script.Parent.SprintService)
local QuestRules=require(game.ReplicatedStorage.Mining.QuestRules)
local Cart=require(game.ReplicatedStorage.Mining.MinecartRules)
local Codec={}
local privateSections=setmetatable({}, {__mode="k"})
local function copyTable(value,seen)
 if type(value)~="table" then return value end
 seen=seen or {}
 if seen[value] then return seen[value] end
 local copy={};seen[value]=copy
 for key,item in pairs(value) do copy[copyTable(key,seen)]=copyTable(item,seen) end
 return copy
end
function Codec.GetPrivateSection(player,name)
 local sections=privateSections[player]
 return sections and sections[name] or nil
end
function Codec.SetPrivateSection(player,name,value)
 if type(name)~="string" or name=="" then return false end
 local sections=privateSections[player]
 if value==nil then
  if not sections then return true end
  sections[name]=nil
  if next(sections)==nil then privateSections[player]=nil end
 elseif sections then sections[name]=value
 else privateSections[player]={[name]=value} end
 return true
end
-- These gates reconstruct XP only for profiles saved before XP existed.
local legacyUpgradeLevels={
 MiningSpeed={5,13,23,34,45,55,65,75,87,100},
 Run={3,7,9,13,17,19,23,25,29,32,35,39,42,44,49,53,55,59,63,65,70,73,77,80,83,88,90,93,97,98},
 Endurance={6,11,13,15,17,19,21,22,24,26,27,29,31,32,34,36,38,40,41,43,45,46,48,50,52,54,56,57,60,62,64,67,69,72,74,76,78,80,82,85,88,91,93,95,97,99},
 Recovery={20,24,28,33,37,41,45,49,54,58,62,66,71,75,78,84,87,92,94,100},
 WarehouseCapacity={6,11,16,22,27,33,37,43,48,54,58,64,69,74,79,85,90,94,97,100},
}
local legacyEngineLevels={10,22,30,40,50,62,70,80,90,99}
local legacyBasketLevels={10,17,27,38,48,58,68,77,88,97}
local function payments(record,build)
 local defaults=Rules.PartPayments(build);local saved=typeof(record.PaidParts)=="table" and record.PaidParts or {}
 for kind,price in defaults do defaults[kind]=Rules.Integer(saved[kind],1e12) and saved[kind] or (kind=="Frame" and 0 or price) end
 return defaults
end
local function count(n,max) return Rules.Integer(n,max or 1e9) and n or 0 end
function Codec.Capture(player)
 local data={Version=2,TempleUpgradeVersion=1,MiningSpeedVersion=1,EnduranceVersion=1,XP=player:GetAttribute("XP") or 0,Pickaxes={},EquippedItem=player:GetAttribute("EquippedPickaxeItem"),Cash=player.leaderstats.Cash.Value,Equipped=player:GetAttribute("EquippedPickaxe"),Owned={},Upgrades={},Inventory={},Warehouse={},Miners={},Placements={}}
 data.SantaGiftYear=player:GetAttribute("SantaGiftYear") or 0
 data.AdventYear=player:GetAttribute("AdventYear") or 0
 data.AdventClaims=player:GetAttribute("AdventClaims") or 0
 data.OreDropOffOwned=player:GetAttribute("OreDropOffOwned")==true
 data.Minecart=Cart.Capture(player)
 data.DailyQuests=player:GetAttribute("DailyQuests") or ""
 if Config.Features.SavedToolbelt then
  data.ToolbeltSlots=player:GetAttribute("ToolbeltSlots") or ""
  data.ToolbeltSuppressed=player:GetAttribute("ToolbeltSuppressed") or ""
 end
 data.AutoMineEnabled=player:GetAttribute("AutoMineEnabled")==true
 data.AutoRunEnabled=player:GetAttribute("AutoRunEnabled")==true
 local speedLimit=player:GetAttribute("RunSpeedLimit")
 data.RunSpeedLimit=typeof(speedLimit)=="number" and math.clamp(math.floor(speedLimit/5+.5)*5,25,100) or 100
 data.Energy,data.EnergyExhausted=Sprint.Balance(player)
 data.BenchVisits=math.min(3,player:GetAttribute("BenchVisits") or 0)
 data.ChecklistStep=player:GetAttribute("ChecklistStep") or 1
 data.NovicePickaxeGranted=player:GetAttribute("NovicePickaxeGranted")==true
 data.ChecklistOrderVersion=3
 data.ChecklistSold=player:GetAttribute("ChecklistSold") or 0
 data.ChecklistCount=player:GetAttribute("ChecklistCount") or 0
 data.TutorialStep=player:GetAttribute("TutorialStep") or 0
 data.OnboardingAnalyticsStep=player:GetAttribute("OnboardingAnalyticsStep") or -1
 data.LevelAnalyticsReached=player:GetAttribute("LevelAnalyticsReached")
 data.TutorialSeenStep=player:GetAttribute("TutorialSeenStep") or -1
 data.EnergyChecklistStep=player:GetAttribute("EnergyChecklistStep") or 0
 data.EnergyTipTriggered=player:GetAttribute("EnergyTipTriggered")==true
 data.EnergyTipSeen=player:GetAttribute("EnergyTipSeen")==true
 for _,tip in {"Bread","Deposit","Break","Daily","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse","RubbishBin"} do
  data[tip.."TipTriggered"]=player:GetAttribute(tip.."TipTriggered")==true
  data[tip.."TipSeen"]=player:GetAttribute(tip.."TipSeen")==true
 end
 data.BreadUntil=player:GetAttribute("BreadUntil") or 0
 data.CakeUntil=player:GetAttribute("CakeUntil") or 0
 data.SpannerUses=player:GetAttribute("SpannerUses") or 0
 data.DoubleFrames=player:GetAttribute("DoubleFrames") or 0
 local torchWear;data.Torches,torchWear=Rules.TorchRead(player)
 local encoded={};for _,n in torchWear do table.insert(encoded,tostring(n)) end;data.TorchWear=table.concat(encoded,",")
 data.SpiderLegs=player:GetAttribute("SpiderLegs") or 0
 data.Bread=player:GetAttribute("Bread") or 0
 data.Cake=player:GetAttribute("Cake") or 0
 if Config.Features.EnergyFudge then data.EnergyFudge=player:GetAttribute("EnergyFudge") or 0 end
 data.CakeOneUse=player:GetAttribute("CakeOneUse") or 0
 data.CakeTwoUses=player:GetAttribute("CakeTwoUses") or 0
 data.HotChocolates=player:GetAttribute("HotChocolates") or 0
 data.CocoaOneSip=player:GetAttribute("CocoaOneSip") or 0
 data.Snowballs=player:GetAttribute("Snowballs") or 0
 if Config.Features.Crops then
  for key in Config.FarmWateringCans do data[key]=player:GetAttribute(key) or 0 end
  for key in Config.FarmClearingTools do data[key]=player:GetAttribute(key) or 0 end
  data.CandyCanes=player:GetAttribute("CandyCanes") or 0
  data.SuperBoosts=player:GetAttribute("SuperBoosts") or 0
  data.JinglesMet=player:GetAttribute("JinglesMet")==true
 end
 data.TeleportCrystals=player:GetAttribute("TeleportCrystals") or 0
 data.TeleportOrbOneCharge,data.TeleportOrbTwoCharges=Rules.OrbWear(data.TeleportCrystals,player:GetAttribute("TeleportOrbOneCharge"),player:GetAttribute("TeleportOrbTwoCharges"))
 data.PendingTeleportCrystals=player:GetAttribute("PendingTeleportCrystals") or 0
 data.SmallCoinChestOfferFloor=player:GetAttribute("SmallCoinChestOfferFloor") or 0
 data.LargeCoinChestOfferFloor=player:GetAttribute("LargeCoinChestOfferFloor") or 0
 data.EnergyDrinks=player:GetAttribute("EnergyDrinks") or 0
 data.DrinkWear=Rules.DrinkRead(player)
 data.SecondPouchRank=player:GetAttribute("SecondPouchRank") or 0
 data.PendingEnergyDrinks=player:GetAttribute("PendingEnergyDrinks") or 0
 data.GemDenomination=2
 data.Gems=player:GetAttribute("Gems") or 0
 data.GemShelvesOwned=player:GetAttribute("GemShelvesOwned")==true
 data.GemPouchOwned=player:GetAttribute("GemPouchOwned")==true
 data.PendingBread=player:GetAttribute("PendingBread") or 0
 data.PaidPickaxes={}
 for _,id in Config.ShopPickaxeOrder do
  if Config.Pickaxes[id].MiningXPMultiplier then
   data.PaidPickaxes[id]=player:GetAttribute("PendingPickaxe_"..id) or 0
  end
 end
 for _,key in {"DailyCalendarDay","DailySeconds","DailyClaimDay","DailyStreak","FirstPlaySeconds"} do data[key]=player:GetAttribute(key) end
 data.Position=Positions.Capture(player)
 data.GoldCredit=player:GetAttribute("GoldCredit") or 0
 data.GoldOfferFloor=player:GetAttribute("GoldOfferFloor") or 0
 data.PendingGold={Amount=player:GetAttribute("PendingGoldAmount"),Encounter=player:GetAttribute("PendingGoldEncounter"),Product=player:GetAttribute("PendingGoldProduct")}
 for id in pairs(Config.Pickaxes) do if player.OwnedPickaxes:GetAttribute(id) then data.Owned[id]=true end end
 for id in pairs(Config.Upgrades) do data.Upgrades[id]=player:GetAttribute(id) or 0 end
 -- Preserve retired compass ownership so the upgrade can be restored later.
 if player:GetAttribute("SurveyorCompass")==1 then data.Upgrades.SurveyorCompass=1 end
 local farmBag=player:FindFirstChild("FarmBag")
 if farmBag then
  data.FarmBag={}
  for _,stock in farmBag:GetChildren() do if stock.Value>0 then data.FarmBag[stock.Name]=stock.Value end end
  local farmSave=Codec.GetPrivateSection(player,"FarmSave")
  if farmSave==nil then
   local legacy=player:FindFirstChild("FarmSave")
   farmSave=legacy and legacy.Value or ""
  end
  data.FarmSave=type(farmSave)=="table" and copyTable(farmSave) or farmSave
  data.Rebirths=player:GetAttribute("Rebirths") or 0
  data.FarmPaidCoins=player:GetAttribute("FarmPaidCoins") or 0
  data.FarmPaidGoldCredit=player:GetAttribute("FarmPaidGoldCredit") or 0
 end
 for id in pairs(Config.Ores) do data.Inventory[id]=player.Inventory[id].Value; data.Warehouse[id]=player.Warehouse[id].Value end
 for _,v in ipairs(player.Pickaxes:GetChildren()) do data.Pickaxes[v.Name]={Kind=v:GetAttribute("Kind"),Durability=v:GetAttribute("Durability")} end
 for _,v in ipairs(player.Miners:GetChildren()) do data.Miners[v.Name]={Build=v:GetAttribute("Build"),PaidParts=Rules.Payments(v,true),HeadDurability=v:GetAttribute("HeadDurability")} end
 for _,record in ipairs(player.Placements:GetChildren()) do
  data.Placements[record.Name]={PaidParts=Rules.Payments(record,true),HeadDurability=record:GetAttribute("HeadDurability"),ItemId=record:GetAttribute("ItemId"),Build=record:GetAttribute("Build"),Stored=record:GetAttribute("Stored") or 0,Progress=record:GetAttribute("Progress") or 0}
 end
 data.Shortcuts=player:FindFirstChild("Shortcuts") and player.Shortcuts:GetAttributes() or {}
 return data
end
function Codec.Apply(player,data)
 if data==nil then privateSections[player]=nil;player:SetAttribute("OnboardingAnalyticsStep",0);return true end
 if typeof(data)~="table" or (data.Version~=1 and data.Version~=2) then return false end
 player:SetAttribute("SantaGiftYear",count(data.SantaGiftYear,9999))
 player:SetAttribute("AdventYear",count(data.AdventYear,9999))
 player:SetAttribute("AdventClaims",count(data.AdventClaims,33554431))
 player:SetAttribute("OreDropOffOwned",data.OreDropOffOwned==true)
 local analyticsStep=data.OnboardingAnalyticsStep
 player:SetAttribute("OnboardingAnalyticsStep",Rules.Integer(analyticsStep,4) and analyticsStep or -1)
 local reached=data.LevelAnalyticsReached
 player:SetAttribute("LevelAnalyticsReached",Rules.Integer(reached,Config.MaxPlayerLevel) and reached>0 and reached or nil)
 if Config.Features.SavedToolbelt then
  player:SetAttribute("ToolbeltSlots",typeof(data.ToolbeltSlots)=="string" and #data.ToolbeltSlots<=2048 and data.ToolbeltSlots or "")
  player:SetAttribute("ToolbeltSuppressed",typeof(data.ToolbeltSuppressed)=="string" and #data.ToolbeltSuppressed<=32768 and data.ToolbeltSuppressed or "")
 end
 local quests=QuestRules.Decode(data.DailyQuests)
 player:SetAttribute("DailyQuests",quests and QuestRules.Encode(quests) or "")
 local cart=player:FindFirstChild("MinecartOres")
 if not cart then cart=Instance.new("Folder");cart.Name="MinecartOres";cart.Parent=player end
 Cart.Restore(player,data.Minecart,cart)
 player:SetAttribute("StarterGranted",true)
 player:SetAttribute("BenchVisits",math.min(3,count(data.BenchVisits)))
 local checklistStep=math.clamp(data.ChecklistStep == nil and (count(data.TutorialStep)>0 and 0 or 1) or count(data.ChecklistStep),0,22)
 local checklistCount=math.min(count(data.ChecklistCount),50)
 if data.ChecklistOrderVersion==nil and checklistStep>=10 and checklistStep<=12 then
  -- Old steps were buy, eat, then sell. Preserve any partial sale.
  checklistCount=checklistStep==12 and checklistCount or 0
  checklistStep=10
 elseif checklistStep==11 or checklistStep==12 then
  checklistStep=13;checklistCount=0
 end
 if checklistStep==19 or checklistStep==20 then checklistStep=21;checklistCount=0 end
 local checklistSold=math.min(count(data.ChecklistSold),50)
 if data.ChecklistOrderVersion~=2 and data.ChecklistOrderVersion~=3 then
  local oldStep,oldCount=checklistStep,checklistCount
  if oldStep>=9 and oldStep<=14 then
   checklistStep=9
   checklistCount=oldStep==9 and oldCount or oldStep==10 and 25 or oldStep==13 and 25+oldCount or 50
   checklistSold=oldStep==9 and 0 or oldStep==10 and oldCount or oldStep==13 and 25 or 25+oldCount
  elseif oldStep>=16 and oldStep<=21 then
   checklistStep=16
   checklistCount=oldStep==16 and oldCount or oldStep==17 and 25 or oldStep==18 and 25+oldCount or 50
   checklistSold=oldStep==16 and 0 or oldStep==17 and oldCount or oldStep==18 and 25 or 25+oldCount
  end
 end
 if data.ChecklistOrderVersion~=3 and checklistStep>=6 and checklistStep<=8 then
  -- The old route placed Run, bench, and the 25-Clay sale after Mining25.
  -- Revisit the sale step, then auto-skip already-owned Run/visited benches.
  checklistStep=6;checklistCount=0;checklistSold=0
 end
 player:SetAttribute("ChecklistStep",checklistStep)
 player:SetAttribute("NovicePickaxeGranted",data.NovicePickaxeGranted==true)
 player:SetAttribute("ChecklistCount",checklistCount)
 player:SetAttribute("ChecklistSold",checklistSold)
 player:SetAttribute("TutorialStep",math.min(count(data.TutorialStep),3))
 player:SetAttribute("TutorialSeenStep",data.TutorialSeenStep==0 and 0 or data.TutorialSeenStep==1 and 1 or data.TutorialSeenStep==2 and 2 or data.TutorialSeenStep==3 and 3 or -1)
 local energyStep=count(data.EnergyChecklistStep)
 player:SetAttribute("EnergyChecklistStep",energyStep==5 and checklistStep==0 and 5 or math.min(energyStep,4))
 player:SetAttribute("EnergyTipTriggered",data.EnergyTipTriggered==true);player:SetAttribute("EnergyTipSeen",data.EnergyTipSeen==true)
 for _,tip in {"Bread","Deposit","Break","Daily","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse","RubbishBin"} do
  local seen=data[tip.."TipSeen"]==true
  local triggered=data[tip.."TipTriggered"]==true
  if tip=="Leaderboard" and not seen then triggered=false end
  player:SetAttribute(tip.."TipTriggered",triggered)
  player:SetAttribute(tip.."TipSeen",seen)
 end
 player:SetAttribute("BreadUntil",math.min(count(data.BreadUntil,1e12),os.time()+60))
 player:SetAttribute("CakeUntil",math.min(count(data.CakeUntil,1e12),os.time()+(Config.FarmCake and Config.FarmCake.Duration or 300)))
 player:SetAttribute("SpannerUses",count(data.SpannerUses));player:SetAttribute("DoubleFrames",count(data.DoubleFrames))
 local torchCount,torchWear=Rules.TorchStock(count(data.Torches),data.TorchWear)
 Rules.TorchWrite(player,torchCount,torchWear)
 player:SetAttribute("SpiderLegs",count(data.SpiderLegs))
 player:SetAttribute("Bread",count(data.Bread))
 player:SetAttribute("Cake",Config.Features.Cake and count(data.Cake) or 0)
 if Config.Features.EnergyFudge then player:SetAttribute("EnergyFudge",count(data.EnergyFudge)) end
 local cakeOne,cakeTwo=Rules.CakeWear(count(data.Cake),data.CakeOneUse,data.CakeTwoUses)
 player:SetAttribute("CakeOneUse",cakeOne);player:SetAttribute("CakeTwoUses",cakeTwo)
 player:SetAttribute("Snowballs",count(data.Snowballs))
 player:SetAttribute("HotChocolates",count(data.HotChocolates))
 player:SetAttribute("CocoaOneSip",math.min(count(data.CocoaOneSip),count(data.HotChocolates)))
 if Config.Features.Crops then
  for key in Config.FarmWateringCans do player:SetAttribute(key,count(data[key])) end
  for key in Config.FarmClearingTools do player:SetAttribute(key,count(data[key])) end
  player:SetAttribute("CandyCanes",count(data.CandyCanes,1e15))
  player:SetAttribute("SuperBoosts",count(data.SuperBoosts))
  player:SetAttribute("JinglesMet",data.JinglesMet==true)
 end
 player:SetAttribute("TeleportCrystals",count(data.TeleportCrystals))
 local orbOne,orbTwo=Rules.OrbWear(count(data.TeleportCrystals),data.TeleportOrbOneCharge,data.TeleportOrbTwoCharges)
 player:SetAttribute("TeleportOrbOneCharge",orbOne);player:SetAttribute("TeleportOrbTwoCharges",orbTwo)
 player:SetAttribute("PendingTeleportCrystals",count(data.PendingTeleportCrystals))
 local function coins(value,max)
  if not Config.Features.FractionalCoins then return count(value,max) end
  if typeof(value)~="number" or value~=value or value<0 or value==math.huge then return 0 end
  return math.min(max,math.round(value))
 end
 player:SetAttribute("SmallCoinChestOfferFloor",coins(data.SmallCoinChestOfferFloor,1e12))
 player:SetAttribute("LargeCoinChestOfferFloor",coins(data.LargeCoinChestOfferFloor,1e12))
 player:SetAttribute("EnergyDrinks",count(data.EnergyDrinks))
 local dw=type(data.DrinkWear)=="table" and data.DrinkWear or {}
 Rules.DrinkWrite(player,Rules.DrinkWear(count(data.EnergyDrinks),dw[1],dw[2],dw[3]))
 player:SetAttribute("SecondPouchRank",math.min(count(data.SecondPouchRank),Config.Upgrades.BagCapacity.MaxLevel))
 player:SetAttribute("PendingEnergyDrinks",count(data.PendingEnergyDrinks))
 local gems=count(data.Gems,1e15)
 player:SetAttribute("Gems",(not Config.Features.LegacyGems or data.GemDenomination==2) and gems or gems*10)
 player:SetAttribute("GemShelvesOwned",data.GemShelvesOwned==true)
 player:SetAttribute("GemPouchOwned",data.GemPouchOwned==true)
 player:SetAttribute("DoubleShelvesOwned",data.GemShelvesOwned==true)
 player:SetAttribute("SecondPouchOwned",data.GemPouchOwned==true)
 player:SetAttribute("PendingBread",count(data.PendingBread))
 local paidPickaxes=typeof(data.PaidPickaxes)=="table" and data.PaidPickaxes or {}
 for _,id in Config.ShopPickaxeOrder do
  if Config.Pickaxes[id].MiningXPMultiplier then
   player:SetAttribute("PendingPickaxe_"..id,count(paidPickaxes[id]))
  end
 end
 for _,key in {"DailyCalendarDay","DailyClaimDay"} do player:SetAttribute(key,Rules.Integer(data[key],1e7) and data[key] or -1) end
 player:SetAttribute("DailySeconds",math.min(300,count(data.DailySeconds)))
 player:SetAttribute("FirstPlaySeconds",math.min(300,count(data.FirstPlaySeconds)))
 player:SetAttribute("DailyStreak",math.min(10,count(data.DailyStreak)))
 Positions.Load(player,data.Position)
 player:SetAttribute("PendingGoldAmount",nil);player:SetAttribute("PendingGoldEncounter",nil);player:SetAttribute("PendingGoldProduct",nil)
 player:SetAttribute("GoldCredit",coins(data.GoldCredit,Config.CreditMax))
 player:SetAttribute("GoldOfferFloor",coins(data.GoldOfferFloor,1e12))
 local pending=typeof(data.PendingGold)=="table" and data.PendingGold or {}
 if coins(pending.Amount,1e12)>0 and typeof(pending.Encounter)=="string" and #pending.Encounter<=128 and count(pending.Product,1e15)>0 then
  player:SetAttribute("PendingGoldAmount",coins(pending.Amount,1e12));player:SetAttribute("PendingGoldEncounter",pending.Encounter);player:SetAttribute("PendingGoldProduct",pending.Product)
 end
 player:SetAttribute("XP",count(data.XP,1e12));player:SetAttribute("Level",Progression.PlayerLevel(player))
 local shortcuts=player:FindFirstChild("Shortcuts")
 if shortcuts and typeof(data.Shortcuts)=="table" then
  for _,id in ipairs(Config.PassageIds) do
   local hits=count(data.Shortcuts[id.."Hits"]);local clear=data.Shortcuts[id]==true or hits>=Config.PassageHits
   shortcuts:SetAttribute(id,clear)
   shortcuts:SetAttribute(id.."Hits",clear and Config.PassageHits or hits)
  end
 end
 -- Older sessions could exceed the wallet cap through sales/admin grants.
 -- Keep that gold as saved credit rather than treating the entire balance as invalid.
 local savedCash=count(data.Cash,Config.CreditMax)
 if Config.Features.FractionalCoins then savedCash=coins(data.Cash,Config.CreditMax) end
 local farmBag=player:FindFirstChild("FarmBag")
 if farmBag then
  local bag=typeof(data.FarmBag)=="table" and data.FarmBag or {}
  for _,stock in farmBag:GetChildren() do stock.Value=count(bag[stock.Name]) end
  local farmSave=data.FarmSave
  if typeof(farmSave)=="string" and #farmSave>200000 then farmSave="" end
  if typeof(farmSave)~="string" and typeof(farmSave)~="table" then farmSave="" end
  Codec.SetPrivateSection(player,"FarmSave",type(farmSave)=="table" and copyTable(farmSave) or farmSave)
  local paid=math.min(savedCash,coins(data.FarmPaidCoins,Config.CreditMax))
  local paidOverflow=math.max(0,paid-math.min(savedCash,Config.CashMax))
  player:SetAttribute("FarmPaidGoldCredit",math.min(Config.CreditMax,coins(data.FarmPaidGoldCredit,Config.CreditMax)+paidOverflow))
  player:SetAttribute("FarmPaidCoins",paid-paidOverflow)
 end
 player.leaderstats.Cash.Value=math.min(savedCash,Config.CashMax)
 player:SetAttribute("GoldCredit",math.min(Config.CreditMax,(player:GetAttribute("GoldCredit") or 0)+math.max(0,savedCash-Config.CashMax)))
 local owned=typeof(data.Owned)=="table" and data.Owned or {}
 for id in pairs(Config.Pickaxes) do player.OwnedPickaxes:SetAttribute(id,id=="Wooden" or owned[id]==true) end
 player:SetAttribute("EquippedPickaxe",Config.Pickaxes[data.Equipped] and player.OwnedPickaxes:GetAttribute(data.Equipped) and data.Equipped or "Wooden")
 local upgrades=typeof(data.Upgrades)=="table" and data.Upgrades or {}
 player:SetAttribute("SurveyorCompass",count(upgrades.SurveyorCompass)>0 and 1 or 0)
 for id,definition in pairs(Config.Upgrades) do
  local rank=count(upgrades[id])
  -- Split each old recovery rank into two so existing recovery rates survive.
  if id=="Recovery" and count(data.TempleUpgradeVersion)<1 then rank*=2 end
  -- Round up so existing players keep at least their old energy capacity.
  if id=="Endurance" and count(data.EnduranceVersion)<1 then rank=math.ceil(math.min(rank,20)*45/definition.EnergyPerRank) end
  -- Retain at least the old hidden upgrade's speed, then save the new rank once.
  if id=="MiningSpeed" and count(data.MiningSpeedVersion)<1 then
   local bonus=(1.2^math.min(rank,5)-1)*100
   rank=0
   while Progression.MiningSpeedBonus(rank)<bonus-1e-9 do rank+=1 end
  end
  player:SetAttribute(id,math.min(rank,definition.MaxLevel))
 end
 for _,id in {"AutoMine","AutoRun"} do player:SetAttribute(id.."Enabled",data[id.."Enabled"]==true and (player:GetAttribute(id) or 0)>0 and (id~="AutoRun" or (player:GetAttribute("Run") or 0)>0)) end
 player:SetAttribute("RunSpeedLimitEnabled",Config.Features.RunSpeedLimit==true)
 player:SetAttribute("RunSpeedLimit",Config.Features.RunSpeedLimit and (typeof(data.RunSpeedLimit)=="number" and math.clamp(math.floor(data.RunSpeedLimit/5+.5)*5,25,100) or 100) or 100)
 if data.Version==1 then
  for _,kind in ipairs(Config.PickaxeOrder) do
   if kind=="Wooden" or owned[kind]==true then
    local item=Items.Pickaxe(player,kind)
    if kind==data.Equipped then player:SetAttribute("EquippedPickaxeItem",item.Name) end
   end
  end
 else
  local picks=typeof(data.Pickaxes)=="table" and data.Pickaxes or {}
  for id,record in pairs(picks) do
   if typeof(id)=="string" and #id<=64 and typeof(record)=="table" and Config.Pickaxes[record.Kind] and count(record.Durability)>0 then
    local item=Items.Pickaxe(player,record.Kind,count(record.Durability),id,true)
    if id==data.EquippedItem then player:SetAttribute("EquippedPickaxeItem",item.Name); player:SetAttribute("EquippedPickaxe",record.Kind) end
   end
  end
 end
 Items.NormalizePickaxes(player)
 local bag=typeof(data.Inventory)=="table" and data.Inventory or {}
 local warehouse=typeof(data.Warehouse)=="table" and data.Warehouse or {}
 for id in pairs(Config.Ores) do player.Inventory[id].Value=count(bag[id]); player.Warehouse[id].Value=count(warehouse[id]) end
 local miners=typeof(data.Miners)=="table" and data.Miners or {}
 for key,record in pairs(miners) do
  if data.Version==1 then
   if Rules.Build(key) then for _=1,count(record,10000) do Items.Miner(player,key,nil,nil,payments({},Rules.Build(key))) end end
  elseif typeof(key)=="string" and #key<=64 and typeof(record)=="table" and Rules.Build(record.Build) then Items.Miner(player,record.Build,key,record.HeadDurability,payments(record,Rules.Build(record.Build))) end
 end
 local placements=typeof(data.Placements)=="table" and data.Placements or {}
 for spot,record in pairs(placements) do
  if typeof(spot)=="string" and typeof(record)=="table" then
   local ore,index=spot:match("^([%w]+)_(%d+)$")
   local build=Rules.Build(record.Build)
   local workshop=Config.WorkshopSpots[spot]
   if build and (workshop or Config.Ores[ore] and (index=="1" or index=="2") and Rules.Yield(Config.Heads[build.Head].Strength,ore)>0) then
    if not workshop and tonumber(index)>(Config.MinerSlots[ore] or 2) then
     -- Removed station: preserve its miner and ore, even if storage temporarily exceeds capacity.
     Items.Miner(player,record.Build,typeof(record.ItemId)=="string" and record.ItemId or nil,record.HeadDurability,payments(record,build))
     player.Warehouse[ore].Value+=math.min(count(record.Stored),Config.Baskets[build.Basket].Capacity)
    else
    local value=Instance.new("Folder"); value.Name=spot
    value:SetAttribute("Build",record.Build)
    for kind,paid in payments(record,build) do value:SetAttribute("Paid"..kind,paid) end
    value:SetAttribute("HeadDurability",math.min(typeof(record.HeadDurability)=="number" and count(record.HeadDurability) or Config.Heads[build.Head].Durability,Config.Heads[build.Head].Durability))
    value:SetAttribute("ItemId",typeof(record.ItemId)=="string" and record.ItemId or game:GetService("HttpService"):GenerateGUID(false))
    value:SetAttribute("Stored",math.min(count(record.Stored),Config.Baskets[build.Basket].Capacity))
    local progress=record.Progress
    value:SetAttribute("Progress",typeof(progress)=="number" and progress==progress and math.clamp(progress,0,Config.Engines[build.Engine].Interval) or 0)
    value.Parent=player.Placements
    end
   end
  end
 end
 if data.XP==nil then
  -- Existing saves keep access to already-earned tools, parts and upgrades.
  local level=1
  for _,item in player.Pickaxes:GetChildren() do
   local pick=Config.Pickaxes[item:GetAttribute("Kind")]
   if pick then level=math.max(level,pick.LegacyRequiredLevel or pick.RequiredLevel) end
  end
  for _,folder in {player.Miners,player.Placements} do for _,item in folder:GetChildren() do
   local build=Rules.Build(item:GetAttribute("Build"))
   if build then local index=table.find(Config.HeadOrder,build.Head);local pick=Config.Pickaxes[Config.PickaxeOrder[index]]
    local headLevel=index==1 and 10 or math.min(100,(pick.LegacyRequiredLevel or pick.RequiredLevel)+10)
    level=math.max(level,headLevel,legacyEngineLevels[table.find(Config.EngineOrder,build.Engine)] or 10,legacyBasketLevels[table.find(Config.BasketOrder,build.Basket)] or 10)
   end
  end end
  for id,d in pairs(Config.Upgrades) do
   local rank=player:GetAttribute(id) or 0
   if id=="Endurance" and count(data.EnduranceVersion)<1 then
    -- Use the old unlock gate when reconstructing XP from a legacy profile.
    local oldUnlocks={10,11,15,24,29,34,38,43,48,52,57,64,67,72,74,82,85,91,95,99}
    level=math.max(level,oldUnlocks[math.min(count(upgrades[id]),#oldUnlocks)] or 0)
   elseif rank>0 and not d.Hidden and (id~="MiningSpeed" or count(data.MiningSpeedVersion)>=1) then
    local schedule=legacyUpgradeLevels[id]
    local required=schedule and schedule[rank] or id=="BagCapacity" and math.floor(5+95*(rank-1)/9+.5) or d.RequiredLevel or 1
    level=math.max(level,required)
   end
  end
  player:SetAttribute("XP",Progression.LegacyXPForLevel(level));player:SetAttribute("Level",Progression.PlayerLevel(player))
 end
 local energy=data.Energy
 local valid=typeof(energy)=="number" and energy==energy and energy>=0 and energy<=1e9
 player:SetAttribute("Energy",valid and energy or Progression.MaxEnergy(player))
 player:SetAttribute("EnergyExhausted",valid and (energy==0 or data.EnergyExhausted==true and energy<20) or false)
 return true
end
return Codec
