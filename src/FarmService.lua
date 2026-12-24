local Shared = game.ReplicatedStorage.Mining
local Catalog = require(Shared.FarmCatalog)
local FarmRebirth = require(Shared.FarmRebirthRules)
local GateRules = require(Shared.FarmGateRules)
local Tutorial = require(Shared.FarmTutorial)
local HarvestRules=require(script.Parent.FarmHarvestRules)
local Plots = require(Shared.FarmPlots)
local FarmerCatalog = require(Shared.FarmerCatalog)
local FarmerPerformance=require(Shared.FarmerPerformance)
local WorkerQueue=require(script.Parent.FarmWorkerQueue)
local FarmerCropPriority=require(script.Parent.FarmCropPriority)
local Workers = require(script.Parent.FarmWorkers)
local Config = require(Shared.Config)
local cans=Config.FarmWateringCans
local clearingTools=Config.FarmClearingTools
local CropClock=require(Shared.FarmCropClock)
local ReturnRules=require(Shared.FarmReturnRules)
local Rules = require(Shared.Rules)
local Codec = require(script.Parent.ProfileCodec)
local CanModel=require(Shared.WateringCanModel)
local CandyModel=require(Shared.CandyCaneModel)
local SiloGem=require(script.Parent.FarmSiloGem)
local CoinPile=require(script.Parent.FarmCoinPile)
local ItemSpawnService=require(script.Parent.ItemSpawnService)
local ClearingModel=require(Shared.FarmClearingToolModel)
local Economy=require(script.Parent.Economy)
local Progression = require(Shared.Progression)
local Sprint = require(script.Parent.SprintService)
local Shop = require(script.Parent.ShopService)
local Quests = require(script.Parent.QuestService)
local ExtraQuests=require(script.Parent.FarmExtraQuests)
local FarmSale=require(script.Parent.FarmSale)
local Visual = require(script.Parent.FarmVisuals)
local Market = require(script.Parent.FarmMarket)
local FarmGateVisuals=require(game.ReplicatedStorage.Mining.FarmGateVisuals)
local FarmView = require(script.Parent.FarmView)
local RockRules = require(Shared.FarmRocks)
local RockVisuals = require(script.Parent.FarmRockVisuals)
local Layout = RockRules.Build(Plots)
local WorkerEvents=WorkerQueue.new()
local syncFarmerCrop
local farmerSell
local workerEventsStarted=false
local workerEventMetrics={Processed=0,Arrivals=0,JourneyUpdates=0,Wakes=0,PeakQueue=0,LastStepSeconds=0}
FarmView.Layout()
local plotApi={Instance=Instance,Vector3=Vector3,CFrame=CFrame,Color3=Color3,Enum=Enum}
local Http = game:GetService("HttpService")
local FarmAnalytics=require(script.Parent.FarmAnalytics)
local FarmEnergy=require(script.Parent.FarmEnergy)
local Farms = {}
local itemSpawnService
for _,name in {"FarmHarvestFX","FarmHarvestNoticeEvent","FarmFarmerSale","FarmFarmerSalary","FarmFarmerDepleted","FarmWaterFX","FarmPlantFX","FarmCandyHarvest","FarmRockBreak"} do
	if not Shared:FindFirstChild(name) then
		local remote=Instance.new("RemoteEvent")
		remote.Name=name
		remote.Parent=Shared
	end
end
local farmerSale=Shared.FarmFarmerSale
local farmHarvestNotice=Shared.FarmHarvestNoticeEvent
local farmerSalary=Shared.FarmFarmerSalary
local farmerDepleted=Shared.FarmFarmerDepleted
local active = {}
local farmerCategories={Grains=true,Bushes=true,Saplings=true}

local function farmerCrop(crop)
	return crop and farmerCategories[crop.Category]==true and not crop.Gem
end

local function cropBuyPrice(crop)
	return math.max(crop.UnlockPrice or 0,crop.Price)
end

local function rememberCropPurchase(data,crop)
	data.BestCropBuyPrice=math.max(data.BestCropBuyPrice,cropBuyPrice(crop))
end

local function currentWealth(p,data)
	return p.leaderstats.Cash.Value+data.BestCropBuyPrice
end

local function harvestNames(crop)
	if crop.Gem then return "gem","gems" end
	if crop.Candy then return "candy cane","candy canes" end
	local name=crop.Produce:lower()
	if crop.Category=="Grains" then
		if crop.Id=="Oats" then return "oat","oats" end
		return name,name
	end
	if name:sub(-1)=="y" and not name:match("[aeiou]y$") then return name,name:sub(1,-2).."ies" end
	if name:sub(-1)=="s" or name:sub(-1)=="x" or name:sub(-1)=="z" or name:sub(-2)=="ch" or name:sub(-2)=="sh" then
		return name,name.."es"
	end
	return name,name.."s"
end

local function newData()
	return {
		LayoutVersion=Plots.LayoutVersion,Owned=Plots.Start,ExtraPlots={},CornerRocks=true,
		Tutorial=Tutorial.Buy,TutorialVersion=Tutorial.Version,TutorialPlanted=0,TutorialHarvested=0,TutorialSold=0,TutorialHub=true,
		OnboardingStep=0,OnboardingFlags={},
		Tokens=0,Rebirths=0,RebirthEarned=0,AllTimeEarned=0,BestCropBuyPrice=0,
		Crops={},Drops={},Cleared={},CropUnlocks={},LegacySeeds={},LegacyProduce={},HarvestCounts={},
		CropUpgradeVersion=1,Bonuses={},YieldBonuses={},HarvestBonuses={},GrowTimeBonuses={},HarvestTimeBonuses={},
		EntranceGate=nil,SecondEntranceGate=nil,SecondGateUnlocked=false,CandyCanesEarned=0,
		SantaSnowfallStartedAt=0,SantaSnowfallUntil=0,ChristmasLightsUntil=0,
		StartingCoinsRank=0,GlobalGrowSpeedRank=0,GlobalHarvestSpeedRank=0,GlobalSaleRank=0,BuyStallRank=0,
		FarmerRank=0,FarmerSalaryRank=0,FarmerDiscountRank=0,FarmerDiscountVersion=FarmerCatalog.DiscountVersion,FarmerPreference=FarmerCropPriority.DefaultPreference,
		Farmers={},FarmerPlots={},FarmerSales={},FarmerUpgrades={Salary={},Discount={},Bag={}},
	}
end

local MAX_HARVEST_COUNT=9007199254740991
local function normalizeHarvestCounts(value)
	local counts={}
	if type(value)~="table" then return counts end
	for id,count in value do
		if Catalog.Crops[id] and Rules.Integer(count,MAX_HARVEST_COUNT) and count>0 then
			counts[id]=count
		end
	end
	return counts
end

local function recordHarvest(data,crop,player)
	local current=data.HarvestCounts[crop.Id] or 0
	if current<MAX_HARVEST_COUNT then data.HarvestCounts[crop.Id]=current+1 end
	data.AnalyticsCropBaselineLogged=data.AnalyticsCropBaselineLogged or {}
	if data.AnalyticsCropBaselineLogged[crop.Id]~=true then
		FarmAnalytics.CropReached(player,crop,current==0 and "New" or "Already reached")
		data.AnalyticsCropBaselineLogged[crop.Id]=true
	end
	local rank=Config.FarmEntranceGate.RankFor(crop.Id)
	return Config.FarmEntranceGate.TierFor(current,rank),Config.FarmEntranceGate.TierFor(data.HarvestCounts[crop.Id] or current,rank)
end

local function snowGateActive(data)
	return data.EntranceGate=="SnowGate" or data.SecondEntranceGate=="SnowGate"
end

local function gateMultiplier(data,crop,kind)
	return GateRules.Multiplier(crop,kind,data.EntranceGate,data.SecondEntranceGate,
		data.HarvestCounts,data.CandyCanesEarned,Catalog.Crops,Config)
end

local updateCropRates
local updateGateCropRates
local function gateTier(data,gateId)
	if gateId=="SnowGate" then return Config.FarmSnowGate.TierFor(data.CandyCanesEarned or 0) end
	return Config.FarmEntranceGate.TierFor(data.HarvestCounts[gateId] or 0,Config.FarmEntranceGate.RankFor(gateId))
end

local function applyGateVisual(runtime,slot)
	local data=runtime.Data
	local id
	if slot=="Second" then id=data.SecondEntranceGate else id=data.EntranceGate end
	FarmGateVisuals.Apply(runtime.Folder,id,gateTier(data,id),slot,data.SecondGateUnlocked)
end

local function refreshGateTier(runtime,crop,previousTier,currentTier)
	if previousTier~=currentTier and (runtime.Data.EntranceGate==crop.Id or runtime.Data.SecondEntranceGate==crop.Id) then
		if runtime.Data.EntranceGate==crop.Id then applyGateVisual(runtime,"First") end
		if runtime.Data.SecondEntranceGate==crop.Id then applyGateVisual(runtime,"Second") end
		if updateGateCropRates then
			updateGateCropRates(runtime,crop.Id,previousTier)
			updateGateCropRates(runtime,crop.Id,currentTier)
		end
	end
end

local function recordCandyCanes(data,crop,yield)
	if not crop.Candy or crop.Gem or yield<=0 then return 0,0 end
	local old=data.CandyCanesEarned or 0
	data.CandyCanesEarned=math.min(1e15,old+yield)
	return Config.FarmSnowGate.TierFor(old),Config.FarmSnowGate.TierFor(data.CandyCanesEarned)
end

local function refreshSnowGateTier(runtime,previousTier,currentTier)
	if previousTier==currentTier or not snowGateActive(runtime.Data) then return end
	if runtime.Data.EntranceGate=="SnowGate" then applyGateVisual(runtime,"First") end
	if runtime.Data.SecondEntranceGate=="SnowGate" then applyGateVisual(runtime,"Second") end
	for _,crop in Catalog.Order.Candy do
		if crop.Candy and not crop.Gem then updateCropRates(runtime,crop.Id) end
	end
end

local function entranceCrop(crop)
	return crop and farmerCategories[crop.Category]==true and not crop.Candy and not crop.Gem
end

local setState
local function syncChristmasLights(p,runtime)
	local data=runtime.Data
	local now=workspace:GetServerTimeNow()
	local variant=data.ChristmasLights
	if not Config.ChristmasLights[variant] or (data.ChristmasLightsUntil or 0)<=now then
		data.ChristmasLights=nil
		data.ChristmasLightsUntil=0
		variant=nil
	end
	if runtime.LightsVariant~=variant then
		if runtime.LightsModel then runtime.LightsModel:Destroy();runtime.LightsModel=nil end
		runtime.LightsVariant=variant
		if variant then runtime.LightsModel=require(script.Parent.FarmChristmasLights).Build(runtime.Folder,variant) end
		Workers.RefreshSpeed(runtime,now)
	end
	if variant and runtime.LightsDeadline~=data.ChristmasLightsUntil then
		local deadline=data.ChristmasLightsUntil
		runtime.LightsDeadline=deadline
		task.delay(math.max(0,deadline-now),function()
			if active[p]==runtime and runtime.LightsDeadline==deadline then
				runtime.LightsDeadline=nil
				setState(p,runtime)
			end
		end)
	end
end

local function clearFirstRowTiles(runtime)
	local count=0
	for column=1,Tutorial.AdvancedRowSize do
		local id=Plots.FirstRowTile(column)
		if Plots.Owns(runtime.Data,id) and not runtime.Occupied[id] and not runtime.RockAt[id] then count+=1 end
	end
	return count
end

local function stopRow(p,runtime)
	runtime.RowHold=nil
	p:SetAttribute("FarmTutorialRowCount",0)
end

setState=function(p, runtime)
	if runtime.BatchState then
		runtime.StateDirty=true
		return
	end
	local data = runtime.Data
	syncChristmasLights(p,runtime)
	Codec.SetPrivateSection(p,"FarmSave",data)
	for id,crop in Catalog.Crops do
		if crop.UnlockPrice then
			local key="FarmCropUnlocked_"..id
			local unlocked=data.CropUnlocks[id]==true
			if p:GetAttribute(key)~=unlocked then p:SetAttribute(key,unlocked) end
		end
	end
	local plantedValue,plantedGrains=0,0
	for _,entry in data.Crops do
		local crop=type(entry)=="table" and Catalog.Crops[entry.Kind]
		if crop then
			plantedValue+=crop.PlantPrice or crop.Price
			if crop.Category=="Grains" and not crop.Candy then plantedGrains+=1 end
		end
	end
	if p:GetAttribute("FarmPlantedHoldingsValue")~=plantedValue then
		p:SetAttribute("FarmPlantedHoldingsValue",plantedValue)
	end
	p:SetAttribute("FarmPlotPrice",runtime.PlotPrice)
	local step=Tutorial.Step(data)
	-- The checklist at the top left reads these. The step that just finished is published first.
	local shown=runtime.ShownStep
	runtime.ShownStep=step
	p:SetAttribute("ChecklistCompletedStep",shown and step==shown+1 and shown or nil)
	p:SetAttribute("ChecklistCount",Tutorial.Progress(data))
	p:SetAttribute("ChecklistStep",step)
	p:SetAttribute("FarmTutorial",step)
	p:SetAttribute("FarmTutorialCoins",Tutorial.CoinReward(data) or 0)
	p:SetAttribute("FarmWelcomeSeen",data.WelcomeSeen==true)
	p:SetAttribute("FarmTutorialCompletion",Tutorial.CompletionVisible(data))
	p:SetAttribute("FarmTutorialGoal",data.TutorialGoal)
	local phase=Tutorial.GoalPhase(data)
	if runtime.RowHold and (data.TutorialGoal~="AdvancedFarming" or phase~=runtime.RowHold.Phase) then
		stopRow(p,runtime)
	end
	p:SetAttribute("FarmTutorialGoalPhase",phase)
	p:SetAttribute("FarmTutorialAdvancedFarmingProgress",data.TutorialAdvancedFarmingProgress)
	p:SetAttribute("FarmTutorialAdvancedFarmingDone",Tutorial.Done(data,"AdvancedFarming"))
	p:SetAttribute("FarmTutorialFarmersDone",Tutorial.Done(data,"Farmers"))
	p:SetAttribute("FarmTutorialClearFirstRow",clearFirstRowTiles(runtime))
	p:SetAttribute(Config.SprintOnlyAttribute,data.TutorialGoal=="Upgrades" and Tutorial.GoalPhase(data)=="Run")
	p:SetAttribute("FarmTutorialPlotPhase",Tutorial.GoalPhase(data,"Plot"))
	p:SetAttribute("FarmTutorialPlotGrain",data.TutorialPlotGrain)
	p:SetAttribute("FarmTutorialBarleyPhase",Tutorial.GoalPhase(data,"Barley"))
	p:SetAttribute("FarmTutorialGrains",plantedGrains)
	p:SetAttribute("FarmTutorialGoalPrize",data.TutorialGoalPrize)
	p:SetAttribute("FarmTutorialBarleyDone",data.TutorialBarleyDone==true)
	p:SetAttribute("FarmTutorialPlotDone",data.TutorialPlotDone==true)
	p:SetAttribute("FarmTutorialWelcomeDone",Tutorial.Done(data,"Welcome"))
	p:SetAttribute("FarmTutorialEnergyDone",Tutorial.Done(data,"Energy"))
	p:SetAttribute("FarmTutorialUpgradesDone",Tutorial.Done(data,"Upgrades"))
	p:SetAttribute("FarmTutorialBasicsDone",Tutorial.BasicsDone(data))
	p:SetAttribute("RebirthTokens",data.Tokens)
	local activeGate=data.EntranceGate or ""
	if p:GetAttribute("FarmEntranceGate")~=activeGate then p:SetAttribute("FarmEntranceGate",activeGate) end
	local secondGate=data.SecondEntranceGate or ""
	if p:GetAttribute("FarmSecondEntranceGate")~=secondGate then p:SetAttribute("FarmSecondEntranceGate",secondGate) end
	p:SetAttribute("FarmSecondGateUnlocked",data.SecondGateUnlocked==true)
	p:SetAttribute("FarmCandyCanesEarned",data.CandyCanesEarned or 0)
	p:SetAttribute("SantaSnowfallUntil",data.SantaSnowfallUntil or 0)
	runtime.PublishedHarvestCounts=runtime.PublishedHarvestCounts or {}
	for id,crop in Catalog.Crops do
		if entranceCrop(crop) then
			local count=data.HarvestCounts[id] or 0
			if runtime.PublishedHarvestCounts[id]~=count then
				p:SetAttribute("FarmHarvestCount_"..id,count)
				runtime.PublishedHarvestCounts[id]=count
			end
		end
	end
	p:SetAttribute(Catalog.GlobalSaleAttribute,data.GlobalSaleRank)
	p:SetAttribute(Catalog.BuyStallAttribute,data.BuyStallRank)
	p:SetAttribute("Rebirths",data.Rebirths)
	p:SetAttribute("RebirthEarned",data.RebirthEarned)
	p:SetAttribute("AllTimeEarned",data.AllTimeEarned)
	require(script.Parent.FarmLeaderboard).Update(p,data.RebirthEarned,data.AllTimeEarned)
	p:SetAttribute("FarmerRank",data.FarmerRank)
	p:SetAttribute("FarmerSalaryRank",data.FarmerSalaryRank)
	p:SetAttribute("FarmerDiscountRank",data.FarmerDiscountRank)
	p:SetAttribute("RebirthStartingCoinsRank",data.StartingCoinsRank)
	p:SetAttribute("GlobalGrowSpeedRank",data.GlobalGrowSpeedRank)
	p:SetAttribute("GlobalHarvestSpeedRank",data.GlobalHarvestSpeedRank)
	p:SetAttribute("FarmerSalary",FarmerCatalog.TotalSalary(data.Farmers,data.FarmerUpgrades.Salary))
	p:SetAttribute("FarmerSalaryDueAt",runtime.NextSalaryAt)
	p:SetAttribute("FarmersOnStrike",runtime.FarmerStrike==true)
	p:SetAttribute("FarmerPreference",data.FarmerPreference)
	for _,worker in FarmerCatalog.Order do
		p:SetAttribute("FarmerOwned_"..worker.Id,data.Farmers[worker.Id] or 0)
		for _,kind in {"Salary","Discount","Bag"} do
			p:SetAttribute("Farmer"..kind.."_"..worker.Id,FarmerCatalog.Rank(data.FarmerUpgrades[kind],worker.Id))
		end
	end
	p:SetAttribute("ChristmasLights",data.ChristmasLights or "")
	p:SetAttribute("ChristmasLightsUntil",data.ChristmasLightsUntil or 0)
	runtime.Folder:SetAttribute("ChristmasLights",data.ChristmasLights or "")
	runtime.Folder:SetAttribute("ChristmasLightsUntil",data.ChristmasLightsUntil or 0)
	p:SetAttribute("FarmersHired",FarmerCatalog.Count(data.Farmers))
	if data.ExtraQuests or p:GetAttribute("ExtraQuestJournal") then ExtraQuests.Sync(p,data) end
end

local function bunch(p,kind,id)
	return p.FarmBag:FindFirstChild(kind..":"..id)
end

local function takeLegacy(data,field,id,count)
	local ledger=data[field]
	local available=type(ledger)=="table" and ledger[id] or 0
	local taken=math.min(count,math.max(0,tonumber(available) or 0))
	if taken>0 then ledger[id]=available-taken end
	return taken
end

local function addLegacy(data,field,id,count)
	data[field]=type(data[field])=="table" and data[field] or {}
	data[field][id]=(data[field][id] or 0)+count
end

local function logTutorial(p, data)
	FarmAnalytics.SyncTutorial(p,data)
end

local function read(p)
	local data=Codec.GetPrivateSection(p,"FarmSave")
	if type(data)=="string" then
		local ok,decoded=pcall(Http.JSONDecode,Http,data)
		data=ok and decoded or nil
	elseif data==nil then
		local legacy=p:FindFirstChild("FarmSave")
		if legacy and legacy.Value~="" then
			local ok,decoded=pcall(Http.JSONDecode,Http,legacy.Value)
			data=ok and decoded or nil
		end
	end
	if type(data) ~= "table" or data.LayoutVersion~=Plots.LayoutVersion then return newData() end
	if p:GetAttribute("AdminEnabled")~=true or not FarmerCropPriority.IsPreference(data.FarmerPreference) then
		data.FarmerPreference=FarmerCropPriority.DefaultPreference
	end
	data.OnboardingFlags=type(data.OnboardingFlags)=="table" and data.OnboardingFlags or {}
	data.OnboardingStep=Rules.Integer(data.OnboardingStep,13) and data.OnboardingStep or 0
	data.TutorialSkipped = data.TutorialSkipped == true
	data.WelcomeSeen = data.WelcomeSeen == true
	data.Tokens = math.max(0,math.floor(tonumber(data.Tokens) or 0))
	data.Rebirths = math.clamp(math.floor(tonumber(data.Rebirths) or 0),0,1e9)
	data.RebirthEarned = math.max(0,math.floor(tonumber(data.RebirthEarned) or 0))
	data.AllTimeEarned = math.max(data.RebirthEarned,tonumber(data.AllTimeEarned) or 0)
	data.SecondGateUnlocked=data.SecondGateUnlocked==true
	data.CandyCanesEarned=math.clamp(math.floor(tonumber(data.CandyCanesEarned) or 0),0,1e15)
	data.SantaSnowfallStartedAt=type(data.SantaSnowfallStartedAt)=="number" and math.clamp(data.SantaSnowfallStartedAt,0,1e12) or 0
	data.SantaSnowfallUntil=type(data.SantaSnowfallUntil)=="number" and math.clamp(data.SantaSnowfallUntil,0,1e12) or 0
	data.StartingCoinsRank=Rules.Integer(data.StartingCoinsRank,9) and data.StartingCoinsRank or 0
	data.GlobalGrowSpeedRank=Rules.Integer(data.GlobalGrowSpeedRank,Config.FarmGlobalCropSpeed.MaxRank) and data.GlobalGrowSpeedRank or 0
	data.GlobalHarvestSpeedRank=Rules.Integer(data.GlobalHarvestSpeedRank,Config.FarmGlobalCropSpeed.MaxRank) and data.GlobalHarvestSpeedRank or 0
	for _,field in {"Crops","Drops","Bonuses","YieldBonuses","HarvestBonuses","GrowTimeBonuses","HarvestTimeBonuses","Farmers","FarmerPlots","FarmerSales","ExtraPlots"} do if type(data[field]) ~= "table" then data[field] = {} end end
	FarmRebirth.MigrateCropBonuses(data,Catalog.Crops,Config.RebirthRules)
	data.HarvestCounts=normalizeHarvestCounts(data.HarvestCounts)
	local migratingPerennials=type(data.CropUnlocks)~="table"
	if migratingPerennials then
		data.CropUnlocks={}
		data.LegacySeeds={}
		data.LegacyProduce={}
		for id,crop in Catalog.Crops do
			if crop.UnlockPrice then
				local seeds,produce=bunch(p,"Seed",id).Value,bunch(p,"Produce",id).Value
				if seeds>0 then data.LegacySeeds[id]=seeds end
				if produce>0 then data.LegacyProduce[id]=produce end
			end
			if crop.UnlockPrice and (bunch(p,"Seed",id).Value>0 or bunch(p,"Produce",id).Value>0
				or (data.HarvestCounts[id] or 0)>0 or (tonumber(data.Bonuses[id]) or 0)>0) then
				data.CropUnlocks[id]=true
			end
		end
		for _,entry in data.Crops do
			local crop=type(entry)=="table" and Catalog.Crops[entry.Kind]
			if crop and crop.UnlockPrice then
				data.CropUnlocks[crop.Id]=true
				entry.LegacyPrice=true
			end
		end
		for _,sale in data.FarmerSales do
			if type(sale)=="table" and Catalog.Crops[sale.Crop] and Catalog.Crops[sale.Crop].UnlockPrice then sale.LegacyPrice=true end
		end
		for _,drop in data.Drops do
			local crop=type(drop)=="table" and Catalog.Item(drop.Key)
			if crop and crop.UnlockPrice then drop.LegacyPrice=true;data.CropUnlocks[crop.Id]=true end
		end
	else
		for id,unlocked in data.CropUnlocks do
			if unlocked~=true or not Catalog.Crops[id] or not Catalog.Crops[id].UnlockPrice then data.CropUnlocks[id]=nil end
		end
	end
	data.AnalyticsCropBaselineLogged=type(data.AnalyticsCropBaselineLogged)=="table" and data.AnalyticsCropBaselineLogged or {}
	local function validGate(id)
		if id=="SnowGate" then return Config.FarmSnowGate.TierFor(data.CandyCanesEarned)>=1 end
		local crop=Catalog.Crops[id]
		return entranceCrop(crop) and Config.FarmEntranceGate.TierFor(data.HarvestCounts[id] or 0,Config.FarmEntranceGate.RankFor(id))>=1
	end
	if not validGate(data.EntranceGate) then data.EntranceGate=nil end
	if not data.SecondGateUnlocked or not validGate(data.SecondEntranceGate) or data.SecondEntranceGate==data.EntranceGate then data.SecondEntranceGate=nil end
	for _,field in {"GrowTimeBonuses","HarvestTimeBonuses"} do
		for id,rank in data[field] do
			if not Catalog.Crops[id] or Catalog.Crops[id].Candy or not Rules.Integer(rank,10) then data[field][id]=nil end
		end
	end
	-- The admin Farm view is never saved: its plots only exist while the admin has built them.
	data.AdminFarm=nil
	-- Cleared rocks are kept by key; a key that no longer names a rock is dropped.
	local cleared={}
	if type(data.Cleared)=="table" then
		for key,value in data.Cleared do
			if value==true and Layout.ByKey[key] then cleared[key]=true end
		end
	end
	data.Cleared=cleared
	data.GlobalSaleRank=Rules.Integer(data.GlobalSaleRank,Catalog.GlobalSaleMaxRank) and data.GlobalSaleRank or 0
	data.BuyStallRank=Rules.Integer(data.BuyStallRank,Catalog.GlobalSaleMaxRank) and data.BuyStallRank or 0
	data.Owned=math.clamp(math.floor(tonumber(data.Owned) or Plots.Start),Plots.Start,Plots.Count)
	Tutorial.Restore(data,bunch(p,"Seed","Wheat").Value,bunch(p,"Produce","Wheat").Value)
	local extras={}
	for key,value in data.ExtraPlots do
		local id=tonumber(key)
		local tile=Plots.Tiles[id]
		if value==true and tile and not Plots.AdminTiles[id] and tile.UnlockRank>data.Owned then extras[tostring(id)]=true end
	end
	data.ExtraPlots=extras
	if data.CornerRocks~=true then
		local moved=Layout.ByKey[RockRules.MovedCornerKey]
		-- Preserve an existing field at the new rock location and carry over old clears by key.
		if Plots.Owns(data,moved.Cells[1]) then data.Cleared[moved.Key]=true end
		data.CornerRocks=true
	end
	data.PlotPurchases=nil
	data.FarmerRank=math.clamp(math.floor(tonumber(data.FarmerRank) or 0),0,FarmerCatalog.MaxRank)
	data.FarmerSalaryRank=math.clamp(math.floor(tonumber(data.FarmerSalaryRank) or 0),0,FarmerCatalog.MaxSalaryRank)
	if data.FarmerDiscountVersion~=FarmerCatalog.DiscountVersion then
		local rank,refund=FarmerCatalog.MigrateDiscount(data.FarmerDiscountRank)
		data.FarmerDiscountRank=rank
		data.Tokens+=refund
		data.FarmerDiscountVersion=FarmerCatalog.DiscountVersion
	end
	data.FarmerDiscountRank=math.clamp(math.floor(tonumber(data.FarmerDiscountRank) or 0),0,FarmerCatalog.MaxDiscountRank)
	if type(data.FarmerUpgrades)~="table" then
		data.FarmerUpgrades={Salary={},Discount={},Bag={}}
		for _,offer in FarmerCatalog.Order do
			data.FarmerUpgrades.Salary[offer.Id]=data.FarmerSalaryRank
			data.FarmerUpgrades.Discount[offer.Id]=data.FarmerDiscountRank
		end
	end
	for _,kind in {"Salary","Discount","Bag"} do
		if type(data.FarmerUpgrades[kind])~="table" then data.FarmerUpgrades[kind]={} end
		for _,offer in FarmerCatalog.Order do
			data.FarmerUpgrades[kind][offer.Id]=FarmerCatalog.Rank(data.FarmerUpgrades[kind],offer.Id,kind=="Bag" and 4 or 10)
		end
	end
	if not Config.ChristmasLights[data.ChristmasLights] then data.ChristmasLights=nil end
	data.ChristmasLightsUntil=type(data.ChristmasLightsUntil)=="number" and math.clamp(data.ChristmasLightsUntil,0,1e12) or 0
	for id,owned in data.Farmers do
		local count=owned==true and 1 or owned
		if FarmerCatalog.ById[id] and data.Rebirths>0 and Rules.Integer(count,FarmerCatalog.MaxSupported) and count>0 then
			data.Farmers[id]=count
		else
			data.Farmers[id]=nil
		end
	end
	for id,sale in data.FarmerSales do
		if type(sale)=="string" then
			local crop=Catalog.Crops[sale]
			sale=crop and {Crop=sale,Count=crop.Yield-1,LegacyPrice=migratingPerennials and crop.UnlockPrice~=nil}
		end
		local crop=type(sale)=="table" and Catalog.Crops[sale.Crop]
		local maximum=crop and (crop.Yield+(crop.Candy and 0 or Catalog.BonusMaxRank))
		if FarmerCatalog.OwnsWorker(data.Farmers,id) and farmerCrop(crop) and Rules.Integer(sale.Count,maximum) and sale.Count>0 then
			local extra={}
			if type(sale.Extra)=="table" then
				for _,item in sale.Extra do
					local extraCrop=type(item)=="table" and Catalog.Crops[item.Crop]
					local limit=extraCrop and (extraCrop.Yield+(extraCrop.Candy and 0 or Catalog.BonusMaxRank))
					if #extra<4 and farmerCrop(extraCrop) and Rules.Integer(item.Count,limit) and item.Count>0 then
						table.insert(extra,{Crop=item.Crop,Count=item.Count,LegacyPrice=item.LegacyPrice==true})
					end
				end
			end
			sale.Extra=extra
			data.FarmerSales[id]=sale
		else
			data.FarmerSales[id]=nil
		end
	end
	if not Rules.Integer(data.BestCropBuyPrice,Config.CashMax) then
		data.BestCropBuyPrice=0
		for id,crop in Catalog.Crops do
			if not crop.Candy and not crop.Gem and (data.CropUnlocks[id] or data.HarvestCounts[id] or bunch(p,"Seed",id).Value>0) then
				rememberCropPurchase(data,crop)
			end
		end
		for _,entry in data.Crops do
			local crop=Catalog.Crops[entry.Kind]
			if crop and not crop.Candy and not crop.Gem then rememberCropPurchase(data,crop) end
		end
	end
	return data
end

-- Energy a farm job costs for this crop. Planting is charged per square of the bed.
local function energyCost(runtime,job,crop,squares)
	if not Config.Features.Energy or not Config.FarmEnergy then return 0 end
	if job=="Plant" then return Config.FarmEnergy.PlantPerSquare*squares end
	return Config.FarmEnergy[job][crop.Category] or 0
end
local function tooTired(p,cost)
	return cost>0 and not Sprint.CanMine(p,cost)
end
local tiredMessage={Plant="You are too tired to plant. Rest on a bench or have some bread.",Harvest="You are too tired to harvest. Rest on a bench or have some bread.",Water="You are too tired to water. Rest on a bench or have some bread."}

local function visit(p, part, distance)
	local c = p.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return p:GetAttribute("ProfileReady") and root and h and h.Health>0 and (root.Position-part.Position).Magnitude<=distance
end

local function space(p)
	return math.max(0,Progression.Capacity(p)-Rules.BagUsed(p))
end

local function cell(runtime, id)
	return runtime.Folder:FindFirstChild("Plot "..id)
end

local function actionTile(runtime,character,targetId)
	local tile=Plots.ActionTile(character,runtime.Folder,targetId)
	if tile or targetId~=nil then return tile end
	-- A crop trunk can block the ground ray while the player is standing on one of
	-- its footprint plots. Resolve that plot from the farm grid for direct actions.
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local frame=runtime.Folder:GetAttribute("FarmFrame")
	if not root or typeof(frame)~="CFrame" then return end
	local at=frame:PointToObjectSpace(root.Position)
	local x=math.round(at.X/Plots.Size)
	local row=math.floor((at.Z-Plots.EntryZ)/Plots.Size)+1
	local id=Plots.Index[row..":"..x]
	local plot=id and Plots.Tiles[id]
	local tile=plot and cell(runtime,id)
	local above=plot and at.Y-plot.Height
	if not tile or above < -1 or above > 12 then return end
	return tile
end

local function cropActionTile(runtime,character,targetId)
	local tile=actionTile(runtime,character,targetId)
	if tile or type(targetId)~="number" or targetId%1~=0 then return tile end
	-- Harvest and Water target the crop anchor, which can be more than one plot
	-- away on a large tree or bush. Accept requests from any of its occupied plots.
	local standing=actionTile(runtime,character,nil)
	local cropId=standing and runtime.Occupied[standing:GetAttribute("PlotId")]
	if cropId==targetId then return cell(runtime,targetId) end
end

local function paint(runtime,id,state)
	Market.PaintPlot(cell(runtime,id),state,plotApi)
end

local function occupy(runtime,id,footprint)
	for _,index in footprint do
		runtime.Occupied[index]=id
		local tile=cell(runtime,index)
		tile:SetAttribute("PlantOccupied",true)
		tile:SetAttribute("CropAnchor",id)
		if #footprint==1 then
			paint(runtime,index,"Grain")
		else
			paint(runtime,index,"Bed")
			Market.JoinBed(tile,Plots.FootprintEdges(footprint,index))
		end
	end
end

local function setWet(runtime,id,category,wetUntil,key,footprintSize)
	for _,plotId in Plots.Footprint(id,category,footprintSize) do Market.WetPlot(cell(runtime,plotId),wetUntil,key,cans[key]) end
end

local function showWet(p,runtime,id,crop,entry)
	if not entry.WetAt then return end
	local key,wetAt=entry.WetSource,entry.WetAt
	local ends=wetAt+cans[key].Duration
	local duration=ends-workspace:GetServerTimeNow()
	if duration<=0 then return end
	setWet(runtime,id,crop.Category,ends,key,crop.Footprint)
	task.delay(duration,function()
		local current=runtime.Data.Crops[tostring(id)]
		if active[p]==runtime and current and current.WetAt==wetAt and current.WetSource==key and cell(runtime,id):GetAttribute("FarmWetUntil")==ends then
			setWet(runtime,id,crop.Category,nil,nil,crop.Footprint)
		end
	end)
end

local function assign(runtime,id,assigned)
	runtime.Data.FarmerPlots[tostring(id)]=assigned or nil
	Visual.Assignment(cell(runtime,id),assigned)
	if syncFarmerCrop then syncFarmerCrop(runtime,id) end
	if runtime.ScheduleWake then runtime.ScheduleWake(workspace:GetServerTimeNow()) end
end

local function workerEventKey(kind,runtime,id)
	return kind..":"..runtime.Owner.UserId..(id and ":"..id or "")
end

local function scheduleWake(runtime,at)
	local key=workerEventKey("Wake",runtime)
	if at then WorkerEvents:Set(key,at,{Kind="Wake",Runtime=runtime}) else WorkerEvents:Remove(key) end
end

local function refreshCropWake(runtime)
	local head=runtime.FarmerCropQueue:Peek()
	if head and next(runtime.Data.Farmers) and not runtime.FarmerStrike then scheduleWake(runtime,math.max(head.At,workspace:GetServerTimeNow()))
	else scheduleWake(runtime,nil) end
end

local function getCropTime(runtime,entry,now)
	local data=runtime.Data
	return CropClock.CropTime(now,entry.WetAt,cans[entry.WetSource],entry.SantaSnowfallCursor,
		data.SantaSnowfallStartedAt,data.SantaSnowfallUntil,Config.SantaSnowfall.GrowthMultiplier)
end

local function getRealCropTime(runtime,entry,target)
	local data=runtime.Data
	return CropClock.RealCropTime(target,entry.WetAt,cans[entry.WetSource],entry.SantaSnowfallCursor,
		data.SantaSnowfallStartedAt,data.SantaSnowfallUntil,Config.SantaSnowfall.GrowthMultiplier)
end

syncFarmerCrop=function(runtime,id)
	local key=tostring(id)
	local entry=runtime.Data.Crops[key]
	if runtime.Data.FarmerPlots[key] and entry and farmerCrop(Catalog.Crops[entry.Kind]) and not runtime.ReservedPlots[id] then
		local readyAt=getRealCropTime(runtime,entry,entry.ReadyAt)
		runtime.FarmerCropQueue:Set(id,readyAt,{Id=id,ReadyAt=readyAt})
	else runtime.FarmerCropQueue:Remove(id) end
	refreshCropWake(runtime)
end

local function renderCrop(runtime,id,entry)
	if entry then
		entry.SantaSnowfallStartedAt=runtime.Data.SantaSnowfallStartedAt
		entry.SantaSnowfallUntil=runtime.Data.SantaSnowfallUntil
	end
	Visual.Crop(runtime,id,entry)
	if syncFarmerCrop and id then
		syncFarmerCrop(runtime,id)
		if runtime.ReservedPlots[id] then scheduleWake(runtime,workspace:GetServerTimeNow()) end
	end
end

local function clear(runtime)
	Workers.Clear(runtime)
	for key in runtime.Data.FarmerPlots do
		local id=tonumber(key)
		if id and Plots.Tiles[id] then Visual.Assignment(cell(runtime,id),false) end
	end
	for id in runtime.Occupied do
		local tile=cell(runtime,id)
		tile:SetAttribute("PlantOccupied",nil)
		tile:SetAttribute("CropAnchor",nil)
		Market.WetPlot(tile,nil)
	end
	for id in runtime.Models do renderCrop(runtime,id,nil) end
	for _,drop in runtime.Drops do drop:Destroy() end
	table.clear(runtime.Models)
	table.clear(runtime.Drops)
	table.clear(runtime.Occupied)
	WorkerEvents:Remove(workerEventKey("Wake",runtime))
	WorkerEvents:Remove(workerEventKey("Salary",runtime))
	if runtime.FarmerCropQueue then runtime.FarmerCropQueue:Clear() end
	table.clear(runtime.ReservedPlots)
end

-- Rocks that are still in the way, as models in the farm and attributes on the squares they cover.
local function hideRocks(runtime)
	for _,model in runtime.Folder:GetChildren() do
		if model:GetAttribute("FarmRockKey") then model:Destroy() end
	end
	for id in runtime.RockAt or {} do
		local tile=cell(runtime,id)
		if tile then
			tile:SetAttribute("FarmRock",nil)
			tile:SetAttribute("FarmRockCells",nil)
		end
	end
	runtime.RockAt={}
	runtime.RockCentre={}
end

local function showRocks(runtime)
	hideRocks(runtime)
	for _,rock in Layout.List do
		if runtime.Data.Cleared[rock.Key] then continue end
		local centre=Vector3.zero
		local ids={}
		for _,id in rock.Cells do
			centre+=Visual.Position(runtime,id)
			table.insert(ids,tostring(id))
		end
		runtime.RockCentre[rock.Key]=centre/#rock.Cells
		RockVisuals.Build(runtime.Folder,rock,centre/#rock.Cells)
		for _,id in rock.Cells do
			runtime.RockAt[id]=rock
			local tile=cell(runtime,id)
			tile:SetAttribute("FarmRock",rock.Key)
			tile:SetAttribute("FarmRockCells",table.concat(ids,","))
		end
	end
end

local function refreshFrontier(runtime)
	local data=runtime.Data
	local terrace,purchased
	if Tutorial.Step(data)==Tutorial.Complete then
		terrace,purchased=Plots.ActiveTerrace(data)
	end
	runtime.Terrace=terrace
	runtime.PlotPrice=terrace and Plots.Cost(terrace,purchased)
	local canBuy=not Tutorial.BlocksFarmWork(data) or (data.TutorialGoal=="Plot" and Tutorial.GoalPhase(data)=="Buy")
	for id in Plots.Tiles do
		local clearForGoal=not Tutorial.BlocksFarmWork(data) or not runtime.RockAt[id]
		cell(runtime,id):SetAttribute("FarmBuyable",canBuy and clearForGoal and Plots.CanBuy(data,id,terrace) or nil)
	end
end

local function resetPlotAppearance(runtime,vacant)
	for id in Plots.Tiles do
		local tile=cell(runtime,id)
		tile:SetAttribute("FarmBuyable",nil)
		if Plots.Owns(runtime.Data,id) then
			paint(runtime,id,not vacant and Plots.Tiles[id].UnlockRank<=Plots.Start and "Dirt" or "Grass")
		end
	end
end

function Farms.Init(p)
	local inventory=Instance.new("Folder",p)
	inventory.Name="FarmBag"
	for id in Catalog.Crops do
		for _,kind in {"Seed","Produce"} do
			local count=Instance.new("IntValue",inventory)
			count.Name=kind..":"..id
		end
	end
end

local sweetName="Super-boost sweet"
local siloCoinAmount=Config.FarmSiloCoinAmount

local function extraContext(p,data)
	local wealth=currentWealth(p,data)
	local capacity=Progression.Capacity(p)
	local planted={}
	for _,entry in data.Crops do planted[entry.Kind]=true end
	local firstFarmerPrice=FarmerCatalog.HireCost(FarmerCatalog.Order[1],0,data.FarmerUpgrades.Discount)
	-- Leave some Bag space for supplies while collecting a delivery.
	local context={Grains=0,Capacity=math.max(1,math.floor(capacity*.8)),Delivery={},GrainOptions={},WateringUses=0,SaleKinds=0,
		FarmerSales=data.Rebirths>=1 and wealth>firstFarmerPrice,FireFarmer=next(data.Farmers)~=nil}
	local footprints={}
	local ownedTiles=0
	for id in Plots.Tiles do if Plots.Owns(data,id) then ownedTiles+=1 end end
	local function fits(crop)
		local size=crop.Footprint or (crop.Category=="Saplings" and 3 or crop.Category=="Bushes" and 2 or 1)
		local first,last=crop.GrowLevel.Min,crop.GrowLevel.Max
		local key=size..":"..first..":"..last
		if footprints[key]~=nil then return footprints[key] end
		for id in Plots.Tiles do
			local level=Plots.Tiles[id].Level
			if level<first or level>last or not Plots.Owns(data,id) then continue end
			local square=Plots.Footprint(id,crop.Category,crop.Footprint)
			if square then
				local owned=true
				for _,cell in square do if not Plots.Owns(data,cell) then owned=false;break end end
				if owned then footprints[key]=true;return true end
			end
		end
		footprints[key]=false
		return false
	end
	for _,category in {"Grains","Bushes","Saplings"} do
		for _,crop in Catalog.Order[category] do
			if crop.Candy or crop.Gem then continue end
			if data.Rebirths<FarmRebirth.CropRequiredRebirths(crop,Config.FarmCropRebirthGates) then continue end
			local held=bunch(p,"Produce",crop.Id).Value
			local unlock=crop.UnlockPrice and not data.CropUnlocks[crop.Id] and Catalog.BuyStallPrice(crop.UnlockPrice,data.BuyStallRank) or 0
			local seed=Catalog.BuyPrice(crop,data.BuyStallRank)
			local growable=(wealth>=unlock+seed or unlock==0 and bunch(p,"Seed",crop.Id).Value>0) and fits(crop)
			if held>0 or growable or planted[crop.Id] then context.SaleKinds+=1 end
			if growable then
				if category=="Grains" then
					context.Grains+=1
					local _,plural=harvestNames(crop)
					table.insert(context.GrainOptions,{Id=crop.Id,Name=plural})
				elseif category=="Bushes" then context.Bushes=true
				else context.Trees=true end
				if category~="Grains" then
					local size=crop.Footprint or (category=="Bushes" and 2 or 3)
					if ownedTiles>size*size then context.MixedCrops=true end
				end
			end
			if category=="Bushes" and planted[crop.Id] then context.Bushes=true end
			if category=="Saplings" and planted[crop.Id] then context.Trees=true end
			if held>0 or (growable or planted[crop.Id]) and cropBuyPrice(crop)<=math.max(Catalog.Crops.Wheat.Price,data.BestCropBuyPrice) then
				local _,plural=harvestNames(crop)
				local goal=category=="Grains" and 50 or 20
				table.insert(context.Delivery,{Id=crop.Id,Name=plural,Target=growable and goal or math.min(goal,held)})
			end
		end
	end
	context.SaleKinds=math.min(capacity,context.SaleKinds)
	for key in cans do context.WateringUses+=p:GetAttribute(key) or 0 end
	return context
end

function Farms.StartExtraQuests(p,day)
	local runtime=active[p]
	if not Config.FarmExtraQuests or not runtime then return end
	local data=runtime.Data
	return ExtraQuests.Start(p,data,function()
		local daily=Quests.Ensure(p)
		if runtime.Data==data and active[p]==runtime and daily and daily.Chest and daily.Day==day then return daily.Day end
	end,function() return extraContext(p,data) end)
end

function Farms.ClaimExtraQuest(p,id,day)
	local runtime=active[p]
	if not Config.FarmExtraQuests or not runtime then return end
	local data=runtime.Data
	return ExtraQuests.Claim(p,data,id,day,function() return extraContext(p,data) end,function(crop,count)
		local produce=bunch(p,"Produce",crop)
		produce.Value-=count
		takeLegacy(data,"LegacyProduce",crop,count)
	end,function() return runtime.Data==data and active[p]==runtime end)
end

function Farms.RecordExtraQuest(p,event,count)
	local runtime=active[p]
	if runtime and ExtraQuests.Record(runtime.Data,event,count or 1) then ExtraQuests.Sync(p,runtime.Data) end
end

local function nearWindmill(runtime)
	local player=runtime.Owner
	local character=player.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health<=0 or player:GetAttribute("Teleporting") then return false end
	local landmarks=runtime.Map:FindFirstChild("Farm Landmarks")
	if not landmarks then return false end
	local windmills={}
	for _,model in landmarks:GetChildren() do
		if model.Name=="Windmill" or model.Name:match("^Windmill Corner %d+$") then table.insert(windmills,model) end
	end
	if #windmills==0 then return false end
	local overlap=OverlapParams.new()
	overlap.FilterType=Enum.RaycastFilterType.Include
	overlap.FilterDescendantsInstances=windmills
	overlap.RespectCanCollide=true
	local position=root.Position
	for _,part in workspace:GetPartBoundsInRadius(position,Plots.Size,overlap) do
		local point=part.CFrame:PointToObjectSpace(position)
		local half=part.Size*.5
		local nearest=Vector3.new(math.clamp(point.X,-half.X,half.X),math.clamp(point.Y,-half.Y,half.Y),math.clamp(point.Z,-half.Z,half.Z))
		if (point-nearest).Magnitude<=Plots.Size then return true end
	end
	return false
end

function Farms.RefreshExtraQuests(p)
	local runtime=active[p]
	if not runtime or not runtime.Data.ExtraQuests then return end
	local data=runtime.Data
	if ExtraQuests.HasPending(data,"VisitWindmill") and nearWindmill(runtime) then
		ExtraQuests.Record(data,"VisitWindmill",1)
	end
	ExtraQuests.Sync(p,data)
end

function Farms.CompleteNextExtraQuest(p)
	local runtime=active[p]
	if not Config.FarmExtraQuests or not runtime then return end
	return ExtraQuests.CompleteNext(p,runtime.Data)
end

function Farms.StartItemSpawns(map)
	if not Config.Features.ItemSpawnPoints or itemSpawnService then return end
	itemSpawnService=ItemSpawnService.new(Config.ItemSpawnPoints,{
		DisplayName=function(id)
			if id=="CoinPile" then return "Pile of coins" end
			if id=="EnergyFudge" then return "Energy Fudge" end
			local tool=cans[id] or clearingTools[id]
			return tool and tool.Name or id=="SuperBoosts" and sweetName or id=="TenGems" and "10 Gems" or tostring(id)
		end,
		CreateVisual=function(id,spawnFrame)
			local model=Instance.new("Model")
			model.Name="SpawnedItem"
			local root
			local can=cans[id]
			local clearing=clearingTools[id]
			if can then
				CanModel.Build(model,can.PreviewScale or can.Scale or 1,false,can)
				local handle=model:FindFirstChild("Handle")
				if handle then
					-- The can's visual handle is rotated to stand its cylinder upright.
					-- Give the world model an unrotated pivot so spawn orientation stays upright.
					root=Instance.new("Part")
					root.Name="SpawnPivot"
					root.Size=Vector3.new(.16,.16,.16)
					root.Transparency=1
					root.Anchored=false
					root.CanCollide=false
					root.CanTouch=false
					root.CanQuery=true
					root.Massless=true
					root.CFrame=CFrame.new()
					root.Parent=model
					local weld=Instance.new("WeldConstraint")
					weld.Part0=root
					weld.Part1=handle
					weld.Parent=root
					model.PrimaryPart=root
				end
			elseif clearing then
				root=ClearingModel.Build(model,clearing.Kind)
				for _,part in model:GetChildren() do
					if part:IsA("BasePart") then part.Anchored=false end
				end
			elseif id=="SuperBoosts" then
				root=CandyModel.Sweet(model,CFrame.Angles(0,0,.35),2.4)
				for _,part in model:GetChildren() do
					if part~=root then
						local weld=Instance.new("WeldConstraint")
						weld.Part0=root
						weld.Part1=part
						weld.Parent=root
						part.Anchored=false
					end
				end
			elseif id=="EnergyFudge" and Config.Features.EnergyFudge then
				root=require(Shared.EnergyFudgeModel).Add(model,CFrame.new(),1.3,false)
			elseif id=="TenGems" then
				root=SiloGem.Build(model)
			elseif id=="CoinPile" then
				root=CoinPile.Build(model)
			else
				model:Destroy()
				return nil
			end
			if not root then model:Destroy();return nil end
			if not model.PrimaryPart then model.PrimaryPart=root end
			model:PivotTo(spawnFrame)
			root.Anchored=true
			return model,root
		end,
		Grant=function(p,id)
			if not active[p] or p:GetAttribute("ProfileReady")~=true then return false end
			if not Farms.TutorialAllows(p,"CollectSupply") then return false end
			if id=="CoinPile" then
				p.leaderstats.Cash.Value+=siloCoinAmount
				task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
				return true,"+◉ "..siloCoinAmount.." collected!"
			end
			if id=="TenGems" then
				p:SetAttribute("Gems",(p:GetAttribute("Gems") or 0)+10)
				task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
				return true,"You got 10 Gems."
			end
			local tool=cans[id] or clearingTools[id]
			local fudge=id=="EnergyFudge" and Config.Features.EnergyFudge
			if not tool and id~="SuperBoosts" and not fudge then return false end
			if space(p)<1 then return false,"Your Bag is full." end
			if id=="SuperBoosts" or fudge then
				p:SetAttribute(id,(p:GetAttribute(id) or 0)+1)
				task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
				return true,fudge and "You got Energy Fudge." or "You got a Super-boost sweet."
			end
			local uses=math.random(3,5)
			p:SetAttribute(id,(p:GetAttribute(id) or 0)+uses)
			task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
			return true,"You got a used "..tool.Name:gsub(" Can$"," can").."."
		end,
		Notify=function(p,message) Shared.Feedback:FireClient(p,message) end,
	})
	itemSpawnService:Start(map)
end

function Farms.ForceItemSpawn()
	if not itemSpawnService then return nil end
	return itemSpawnService:ForceSpawnAll()
end

function Farms.Bind(p,folder,map,isNew)
	if not folder then return end
	local previous=Codec.GetPrivateSection(p,"FarmSave")
	local legacy=p:FindFirstChild("FarmSave")
	local returning=type(previous)=="table" or (type(previous)=="string" and previous~="") or (legacy and legacy.Value~="")
	local data=read(p)
	if isNew==false and (not returning or data.TutorialHub~=true) then
		Tutorial.Adopt(data)
		data.TutorialHub=true
	end
	for kind,prefix in Catalog.BonusAttributes do
		local bonuses=data[Catalog.BonusFields[kind]]
		for id,rank in bonuses do
			local crop=Catalog.Crops[id]
			if crop and not crop.Candy and Rules.Integer(rank,1e9) then
				-- Ranks saved under an older, higher cap are kept at the new maximum.
				rank=math.min(rank,FarmRebirth.BonusCap(kind,Config.RebirthRules) or Catalog.BonusCap(crop,kind))
				bonuses[id]=rank
				p:SetAttribute(prefix..id,rank)
			else bonuses[id]=nil end
		end
	end
	for _,entry in {{"GrowTime","GrowTimeBonuses"},{"HarvestTime","HarvestTimeBonuses"}} do
		for id,crop in Catalog.Crops do
			local rank=data[entry[2]][id] or 0
			data[entry[2]][id]=rank
			p:SetAttribute(entry[1].."Bonus_"..id,rank)
		end
	end
	local runtime={Data=data,Folder=folder,Slot=folder.Name,Owner=p,Models={},Drops={},Occupied={},Workers={},Map=map,Root=map.Crops,RockAt={},RockCentre={},NextSalaryAt=nil,FarmerStrike=false,
		ReservedPlots={},FarmerCropQueue=WorkerQueue.new(),WorkerRoster=nil,WorkerPathCache={}}
	runtime.ScheduleWorker=function(id,at,revision)
		local key=workerEventKey("Arrival",runtime,id)
		WorkerEvents:Set(key,at,{Kind="Arrival",Runtime=runtime,FarmerId=id,Revision=revision})
		workerEventMetrics.JourneyUpdates+=1
	end
	runtime.ScheduleWorkerPause=function(id,at)
		local key=workerEventKey("Pause",runtime,id)
		WorkerEvents:Set(key,at,{Kind="Pause",Runtime=runtime,FarmerId=id})
	end
	runtime.CancelWorker=function(id) WorkerEvents:Remove(workerEventKey("Arrival",runtime,id)) end
	runtime.CancelWorkerPause=function(id) WorkerEvents:Remove(workerEventKey("Pause",runtime,id)) end
	runtime.ScheduleWake=function(at) scheduleWake(runtime,at) end
	runtime.ScheduleSalary=function(at)
		local key=workerEventKey("Salary",runtime)
		if at then WorkerEvents:Set(key,at,{Kind="Salary",Runtime=runtime}) else WorkerEvents:Remove(key) end
	end
	runtime.ReleaseFarmerPlot=function(id,workerId)
		if runtime.ReservedPlots[id]~=workerId then return false end
		runtime.ReservedPlots[id]=nil
		syncFarmerCrop(runtime,id)
		return true
	end
	local cash=p:FindFirstChild("leaderstats") and p.leaderstats:FindFirstChild("Cash")
	if cash then
		runtime.CashConnection=cash:GetPropertyChangedSignal("Value"):Connect(function()
			if active[p]==runtime and runtime.FarmerStrike and cash.Value>=FarmerCatalog.TotalSalary(runtime.Data.Farmers,runtime.Data.FarmerUpgrades.Salary) then
				runtime.ScheduleSalary(workspace:GetServerTimeNow())
			end
		end)
	end
	Codec.SetPrivateSection(p,"FarmSave",data)
	active[p]=runtime
	runtime.TutorialRestConnection=p:GetAttributeChangedSignal("Resting"):Connect(function()
		if p:GetAttribute("Resting") and Tutorial.EnergyStep(runtime.Data,"Rest","Eat") then
			setState(p,runtime)
			task.spawn(require(script.Parent.ProfileStore).Save,p,false)
		end
	end)
	FarmAnalytics.Bind(p,data)
	FarmEnergy.Bind(p,runtime,map,isNew)
	applyGateVisual(runtime,"First")
	applyGateVisual(runtime,"Second")
	showRocks(runtime)
	for id in Plots.Tiles do
		if Plots.Owns(data,id) then paint(runtime,id,"Dirt") end
	end
	refreshFrontier(runtime)
	local savedCrops=data.Crops
	data.Crops={}
	for key,entry in savedCrops do
		local id=tonumber(key)
		local crop=type(entry)=="table" and Catalog.Crops[entry.Kind]
		if not id or not Plots.Tiles[id] or not Plots.Owns(data,id) or not crop or type(entry.ReadyAt)~="number" or type(entry.GrowAt)~="number"
			or type(entry.Started)~="number" or not Rules.Integer(entry.Left,1e9) or entry.Left==0 then continue end
		local footprint=Plots.Footprint(id,crop.Category,crop.Footprint)
		if not footprint then continue end
		local free=true
		for _,occupied in footprint do if not Plots.Owns(data,occupied) or runtime.Occupied[occupied] then free=false break end end
		if not free then continue end
		local harvestCap=Catalog.Harvests(crop,data.HarvestBonuses[crop.Id])
		if crop.PreviousHarvests then
			harvestCap=math.max(harvestCap,crop.PreviousHarvests+Catalog.BonusCap(crop,"Harvest"))
		end
		entry.Left=math.min(entry.Left,harvestCap)
		if type(entry.WetAt)=="number" and entry.WetAt>=0 and entry.WetAt<=workspace:GetServerTimeNow() then
			entry.WetSource=cans[entry.WetSource] and entry.WetSource or "WateringCanUses"
		else
			entry.WetAt,entry.WetSource=nil,nil
		end
		entry.SantaSnowfallCursor=type(entry.SantaSnowfallCursor)=="number" and math.clamp(entry.SantaSnowfallCursor,0,1e12)
			or entry.WetAt or entry.Started
		data.Crops[tostring(id)]=entry
		occupy(runtime,id,footprint)
		showWet(p,runtime,id,crop,entry)
		renderCrop(runtime,id,entry)
	end
	local now=workspace:GetServerTimeNow()
	if returning then
		local summary=ReturnRules.Summary(data.Crops,Catalog.Crops,data.LastFarmSeenAt,now,function(entry,at)
			return getCropTime(runtime,entry,at)
		end)
		p:SetAttribute("FarmReturnSummary",Http:JSONEncode(summary))
	end
	data.LastFarmSeenAt=now
	for _,gateId in {data.EntranceGate,data.SecondEntranceGate} do
		if gateId and gateId~="SnowGate" then updateGateCropRates(runtime,gateId,gateTier(data,gateId)) end
	end
	if snowGateActive(data) then
		for _,crop in Catalog.Order.Candy do
			if crop.Candy and not crop.Gem then updateCropRates(runtime,crop.Id) end
		end
	end
	for key,drop in data.Drops do
		if type(key)~="string" or type(drop)~="table" or not Catalog.Item(drop.Key) or not Rules.Integer(drop.Count,1e9)
			or drop.Count <1 or not Plots.Tiles[drop.Plot] or Plots.AdminTiles[drop.Plot] then data.Drops[key]=nil
		else Visual.Drop(runtime,key,drop) end
	end
	for key,assigned in data.FarmerPlots do
		local entry=data.Crops[key]
		local crop=entry and Catalog.Crops[entry.Kind]
		if assigned==true and data.Rebirths>0 and farmerCrop(crop) then
			Visual.Assignment(cell(runtime,tonumber(key)),true)
		else
			data.FarmerPlots[key]=nil
			syncFarmerCrop(runtime,tonumber(key))
		end
	end
	Workers.InvalidateRoster(runtime)
	for key in data.FarmerPlots do
		local id=tonumber(key)
		if id then syncFarmerCrop(runtime,id) end
	end
	if next(data.Farmers) then
		local now=workspace:GetServerTimeNow()
		runtime.NextSalaryAt=now+FarmerCatalog.SalaryPeriod
		p:SetAttribute("FarmerSalaryDueAt",runtime.NextSalaryAt)
		runtime.ScheduleSalary(runtime.NextSalaryAt)
		scheduleWake(runtime,now)
	end
	p:SetAttribute("FarmSlot",folder.Name)
	setState(p,runtime)
	if data.OnboardingFlags.FarmTutorialV5==true and not data.TutorialSkipped and data.OnboardingFlags.FieldEntered~=true then
		task.spawn(function()
			while active[p]==runtime and p.Parent and not data.TutorialSkipped and data.OnboardingFlags.FieldEntered~=true do
				local tile=data.Tutorial>=Tutorial.Plant and p:GetAttribute("ProfileReady") and actionTile(runtime,p.Character)
				local plotId=tile and tonumber(tile.Name:match("^Plot (%d+)$"))
				if plotId and Plots.Owns(data,plotId) then
					if FarmAnalytics.MarkTutorialCheckpoint(p,data,"FieldEntered") then
						setState(p,runtime)
						task.spawn(require(script.Parent.ProfileStore).Save,p,false)
					end
					break
				end
				task.wait(.5)
			end
		end)
	end
end

function Farms.Release(p)
	local runtime=active[p]
	if not runtime then return end
	FarmEnergy.Release(p)
	if runtime.TutorialRestConnection then runtime.TutorialRestConnection:Disconnect() end
	-- The profile retains this table for the final save after the farm is released.
	runtime.Data.LastFarmSeenAt=workspace:GetServerTimeNow()
	if runtime.LightsModel then runtime.LightsModel:Destroy() end
	runtime.Folder:SetAttribute("ChristmasLights",nil)
	runtime.Folder:SetAttribute("ChristmasLightsUntil",nil)
	hideRocks(runtime)
	resetPlotAppearance(runtime,true)
	clear(runtime)
	WorkerEvents:Remove(workerEventKey("Wake",runtime))
	WorkerEvents:Remove(workerEventKey("Salary",runtime))
	runtime.FarmerCropQueue:Clear()
	if runtime.CashConnection then runtime.CashConnection:Disconnect();runtime.CashConnection=nil end
	FarmView.Release(p,runtime.Folder)
	active[p]=nil
	FarmAnalytics.Cleanup(p)
end

function Farms.BuyShopOpened(p)
	local runtime=active[p]
	if not runtime or not Shop.Near(p,"PickaxeShop") then return false end
	if not FarmAnalytics.MarkTutorialCheckpoint(p,runtime.Data,"BuyShopOpened") then return false end
	setState(p,runtime)
	task.spawn(require(script.Parent.ProfileStore).Save,p,false)
	return true
end

function Farms.UnlockCrop(p,id)
	local crop=Catalog.Crops[id]
	local runtime=active[p]
	if not crop or not crop.UnlockPrice or not runtime or not Shop.Near(p,"PickaxeShop") then return "Visit the Buy stall." end
	local data=runtime.Data
	if not Tutorial.CanBuy(data,id) then return "Follow the tutorial steps." end
	local required=FarmRebirth.CropRequiredRebirths(crop,Config.FarmCropRebirthGates)
	if data.Rebirths<required then return "Requires "..required.." rebirth"..(required==1 and "" or "s").."." end
	if data.CropUnlocks[id] then return crop.Produce.." is already unlocked." end
	local price=Catalog.BuyStallPrice(crop.UnlockPrice,data.BuyStallRank)
	local cash=p.leaderstats.Cash
	if cash.Value<price then return "You need more coins." end
	cash.Value=Catalog.Round(cash.Value-price)
	data.CropUnlocks[id]=true
	rememberCropPurchase(data,crop)
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return crop.Produce.." unlocked."
end

function Farms.Buy(p,id)
	local crop=Catalog.Crops[id]
	if not crop or crop.Candy or not active[p] or not Shop.Near(p,"PickaxeShop") then return "Visit the Buy stall." end
	local runtime=active[p]
	if not Tutorial.CanBuy(runtime.Data,id) then return "Follow the tutorial steps." end
	local requiredRebirths=FarmRebirth.CropRequiredRebirths(crop,Config.FarmCropRebirthGates)
	if runtime.Data.Rebirths<requiredRebirths then
		return "Requires "..requiredRebirths.." rebirth"..(requiredRebirths==1 and "" or "s").."."
	end
	if crop.UnlockPrice and not runtime.Data.CropUnlocks[id] then return Farms.UnlockCrop(p,id) end
	local cash=p.leaderstats.Cash
	local price=Catalog.BuyPrice(crop,runtime.Data.BuyStallRank)
	if cash.Value<price then return "You need more coins." end
	if space(p)<1 then return "Your Bag is full." end
	cash.Value=Catalog.Round(cash.Value-price)
	local stock=bunch(p,"Seed",id)
	local first=stock.Value==0
	stock.Value+=1
	rememberCropPurchase(runtime.Data,crop)
	Quests.Record(p,"BuySeed",nil,1)
	local goalPurchase=false
	if id=="Barley" and runtime.Data.TutorialGoal=="Barley" then
		local needsHarvest=true
		for plotId in Plots.Tiles do
			if Plots.Owns(runtime.Data,plotId) and not runtime.Occupied[plotId] and not runtime.RockAt[plotId] then
				needsHarvest=false
				break
			end
		end
		goalPurchase=Tutorial.GoalPurchased(runtime.Data,"Barley",needsHarvest)
	end
	if runtime.Data.TutorialGoal=="AdvancedFarming" then
		Tutorial.AdvanceFarming(runtime.Data)
		goalPurchase=Tutorial.GoalPhase(runtime.Data)=="Plant"
	end
	local tutorialPurchase=Tutorial.Bought(runtime.Data,id) or goalPurchase
	logTutorial(p,runtime.Data)
	setState(p,runtime)
	if first or goalPurchase and runtime.Data.TutorialGoal=="AdvancedFarming" then Farms.Equip(p,"Seed:"..id,true) end
	if goalPurchase then task.spawn(require(script.Parent.ProfileStore).Save,p,false) end
	local item=crop.Category=="Grains" and crop.Name:sub(1,1):lower()..crop.Name:sub(2) or crop.Name
	return "Bought 1 "..item..".",tutorialPurchase
end

local function buyCan(p,key,discount,trade)
	local can=cans[key]
	if not active[p] or not can or not can.Gems then return false end
	local first=(p:GetAttribute(key) or 0)==0
	if trade then
		local stock=bunch(p,"Produce",trade.Crop)
		if not stock or stock.Value<trade.Count then return false,"You need more "..Catalog.Crops[trade.Crop].Produce.."." end
		if Rules.BagUsed(p)-trade.Count+1>Progression.Capacity(p) then return false,"Your Bag is full." end
		stock.Value-=trade.Count
		takeLegacy(active[p].Data,"LegacyProduce",trade.Crop,trade.Count)
	else
		if space(p)<1 then return false,"Your Bag is full." end
		local paid,message=Economy.SpendGems(p,discount and math.ceil(can.Gems/2) or can.Gems)
		if not paid then return false,message end
	end
	p:SetAttribute(key,(p:GetAttribute(key) or 0)+can.Uses)
	if first then Farms.Equip(p,key,true) end
	task.defer(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return true,"Bought 1 "..can.Name.."."
end

function Farms.BuyWateringCan(p,key)
	if not Shop.Near(p,"FarmItemsShop") then return "Visit the Items stall." end
	local bought,message=buyCan(p,key,false)
	if bought then Farms.RecordExtraQuest(p,"ItemShopGems") end
	return message
end

function Farms.BuyClearingTool(p,key)
	local tool=clearingTools[key]
	if not active[p] or not tool then return end
	if not Shop.Near(p,"FarmItemsShop") then return "Visit the Items stall." end
	if space(p)<1 then return "Your Bag is full." end
	local paid,message=Economy.SpendGems(p,tool.Gems)
	if not paid then return message end
	Farms.RecordExtraQuest(p,"ItemShopGems")
	local first=(p:GetAttribute(key) or 0)==0
	p:SetAttribute(key,(p:GetAttribute(key) or 0)+tool.Uses)
	if first then Farms.Equip(p,key,true) end
	task.defer(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return "Bought 1 "..tool.Name.."."
end

-- MerchantService owns the encounter, range and one-time crop quote.
function Farms.BuyPedlarCan(p,key,trade)
	return buyCan(p,key,true,trade)
end

function Farms.Equip(p,key,keepSelected)
	if not active[p] then return end
	local watering=cans[key]
	local clearing=clearingTools[key]
	local crop,kind=Catalog.Plantable(key)
	if not watering and not crop and not clearing then return end
	local stock=crop and bunch(p,kind,crop.Id)
	local function remaining()
		return (watering or clearing) and (p:GetAttribute(key) or 0) or stock.Value
	end
	local character=p.Character
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	local backpack=p:FindFirstChildOfClass("Backpack")
	if remaining()<=0 or not humanoid or humanoid.Health<=0 or not backpack then return end
	local current=character:FindFirstChildOfClass("Tool")
	if current and (current:GetAttribute("FarmPlantable")==key or current:GetAttribute("WateringCanTool")==key or current:GetAttribute("FarmClearingTool")==key) then
		if not keepSelected then current:Destroy() end
		return
	end
	local tool
	if watering then
		tool=Instance.new("Tool")
		tool.Name=watering.Name
		tool.CanBeDropped=false
		tool.ManualActivationOnly=true
		tool:SetAttribute("WateringCanTool",key)
		CanModel.Build(tool,watering.Scale,false,watering)
		tool.Grip=CanModel.Grip(watering.Scale,0)
	elseif clearing then
		tool=Instance.new("Tool")
		tool.Name=clearing.Name
		tool.CanBeDropped=false
		tool:SetAttribute("FarmClearingTool",key)
		tool:SetAttribute(clearing.Kind.."Tool",true)
		ClearingModel.Build(tool,clearing.Kind)
	else
		tool=Visual.PlantingTool(crop,kind)
		tool:SetAttribute("FarmPlantable",key)
	end
	local signal=(watering or clearing) and p:GetAttributeChangedSignal(key) or stock.Changed
	local stockChanged=signal:Connect(function()
		if remaining()<=0 then tool:Destroy() end
	end)
	tool.Destroying:Once(function() stockChanged:Disconnect() end)
	tool.Parent=backpack
	humanoid:EquipTool(tool)
	if tool.Parent~=character then tool:Destroy() end
end

-- The can dips its spout, holds, then straightens again.
local pourTilt,pourIn,pourHold,pourOut=.95,.22,.65,.3
local function smooth(amount) return amount*amount*(3-2*amount) end

local function animatePour(tool,character,scale)
	local started=os.clock()
	local total=pourIn+pourHold+pourOut
	while tool.Parent==character do
		local elapsed=os.clock()-started
		if elapsed>=total then break end
		local amount=1
		if elapsed<pourIn then amount=smooth(elapsed/pourIn)
		elseif elapsed>pourIn+pourHold then amount=smooth(1-(elapsed-pourIn-pourHold)/pourOut) end
		tool.Grip=CanModel.Grip(scale,pourTilt*amount)
		task.wait()
	end
	if tool.Parent==character then tool.Grip=CanModel.Grip(scale,0) end
end

function Farms.Water(p,targetId)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	local character=p.Character
	local tool=character and character:FindFirstChildOfClass("Tool")
	local key=tool and tool:GetAttribute("WateringCanTool")
	if not cans[key] then return end
	local uses=p:GetAttribute(key) or 0
	if uses<=0 then return end
	local tile=cropActionTile(runtime,character,targetId)
	local id=tile and runtime.Occupied[tile:GetAttribute("PlotId")]
	local entry=id and runtime.Data.Crops[tostring(id)]
	local now=workspace:GetServerTimeNow()
	if not entry or (tool:GetAttribute("PourUntil") or 0)>now then return end
	local crop=Catalog.Crops[entry.Kind]
	local cost=energyCost(runtime,"Water",crop)
	-- Try on a copy first: a plot that cannot be watered must not cost energy or show a tired message.
	local data=runtime.Data
	if not CropClock.Water(table.clone(entry),now,key,cans,data.SantaSnowfallStartedAt,data.SantaSnowfallUntil,Config.SantaSnowfall.GrowthMultiplier) then return end
	if tooTired(p,cost) then
		FarmEnergy.Blocked(p,"Water")
		return tiredMessage.Water
	end
	CropClock.Water(entry,now,key,cans,data.SantaSnowfallStartedAt,data.SantaSnowfallUntil,Config.SantaSnowfall.GrowthMultiplier)
	FarmEnergy.Farmed(p)
	if cost>0 then Sprint.SpendMining(p,cost) end
	tool:SetAttribute("PourUntil",now+pourIn+pourHold+pourOut)
	showWet(p,runtime,id,crop,entry)
	renderCrop(runtime,id,entry)
	local nozzle=tool:FindFirstChild("Nozzle",true)
	if nozzle then
		Shared.FarmWaterFX:FireAllClients(nozzle.WorldPosition,tool,key)
		task.spawn(animatePour,tool,character,cans[key].Scale)
	end
	p:SetAttribute(key,uses-1)
	ExtraQuests.Record(data,"Water",1)
	setState(p,runtime)
end

function Farms.SnowfallTarget(p)
	local runtime=active[p]
	if not runtime or p:GetAttribute("ProfileReady")~=true then return end
	local frame=runtime.Folder:GetAttribute("FarmFrame")
	if typeof(frame)~="CFrame" then return end
	-- Stand at the far end of the farm path, just before its first planted row.
	local position=frame:PointToWorldSpace(Vector3.new(0,Plots.GroundY,Plots.EntryZ-2))
	local target=CFrame.lookAt(position,position-frame.LookVector)
	local minX,maxX,maxRow,maxHeight=math.huge,-math.huge,0,Plots.GroundY
	for _,tile in Plots.Tiles do
		if tile.Admin then continue end
		minX=math.min(minX,tile.X);maxX=math.max(maxX,tile.X)
		maxRow=math.max(maxRow,tile.Row);maxHeight=math.max(maxHeight,tile.Height or Plots.GroundY)
	end
	if minX==math.huge or maxRow==0 then return end
	local localCenter=Vector3.new((minX+maxX)*.5*Plots.Size,maxHeight,Plots.EntryZ+maxRow*Plots.Size*.5)
	local fieldCenter=frame:PointToWorldSpace(localCenter)
	local fieldSize=Vector2.new((maxX-minX+1)*Plots.Size,maxRow*Plots.Size)
	return target,fieldCenter,fieldSize,maxHeight,frame
end

function Farms.ApplySnowfall(p)
	local runtime=active[p]
	if not runtime or p:GetAttribute("ProfileReady")~=true or Shared:GetAttribute("SnowSeason")~=true then return end
	local now=workspace:GetServerTimeNow()
	local data=runtime.Data
	for cropKey,entry in data.Crops do
		local elapsed=getCropTime(runtime,entry,now)-now
		if elapsed>0 then
			entry.Started-=elapsed
			entry.GrowAt-=elapsed
			entry.ReadyAt-=elapsed
		end
		entry.SantaSnowfallCursor=now
	end
	data.SantaSnowfallStartedAt=now
	data.SantaSnowfallUntil=now+Config.SantaSnowfall.Duration
	for cropKey,entry in data.Crops do renderCrop(runtime,tonumber(cropKey),entry) end
	setState(p,runtime)
	return data.SantaSnowfallUntil
end

local function timeMultiplier(rank)
	return math.max(.5,1-.05*math.clamp(rank or 0,0,10))
end

local function globalSpeedMultiplier(rank)
	return 1+math.clamp(rank or 0,0,Config.FarmGlobalCropSpeed.MaxRank)/100
end

local function cropDurations(data,crop)
	local growSpeed=gateMultiplier(data,crop,"Grow")
	local harvestSpeed=gateMultiplier(data,crop,"Harvest")
	local grow=crop.Grow*timeMultiplier(data.GrowTimeBonuses[crop.Id])/globalSpeedMultiplier(data.GlobalGrowSpeedRank)/growSpeed
	local ripen=crop.Ripen*timeMultiplier(data.HarvestTimeBonuses[crop.Id])/globalSpeedMultiplier(data.GlobalHarvestSpeedRank)/harvestSpeed
	return grow,ripen
end

updateCropRates=function(runtime,cropId)
	local data=runtime.Data
	local crop=Catalog.Crops[cropId]
	if not crop then return end
	local grow,ripen=cropDurations(data,crop)
	local now=workspace:GetServerTimeNow()
	for key,entry in data.Crops do
		if entry.Kind~=cropId then continue end
		local oldGrow=math.max(.001,entry.GrowAt-entry.Started)
		local oldRipen=math.max(.001,entry.ReadyAt-entry.GrowAt)
		local cropNow=getCropTime(runtime,entry,now)
		if cropNow<entry.GrowAt then
			local progress=math.clamp((cropNow-entry.Started)/oldGrow,0,1)
			entry.Started=cropNow-progress*grow
			entry.GrowAt=entry.Started+grow
			entry.ReadyAt=entry.GrowAt+ripen
		elseif cropNow<entry.ReadyAt then
			local progress=math.clamp((cropNow-entry.GrowAt)/oldRipen,0,1)
			entry.GrowAt=cropNow-progress*ripen
			entry.Started=entry.GrowAt-grow
			entry.ReadyAt=entry.GrowAt+ripen
		end
		renderCrop(runtime,tonumber(key),entry)
	end
end

updateGateCropRates=function(runtime,gateId,tier)
	local gateCrop=gateId and Catalog.Crops[gateId]
	if not gateCrop then return end
	for _,crop in Catalog.Crops do
		if crop.Id==gateId or crop.Category==gateCrop.Category or tier>=4 then updateCropRates(runtime,crop.Id) end
	end
end

local function newCrop(data,crop,now)
	local rank=data.HarvestBonuses[crop.Id]
	if crop.Id=="Wheat" and Tutorial.Step(data)<Tutorial.Complete then rank=0 end
	local grow,ripen=cropDurations(data,crop)
	return {Kind=crop.Id,Started=now,GrowAt=now+grow,ReadyAt=now+grow+ripen,Left=Catalog.Harvests(crop,rank),SantaSnowfallCursor=now}
end

local function regrow(entry,crop,now,data)
	entry.Left-=1
	local _,ripen=cropDurations(data,crop)
	entry.Started,entry.GrowAt,entry.ReadyAt=now,now,now+ripen
	entry.SantaSnowfallCursor=now
end

function Farms.Plant(p,targetId,rowHold)
	local runtime=active[p]
	local character=p.Character
	if not runtime or not character or p:GetAttribute("Teleporting") then return end
	local tool=character:FindFirstChildOfClass("Tool")
	local crop,kind=Catalog.Plantable(tool and tool:GetAttribute("FarmPlantable"))
	if not crop then return end
	local requiredRebirths=FarmRebirth.CropRequiredRebirths(crop,Config.FarmCropRebirthGates)
	if runtime.Data.Rebirths<requiredRebirths then
		return "Requires "..requiredRebirths.." rebirth"..(requiredRebirths==1 and "" or "s").."."
	end
	if crop.UnlockPrice and not runtime.Data.CropUnlocks[crop.Id] then return "Unlock "..crop.Produce.." first." end
	local stock=bunch(p,kind,crop.Id)
	if stock.Value<=0 then return end
	local tile=Plots.ActionTile(character,runtime.Folder,targetId)
	local id=tile and tile:GetAttribute("PlotId")
	local data=runtime.Data
	if not id or not Plots.Owns(data,id) then return "Stand on an owned plot on your farm." end
	local growLevel=crop.GrowLevel
	local plotLevel=Plots.Tiles[id].Level
	if growLevel and (plotLevel<growLevel.Min or plotLevel>growLevel.Max) then
		if growLevel.Min==growLevel.Max then return "This crop can only be planted on level "..growLevel.Min.."." end
		return "This crop can only be planted on levels "..growLevel.Min.."-"..growLevel.Max.."."
	end
	if runtime.RockAt[id] then return "Clear the rock first." end
	if not Tutorial.CanPlant(data,kind,crop.Id,crop.Category=="Grains" and not crop.Candy) then
		return "Follow the tutorial steps."
	end
	if data.TutorialGoal=="AdvancedFarming" and (not rowHold or rowHold~=runtime.RowHold or id~=Plots.FirstRowTile(Tutorial.AdvancedColumn(data))) then return end
	if runtime.Occupied[id] then return end
	local footprint=Plots.Footprint(id,crop.Category,crop.Footprint)
	if not footprint then return "Not enough space" end
	for _,index in footprint do
		if runtime.RockAt[index] then return "Clear the rocks first." end
		if runtime.Occupied[index] then return end
		if not Plots.Owns(data,index) then return "Not enough space" end
	end
	local cost=energyCost(runtime,"Plant",crop,#footprint)
	if tooTired(p,cost) then
		FarmEnergy.Blocked(p,"Plant")
		return tiredMessage.Plant
	end
	FarmEnergy.Farmed(p)
	if cost>0 then Sprint.SpendMining(p,cost) end
	stock.Value-=1
	local now=workspace:GetServerTimeNow()
	local entry=newCrop(data,crop,now)
	if crop.UnlockPrice and kind=="Seed" and takeLegacy(data,"LegacySeeds",crop.Id,1)>0 then entry.LegacyPrice=true end
	data.Crops[tostring(id)]=entry
	occupy(runtime,id,footprint)
	renderCrop(runtime,id,entry)
	Shared.FarmPlantFX:FireAllClients(Visual.Position(runtime,id))
	Quests.Record(p,"Plant",nil,1)
	if not crop.Candy then
		local event=({Grains="PlantGrains",Bushes="PlantBush",Saplings="PlantTree"})[crop.Category]
		if event then ExtraQuests.Record(data,event,1) end
		if crop.Category=="Grains" then
			ExtraQuests.Record(data,"PlantVariety",1,crop.Id)
			if kind=="Produce" then ExtraQuests.Record(data,"ReplantGrains",1) end
		end
	end
	Tutorial.Planted(data,kind,entry)
	local goalComplete=false
	if data.TutorialGoal=="AdvancedFarming" then
		Tutorial.AdvanceFarming(data)
	elseif Tutorial.BlocksFarmWork(data) then
		local grains=0
		for _,planted in data.Crops do
			local plant=Catalog.Crops[planted.Kind]
			if plant.Category=="Grains" and not plant.Candy then grains+=1 end
		end
		goalComplete=Tutorial.GoalPlanted(data,crop.Id,grains,stock.Value>0)
		if goalComplete then refreshFrontier(runtime) end
	end
	logTutorial(p,data)
	if crop.Id=="Barley" then FarmAnalytics.MarkTutorialCheckpoint(p,data,"BarleyPlanted") end
	setState(p,runtime)
	if goalComplete then task.spawn(require(script.Parent.ProfileStore).Save,p,false) end
end

-- Admin Farm view: every crop planted fresh in its own bed, ready to water, harvest and replant.
function Farms.FarmView(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	if not FarmView.Prepare(p,runtime.Folder) then return "Farm view is in use by another admin." end
	local data=runtime.Data
	data.AdminFarm=true
	-- Clear whatever is left of an earlier visit, then plant every bed.
	for key in data.Crops do
		local id=tonumber(key)
		local entry=data.Crops[key]
		local crop=id and Plots.AdminTiles[id] and Catalog.Crops[entry.Kind]
		if crop then
			for _,index in Plots.Footprint(id,crop.Category,crop.Footprint) or {id} do
				runtime.Occupied[index]=nil
				local tile=cell(runtime,index)
				tile:SetAttribute("PlantOccupied",nil)
				tile:SetAttribute("CropAnchor",nil)
				Market.WetPlot(tile,nil)
				paint(runtime,index,"Dirt")
			end
			if data.FarmerPlots[key] then assign(runtime,id,false) end
			data.Crops[key]=nil
			renderCrop(runtime,id,nil)
		end
	end
	local now=workspace:GetServerTimeNow()
	for _,row in FarmView.Layout().Rows do
		for _,bed in row.Beds do
			local crop,id=bed.Crop,bed.AnchorId
			local footprint=id and Plots.Footprint(id,crop.Category,crop.Footprint)
			if footprint then
				local entry=newCrop(data,crop,now)
				data.Crops[tostring(id)]=entry
				occupy(runtime,id,footprint)
				renderCrop(runtime,id,entry)
			end
		end
	end
	setState(p,runtime)
	FarmView.Teleport(p)
	return "Farm view: every crop is freshly planted."
end

function Farms.Plot(p,targetId)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	local tile=actionTile(runtime,p.Character,targetId)
	if not tile then return end
	local id=tile:GetAttribute("PlotId")
	local data=runtime.Data
	if not runtime.Terrace or not Plots.CanBuy(data,id,runtime.Terrace) then return end
	if Tutorial.BlocksFarmWork(data) and (data.TutorialGoal~="Plot" or Tutorial.GoalPhase(data)~="Buy" or runtime.RockAt[id]) then
		return "Follow the tutorial steps."
	end
	local price=runtime.PlotPrice
	local cash=p.leaderstats.Cash
	if cash.Value<price then return "You need more coins." end
	cash.Value-=price
	data.ExtraPlots[tostring(id)]=true
	local goalPurchase=Tutorial.GoalPurchased(data,"Plot",true)
	paint(runtime,id,"Dirt")
	refreshFrontier(runtime)
	setState(p,runtime)
	Quests.Record(p,"BuyPlot",nil,1)
	FarmAnalytics.MarkTutorialCheckpoint(p,data,"PlotBought")
	if goalPurchase then task.spawn(require(script.Parent.ProfileStore).Save,p,false) end
end

-- Stand beside a rock you own and clear it for Gems. A boulder needs every square under it.
function Farms.Clear(p,targetKey)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if not root or not p:GetAttribute("ProfileReady") then return end
	local rock
	if targetKey~=nil then
		if type(targetKey)~="string" or #targetKey>24 then return end
		local candidate=Layout.ByKey[targetKey]
		local centre=runtime.RockCentre[targetKey]
		if not candidate or not centre then return end
		local flat=Vector3.new(root.Position.X-centre.X,0,root.Position.Z-centre.Z).Magnitude-candidate.Size*4
		if flat>3.5 or math.abs(root.Position.Y-centre.Y)>14 then return end
		rock=candidate
	else
		local nearest
		for key,centre in runtime.RockCentre do
			local candidate=Layout.ByKey[key]
			local flat=Vector3.new(root.Position.X-centre.X,0,root.Position.Z-centre.Z).Magnitude-candidate.Size*4
			if flat<=3.5 and math.abs(root.Position.Y-centre.Y)<=14 and (not nearest or flat<nearest) then rock,nearest=candidate,flat end
		end
	end
	if not rock then return end
	local data=runtime.Data
	for _,id in rock.Cells do
		if not Plots.Owns(data,id) then
			return rock.Size>1 and "Buy every square under the boulder first." or "Buy this square first."
		end
	end
	local paid,reason=Economy.SpendGems(p,rock.Cost)
	if not paid then return reason end
	data.Cleared[rock.Key]=true
	runtime.RockCentre[rock.Key]=nil
	local model=runtime.Folder:FindFirstChild("Rock "..rock.Key)
	local centre=model and model.PrimaryPart and model.PrimaryPart.Position
	if model then
		Shared.FarmRockBreak:FireAllClients(Vector3.new(centre.X,Visual.Position(runtime,rock.Cells[1]).Y,centre.Z),RockVisuals.Pieces(model),rock.Size>1)
		model:Destroy()
	end
	for _,id in rock.Cells do
		runtime.RockAt[id]=nil
		local square=cell(runtime,id)
		square:SetAttribute("FarmRock",nil)
		square:SetAttribute("FarmRockCells",nil)
	end
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return rock.Size>1 and "Boulder cleared." or "Rock cleared."
end

function Farms.Harvest(p,targetId,rowHold)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	local tile=cropActionTile(runtime,p.Character,targetId)
	local id=tile and runtime.Occupied[tile:GetAttribute("PlotId")]
	if not id then return end
	local key=tostring(id)
	local data=runtime.Data
	local entry=data.Crops[key]
	local realNow=workspace:GetServerTimeNow()
	if not entry then return end
	local now=getCropTime(runtime,entry,realNow)
	if now<entry.ReadyAt then return end
	local crop=Catalog.Crops[entry.Kind]
	if not Tutorial.CanHarvest(data,crop.Id,crop.Category=="Grains" and not crop.Candy) then return "Follow the tutorial steps." end
	local advanced=data.TutorialGoal=="AdvancedFarming"
	if advanced and (not rowHold or rowHold~=runtime.RowHold or id~=Plots.FirstRowTile(Tutorial.AdvancedColumn(data))) then return end
	local yield=Catalog.Yield(crop,not crop.Candy and data.YieldBonuses[crop.Id] or nil)
	local harvestCount=crop.Gem and (crop.GemYield or yield) or yield
	local harvestSingular,harvestPlural=harvestNames(crop)
	local autoEquip=false
	-- Candy canes are a balance, not Bag items.
	if not crop.Candy and space(p)<yield then return "Not enough space in bag" end
	local cost=energyCost(runtime,"Harvest",crop)
	if tooTired(p,cost) then
		FarmEnergy.Blocked(p,"Harvest")
		return tiredMessage.Harvest
	end
	FarmEnergy.Farmed(p)
	if cost>0 then Sprint.SpendMining(p,cost) end
	local previousTier,currentTier=recordHarvest(data,crop,p)
	refreshGateTier(runtime,crop,previousTier,currentTier)
	local previousSnowTier,currentSnowTier=recordCandyCanes(data,crop,yield)
	refreshSnowGateTier(runtime,previousSnowTier,currentSnowTier)
	Visual.Harvest(runtime,id)
	if data.FarmerPlots[key] then assign(runtime,id,false) end
	if crop.Gem then
		local gems=crop.GemYield or yield
		p:SetAttribute("Gems",(p:GetAttribute("Gems") or 0)+gems)
		task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	elseif crop.Candy then
		p:SetAttribute("CandyCanes",(p:GetAttribute("CandyCanes") or 0)+yield)
		Shared.FarmCandyHarvest:FireClient(p,Visual.Position(runtime,id),yield)
		task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	else
		local stock=bunch(p,"Produce",crop.Id)
		autoEquip=HarvestRules.AutoEquip(crop,stock.Value,p:GetAttribute("ToolbeltSlots"))
		stock.Value+=yield
		if entry.LegacyPrice then addLegacy(data,"LegacyProduce",crop.Id,yield) end
	end
	if entry.Left==1 then
		for _,index in Plots.Footprint(id,crop.Category,crop.Footprint) do
			runtime.Occupied[index]=nil
			cell(runtime,index):SetAttribute("PlantOccupied",nil)
			cell(runtime,index):SetAttribute("CropAnchor",nil)
			Market.WetPlot(cell(runtime,index),nil)
			paint(runtime,index,"Dirt")
		end
		data.Crops[key]=nil
	else
		regrow(entry,crop,realNow,data)
	end
	renderCrop(runtime,id,data.Crops[key])
	Quests.Record(p,"Harvest",nil,1)
	if not crop.Candy then
		local event=({Grains="HarvestGrains",Bushes="HarvestBerries",Saplings="HarvestFruit"})[crop.Category]
		if event then ExtraQuests.Record(data,event,yield,crop.Id) end
		local action=({Grains="HarvestVariety",Bushes="HarvestBushes",Saplings="HarvestTrees"})[crop.Category]
		if action then ExtraQuests.Record(data,action,1,crop.Id) end
	end
	Tutorial.Harvested(data,entry)
	if advanced then
		Tutorial.AdvanceFarming(data)
		if data.TutorialGoalPrize then refreshFrontier(runtime) end
	else
		Tutorial.GoalHarvested(data,crop.Id)
	end
	logTutorial(p,data)
	farmHarvestNotice:FireClient(p,{CropId=crop.Id,Count=harvestCount,Singular=harvestSingular,Plural=harvestPlural})
	setState(p,runtime)
	if advanced and data.TutorialGoalPrize then task.spawn(require(script.Parent.ProfileStore).Save,p,false) end
	if data.TutorialGoal=="Barley" and bunch(p,"Seed","Barley").Value>0 then
		Farms.Equip(p,"Seed:Barley",true)
	elseif autoEquip then
		Farms.Equip(p,"Produce:"..crop.Id,true)
	end
end

function Farms.ClearCrop(p,targetId)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") then return end
	if Tutorial.Step(runtime.Data)<Tutorial.Complete or Tutorial.BlocksFarmWork(runtime.Data) then return "Follow the tutorial steps." end
	local character=p.Character
	local tool=character and character:FindFirstChildOfClass("Tool")
	local key=tool and tool:GetAttribute("FarmClearingTool")
	local definition=clearingTools[key]
	if not definition or (p:GetAttribute(key) or 0)<=0 then return end
	local tile=cropActionTile(runtime,character,targetId)
	local id=tile and runtime.Occupied[tile:GetAttribute("PlotId")]
	if not id then return end
	local cropKey=tostring(id)
	local data=runtime.Data
	local entry=data.Crops[cropKey]
	local crop=entry and Catalog.Crops[entry.Kind]
	if not crop then return end
	if definition.Kind=="Machete" and crop.Category~="Grains" and crop.Category~="Bushes" then return end
	if definition.Kind=="Axe" and crop.Category~="Saplings" then return end
	local uses=crop.Category=="Bushes" and 2 or 1
	local remaining=p:GetAttribute(key) or 0
	if remaining<uses then return "Your machete needs 2 uses to clear a bush." end
	if runtime.ReservedPlots[id] then return "Your farmer is working on that crop." end
	for _,index in Plots.Footprint(id,crop.Category,crop.Footprint) do
		if not Plots.Owns(data,index) then return "You need to own the whole crop field first." end
	end
	Visual.Clearing(runtime,id)
	if data.FarmerPlots[cropKey] then assign(runtime,id,false) end
	data.Crops[cropKey]=nil
	for _,index in Plots.Footprint(id,crop.Category,crop.Footprint) do
		runtime.Occupied[index]=nil
		local square=cell(runtime,index)
		square:SetAttribute("PlantOccupied",nil)
		square:SetAttribute("CropAnchor",nil)
		Market.WetPlot(square,nil)
		paint(runtime,index,"Dirt")
	end
	renderCrop(runtime,id,nil)
	p:SetAttribute(key,remaining-uses)
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return crop.Produce.." cleared."
end

function Farms.Take(p,id)
	local runtime=active[p]
	local drop=runtime and runtime.Data.Drops[id]
	local model=runtime and runtime.Drops[id]
	if not drop or not model or not visit(p,model,12) then return end
	local count=math.min(space(p),drop.Count)
	if count==0 then return "Your Bag is full." end
	p.FarmBag[drop.Key].Value+=count
	if drop.LegacyPrice then
		local crop,kind=Catalog.Item(drop.Key)
		if crop then addLegacy(runtime.Data,kind=="Seed" and "LegacySeeds" or "LegacyProduce",crop.Id,count) end
	end
	drop.Count-=count
	if drop.Count==0 then runtime.Data.Drops[id]=nil end
	Visual.Drop(runtime,id,runtime.Data.Drops[id])
	setState(p,runtime)
end

function Farms.Sell(p,id,quantity)
	local runtime=active[p]
	if not runtime or not Shop.Near(p,"SellShop") then return "Visit the Sell stall." end
	if id~="All" and (not Catalog.Crops[id] or not Rules.Integer(quantity,1e9) or quantity<1) then return end
	local data=runtime.Data
	if Tutorial.BlocksFarmWork(data) then return "Save your grain for the tutorial." end
	local protectWheat=Tutorial.Step(data)<Tutorial.Sell
	local tutorialSale=Tutorial.Step(data)==Tutorial.Sell
	local wheatHeld=bunch(p,"Produce","Wheat").Value
	local total,count,kinds=0,0,0
	local completed=false
	for cropId,crop in Catalog.Crops do
		if cropId=="Wheat" and protectWheat then continue end
		if tutorialSale and cropId~="Wheat" then continue end
		if id~="All" and id~=cropId then continue end
		local stock=bunch(p,"Produce",cropId)
		local amount=id=="All" and stock.Value or math.min(stock.Value,quantity)
		if tutorialSale and cropId=="Wheat" then amount=math.min(amount,1) end
		if amount<=0 then continue end
		stock.Value-=amount
		count+=amount
		kinds+=1
		if crop.Category=="Grains" and not crop.Candy then ExtraQuests.Record(data,"SellGrains",amount) end
		local price,legacy=FarmSale.Quote(data,crop,amount)
		if legacy>0 then takeLegacy(data,"LegacyProduce",cropId,legacy) end
		total+=price
		if Tutorial.Sold(data,cropId,amount) then completed=true end
	end
	if count==0 then
		if protectWheat and wheatHeld>0 then return "Keep your wheat for the tutorial." end
		return "Your Bag has no crops to sell."
	end
	ExtraQuests.Record(data,"MixedSale",kinds)
	local cash=p.leaderstats.Cash
	cash.Value=Catalog.Round(cash.Value+total)
	data.RebirthEarned+=total
	data.AllTimeEarned+=total
	FarmAnalytics.SyncEarnings(p,data.AllTimeEarned)
	p:SetAttribute("QuestSold",(p:GetAttribute("QuestSold") or 0)+count)
	if completed then
		logTutorial(p,data)
		refreshFrontier(runtime)
	end
	setState(p,runtime)
	if completed then task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end) end
	return "Sold "..count.." crops for ◉ "..Catalog.FormatCoins(total).."."
end

function Farms.ConfigureEntrance(p,id,slot)
	local runtime=active[p]
	local character=p.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not runtime or not root then return "Your farm entrance is unavailable." end
	slot=slot=="Second" and "Second" or "First"
	local data=runtime.Data
	if slot=="Second" and not data.SecondGateUnlocked then return "Unlock the second gate first." end
	local close=false
	if slot=="Second" then
		for _,spot in runtime.Folder:GetChildren() do
			if spot.Name:match("^Second gate spot ") and spot:IsA("BasePart") and (root.Position-spot.Position).Magnitude<=10 then close=true;break end
		end
	else
		for _,post in runtime.Folder:GetDescendants() do
			local base=post:IsA("BasePart") and post.Position-Vector3.yAxis*post.Size.Y/2
			if post.Name=="Gate post" and post:IsA("BasePart") and post.Parent.Name=="ActiveCropGate" and (root.Position-base).Magnitude<=10 then close=true;break end
		end
	end
	if not close then return slot=="Second" and "Stand beside the second gate." or "Stand beside your farm entrance." end
	local nextGate=id
	if id=="None" then nextGate=nil end
	if nextGate and nextGate~="SnowGate" then
		local crop=Catalog.Crops[nextGate]
		if not entranceCrop(crop) or Config.FarmEntranceGate.TierFor(data.HarvestCounts[nextGate] or 0,Config.FarmEntranceGate.RankFor(nextGate))<1 then
			local required=Config.FarmEntranceGate.ThresholdFor(Config.FarmEntranceGate.RankFor(nextGate),1)
			return "Harvest "..Catalog.FormatCoins(required).." "..(crop and crop.Produce or "crops").." to unlock this gate."
		end
	elseif nextGate=="SnowGate" and Config.FarmSnowGate.TierFor(data.CandyCanesEarned or 0)<1 then
		return "Earn 100 candy canes to unlock the Snow Gate."
	end
	local field=slot=="Second" and "SecondEntranceGate" or "EntranceGate"
	local otherField=slot=="Second" and "EntranceGate" or "SecondEntranceGate"
	local previous=data[field]
	if nextGate and data[otherField]==nextGate then return "That gate is already active at the other entrance." end
	if previous==nextGate then return nextGate and (nextGate=="SnowGate" and "Snow Gate is already active." or (Catalog.Crops[nextGate].Produce.." Gate is already active.")) or "This gate is already basic." end
	local hadSnowGate=snowGateActive(data)
	local previousTier=previous and previous~="SnowGate" and gateTier(data,previous) or 0
	data[field]=nextGate
	if previous and previous~="SnowGate" then updateGateCropRates(runtime,previous,previousTier) end
	if nextGate and nextGate~="SnowGate" then updateGateCropRates(runtime,nextGate,gateTier(data,nextGate)) end
	applyGateVisual(runtime,slot)
	if hadSnowGate~=snowGateActive(data) then
		for _,crop in Catalog.Order.Candy do if crop.Candy and not crop.Gem then updateCropRates(runtime,crop.Id) end end
	end
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return nextGate and (nextGate=="SnowGate" and "Snow Gate equipped." or (Catalog.Crops[nextGate].Produce.." Gate equipped.")) or "Basic gate equipped."
end

function Farms.UnlockSecondGate(p)
	local runtime=active[p]
	if not runtime then return "Your farm entrance is unavailable." end
	if runtime.Data.SecondGateUnlocked then return "Your second gate is already unlocked." end
	local near=false
	for _,spot in runtime.Folder:GetChildren() do
		if spot.Name:match("^Second gate spot ") and visit(p,spot,10) then near=true;break end
	end
	if not near then return "Stand beside a second gate spot." end
	local price=Config.FarmEntranceGate.SecondUnlockGemPrice
	local paid=Economy.SpendGems(p,price)
	if not paid then return "You need "..Catalog.FormatCoins(price).." Gems to unlock the second gate." end
	runtime.Data.SecondGateUnlocked=true
	applyGateVisual(runtime,"Second")
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return "Second gate unlocked permanently."
end

function Farms.Bonus(p,id,kind)
	local runtime=active[p]
	kind=kind==nil and "Price" or kind
	local timeKind=kind=="GrowTime" or kind=="HarvestTime"
	local prefix=timeKind and kind.."Bonus_" or Catalog.BonusAttributes[kind]
	local crop=Catalog.Crops[id]
	if not runtime or not crop or crop.Candy or not prefix then return end
	local data=runtime.Data
	local field=timeKind and (kind.."Bonuses") or Catalog.BonusFields[kind]
	local bonuses=data[field]
	local rank=bonuses[id] or 0
	local cap=timeKind and 10 or (FarmRebirth.BonusCap(kind,Config.RebirthRules) or Catalog.BonusCap(crop,kind))
	if rank>=cap then return (kind=="Yield" and "Extra Yield" or kind=="Price" and "Sell price" or kind).." is at its maximum." end
	local costKind=timeKind and "Time" or kind
	local price=FarmRebirth.BonusCost(rank,costKind,crop,Config.RebirthRules)
	if data.Tokens<price then return "You need more Rebirth Tokens." end
	data.Tokens-=price
	bonuses[id]=rank+1
	FarmAnalytics.SpendRebirthTokens(p,data,price,"Crop"..kind,crop.Category,crop.Id..":"..kind,rank+1)
	if timeKind then
		local globalRank=data[kind=="GrowTime" and "GlobalGrowSpeedRank" or "GlobalHarvestSpeedRank"]
		local reduction=(kind=="GrowTime" and crop.Grow or crop.Ripen)*.05/globalSpeedMultiplier(globalRank)
		local now=workspace:GetServerTimeNow()
		for key,entry in data.Crops do
			if entry.Kind==id then
				local cropNow=getCropTime(runtime,entry,now)
				if kind=="GrowTime" and cropNow<entry.GrowAt then
					entry.GrowAt-=reduction
					entry.ReadyAt-=reduction
				elseif kind=="HarvestTime" and cropNow<entry.ReadyAt then
					entry.ReadyAt-=reduction
				end
				renderCrop(runtime,tonumber(key),entry)
			end
		end
	elseif kind=="Harvest" and (id~="Wheat" or Tutorial.Step(data)>=Tutorial.Complete) then
		for key,entry in data.Crops do
			if entry.Kind==id then
				entry.Left+=1
				renderCrop(runtime,tonumber(key),entry)
			end
		end
	end
	p:SetAttribute(prefix..id,rank+1)
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return (kind=="Yield" and "Extra Yield" or kind=="Price" and "Sell price" or kind).." upgraded."
end

local function rebirthShopGate(data,category)
	local required=category=="Shops" and 5 or 10
	if (data.Rebirths or 0)<required then
		return category.." unlock at "..required.." rebirths."
	end
	return nil
end

function Farms.BuyGlobalSale(p)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	local locked=rebirthShopGate(data,"Shops")
	if locked then return locked end
	local rank=data.GlobalSaleRank
	if rank>=Catalog.GlobalSaleMaxRank then return "Maximum sale price bonus." end
	local cost=Catalog.GlobalSaleCost(rank)
	if data.Tokens<cost then return "You need more Rebirth Tokens." end
	data.Tokens-=cost
	data.GlobalSaleRank+=1
	FarmAnalytics.SpendRebirthTokens(p,data,cost,"GlobalSellBonus","Shops","GlobalSellBonus",rank+1)
	setState(p,runtime)
end

function Farms.BuyBuyStall(p)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	local locked=rebirthShopGate(data,"Shops")
	if locked then return locked end
	local rank=data.BuyStallRank
	if rank>=Catalog.GlobalSaleMaxRank then return "Maximum buy bonus." end
	local cost=Catalog.GlobalSaleCost(rank)
	if data.Tokens<cost then return "You need more Rebirth Tokens." end
	data.Tokens-=cost
	data.BuyStallRank+=1
	FarmAnalytics.SpendRebirthTokens(p,data,cost,"GlobalBuyBonus","Shops","GlobalBuyBonus",rank+1)
	setState(p,runtime)
end

function Farms.BuyStartingCoins(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	local data=runtime.Data
	local locked=rebirthShopGate(data,"Upgrades")
	if locked then return locked end
	local tuning=Config.RebirthStartingCoins
	local rank=data.StartingCoinsRank
	local maxRank=math.floor((tuning.Max-tuning.Base)/tuning.Increment)
	if rank>=maxRank then return "Starting coins are already at the maximum." end
	local cost=tuning.FirstCost*2^rank
	if data.Tokens<cost then return "You need more Rebirth Tokens." end
	data.Tokens-=cost
	data.StartingCoinsRank=rank+1
	FarmAnalytics.SpendRebirthTokens(p,data,cost,"StartingCoins","Upgrades","StartingCoins",rank+1)
	setState(p,runtime)
	return "Starting coins increased to "..(tuning.Base+(rank+1)*tuning.Increment).."."
end

function Farms.BuyGlobalCropSpeed(p,kind)
	local runtime=active[p]
	if not runtime or (kind~="Grow" and kind~="Harvest") then return end
	local data=runtime.Data
	local locked=rebirthShopGate(data,"Upgrades")
	if locked then return locked end
	local field="Global"..kind.."SpeedRank"
	local rank=data[field] or 0
	local tuning=Config.FarmGlobalCropSpeed
	if rank>=tuning.MaxRank then return kind.." speed is already at the maximum." end
	local cost=math.ceil(tuning.FirstCost*tuning.CostGrowth^rank)
	if data.Tokens<cost then return "You need more Rebirth Tokens." end
	data.Tokens-=cost
	local oldSpeed=globalSpeedMultiplier(rank)
	local newRank=rank+1
	local newSpeed=globalSpeedMultiplier(newRank)
	local ratio=oldSpeed/newSpeed
	data[field]=newRank
	FarmAnalytics.SpendRebirthTokens(p,data,cost,"Global"..kind.."Speed","Upgrades","Global"..kind.."Speed",newRank)
	local now=workspace:GetServerTimeNow()
	for key,entry in data.Crops do
		local crop=Catalog.Crops[entry.Kind]
		if not crop then continue end
		local cropNow=getCropTime(runtime,entry,now)
		if kind=="Grow" and cropNow<entry.GrowAt then
			local growRemaining=entry.GrowAt-cropNow
			local ripenRemaining=math.max(0,entry.ReadyAt-entry.GrowAt)
			entry.GrowAt=cropNow+growRemaining*ratio
			entry.ReadyAt=entry.GrowAt+ripenRemaining
		elseif kind=="Harvest" and cropNow<entry.ReadyAt then
			local growRemaining=math.max(0,entry.GrowAt-cropNow)
			local ripenStart=math.max(cropNow,entry.GrowAt)
			local ripenRemaining=math.max(0,entry.ReadyAt-ripenStart)
			entry.ReadyAt=cropNow+growRemaining+ripenRemaining*ratio
		end
		renderCrop(runtime,tonumber(key),entry)
	end
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return kind.." speed increased to "..newRank.."%."
end

function Farms.BuyFarmer(p,id)
	local runtime=active[p]
	local offer=FarmerCatalog.ById[id]
	if not runtime or not offer or not Shop.Near(p,"FarmersShop") then return end
	local data=runtime.Data
	if data.Rebirths<1 then return "Rebirth once to unlock Farmers." end
	local requiredRebirths=offer.RequiredRebirths or 0
	if data.Rebirths<requiredRebirths then return "Requires "..requiredRebirths.." rebirths." end
	if FarmerCatalog.Count(data.Farmers)>=1+data.FarmerRank then return "You need an open farmer slot." end
	local hired=data.Farmers[id] or 0
	local price=FarmerCatalog.HireCost(offer,hired,data.FarmerUpgrades.Discount)
	local cash=p.leaderstats.Cash
	if cash.Value<price then return "You need more coins." end
	local firstFarmer=FarmerCatalog.Count(data.Farmers)==0
	cash.Value-=price
	data.Farmers[id]=hired+1
	if firstFarmer then runtime.NextSalaryAt=workspace:GetServerTimeNow()+FarmerCatalog.SalaryPeriod end
	Workers.InvalidateRoster(runtime)
	if firstFarmer then runtime.ScheduleSalary(runtime.NextSalaryAt) end
	runtime.ScheduleWake(workspace:GetServerTimeNow())
	setState(p,runtime)
	local inLesson=data.TutorialGoal=="Farmers"
	if inLesson then task.spawn(require(script.Parent.ProfileStore).Save,p,false) end
	return offer.Name.." hired.",firstFarmer and not inLesson
end

function Farms.FireFarmer(p,id)
	local runtime=active[p]
	local offer=FarmerCatalog.ById[id]
	if not runtime or not offer or not Shop.Near(p,"FarmersShop") then return end
	local data=runtime.Data
	local hired=data.Farmers[id]
	if not hired then return end
	local worker=FarmerCatalog.WorkerKey(id,hired)
	data.Farmers[id]=hired>1 and hired-1 or nil
	if data.FarmerSales[worker] and farmerSell then farmerSell(runtime,worker,true) end
	Workers.Remove(runtime,worker)
	Workers.InvalidateRoster(runtime)
	runtime.ScheduleWake(workspace:GetServerTimeNow())
	if FarmerCatalog.Count(data.Farmers)==0 then
		runtime.NextSalaryAt=nil
		runtime.FarmerStrike=false
		p:SetAttribute("FarmerSalaryDueAt",nil)
		runtime.ScheduleSalary(nil)
	end
	ExtraQuests.Record(data,"FireFarmer",1)
	setState(p,runtime)
	return offer.Name.." fired."
end

function Farms.BuyFarmerSlot(p)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	if data.Rebirths<1 then return "Rebirth once to unlock Farmers." end
	if data.FarmerRank>=FarmerCatalog.MaxRank then return "Maximum active farmers." end
	local cost=FarmerCatalog.SlotCost(data.FarmerRank)
	if data.Tokens<cost then return "You need more Rebirth Tokens." end
	data.Tokens-=cost
	data.FarmerRank+=1
	Workers.InvalidateRoster(runtime)
	runtime.ScheduleWake(workspace:GetServerTimeNow())
	FarmAnalytics.SpendRebirthTokens(p,data,cost,"FarmerSlots","Farmers","FarmerSlots",data.FarmerRank)
	setState(p,runtime)
	return "You can now have "..(1+data.FarmerRank).." active farmers."
end

function Farms.SetFarmerPreference(p,preference)
	local runtime=active[p]
	if not runtime or p:GetAttribute("AdminEnabled")~=true or p:GetAttribute("ProfileReady")~=true
		or runtime.Data.Rebirths<1 or not Shop.Near(p,"FarmersShop")
		or not FarmerCropPriority.IsPreference(preference) then return end
	local data=runtime.Data
	if data.FarmerPreference==preference then return end
	data.FarmerPreference=preference
	setState(p,runtime)
	runtime.ScheduleWake(workspace:GetServerTimeNow())
	return preference=="FirstReady" and "Farmers will choose the first ready crop." or "Farmers will choose the highest-value crop.",true
end

function Farms.BuyFarmerUpgrade(p,id,kind)
	local runtime=active[p]
	local offer=FarmerCatalog.ById[id]
	if not runtime or not offer or not ({Salary=true,Discount=true,Bag=true})[kind] then return end
	local data=runtime.Data
	if data.Rebirths<1 then return "Rebirth once to unlock Farmers." end
	local ranks=data.FarmerUpgrades[kind]
	local rank=ranks[id] or 0
	local cost=FarmerCatalog.UpgradeCost(offer,kind,rank)
	if not cost then return "This upgrade is at maximum." end
	if data.Tokens<cost then return "You need more Rebirth Tokens." end
	data.Tokens-=cost
	ranks[id]=rank+1
	FarmAnalytics.SpendRebirthTokens(p,data,cost,"Farmer"..kind,"Farmers",id,rank+1)
	setState(p,runtime)
	return offer.Name.." upgraded.",true
end

function Farms.ActivateChristmasLights(p,id)
	local runtime=active[p]
	local definition=Config.ChristmasLights[id]
	if not runtime or not definition then return false end
	if (runtime.Data.ChristmasLightsUntil or 0)>workspace:GetServerTimeNow() then
		return false,"You already have lights."
	end
	runtime.Data.ChristmasLights=id
	runtime.Data.ChristmasLightsUntil=workspace:GetServerTimeNow()+definition.Duration
	setState(p,runtime)
	return true
end

function Farms.AssignFarmer(p,targetId,desiredState)
	local runtime=active[p]
	if not runtime or p:GetAttribute("Teleporting") or type(desiredState)~="boolean" then return end
	local data=runtime.Data
	if data.Rebirths<1 or not next(data.Farmers) then return end
	local tile=Plots.ActionTile(p.Character,runtime.Folder,targetId)
	if not tile then return end
	local id=tile:GetAttribute("CropAnchor") or tile:GetAttribute("PlotId")
	local key=tostring(id)
	local entry=data.Crops[key]
	local crop=entry and Catalog.Crops[entry.Kind]
	if not farmerCrop(crop) then return end
	if (data.FarmerPlots[key]==true)==desiredState then return end
	assign(runtime,id,desiredState)
	setState(p,runtime)
	if data.TutorialGoal=="Farmers" then task.spawn(require(script.Parent.ProfileStore).Save,p,false) end
end

local function nextFarmerPlot(runtime,now,workerId,origin)
	local ready={}
	local prices={}
	-- Keep the heap ordered by ripening time for wake scheduling, but inspect all
	-- ripe assignments so crop tier can decide which plot gets sent to a worker.
	for _,node in table.clone(runtime.FarmerCropQueue.Heap) do
		local id=node.Key
		local entry=runtime.Data.Crops[tostring(id)]
		local crop=entry and Catalog.Crops[entry.Kind]
		local readyAt=entry and getRealCropTime(runtime,entry,entry.ReadyAt)
		if runtime.Data.FarmerPlots[tostring(id)]~=true or not farmerCrop(crop) or runtime.ReservedPlots[id] then
			runtime.FarmerCropQueue:Remove(id)
		elseif readyAt~=node.At then
			runtime.FarmerCropQueue:Set(id,readyAt,{Id=id,ReadyAt=readyAt})
		elseif readyAt<=now then
			local value=0
			if not crop.Candy and runtime.Data.FarmerPreference~="FirstReady" then
				local count=Catalog.Yield(crop,runtime.Data.YieldBonuses[crop.Id])
				if crop.Category=="Grains" and entry.Left<=1 then count-=1 end
				local unitPrice=prices[crop.Id]
				if not unitPrice then
					unitPrice=FarmRebirth.UnitPrice(crop,runtime.Data.Bonuses[crop.Id],Config.RebirthRules)
					unitPrice*=gateMultiplier(runtime.Data,crop,"Sell")
					prices[crop.Id]=unitPrice
				end
				value=count*unitPrice
			end
			table.insert(ready,{Id=id,At=readyAt,Crop=crop,Value=value})
		end
	end
	local selected
	if origin then
		local distance=math.huge
		for _,candidate in ready do
			local delta=Visual.Position(runtime,candidate.Id)-origin
			local d=delta:Dot(delta)
			if d<distance or d==distance and (not selected or candidate.Id<selected.Id) then
				selected,distance=candidate,d
			end
		end
	else
		selected=FarmerCropPriority.Select(ready,runtime.Data.FarmerPreference)
	end
	if not selected then
		refreshCropWake(runtime)
		return nil
	end
	runtime.FarmerCropQueue:Remove(selected.Id)
	runtime.ReservedPlots[selected.Id]=workerId
	refreshCropWake(runtime)
	return selected.Id
end

local function farmerTargetValid(runtime,id,now)
	local key=tostring(id)
	local data=runtime.Data
	local entry=data.Crops[key]
	local crop=entry and Catalog.Crops[entry.Kind]
	return data.FarmerPlots[key]==true and farmerCrop(crop) and entry.ReadyAt<=getCropTime(runtime,entry,now)
end

local function farmerHarvest(runtime,farmerId,id,now)
	local data=runtime.Data
	local key=tostring(id)
	local entry=data.Crops[key]
	local crop=entry and Catalog.Crops[entry.Kind]
	local sale=data.FarmerSales[farmerId]
	local worker=runtime.Workers[farmerId]
	if not worker or not data.FarmerPlots[key] or not farmerCrop(crop) or entry.ReadyAt>getCropTime(runtime,entry,now) then return end
	if sale and 1+#(sale.Extra or {})>=FarmerCatalog.BagSize(data.FarmerUpgrades.Bag,worker.Definition.Id) then return end
	local previousTier,currentTier=recordHarvest(data,crop,runtime.Owner)
	refreshGateTier(runtime,crop,previousTier,currentTier)
	Visual.Harvest(runtime,id)
	local count=Catalog.Yield(crop,data.YieldBonuses[crop.Id])
	if entry.Left>1 then
		regrow(entry,crop,now,data)
	elseif crop.Category=="Grains" and not crop.Candy then
		-- Reserve one grain for the next planting only after the last harvest.
		count-=1
		local nextCrop=newCrop(data,crop,now)
		nextCrop.WetAt,nextCrop.WetSource=entry.WetAt,entry.WetSource
		data.Crops[key]=nextCrop
	else
		for _,index in Plots.Footprint(id,crop.Category,crop.Footprint) do
			runtime.Occupied[index]=nil
			cell(runtime,index):SetAttribute("PlantOccupied",nil)
			cell(runtime,index):SetAttribute("CropAnchor",nil)
			Market.WetPlot(cell(runtime,index),nil)
			paint(runtime,index,"Dirt")
		end
		data.Crops[key]=nil
		assign(runtime,id,false)
		farmerDepleted:FireClient(runtime.Owner,crop.Name)
	end
	local load={Crop=crop.Id,Count=count,LegacyPrice=entry.LegacyPrice==true}
	if sale then
		sale.Extra=sale.Extra or {}
		table.insert(sale.Extra,load)
	else data.FarmerSales[farmerId]=load end
	renderCrop(runtime,id,data.Crops[key])
	setState(runtime.Owner,runtime)
	return true
end

farmerSell=function(runtime,farmerId,dismissed)
	local data=runtime.Data
	local sale=data.FarmerSales[farmerId]
	if not sale then return end
	local loads={sale}
	for _,extra in sale.Extra or {} do table.insert(loads,extra) end
	data.FarmerSales[farmerId]=nil
	local p=runtime.Owner
	local saveCandy=false
	local items,byCrop={},{}
	local totalCoins,totalCandy=0,0
	for _,load in loads do
		local crop=Catalog.Crops[load.Crop]
		if not crop then continue end
		local count=load.Count
		if count>0 and not crop.Candy then
			if not byCrop[load.Crop] then
				byCrop[load.Crop]={Id=load.Crop,Count=0}
				table.insert(items,byCrop[load.Crop])
			end
			byCrop[load.Crop].Count+=count
		end
		if crop.Candy then
			local previousTier,currentTier=recordCandyCanes(data,crop,count)
			refreshSnowGateTier(runtime,previousTier,currentTier)
			p:SetAttribute("CandyCanes",math.min(1e15,(p:GetAttribute("CandyCanes") or 0)+count))
			totalCandy+=count
			saveCandy=true
		else
			local unitPrice
			if load.LegacyPrice and crop.UnlockPrice then unitPrice=FarmSale.LegacyUnitPrice(data,crop)
			else
				unitPrice=FarmRebirth.UnitPrice(crop,data.Bonuses[crop.Id],Config.RebirthRules)
				unitPrice*=gateMultiplier(data,crop,"Sell")
			end
			local coins=count*unitPrice
			totalCoins+=coins
			p.leaderstats.Cash.Value+=coins
			data.RebirthEarned+=coins
			data.AllTimeEarned+=coins
			p:SetAttribute("QuestSold",(p:GetAttribute("QuestSold") or 0)+count)
		end
	end
	for _,item in items do
		local singular,plural=harvestNames(Catalog.Crops[item.Id])
		item.Name=item.Count==1 and singular or plural
	end
	if #items>0 then farmerSale:FireClient(p,items,totalCoins,totalCandy) end
	if #items==0 and totalCandy>0 then farmerSale:FireClient(p,items,totalCoins,totalCandy) end
	local lessonCompleted=false
	if not dismissed and (#items>0 or totalCandy>0) then
		ExtraQuests.Record(data,"FarmerSales",1)
		lessonCompleted=Tutorial.FarmerSold(data)
	end
	FarmAnalytics.SyncEarnings(p,data.AllTimeEarned)
	setState(p,runtime)
	if saveCandy or lessonCompleted then task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end) end
	return true
end

local function chargeFarmerSalary(p,runtime,now)
	local data=runtime.Data
	local salary=FarmerCatalog.TotalSalary(data.Farmers,data.FarmerUpgrades.Salary)
	if salary<=0 then
		runtime.NextSalaryAt=nil
		runtime.FarmerStrike=false
		p:SetAttribute("FarmerSalaryDueAt",nil)
		p:SetAttribute("FarmersOnStrike",false)
		return false
	end
	if not runtime.FarmerStrike and not runtime.NextSalaryAt then
		runtime.NextSalaryAt=now+FarmerCatalog.SalaryPeriod
		p:SetAttribute("FarmerSalaryDueAt",runtime.NextSalaryAt)
	end
	if not runtime.FarmerStrike and now<runtime.NextSalaryAt then return false end
	local cash=p.leaderstats.Cash
	if cash.Value<salary then
		runtime.NextSalaryAt=nil
		runtime.ScheduleSalary(nil)
		p:SetAttribute("FarmerSalaryDueAt",nil)
		runtime.FarmerStrike=true
		p:SetAttribute("FarmersOnStrike",true)
		return true
	end
	cash.Value-=salary
	runtime.NextSalaryAt=now+FarmerCatalog.SalaryPeriod
	runtime.ScheduleSalary(runtime.NextSalaryAt)
	p:SetAttribute("FarmerSalaryDueAt",runtime.NextSalaryAt)
	if runtime.FarmerStrike then
		runtime.FarmerStrike=false
		p:SetAttribute("FarmersOnStrike",false)
	end
	farmerSalary:FireClient(p,"Paid",salary)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return false
end

function Farms.StartWorkers()
	if workerEventsStarted then return end
	workerEventsStarted=true
	-- Keep a recent departure estimate in autosaves if a server closes unexpectedly.
	task.spawn(function()
		while task.wait(15) do
			local now=workspace:GetServerTimeNow()
			for player,runtime in active do
				if player:GetAttribute("ProfileReady")==true then runtime.Data.LastFarmSeenAt=now end
			end
		end
	end)
	game:GetService("RunService").Heartbeat:Connect(function()
		local now=workspace:GetServerTimeNow()
		local processed=0
		local instrument=FarmerPerformance.Debug.Enabled
		local started=instrument and os.clock()
		if instrument then debug.profilebegin("FarmWorkerScheduler") end
		while processed<FarmerPerformance.Server.MaxDueEventsPerHeartbeat do
			local event=WorkerEvents:PopDue(now)
			if not event then break end
			processed+=1
			local runtime=event.Value.Runtime
			local p=runtime and runtime.Owner
			if not p or active[p]~=runtime then continue end
			if not p:GetAttribute("ProfileReady") then
				WorkerEvents:Set(event.Key,now+.5,event.Value)
				continue
			end
			runtime.BatchState=true
			local ok,problem=pcall(function()
				if event.Value.Kind=="Arrival" then
					workerEventMetrics.Arrivals+=1
					Workers.Arrive(runtime,event.Value.FarmerId,event.Value.Revision,now,farmerHarvest,farmerSell,farmerTargetValid)
					scheduleWake(runtime,now)
				elseif event.Value.Kind=="Pause" then
					scheduleWake(runtime,now)
				elseif event.Value.Kind=="Wake" then
					workerEventMetrics.Wakes+=1
					if next(runtime.Data.Farmers) then Workers.Wake(runtime,now,nextFarmerPlot,farmerHarvest,farmerSell,farmerTargetValid) end
				elseif event.Value.Kind=="Salary" then
					local striking=chargeFarmerSalary(p,runtime,now)
					if next(runtime.Data.Farmers) then
						Workers.Wake(runtime,now,nextFarmerPlot,farmerHarvest,farmerSell,farmerTargetValid)
						if not striking and runtime.NextSalaryAt then runtime.ScheduleSalary(runtime.NextSalaryAt) end
					end
				end
			end)
			runtime.BatchState=false
			if runtime.StateDirty then runtime.StateDirty=false;setState(p,runtime) end
			if not ok then warn("Farm worker event failed: "..tostring(problem)) end
		end
		workerEventMetrics.Processed+=processed
		if instrument then workerEventMetrics.LastStepSeconds=os.clock()-started end
		workerEventMetrics.PeakQueue=math.max(workerEventMetrics.PeakQueue,WorkerEvents:Size())
		if instrument then debug.profileend() end
	end)
end

function Farms.GetFarmerMetrics()
	local metrics={Farmers=0,Active=0,Travelling=0,Idle=0,ReservedPlots=0,CropQueueEntries=0,
		ScheduledEvents=WorkerEvents:Size(),CompletedEvents=workerEventMetrics.Processed,Arrivals=workerEventMetrics.Arrivals,
		JourneyUpdates=workerEventMetrics.JourneyUpdates,Wakes=workerEventMetrics.Wakes,PeakEvents=workerEventMetrics.PeakQueue,
		LastSchedulerSeconds=workerEventMetrics.LastStepSeconds,RaycastsPerSecond=0,ContinuousJourneyUpdatesPerSecond=0,
		RouteCacheHits=0,RouteCacheMisses=0}
	for _,runtime in active do
		metrics.Farmers+=FarmerCatalog.Count(runtime.Data.Farmers)
		metrics.CropQueueEntries+=runtime.FarmerCropQueue:Size()
		for _ in runtime.ReservedPlots do metrics.ReservedPlots+=1 end
		for _,worker in runtime.Workers do
			metrics.Active+=1
			if worker.Journey then metrics.Travelling+=1 else metrics.Idle+=1 end
		end
		metrics.RouteCacheHits+=(runtime.RouteCacheHits or 0)
		metrics.RouteCacheMisses+=(runtime.RouteCacheMisses or 0)
	end
	local ok,kb=pcall(gcinfo)
	if ok then metrics.MemoryKB=kb end
	return metrics
end

function Farms.GrantRebirth(p,rebirths,tokens)
	local runtime=active[p]
	if not runtime then return false end
	local data=runtime.Data
	data.Rebirths=math.min(1e9,data.Rebirths+rebirths)
	data.Tokens+=tokens
	setState(p,runtime)
	return true
end

function Farms.SetAdminRebirth(p,level,tokens)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	if not Rules.Integer(level,1e9) then return "Rebirth level must be 0 to 1,000,000,000." end
	if not Rules.Integer(tokens,9007199254740991) then return "Enter a valid whole token balance." end
	runtime.Data.Rebirths=level
	runtime.Data.Tokens=tokens
	setState(p,runtime)
	return "Rebirth values applied.",true
end

function Farms.SetAdminEarnings(p,allTime,current,coins)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	-- The earnings leaderboard scores in hundredths of a coin.
	if not Rules.Integer(allTime,math.huge) or allTime*100==math.huge or not Rules.Integer(current,math.huge) then
		return "Enter valid whole earnings amounts."
	end
	if current>allTime then return "Current earnings cannot exceed all-time earnings." end
	if not Rules.Integer(coins,Config.CashMax) then return "Enter a coin balance within the wallet limit." end
	runtime.Data.AllTimeEarned=allTime
	runtime.Data.RebirthEarned=current
	p.leaderstats.Cash.Value=coins
	setState(p,runtime)
	return "Earnings and coins applied.",true
end

function Farms.GrantAdminEarnings(p,amount)
	local runtime=active[p]
	if not runtime or not Rules.Integer(amount,Config.CashMax) then return false end
	local leaderstats=p:FindFirstChild("leaderstats")
	local cash=leaderstats and leaderstats:FindFirstChild("Cash")
	if not cash then return false end
	cash.Value+=amount
	runtime.Data.RebirthEarned+=amount
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return true
end

function Farms.AdvanceFarmGateStar(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	local crops={}
	for _,category in {"Grains","Bushes","Saplings"} do
		for _,crop in Catalog.Order[category] do
			if entranceCrop(crop) then table.insert(crops,crop) end
		end
	end
	local data=runtime.Data
	local commonTier=0
	for tier,entry in Config.FarmEntranceGate.Tiers do
		local allReached=true
		for _,crop in crops do
			if (data.HarvestCounts[crop.Id] or 0)<entry.Harvests then allReached=false;break end
		end
		if not allReached then break end
		commonTier=tier
	end
	local nextTier=Config.FarmEntranceGate.Tiers[commonTier+1]
	if not nextTier then return "Every crop gate has five stars." end
	for _,crop in crops do
		data.HarvestCounts[crop.Id]=math.max(data.HarvestCounts[crop.Id] or 0,nextTier.Harvests)
	end
	for _,slot in {"First","Second"} do
		local id
		if slot=="First" then id=data.EntranceGate else id=data.SecondEntranceGate end
		local crop=Catalog.Crops[id]
		if crop then applyGateVisual(runtime,slot);updateGateCropRates(runtime,crop.Id,gateTier(data,crop.Id)) end
	end
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return "Every crop now has at least "..Catalog.FormatCoins(nextTier.Harvests).." harvests."
end

function Farms.BuyLedge(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	local data=runtime.Data
	local terrace=Plots.ActiveTerrace(data)
	if not terrace then return "You already own every ledge." end
	local bought=0
	for _,id in Plots.Terraces[terrace] do
		if not Plots.Owns(data,id) then
			data.ExtraPlots[tostring(id)]=true
			paint(runtime,id,"Dirt")
			bought+=1
		end
	end
	refreshFrontier(runtime)
	setState(p,runtime)
	return "Bought ledge "..terrace.." ("..bought..(bought==1 and " tile)." or " tiles).")
end

function Farms.Warp(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	local now=workspace:GetServerTimeNow()
	local advanced=0
	for key,entry in runtime.Data.Crops do
		local cropNow=getCropTime(runtime,entry,now)
		if cropNow<entry.GrowAt then
			local crop=Catalog.Crops[entry.Kind]
			entry.Started,entry.GrowAt,entry.ReadyAt=cropNow-crop.Grow,cropNow,cropNow+crop.Ripen
		elseif cropNow<entry.ReadyAt then
			entry.ReadyAt=cropNow
		else
			continue
		end
		renderCrop(runtime,tonumber(key),entry)
		advanced+=1
	end
	if advanced==0 then return "No crops to warp." end
	setState(p,runtime)
	return "Warped "..advanced..(advanced==1 and " crop." or " crops.")
end

local tutorialDeliveries={Barley={Attribute="WateringCanUses",Amount=cans.WateringCanUses.Uses},
	Upgrades={Attribute="SuperBoosts",Amount=1},AdvancedFarming={Attribute="EnergyFudge",Amount=3,Slots=3},Farmers={Attribute="SuperBoosts",Amount=1}}

local function deliverTutorialItem(p,data,goal)
	local key="TutorialPending"..goal
	local delivery=tutorialDeliveries[goal]
	if data[key]~=true or space(p)<(delivery.Slots or 1) then return false end
	data[key]=nil
	p:SetAttribute(delivery.Attribute,(p:GetAttribute(delivery.Attribute) or 0)+delivery.Amount)
	return true
end

function Farms.DeliverTutorialItems(p)
	local runtime=active[p]
	if not runtime or not p:GetAttribute("ProfileReady") then return end
	local data=runtime.Data
	local hasDelivery=false
	local free=space(p)
	for goal,delivery in tutorialDeliveries do
		if data["TutorialPending"..goal]==true and free>=(delivery.Slots or 1) then hasDelivery=true;break end
	end
	if not hasDelivery then return end
	require(script.Parent.ProfileStore).GrantReward(p,function()
		if active[p]~=runtime or runtime.Data~=data then return false end
		local delivered=false
		for goal in tutorialDeliveries do
			if deliverTutorialItem(p,data,goal) then delivered=true end
		end
		return delivered
	end)
end

function Farms.CollectTutorialCoins(p)
	local runtime=active[p]
	if not runtime or (not Tutorial.CoinReward(runtime.Data) and not Tutorial.ItemPrizes[runtime.Data.TutorialGoalPrize]) then return end
	local amount
	local notice
	require(script.Parent.ProfileStore).GrantReward(p,function()
		if active[p]~=runtime then return false end
		local data=runtime.Data
		local goal=data.TutorialGoalPrize
		local item=Tutorial.ClaimItem(data)
		if item then
			if goal=="Energy" then
				p:SetAttribute("PendingEnergyDrinks",(p:GetAttribute("PendingEnergyDrinks") or 0)+1)
				require(script.Parent.DrinkTools).Deliver(p,{EnergyDrinks=1})
				if (p:GetAttribute("PendingEnergyDrinks") or 0)>0 then notice="Pick up your Energy Drink at Items when you have Bag space." end
			else
				data["TutorialPending"..goal]=true
				if not deliverTutorialItem(p,data,goal) then notice="Your prize will arrive when you have Bag space." end
			end
			setState(p,runtime)
			return true
		end
		local finishingWheat=runtime.Data.Tutorial==Tutorial.CollectFinal
		amount=Tutorial.ClaimCoins(runtime.Data)
		if not amount then return false end
		local cash=p.leaderstats.Cash
		cash.Value=Catalog.Round(cash.Value+amount)
		if finishingWheat then refreshFrontier(runtime) end
		logTutorial(p,runtime.Data)
		setState(p,runtime)
		p:SetAttribute("FarmTutorialCoinAmount",amount)
		p:SetAttribute("FarmTutorialCoinSequence",(p:GetAttribute("FarmTutorialCoinSequence") or 0)+1)
		return true
	end)
	return notice
end

function Farms.SelectTutorialGoal(p,goal)
	local runtime=active[p]
	if runtime and (goal=="Energy" or goal=="Upgrades") then
		if goal=="Energy" and space(p)<1 then return "Free one Bag space before starting Energy and recovery." end
		require(script.Parent.ProfileStore).GrantReward(p,function()
			if active[p]~=runtime or goal=="Energy" and space(p)<1
				or not Tutorial.SelectGoal(runtime.Data,goal,Progression.Level(p,"Run")>0) then return false end
			local cash=p.leaderstats.Cash
			if goal=="Energy" then
				local energy,exhausted=Sprint.Balance(p)
				cash.Value+=Config.Bread.Price
				if energy>50 then Sprint.Reset(p,50,exhausted) end
			else
				cash.Value+=Progression.UpgradeQuote(p,"Run").Cash
				runtime.TutorialRunSample=nil
				runtime.TutorialRunDistance=0
			end
			refreshFrontier(runtime)
			setState(p,runtime)
			return true
		end)
		return
	end
	if not runtime or not p:GetAttribute("ProfileReady") then return end
	local requirements
	if goal=="AdvancedFarming" then
		requirements={Coins=p.leaderstats.Cash.Value,ClearTiles=clearFirstRowTiles(runtime),BagSpace=space(p)}
	elseif goal=="Farmers" then
		local data=runtime.Data
		local price=FarmerCatalog.HireCost(FarmerCatalog.ById.Hand,0,data.FarmerUpgrades.Discount)
		requirements={Rebirths=data.Rebirths,FarmerReady=(next(data.Farmers) or p.leaderstats.Cash.Value>=price) and 1 or 0}
	end
	if not Tutorial.MeetsRequirements(goal,requirements) then return "Check the tutorial requirements." end
	if (goal=="Plot" and Tutorial.GoalPhase(runtime.Data,goal)=="Buy" and not runtime.PlotPrice)
		or not Tutorial.SelectGoal(runtime.Data,goal,nil,requirements) then return end
	local data=runtime.Data
	if (goal=="Plot" or goal=="Barley") and Tutorial.GoalPhase(data)=="Buy" then
		local price=goal=="Plot" and runtime.PlotPrice or Catalog.BuyPrice(Catalog.Crops.Barley,data.BuyStallRank)
		local cash=p.leaderstats.Cash
		cash.Value=math.max(cash.Value,price)
	end
	if goal=="Plot" and Tutorial.GoalPhase(data)=="Plant" then
		local crop=Catalog.Crops[data.TutorialPlotGrain]
		if not crop or bunch(p,"Produce",crop.Id).Value==0 then
			data.TutorialPlotPhase="Harvest"
			data.TutorialPlotGrain=nil
		end
	end
	refreshFrontier(runtime)
	setState(p,runtime)
	task.spawn(require(script.Parent.ProfileStore).Save,p,false)
end

function Farms.SkipBasicTutorials(p)
	local runtime=active[p]
	if not runtime or not Tutorial.SkipBasics(runtime.Data) then return end
	refreshFrontier(runtime)
	setState(p,runtime)
	task.spawn(require(script.Parent.ProfileStore).Save,p,false)
end

function Farms.TutorialHold(p,phase)
	local runtime=active[p]
	if not runtime or runtime.Data.TutorialGoal~="AdvancedFarming" then return end
	if phase==false then
		if runtime.RowHold then
			stopRow(p,runtime)
			Shared.ShopRequest:FireClient(p,"FarmTutorialRowReleased")
		end
	elseif (phase=="Plant" or phase=="Harvest") and phase==Tutorial.GoalPhase(runtime.Data) and not runtime.RowHold then
		runtime.RowHold={Phase=phase,Count=0}
	end
end

function Farms.WorkTutorialRow(p,id)
	local runtime=active[p]
	local hold=runtime and runtime.RowHold
	if not hold or p:GetAttribute("Teleporting") then return end
	local data=runtime.Data
	local column=Tutorial.RowColumn(hold.Phase,hold.Count)
	if not column or id~=Plots.FirstRowTile(column) or not Plots.ActionTile(p.Character,runtime.Folder,id) then return end
	local step=Tutorial.RowStep(data,hold,column)
	if not step then return end
	local before=data.TutorialAdvancedFarmingProgress
	local message
	if step=="Plant" then
		message=Farms.Plant(p,id,hold)
	elseif step=="Harvest" then
		message=Farms.Harvest(p,id,hold)
	end
	-- A retry walks over finished tiles without touching the crop or inventory.
	if runtime.RowHold==hold and (step=="Retrace" or data.TutorialAdvancedFarmingProgress~=before) then
		hold.Count+=1
		p:SetAttribute("FarmTutorialRowCount",hold.Count)
	end
	return message
end

function Farms.CancelTutorialGoal(p)
	local runtime=active[p]
	if not runtime or not p:GetAttribute("ProfileReady") or not Tutorial.CancelGoal(runtime.Data) then return end
	refreshFrontier(runtime)
	setState(p,runtime)
	task.spawn(require(script.Parent.ProfileStore).Save,p,false)
end

local tutorialActions={FarmTutorialCollectCoins=true,FarmTutorialSelectGoal=true,FarmTutorialRowTile=true,
	FarmTutorialSkipBasics=true,FarmTutorialBuyShopOpened=true,FarmWelcomeSeen=true}
local farmingActions={FarmSeed=true,FarmPlant=true,FarmHarvest=true,FarmSell=true,FarmPlot=true,FarmEquip=true}
function Farms.TutorialAllows(p,action,id)
	local runtime=active[p]
	if not runtime or tutorialActions[action] then return true end
	local data=runtime.Data
	if data.TutorialGoal=="Upgrades" then
		return action=="Upgrades" and id=="Run" and Tutorial.GoalPhase(data)=="Buy"
	end
	if data.TutorialGoal=="Energy" then
		local phase=Tutorial.GoalPhase(data)
		return action=="Bread" and phase=="Buy" or action=="EquipBread" or action=="UseBread" and phase=="Eat"
	end
	if data.TutorialGoalPrize then return false end
	if Tutorial.BlocksFarmWork(data) or not Tutorial.Done(data,"Welcome") then return farmingActions[action]==true end
	if not Tutorial.BasicsDone(data) then return false end
	return true
end

function Farms.AdvanceRunningTutorial(p)
	local runtime=active[p]
	if not runtime or not p:GetAttribute("ProfileReady") or runtime.Data.TutorialGoal~="Upgrades" then return end
	local data=runtime.Data
	if Progression.Level(p,"Run")==0 then return end
	if Tutorial.UpgradeStep(data,"Buy","Run") then
		setState(p,runtime)
		task.spawn(require(script.Parent.ProfileStore).Save,p,false)
		return true
	end
	local character=p.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health<=0 or humanoid.Sit then
		runtime.TutorialRunSample=nil
		return
	end
	local now=os.clock()
	local previous=runtime.TutorialRunSample
	local sprinting=p:GetAttribute("Sprinting")==true
	runtime.TutorialRunSample={Root=root,Position=root.Position,Time=now,Sprinting=sprinting}
	if not previous or previous.Root~=root or not sprinting then return end
	local delta=root.Position-previous.Position
	local distance=Vector2.new(delta.X,delta.Z).Magnitude
	if previous.Sprinting and distance<=Progression.RunSpeed(p)*(now-previous.Time)+2 then
		runtime.TutorialRunDistance=(runtime.TutorialRunDistance or 0)+distance
	end
	local target=runtime.Map:FindFirstChild(Tutorial.RunDestination.."Pad")
	if not target or (root.Position-target.Position).Magnitude>10
		or (runtime.TutorialRunDistance or 0)<Tutorial.RunDistance then return end
	if Tutorial.UpgradeStep(data,"Run") then
		refreshFrontier(runtime)
		setState(p,runtime)
		task.spawn(require(script.Parent.ProfileStore).Save,p,false)
	end
end

function Farms.CanEatTutorialBread(p)
	local runtime=active[p]
	return not runtime or runtime.Data.TutorialGoal~="Energy" or p:GetAttribute("Resting")==true
end

function Farms.AdvanceTutorialBread(p,phase)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	if phase=="Buy" and not Tutorial.EnergyStep(data,"Buy","Rest") then return end
	if phase=="Eat" and not Tutorial.EnergyStep(data,"Eat") then return end
	if phase=="Eat" then refreshFrontier(runtime) end
	setState(p,runtime)
	task.spawn(require(script.Parent.ProfileStore).Save,p,false)
	return true
end

function Farms.WelcomeSeen(p)
	local runtime=active[p]
	if not runtime or runtime.Data.WelcomeSeen then return end
	runtime.Data.WelcomeSeen=true
	setState(p,runtime)
end

function Farms.SkipTutorial(p)
	local runtime=active[p]
	if not runtime then return "No farm is available." end
	if runtime.Data.TutorialGoal=="Energy" or runtime.Data.TutorialGoal=="Upgrades" then return "Finish the active tutorial first." end
	Tutorial.Adopt(runtime.Data)
	refreshFrontier(runtime)
	setState(p,runtime)
	task.spawn(function() require(script.Parent.ProfileStore).Save(p,false) end)
	return "Tutorial skipped."
end

local function resetFields(p,runtime)
	for _,stock in p.FarmBag:GetChildren() do stock.Value=0 end
	table.clear(runtime.Data.LegacySeeds or {})
	table.clear(runtime.Data.LegacyProduce or {})
	resetPlotAppearance(runtime)
	clear(runtime)
end

function Farms.Reset(p)
	local runtime=active[p]
	if not runtime then return false end
	resetFields(p,runtime)
	for kind,prefix in Catalog.BonusAttributes do
		for id in runtime.Data[Catalog.BonusFields[kind]] do p:SetAttribute(prefix..id,nil) end
	end
	for _,entry in {{"GrowTime","GrowTimeBonuses"},{"HarvestTime","HarvestTimeBonuses"}} do
		for id in runtime.Data[entry[2]] do p:SetAttribute(entry[1].."Bonus_"..id,nil) end
	end
	runtime.Data=newData()
	runtime.NextSalaryAt=nil
	runtime.FarmerStrike=false
	applyGateVisual(runtime,"First")
	applyGateVisual(runtime,"Second")
	showRocks(runtime)
	refreshFrontier(runtime)
	p:SetAttribute("FarmPaidCoins",0)
	p:SetAttribute("FarmPaidGoldCredit",0)
	p:SetAttribute("GoldCredit",0)
	p.leaderstats.Cash.Value=Config.RebirthStartingCoins.Base
	setState(p,runtime)
	return true
end

function Farms.Rebirth(p,doubleTokens)
	local runtime=active[p]
	if not runtime then return end
	local data=runtime.Data
	local cash=p.leaderstats.Cash
	local tokens=FarmRebirth.Tokens(data.RebirthEarned,Config.RebirthRules)
	if tokens<=0 then return "Earn ◉ "..Catalog.FormatCoins(Config.RebirthRules.Minimum).." to rebirth." end
	if doubleTokens then
		local spent=Economy.SpendGems(p,Config.RebirthRules.DoubleGemCost)
		if not spent then return "You need 1,000 Gems to double your Rebirth Tokens." end
		tokens=FarmRebirth.Award(data.RebirthEarned,Config.RebirthRules,true)
	end
	if data.TutorialGoal=="Farmers" then Tutorial.CancelGoal(data) end
	data.Rebirths+=1
	data.Tokens+=tokens
	FarmAnalytics.RebirthCompleted(p,data.Rebirths)
	FarmAnalytics.GrantRebirthTokens(p,data,tokens,data.RebirthEarned,doubleTokens==true)
	data.RebirthEarned=0
	local startingCoins=Config.RebirthStartingCoins
	cash.Value=math.min(startingCoins.Max,startingCoins.Base+data.StartingCoinsRank*startingCoins.Increment)
	p:SetAttribute("FarmPaidCoins",0)
	p:SetAttribute("FarmPaidGoldCredit",0)
	p:SetAttribute("GoldCredit",0)
	p:SetAttribute("Bread",0)
	p:SetAttribute("PendingBread",0)
	p:SetAttribute("BreadUntil",0)
	p:SetAttribute("Cake",0);p:SetAttribute("CakeOneUse",0);p:SetAttribute("CakeTwoUses",0);p:SetAttribute("CakeUntil",0)
	if Config.Features.EnergyFudge then p:SetAttribute("EnergyFudge",0) end
	for _,id in Config.UpgradeOrder do p:SetAttribute(id,0) end
	resetFields(p,runtime)
	table.clear(data.CropUnlocks)
	data.Owned=Plots.Start
	table.clear(data.ExtraPlots)
	refreshFrontier(runtime)
	if Tutorial.Step(data)<Tutorial.Complete then
		data.Tutorial=Tutorial.Buy
		data.TutorialPlanted=0
		data.TutorialHarvested=0
		data.TutorialSold=0
	end
	table.clear(data.Crops)
	table.clear(data.Drops)
	table.clear(data.Farmers)
	table.clear(data.FarmerPlots)
	table.clear(data.FarmerSales)
	runtime.NextSalaryAt=nil
	runtime.FarmerStrike=false
	Sprint.Reset(p)
	local character=p.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	local spawn=runtime.Map:FindFirstChild("CampSpawn")
	if root and humanoid and spawn then
		humanoid.Sit=false
		local groundOffset=spawn.Size.Y/2+math.max(3,humanoid.HipHeight+root.Size.Y/2)
		root.CFrame=spawn.CFrame*CFrame.new(0,groundOffset,0)
		root.AssemblyLinearVelocity=Vector3.zero
		root.AssemblyAngularVelocity=Vector3.zero
	end
	setState(p,runtime)
	return "Rebirth complete. +"..Catalog.FormatCoins(tokens).." Rebirth Tokens."
end

return Farms
