local Catalog = require("../src/core/FarmCatalog")
local FarmRebirth = require("../src/FarmRebirthRules")
local Plots = require("../src/FarmPlots")
local Farmers = require("../src/FarmerCatalog")
local FarmerCropPriority = require("../src/FarmCropPriority")
local FarmHarvestNotice = require("../src/FarmHarvestNotice")
local HarvestRules = require("../src/FarmHarvestRules")
local Tutorial = require("../src/FarmTutorial")

do
	local wheat=Catalog.Crops.Wheat
	assert(HarvestRules.AutoEquip(wheat,0,"Seed:Wheat"),"first harvested grain equips")
	assert(not HarvestRules.AutoEquip(wheat,2,""),"grain already in the Bag stays unequipped")
	assert(not HarvestRules.AutoEquip(wheat,0,"Produce:Wheat"),"existing shortcut stays unequipped")
	assert(HarvestRules.AutoEquip(Catalog.Crops.Barley,0,"Produce:Wheat"),"a different grain can equip")
	assert(not HarvestRules.AutoEquip(Catalog.Order.Bushes[1],0,""),"bushes do not auto-equip")
	assert(not HarvestRules.AutoEquip(Catalog.Order.Saplings[1],0,""),"trees do not auto-equip")
	assert(not HarvestRules.AutoEquip(Catalog.Crops.CandyCane,0,""),"candy is a balance")
end

do
	local function crop(category,tier)
		return {Category=category,Tier=tier}
	end
	local grains={
		{Id=1,At=1,Crop=crop("Grains",2)},
		{Id=2,At=20,Crop=crop("Grains",9)},
	}
	assert(FarmerCropPriority.DefaultPreference=="FirstReady","new farmers pick the first ready crop")
	assert(FarmerCropPriority.Select(grains).Id==1 and FarmerCropPriority.Select(grains,"FirstReady").Id==1,
		"first ready follows ripening time regardless of grain tier")
	assert(FarmerCropPriority.Select(grains,"HighestValue").Id==2,"highest value prioritizes higher-tier grains")
	assert(FarmerCropPriority.IsPreference("FirstReady") and FarmerCropPriority.IsPreference("HighestValue")
		and not FarmerCropPriority.IsPreference("Random"),"farmer preference accepts only the two supported choices")
	local tree=FarmerCropPriority.Select({
		{Id=3,At=1,Crop=crop("Saplings",1)},
		{Id=4,At=20,Crop=crop("Saplings",8)},
	},"HighestValue")
	assert(tree.Id==4,"ripe higher-tier trees outrank lower trees")
	local mixed=FarmerCropPriority.Select({
		{Id=5,At=4,Crop=crop("Grains",3),Value=100},
		{Id=6,At=2,Crop=crop("Bushes",0),Value=50},
	},"HighestValue")
	assert(mixed.Id==5,"different crop categories compare expected coin payouts")
end
do
	local state={}
	assert(FarmHarvestNotice.Add(state,"Wheat",2,10)==2,"first harvest starts the displayed crop total")
	assert(FarmHarvestNotice.Add(state,"Wheat",2,10.7)==4,"same-crop harvests stack before the toast expires")
	assert(FarmHarvestNotice.Add(state,"Wheat",2,11.8)==2,"same crop starts over after the toast window expires")
	assert(FarmHarvestNotice.Add(state,"Apple",3,11.9)==3,"switching crops resets the displayed count")
end
assert(Catalog.ChestCoins("SmallCoinChest",1000000)==1000000)
assert(Catalog.ChestCoins("LargeCoinChest",1000000)==10000000)
assert(Catalog.ChestCoins("SmallCoinChest",0)==5000 and Catalog.ChestCoins("LargeCoinChest",0)==50000)
assert(Catalog.ChestCoins("GoldChest",1000000)==0)
print("PASS: Gem chest rewards scale by current-rebirth earnings")

local data={Crops={}}
Tutorial.Restore(data,0,0)
assert(Tutorial.Step(data)==Tutorial.Buy and not Tutorial.ClaimItem(data))
assert(not Tutorial.Bought(data,"Barley") and Tutorial.Bought(data,"Wheat"))
assert(not Tutorial.CoinReward(data) and not Tutorial.ClaimCoins(data),"no prize for buying")
local first={Kind="Wheat"}
Tutorial.Planted(data,"Seed",first)
assert(Tutorial.Step(data)==Tutorial.Harvest and not Tutorial.CanPlant(data,"Seed","Wheat"))
Tutorial.Harvested(data,first)
assert(Tutorial.Step(data)==Tutorial.CollectFirst and Tutorial.CoinReward(data)==10)
assert(Tutorial.ClaimCoins(data)==10 and not Tutorial.ClaimCoins(data))
assert(Tutorial.Step(data)==Tutorial.PlantTwo and not Tutorial.Sold(data,"Wheat",2))
assert(Tutorial.CanPlant(data,"Produce","Wheat") and not Tutorial.CanPlant(data,"Seed","Wheat"))
local two={{Kind="Wheat"},{Kind="Wheat"}}
Tutorial.Planted(data,"Produce",two[1])
Tutorial.Harvested(data,two[1])
assert(Tutorial.Step(data)==Tutorial.PlantTwo)
Tutorial.Restore(data,0,3)
assert(data.TutorialPlanted==1 and data.TutorialHarvested==1)
Tutorial.Planted(data,"Produce",two[2])
assert(Tutorial.Step(data)==Tutorial.HarvestTwo)
Tutorial.Harvested(data,two[2])
assert(Tutorial.Step(data)==Tutorial.CollectTwo and Tutorial.ClaimCoins(data)==20)
assert(Tutorial.Step(data)==Tutorial.Replant and Tutorial.CanPlant(data,"Produce","Wheat"))
for index=1,3 do
	local crop={Kind="Wheat"}
	Tutorial.Planted(data,"Produce",crop)
	assert(crop.TutorialRound==nil,"replanted wheat is not a harvest round")
	assert(Tutorial.Step(data)==(index<3 and Tutorial.Replant or Tutorial.Sell))
end
assert(not Tutorial.CanPlant(data,"Produce","Wheat"))
assert(not Tutorial.CanHarvest(data,"Wheat",true) and not Tutorial.Sold(data,"Barley",1))
assert(Tutorial.Sold(data,"Wheat",1))
assert(Tutorial.Step(data)==Tutorial.CollectFinal and Tutorial.ClaimCoins(data)==35)
assert(Tutorial.Step(data)==Tutorial.Complete and not Tutorial.ClaimItem(data),"Welcome awards coins only")
assert(Tutorial.CompletionVisible(data))
assert(not Tutorial.ClaimCoins(data) and not Tutorial.Sold(data,"Wheat",2))
local skippedBasics=table.clone(data)
assert(Tutorial.SkipBasics(skippedBasics) and Tutorial.BasicsDone(skippedBasics))
assert(not Tutorial.SkipBasics(skippedBasics))
local function completeTutorialGoal(progress,goal)
	assert(Tutorial.GoalPurchased(progress,goal,true) and Tutorial.GoalPhase(progress)=="Harvest")
	assert(not Tutorial.CoinReward(progress) and not Tutorial.CanPlant(progress,"Produce","Wheat",true))
	assert(Tutorial.CanHarvest(progress,"Wheat",true) and Tutorial.CanHarvest(progress,"Barley",true))
	assert(not Tutorial.CanHarvest(progress,"Apple",false))
	Tutorial.Restore(progress,0,0)
	Tutorial.GoalHarvested(progress,goal=="Plot" and "Barley" or "Wheat")
	assert(not Tutorial.CanHarvest(progress,"Wheat",true) and Tutorial.GoalPhase(progress)=="Plant")
	if goal=="Plot" then
		assert(Tutorial.CanPlant(progress,"Produce","Barley",true))
		assert(not Tutorial.CanPlant(progress,"Produce","Wheat",true))
		assert(not Tutorial.GoalPlanted(progress,"Barley",3,true))
		assert(not Tutorial.CoinReward(progress))
		assert(Tutorial.GoalPlanted(progress,"Barley",4,false))
	else
		assert(not Tutorial.CanPlant(progress,"Produce","Wheat",true))
		assert(Tutorial.CanPlant(progress,"Seed","Barley",true))
		assert(Tutorial.GoalPlanted(progress,"Barley",3,false))
	end
end

local function claimBasicPrize(progress,goal)
	if goal=="Plot" then
		assert(not Tutorial.ClaimItem(progress) and Tutorial.ClaimCoins(progress)==50)
		return 50
	end
	assert(not Tutorial.CoinReward(progress) and not Tutorial.ClaimCoins(progress))
	assert(Tutorial.ClaimItem(progress)=="WateringCan" and not Tutorial.ClaimItem(progress))
	return 0
end
for _,firstGoal in {"Plot","Barley"} do
	local nextGoal=firstGoal=="Plot" and "Barley" or "Plot"
	local price={Plot=30,Barley=40}
	local progress={Tutorial=Tutorial.Complete,TutorialVersion=Tutorial.Version,
		TutorialCompletionPending=true}
	assert(not Tutorial.SelectGoal(progress,{}) and not Tutorial.SelectGoal(progress,"Wheat"))
	assert(Tutorial.SelectGoal(progress,firstGoal) and not Tutorial.CompletionVisible(progress))
	assert(not Tutorial.GoalPurchased(progress,nextGoal,true) and not Tutorial.CoinReward(progress))
	assert(not Tutorial.SkipBasics(progress) and not Tutorial.SelectGoal(progress,nextGoal))
	completeTutorialGoal(progress,firstGoal)
	Tutorial.Restore(progress,0,0)
	assert(Tutorial.CompletionVisible(progress) and not Tutorial.SkipBasics(progress))
	assert(not Tutorial.SelectGoal(progress,nextGoal))
	local wallet=70-price[firstGoal]+claimBasicPrize(progress,firstGoal)
	assert(wallet>=price[nextGoal] and not Tutorial.ClaimCoins(progress))
	local finished=table.clone(progress)
	assert(Tutorial.SkipBasics(finished) and not Tutorial.SelectGoal(finished,nextGoal))
	assert(not Tutorial.SelectGoal(progress,firstGoal) and Tutorial.SelectGoal(progress,nextGoal))
	completeTutorialGoal(progress,nextGoal)
	assert(wallet-price[nextGoal]+claimBasicPrize(progress,nextGoal)==50)
	assert(not Tutorial.SelectGoal(progress,nextGoal) and Tutorial.BasicsDone(progress))
end

local energy={Tutorial=Tutorial.Buy}
assert(not Tutorial.SelectGoal(energy,"Energy"))
Tutorial.Adopt(energy)
assert(Tutorial.BasicsDone(energy) and not Tutorial.Done(energy,"Energy"))
assert(Tutorial.SelectGoal(energy,"Energy"))
assert(not Tutorial.SelectGoal(energy,"Energy") and not Tutorial.EnergyStep(energy,"Eat"))
assert(Tutorial.EnergyStep(energy,"Buy","Rest"))
assert(Tutorial.EnergyStep(energy,"Rest","Eat"))
assert(Tutorial.EnergyStep(energy,"Eat") and not Tutorial.CoinReward(energy))
assert(Tutorial.ClaimItem(energy)=="EnergyDrink" and not Tutorial.ClaimItem(energy))
assert(Tutorial.Done(energy,"Energy") and not Tutorial.SelectGoal(energy,"Energy"))
local upgrades={Tutorial=Tutorial.CollectFirst,TutorialVersion=Tutorial.Version}
assert(not Tutorial.SelectGoal(upgrades,"Upgrades",false),"the optional running lesson requires the basics")
upgrades.Tutorial=Tutorial.Complete
upgrades.TutorialBarleyDone=true
assert(not Tutorial.SelectGoal(upgrades,"Upgrades",false),"both follow-up lessons are required")
upgrades.TutorialPlotDone=true
assert(not Tutorial.SelectGoal(upgrades,"Upgrades",true),"owners cannot claim the starting grant")
assert(Tutorial.SelectGoal(upgrades,"Upgrades",false),"the running lesson unlocks with the basics")
assert(not Tutorial.ClaimCoins(upgrades) and not Tutorial.UpgradeStep(upgrades,"Run"))
assert(Tutorial.UpgradeStep(upgrades,"Buy","Run"))
Tutorial.Restore(upgrades,0,0)
assert(Tutorial.GoalPhase(upgrades)=="Run" and Tutorial.UpgradeStep(upgrades,"Run"))
assert(Tutorial.ClaimItem(upgrades)=="SuperBoost" and not Tutorial.ClaimItem(upgrades))
assert(not Tutorial.CoinReward(upgrades) and not Tutorial.SelectGoal(upgrades,"Upgrades",false))
local oldWheat={Tutorial=Tutorial.Sell,TutorialVersion=4,Crops={{Kind="Wheat"},{Kind="Wheat"}}}
Tutorial.Restore(oldWheat,0,2)
assert(oldWheat.Tutorial==Tutorial.Replant and oldWheat.TutorialPlanted==2)
local oldPrize={Tutorial=Tutorial.CollectFinal,TutorialVersion=4}
Tutorial.Restore(oldPrize,0,0)
assert(Tutorial.ClaimCoins(oldPrize)==20,"v4 sales retain their earned final reward")
local legacyComplete={Tutorial=5,Crops={}}
Tutorial.Restore(legacyComplete,0,0)
assert(Tutorial.Step(legacyComplete)==Tutorial.Complete and not Tutorial.ClaimItem(legacyComplete))
local legacySale={Tutorial=4,Crops={}}
Tutorial.Restore(legacySale,0,2)
assert(Tutorial.Step(legacySale)==Tutorial.CollectFirst)
local legacyReplanted={Tutorial=4,Crops={{Kind="Wheat"}}}
Tutorial.Restore(legacyReplanted,0,1)
assert(Tutorial.Step(legacyReplanted)==Tutorial.Harvest)
local earlyLegacy={Tutorial=4,TutorialVersion=3,TutorialPlanted=1,TutorialHarvested=1,Crops={}}
Tutorial.Restore(earlyLegacy,0,2)
local lastLegacyCrop={Kind="Wheat"}
Tutorial.Planted(earlyLegacy,"Produce",lastLegacyCrop)
Tutorial.Harvested(earlyLegacy,lastLegacyCrop)
assert(Tutorial.Step(earlyLegacy)==Tutorial.CollectTwo,"early legacy harvest stays credited")
for old,expected in {[1]=1,[7]=Tutorial.Replant,[8]=Tutorial.Sell,[9]=Tutorial.Complete} do
	local saved={Tutorial=old,TutorialVersion=2,TutorialPlanted=1,TutorialHarvested=0,Crops={},TutorialRewardClaimed=old==9}
	Tutorial.Restore(saved,0,0)
	assert(saved.Tutorial==expected and saved.TutorialVersion==Tutorial.Version,"version 2 step "..old)
end
assert(Tutorial.Replant==8 and Tutorial.Sell==9 and Tutorial.Complete==11)
local skipped={Tutorial=1,TutorialSkipped=true,Crops={}}
Tutorial.Restore(skipped,0,0)
assert(Tutorial.Step(skipped)==Tutorial.Complete and not Tutorial.ClaimItem(skipped))
print("PASS: wheat tutorial batches, early harvest, partial sales, saved progress and legacy migration")

do
	local data={TutorialVersion=Tutorial.Version}
	Tutorial.Adopt(data)
	local lesson="AdvancedFarming"
	local ready={Coins=50,ClearTiles=5,BagSpace=20}
	for key,value in ready do
		local unmet=table.clone(ready)
		unmet[key]=value-1
		assert(not Tutorial.SelectGoal(data,lesson,nil,unmet),key)
	end
	assert(Tutorial.SelectGoal(data,"Energy") and not Tutorial.CancelGoal(data))
	Tutorial.Adopt(data)
	assert(Tutorial.SelectGoal(data,lesson,nil,ready))
	assert(Tutorial.AdvancedColumn(data)==nil and Tutorial.CanBuy(data,"Wheat") and not Tutorial.CanBuy(data,"Barley"))
	Tutorial.AdvanceFarming(data)
	assert(Tutorial.CancelGoal(data) and Tutorial.SelectGoal(data,lesson,nil,ready))
	assert(data.TutorialAdvancedFarmingProgress==0)
	for column=1,5 do
		assert(Plots.Tiles[Plots.FirstRowTile(column)].X==3-column)
		Tutorial.AdvanceFarming(data)
	end
	for column=1,5 do
		assert(Tutorial.GoalPhase(data)=="Plant" and Tutorial.AdvancedColumn(data)==column)
		assert(Tutorial.CanPlant(data,"Seed","Wheat",true) and not Tutorial.CanPlant(data,"Produce","Wheat",true))
		Tutorial.AdvanceFarming(data)
	end
	Tutorial.Restore(data,0,0)
	for column=5,1,-1 do
		assert(Tutorial.GoalPhase(data)=="Harvest" and Tutorial.AdvancedColumn(data)==column)
		assert(Tutorial.CanHarvest(data,"Wheat",true) and not Tutorial.CanHarvest(data,"Barley",true))
		Tutorial.AdvanceFarming(data)
	end
	assert(not Tutorial.CancelGoal(data) and Tutorial.ClaimItem(data)=="EnergyFudge")
	assert(Tutorial.ClaimItem(data)==nil and not Tutorial.SelectGoal(data,lesson,nil,ready))
end
print("PASS: advanced farming requirements, cancellation, row order, resume and one-time prize")

do
	for _,phase in {"Plant","Harvest"} do
		local data={TutorialGoal="AdvancedFarming",TutorialAdvancedFarmingProgress=phase=="Plant" and 5 or 10}
		local first=phase=="Plant" and 1 or 5
		local last=6-first
		local hold={Phase=phase,Count=0}
		local direction=phase=="Plant" and 1 or -1
		-- Releasing after two real transactions leaves the crops intact.
		for tile=1,2 do
			local column=first+direction*(tile-1)
			assert(Tutorial.RowStep(data,hold,column)==phase)
			Tutorial.AdvanceFarming(data)
			hold.Count+=1
		end
		local nextColumn=Tutorial.AdvancedColumn(data)
		assert(not Tutorial.RowStep(data,nil,nextColumn))
		assert(not Tutorial.RowStep(data,{Phase=phase,Count=0},nextColumn))
		hold={Phase=phase,Count=0}
		for tile=1,5 do
			local column=first+direction*(tile-1)
			assert(not Tutorial.RowStep(data,hold,column+direction))
			if tile<=2 then
				assert(Tutorial.RowStep(data,hold,column)=="Retrace")
			else
				assert(Tutorial.RowStep(data,hold,column)==phase)
				Tutorial.AdvanceFarming(data)
			end
			hold.Count+=1
			assert(not Tutorial.RowStep(data,hold,column))
		end
		assert(Tutorial.GoalPhase(data)~=phase and not Tutorial.RowStep(data,hold,last))
	end
end
print("PASS: individual taps cannot finish a row, and retries retrace completed tiles")

do
	local data={Farmers={},FarmerPlots={}}
	Tutorial.Adopt(data)
	assert(not Tutorial.SelectGoal(data,"Farmers",nil,{Rebirths=0,FarmerReady=1}))
	assert(not Tutorial.SelectGoal(data,"Farmers",nil,{Rebirths=1,FarmerReady=0}))
	local ready={Rebirths=1,FarmerReady=1}
	assert(Tutorial.SelectGoal(data,"Farmers",nil,ready))
	assert(Tutorial.GoalPhase(data)=="Hire" and not Tutorial.BlocksFarmWork(data))
	assert(Tutorial.CanBuy(data,"Wheat") and Tutorial.CanPlant(data,"Seed","Wheat",true) and Tutorial.CanHarvest(data,"Wheat",true))
	data.Farmers.Hand=1
	assert(Tutorial.GoalPhase(data)=="Assign")
	data.FarmerPlots["1001"]=true
	assert(Tutorial.GoalPhase(data)=="Sell")
	assert(Tutorial.CancelGoal(data) and not Tutorial.FarmerSold(data))
	assert(data.Farmers.Hand==1 and data.FarmerPlots["1001"])
	assert(Tutorial.SelectGoal(data,"Farmers",nil,ready) and Tutorial.GoalPhase(data)=="Sell")
	assert(Tutorial.FarmerSold(data) and not Tutorial.FarmerSold(data) and not Tutorial.CancelGoal(data))
	assert(Tutorial.ClaimItem(data)=="SuperBoost" and Tutorial.ClaimItem(data)==nil)
	assert(not Tutorial.SelectGoal(data,"Farmers",nil,ready))
end
print("PASS: farmers tutorial entry, existing hires, farming access, cancellation and one-time prize")

local function fakeTile(attrs)
	return {GetAttribute=function(_,key) return attrs[key] end}
end
local anchorTile=fakeTile({PlotId=1,CropAnchor=1,HarvestReadyAt=100})
local adjoiningTile=fakeTile({PlotId=2,CropAnchor=1})
local unrelatedTile=fakeTile({PlotId=3})
local farm={FindFirstChild=function(_,name) if name=="Plot 1" then return anchorTile end end}
assert(Plots.HarvestReady(anchorTile,farm,100) and Plots.HarvestReady(adjoiningTile,farm,100))
assert(not Plots.HarvestReady(adjoiningTile,farm,99) and not Plots.HarvestReady(unrelatedTile,farm,100))
assert(not Plots.HarvestReady(nil,nil,100) and not Plots.HarvestReady(fakeTile({CropAnchor=5}),farm,100))
assert(Plots.WaterTarget(adjoiningTile,farm,99)==1 and not Plots.WaterTarget(adjoiningTile,farm,100))

local crew={Hand=2,Foreman=1,Master=1}
assert(#Farmers.Active(crew,0)==1 and Farmers.Active(crew,0)[1].Key=="Master")
assert(#Farmers.Active(crew,1)==2 and Farmers.Active(crew,1)[2].Key=="Foreman")
assert(#Farmers.Active({},0)==0 and Farmers.SlotCost(0)==3 and Farmers.Count(crew)==4)
local all=Farmers.Active(crew)
assert(all[3].Key=="Hand" and all[4].Key=="Hand:2" and all[4].Definition==Farmers.ById.Hand)
assert(Farmers.OwnsWorker(crew,"Hand") and Farmers.OwnsWorker(crew,"Hand:2") and not Farmers.OwnsWorker(crew,"Hand:3"))
for hired=0,3 do assert(Farmers.HireCost(Farmers.ById.Hand,hired)==25000*(hired+1)) end
local expectedFarmerPrices={25000,200000,1500000,12500000,100000000,800000000}
local expectedSalaries={5000,40000,300000,2500000,20000000,160000000}
for i,worker in Farmers.Order do
	assert(worker.Price==expectedFarmerPrices[i],"farmer price "..worker.Id)
	for rank=0,10 do
		assert(Farmers.HireCost(worker,2,rank)==math.floor(worker.Price*3*(20-rank)/20),"farmer discount "..worker.Id)
	end
	assert(Farmers.Salary(worker,0)==expectedSalaries[i] and Farmers.Salary(worker,10)==expectedSalaries[i]/2,"farmer salary "..worker.Id)
	if i>1 then
		local previous=Farmers.Order[i-1]
		assert(worker.Speed>previous.Speed and worker.Price>previous.Price)
		assert(Farmers.SlotCost(i-1)>Farmers.SlotCost(i-2))
	end
end
assert(Farmers.DiscountCost(0)==5 and Farmers.DiscountCost(9)==2560 and Farmers.DiscountCost(10)==nil)
for oldRank=0,5 do
	local rank,refund=Farmers.MigrateDiscount(oldRank)
	assert(rank==math.min(10,oldRank*4) and refund==({0,0,0,10,50,130})[oldRank+1],"discount migration")
end
assert(Farmers.SalaryReductionCost(0)==5 and Farmers.SalaryReductionCost(9)==2560 and Farmers.SalaryReductionCost(10)==nil)
assert(Farmers.TotalSalary({Hand=2},0)==10000 and Farmers.TotalSalary({Hand=2},10)==5000)
-- Twenty slots, each dearer than the last, the step growing after the sixth.
assert(Farmers.MaxSlots==20 and Farmers.MaxRank==19)
for rank=1,Farmers.MaxRank-1 do
	assert(Farmers.SlotCost(rank)>Farmers.SlotCost(rank-1))
	if rank>=2 then assert(Farmers.SlotCost(rank)/Farmers.SlotCost(rank-1)>=Farmers.SlotCost(rank-1)/Farmers.SlotCost(rank-2)) end
end
assert(Farmers.SlotCost(4)==243 and Farmers.SlotCost(5)==1215 and Farmers.SlotCost(18)<1e15)

local sources={WateringCanUses={Duration=60,Multiplier=2},LargeWateringCanUses={Duration=180,Multiplier=2.5}}
local small,large=sources.WateringCanUses,sources.LargeWateringCanUses
local watered={Started=100,GrowAt=125,ReadyAt=150}
assert(Catalog.Water(watered,115,"WateringCanUses",sources))
assert(watered.WetSource=="WateringCanUses")
assert(Catalog.CropTime(120,watered.WetAt,small)==125)
assert(Catalog.RealCropTime(125,watered.WetAt,small)==120)
assert(Catalog.RealCropTime(150,watered.WetAt,small)==132.5)
assert(not Catalog.Water(watered,116,"LargeWateringCanUses",sources))
assert(Catalog.CropTime(180,watered.WetAt,small)==240)
assert(Catalog.RealCropTime(245,watered.WetAt,small)==185)
local longCrop={Started=100,GrowAt=500,ReadyAt=650,WetAt=115,WetSource="WateringCanUses"}
assert(Catalog.Water(longCrop,175,"LargeWateringCanUses",sources) and longCrop.GrowAt==440)
assert(longCrop.WetSource=="LargeWateringCanUses" and longCrop.ReadyAt==590)
assert(Catalog.CropTime(175,longCrop.WetAt,large)==175)
assert(Catalog.CropTime(275,longCrop.WetAt,large)==425)
assert(Catalog.CropTime(355,longCrop.WetAt,large)==625)
assert(Catalog.RealCropTime(625,longCrop.WetAt,large)==355)
assert(Catalog.RealCropTime(650,longCrop.WetAt,large)==380)
assert(not Catalog.Water(longCrop,354,"WateringCanUses",sources))
local wheat = Catalog.Crops.Wheat
assert(#Catalog.Order.Bushes==17 and #Catalog.Order.Saplings==18 and #Catalog.Order.Grains==17)
local timings={Grains={8,600,3,120},Bushes={55,1800,12,300},Saplings={260,3600,28,900}}
for category,range in timings do
	local crops=Catalog.Order[category]
	local originalCount=category=="Grains" and 14 or 12
	for index=1,3 do
		local crop=crops[index]
		local progress=(index-1)/(originalCount-1)
		local expectedGrow=math.round(range[1]*(range[2]/range[1])^progress)
		local expectedRipen=math.round(range[3]*(range[4]/range[3])^progress)
		if category=="Grains" and index==1 then
			assert(crop.Grow==6 and crop.Ripen==3)
		else
			assert(crop.Grow==expectedGrow and crop.Ripen==expectedRipen)
		end
	end
	for index=2,#crops do
		assert(crops[index].Grow>=crops[index-1].Grow and crops[index].Ripen>crops[index-1].Ripen,
		crops[index].Id.." timings must increase after "..crops[index-1].Id)
	end
	for index,crop in crops do
		if index<=3 then continue end
		local nearestHour=math.round(crop.Grow/3600)*3600
		if nearestHour>=3600 and math.abs(crop.Grow-nearestHour)<=10*60 then
			assert(crop.Grow==nearestHour,crop.Id.." must round to hour: "..crop.Grow.." vs "..nearestHour)
		end
		local step=crop.Grow>3600 and 600 or crop.Grow>1800 and 300 or crop.Grow>600 and 60
			or crop.Grow>300 and 30 or crop.Grow>60 and 10 or crop.Grow>30 and 5 or 1
		assert(crop.Grow%step==0,"Grow time is not rounded at "..crop.Id)
	end
end
assert(Catalog.Crops.DragonAmaranth.Grow==3*60*60 and Catalog.Crops.DragonAmaranth.Ripen==145)
assert(Catalog.Crops.Emberberry.Grow==6*60*60 and Catalog.Crops.Emberberry.Ripen==440)
assert(Catalog.Crops.DragonFruit.Grow==10*60*60 and Catalog.Crops.DragonFruit.Ripen==1025)
assert(Catalog.Crops.EclipseTree.Grow==12*60*60 and Catalog.Crops.EclipseTree.Ripen==1150)
assert(Catalog.StartingCoins == 10 and wheat.Price == 10 and Catalog.UnitPrice(wheat) * wheat.Yield == 10)
for _, category in Catalog.Categories do
	if category == "Candy" then continue end
	local previous = 0
	for _, crop in Catalog.Order[category] do
		assert(crop.Price > previous and crop.Yield == (crop.Apex and 8 or ({Grains=2,Bushes=3,Saplings=4})[category]))
		if category=="Grains" then assert(crop.Harvests==1) end
		previous = crop.Price
	end
end

local barley=Catalog.Crops.Barley
assert(Catalog.UnitPrice(wheat)==5 and barley.Price==60 and Catalog.UnitPrice(barley)==30)
local previousRecovery=Catalog.UnitPrice(barley)*barley.Yield/barley.Price
for rank=3,14 do
	local crop=Catalog.Order.Grains[rank]
	local unitPrice=Catalog.UnitPrice(crop)
	local recovery=unitPrice*crop.Yield/crop.Price
	assert(unitPrice==math.floor(unitPrice) and recovery<previousRecovery)
	assert(recovery<1)
	previousRecovery=recovery
end
local grains,bushes,trees=Catalog.Order.Grains,Catalog.Order.Bushes,Catalog.Order.Saplings
assert(bushes[1].Price>grains[4].Price and bushes[1].Price<grains[5].Price)
assert(trees[1].Price>bushes[4].Price and trees[1].Price<bushes[5].Price)
for _,category in {grains,bushes,trees} do assert(category[#category].Price<1e30) end
local function grainRate(crop,priceRank,yieldRank)
	return Catalog.UnitPrice(crop,priceRank)*(Catalog.Yield(crop,yieldRank)-1)/(crop.Grow+crop.Ripen)
end
for i=1,8 do
	local current,nextCrop,skip=grains[i],grains[i+1],grains[i+2]
	local bypass=(skip.Price-nextCrop.Price)/grainRate(current,0,0)
	local upgrade=skip.Price/grainRate(nextCrop,0,0)
	local threshold=current.Id=="Wheat" and 1.5 or i==2 and 3 or 2
	assert(bypass/upgrade>threshold,"Skipping should be slower at "..current.Id)
end
for i=15,#grains do
	assert(grainRate(grains[i],0,0)>grainRate(grains[i-1],0,0))
	assert(grains[i].Grow>grains[i-1].Grow and grains[i].Ripen>grains[i-1].Ripen)
end
for i=13,#trees do
	assert(trees[i].Grow>trees[i-1].Grow and trees[i].Ripen>trees[i-1].Ripen)
end
assert(Catalog.RebirthTokens(Catalog.RebirthMinimum)==5)
assert(Catalog.BonusCost(0,"Price")+Catalog.BonusCost(0,"Yield")==5)
for category,cap in {Grains=2,Bushes=5,Saplings=10} do
	for _,crop in Catalog.Order[category] do
		assert(Catalog.BonusCap(crop,"Harvest")==cap)
		assert(Catalog.Harvests(crop)==crop.Harvests)
		assert(Catalog.Harvests(crop,1)==crop.Harvests+1)
		assert(Catalog.Harvests(crop,cap+1)==crop.Harvests+cap)
	end
end
assert(Catalog.BonusCost(0,"Harvest")>=8*Catalog.BonusCost(0,"Yield"))
assert(Catalog.BonusCost(2,"Harvest")>2*Catalog.BonusCost(1,"Harvest"))
assert(Catalog.GlobalSaleMaxRank==200 and Catalog.GlobalSalePercent(1)==.5)
assert(Catalog.GlobalSalePercent(201)==100 and Catalog.GlobalSalePercent()==0)
assert(Catalog.GlobalSaleCost(100)>10*Catalog.GlobalSaleCost(50))
assert(Catalog.SaleAmount(5,100,0)==500 and Catalog.SaleAmount(5,100,1)==503)
assert(Catalog.SaleAmount(5,100,200)==1000)
assert(grainRate(Catalog.Crops.Sorghum,1,1)>2.19*grainRate(Catalog.Crops.Sorghum,0,0))
assert(Catalog.Order.Bushes[1].Harvests==3)
for category,range in {Bushes={3,10},Saplings={10,25}} do
	local wentDown=false
	local previous
	for _,crop in Catalog.Order[category] do
		assert(crop.Harvests>=range[1] and crop.Harvests<=range[2])
		if crop.Price<=16000000 then assert(Catalog.UnitPrice(crop)==math.round(crop.Price*(category=="Bushes" and 1.9 or 2.4)/(crop.Yield*crop.Harvests))) end
		if previous and crop.Harvests<previous.Harvests then
			wentDown=true
			assert(crop.UnitPrice/crop.Price>previous.UnitPrice/previous.Price)
		end
		previous=crop
	end
	assert(wentDown)
end

assert(Plots.Size==8 and Plots.FirstRise==1.05 and Plots.SecondRise==1.4 and Plots.UpperRise==2 and Plots.Start==3)
assert(#Plots.UnlockOrder==Plots.Count)
assert(Plots.Index["1:0"]==1001 and Plots.Terraces[2][1]==2001)
local widths={}
for rank,id in Plots.UnlockOrder do
	local tile=Plots.Tiles[id]
	local expectedHeight=0
	local expectedTerrace=Plots.LedgeOf(tile.Row,tile.X)
	if (tile.Row>=11 and tile.Row<=17) and math.abs(tile.X)<=1 then expectedTerrace=4 end
	assert(tile.Terrace==expectedTerrace)
	for terrace=2,expectedTerrace do expectedHeight+=Plots.Rise(terrace) end
	assert(math.abs(tile.Height-expectedHeight)<.0001)
	assert(tile.UnlockRank==rank and math.floor(id/1000)==tile.Terrace and id%1000>=1 and id%1000<=999)
	assert((rank<=Plots.Start)==(tile.Row==1 and math.abs(tile.X)<=1))
	widths[tile.Row]=(widths[tile.Row] or 0)+1
	assert((math.abs(tile.X)+.5)*Plots.Size<(56+(tile.Row-1)*Plots.Size)*math.tan(math.pi/8))
end
assert(Plots.Rise(4)==1.5 and Plots.Rise(9)==1.5 and Plots.Rise(5)==2)
for terrace=2,#Plots.Terraces do assert(Plots.Rise(terrace)<=2,"no ledge rises more than 2 studs") end
for terrace=5,#Plots.Terraces do assert(Plots.Rise(terrace)==(terrace==9 and 1.5 or Plots.UpperRise)) end
assert(widths[1]==5)
for row=2,Plots.Depth do
	local step=widths[row]-widths[row-1]
	assert(step==0 or step==2,"rows only widen by one plot each side")
	if Plots.LedgeOf(row)==Plots.LedgeOf(row-1) then assert(step==0,"hill width stays level within a ledge") end
end
for _,row in {22,25,29,33} do assert(widths[row]-widths[row-1]==2,"the hill widens at ledge row "..row) end
assert(Plots.SecondGateZ==Plots.EntryZ-1.5*Plots.Size, "second gate sits one and a half tiles before the first field")
assert(Plots.Depth==36 and Plots.EntryZ==52 and Plots.EntryJoinOverlap==.25 and #Plots.Terraces==20 and Plots.LedgeOf(36)==13 and Plots.LedgeOf(18)==8 and Plots.LedgeOf(19)==9)
-- The last four old ledges become sections 1-b: one split row, then three rows with a seven-tile centre.
assert(Plots.Tiles[Plots.Index["22:-1"]].Terrace==10 and Plots.Tiles[Plots.Index["22:0"]].Terrace==11)
assert(Plots.Tiles[Plots.Index["25:-4"]].Terrace==18 and Plots.Tiles[Plots.Index["25:0"]].Terrace==17 and Plots.Tiles[Plots.Index["25:4"]].Terrace==12)
assert(Plots.Tiles[Plots.Index["29:-4"]].Terrace==19 and Plots.Tiles[Plots.Index["29:0"]].Terrace==16 and Plots.Tiles[Plots.Index["29:4"]].Terrace==13)
assert(Plots.Tiles[Plots.Index["33:-4"]].Terrace==20 and Plots.Tiles[Plots.Index["33:0"]].Terrace==15 and Plots.Tiles[Plots.Index["33:4"]].Terrace==14)
-- Ledges 1, 2, and 5 to 8 are two rows deep; terraces 10-20 fill the last four depth bands.
for ledge,ids in Plots.Terraces do
	local rows={}
	for _,id in ids do
		local tile=Plots.Tiles[id]
		-- The T's stem is not part of a ledge's depth.
		if not (tile.Row>=11 and tile.Row<=17 and math.abs(tile.X)<=1) or ledge==4 and tile.Row<=10 then rows[tile.Row]=true end
	end
	local depth=0
	for _ in rows do depth+=1 end
	assert(depth==((ledge<=2 or ledge>=5 and ledge<=8) and 2 or ledge>=12 and 4 or 3),"ledge "..ledge.." depth")
end
-- Ledges 4 and 9 rise 1.5 studs, the others 2, and every step can be jumped.
for row,spec in {[7]={0,1.5},[18]={0,1.5},[21]={-5,2},[24]={5,2}} do
	local distance,rise=Plots.JumpAhead(Plots.Index[row..":"..spec[1]],0,3,0,1)
	assert(distance==1 and math.abs(rise-spec[2])<.0001,"jump at row "..row)
end
-- The stem of the T runs level from the fourth ledge to one row into the eighth, so it cannot be jumped out of ahead.
for row=11,17 do assert(Plots.Tiles[Plots.Index[row..":0"]].Height==Plots.Tiles[Plots.Index["11:0"]].Height) end
assert(Plots.JumpAhead(Plots.Index["17:0"],0,3,0,1)==nil)
assert(Plots.Tiles[Plots.Index["18:0"]].Height>Plots.Tiles[Plots.Index["17:0"]].Height+2)
-- Its sides are climbed by stepping up onto ledge 5, then ledge 6 and 7 along the rows.
local d1,r1=Plots.JumpAhead(Plots.Index["12:1"],3,0,1,0)
assert(d1==1 and math.abs(r1-2)<.0001)
assert(Plots.JumpAhead(Plots.Index["14:1"],3,0,1,0)==nil and Plots.JumpAhead(Plots.Index["16:1"],3,0,1,0)==nil)
assert(Plots.Tiles[Plots.Index["12:2"]].Terrace==5 and Plots.Tiles[Plots.Index["16:2"]].Terrace==7 and Plots.Tiles[Plots.Index["17:2"]].Terrace==8)
-- No stem plot touches the other half: each of ledges 5-7 is cut in two.
for row=11,16 do
	assert(Plots.Tiles[Plots.Index[row..":-1"]].Terrace==4 and Plots.Tiles[Plots.Index[row..":-2"]].Terrace==Plots.LedgeOf(row))
end
-- The eleven new sections form one connected, two-stud-at-a-time route in height order.
for terrace=10,19 do
	local joined=false
	for _,tile in Plots.Tiles do
		if tile.Terrace==terrace then
			for _,neighborId in tile.Neighbors do
				local neighbor=Plots.Tiles[neighborId]
				if neighbor.Terrace==terrace+1 then
					assert(math.abs(neighbor.Height-tile.Height)<=2.0001)
					joined=true
				end
			end
		end
	end
	assert(joined,"height section "..terrace.." touches the next section")
end
assert(#Plots.Terraces[4]==54 and #Plots.Terraces[5]==20 and #Plots.Terraces[6]==24 and #Plots.Terraces[7]==24 and #Plots.Terraces[8]==31)
assert(not Plots.Footprint(Plots.Index["1:0"],"Saplings"))
assert(#Plots.Footprint(Plots.Index["2:0"],"Saplings")==9)
local anchor=Plots.Index["1:0"]
local bushBed=Plots.Footprint(anchor,"Bushes")
assert(#bushBed==4 and bushBed[1]==anchor and bushBed[2]==Plots.Index["1:1"]
	and bushBed[3]==Plots.Index["2:0"] and bushBed[4]==Plots.Index["2:1"])
assert(not Plots.Footprint(Plots.Index["2:0"],"Bushes"))
assert(not Plots.Footprint(Plots.Index["13:1"],"Bushes"))
local oversteepTreeAnchor
for id,tile in Plots.Tiles do
	local valid,crossesTooManyLevels=true,false
	for row=tile.Row-1,tile.Row+2 do
		for x=tile.X-1,tile.X+2 do
			local cell=Plots.Index[row..":"..x]
			if not cell then valid=false else
				if math.abs(Plots.Tiles[cell].Terrace-tile.Terrace)>1 then crossesTooManyLevels=true end
			end
		end
	end
	if valid and crossesTooManyLevels then oversteepTreeAnchor=id break end
end
assert(oversteepTreeAnchor and not Plots.Footprint(oversteepTreeAnchor,"Saplings",4),"trees cannot cross a step more than one ledge above or below")
local left,right,near,far=Plots.FootprintEdges(bushBed,anchor)
assert(not left and right and not near and far)
for _,crop in Catalog.Order.Bushes do
	assert(Catalog.UnitPrice(crop)*crop.Yield*crop.Harvests>crop.Price)
	assert(Catalog.Plantable("Seed:"..crop.Id)==crop and not Catalog.Plantable("Produce:"..crop.Id))
end
assert(Plots.Count>=335)
-- The final eleven upper sections occupy aligned, four-row depth bands.
assert(#Plots.Terraces==20 and #Plots.Terraces[15]==28 and #Plots.Terraces[16]==28 and #Plots.Terraces[17]==28 and Plots.Depth==36)
assert(Plots.Terraces[20][1]>Plots.Terraces[19][#Plots.Terraces[19]] and Plots.Tiles[Plots.Terraces[20][1]].Row>=33)
assert(Plots.Index["36:13"] and Plots.Index["36:-13"] and not Plots.Index["36:14"] and Plots.Index["32:12"])
assert(Plots.Count==495+81+2-17-12+81-6)
local fresh={Owned=Plots.Start,ExtraPlots={}}
local level,count=Plots.ActiveTerrace(fresh)
assert(level==1 and count==0 and Plots.Cost(level,count)==30)
assert(Plots.CanBuy(fresh,Plots.Index["2:0"],level) and not Plots.CanBuy(fresh,Plots.Index["4:0"],level))
for _,corner in {Plots.Index["2:-2"],Plots.Index["2:2"]} do assert(not Plots.CanBuy(fresh,corner,level)) end
for purchased=0,8 do assert(Plots.Cost(1,purchased+1)>Plots.Cost(1,purchased)) end
for _,id in Plots.Terraces[1] do if Plots.Tiles[id].UnlockRank>Plots.Start then fresh.ExtraPlots[tostring(id)]=true end end
level,count=Plots.ActiveTerrace(fresh)
assert(level==2 and count==0 and Plots.Cost(level,count)==200)
assert(Plots.Cost(2,1)>200 and Plots.Cost(3,0)==1_000)
local edge=Plots.Index["3:2"]
local diagonal=Plots.Index["3:3"]
assert(Plots.CanBuy(fresh,edge,level) and not Plots.CanBuy(fresh,diagonal,level))
fresh.ExtraPlots[tostring(edge)]=true
assert(Plots.CanBuy(fresh,diagonal,level) and not Plots.CanBuy(fresh,edge,level))
local later=Plots.Index["7:0"]
fresh.ExtraPlots[tostring(Plots.Index["6:0"])]=true
assert(not Plots.CanBuy(fresh,later,level))
for _,id in Plots.Terraces[2] do fresh.ExtraPlots[tostring(id)]=true end
level,count=Plots.ActiveTerrace(fresh)
assert(level==3 and count==1 and Plots.CanBuy(fresh,later,level))
assert(Plots.Cost(5,0)==50_000, "first level 4 plot costs 50k coins")
assert(Plots.Cost(4,0)==5_000 and Plots.Cost(6,0)==100_000, "upper levels follow the crop economy")
for terrace=1,#Plots.Terraces-1 do
	local startingOwned=terrace==1 and Plots.Start or 0
	local lastPurchase=#Plots.Terraces[terrace]-startingOwned-1
	assert(Plots.Cost(terrace,lastPurchase)<Plots.Cost(terrace+1,0), "plot price must not drop between terraces")
end
assert(Plots.Cost(#Plots.Terraces,#Plots.Terraces[#Plots.Terraces]-1)>1e10 and Plots.Cost(#Plots.Terraces,#Plots.Terraces[#Plots.Terraces]-1)<1e33)
assert(Catalog.UnitPrice(wheat,1)==8 and Catalog.UnitPrice(wheat,2)==10)
assert(Catalog.Yield(wheat,0)==wheat.Yield and Catalog.Yield(wheat,2)==wheat.Yield+2)
assert(Catalog.BonusCost(0,"Price")==2 and Catalog.BonusCost(0,"Yield")==3)

-- Price ranks: +50% each to +1,000%, then +500% each to +10,000%, about 100x in total.
assert(Catalog.PriceMaxRank==38 and Catalog.BonusCap(wheat,"Price")==38 and Catalog.BonusCap(wheat,"Yield")==Catalog.BonusMaxRank)
assert(Catalog.PricePercent(0)==0 and Catalog.PricePercent(1)==50 and Catalog.PricePercent(20)==1000)
assert(Catalog.PricePercent(21)==1500 and Catalog.PricePercent(38)==10000 and Catalog.PricePercent(60)==10000)
assert(Catalog.UnitPrice(wheat,38)==Catalog.UnitPrice(wheat)*101)
assert(Catalog.SaleAmount(Catalog.UnitPrice(wheat,38),1,0)==505)

-- Staggering: past the ~10M tier no category runs away from the others.
local ordered={}
for _,category in {grains,bushes,trees} do for _,crop in category do table.insert(ordered,crop) end end
table.sort(ordered,function(a,b) return a.Price<b.Price end)
local run,longest,lastCategory=0,0,nil
for _,crop in ordered do
	if crop.Price>1e7 then
		run=crop.Category==lastCategory and run+1 or 1
		longest=math.max(longest,run)
		lastCategory=crop.Category
	end
end
assert(longest<=2,"Grains, bushes and trees should leapfrog each other")
for _,category in {grains,bushes,trees} do
	for i=2,#category do assert(category[i].Price>category[i-1].Price*1.5) end
end

-- Pacing: coins per second from a 60 tile farm of one crop, and how long the best earlier crop
-- takes to pay for the next one. Early tiers are quick, late tiers take hours without rank upgrades.
local FARM_TILES=60
local function farmRate(crop,priceRank)
	local tiles=crop.Category=="Grains" and 1 or (crop.Category=="Bushes" and 4 or (crop.Footprint or 3)^2)
	local plants=math.floor(FARM_TILES/tiles)
	local unit=Catalog.UnitPrice(crop,priceRank)
	if crop.Category=="Grains" then return plants*unit*(crop.Yield-1)/(crop.Grow+crop.Ripen) end
	return plants*(unit*crop.Yield*crop.Harvests-crop.Price)/(crop.Grow+crop.Harvests*crop.Ripen)
end
local bestRate,bestRanked=0,0
local lateHours,hardest={},0
for _,crop in ordered do
	local hours=crop.Price/math.max(bestRate,1e-9)/3600
	if crop.Price<1e9 and bestRate>0 then assert(hours<.25,crop.Id.." should be quick early on") end
	if crop.Price>=1e13 then
		if hours>=1 then assert(crop.Price/bestRanked/3600<hours/20,"A fully ranked crop should skip ahead: "..crop.Id) end
		table.insert(lateHours,hours)
		hardest=math.max(hardest,hours)
	end
	bestRate=math.max(bestRate,farmRate(crop,0))
	bestRanked=math.max(bestRanked,farmRate(crop,38))
end
local lateTotal=0
for _,hours in lateHours do lateTotal+=hours end
assert(#lateHours>=19)
assert(lateTotal/#lateHours>=5,"Late crops should take hours each without rebirth upgrades")
assert(hardest>=100,"The steepest jumps should be nearly out of reach without upgrades")

-- The step between neighbours grows exponentially: each ladder's last jump is its steepest and the
-- grain ladder ends on about 5000x.
for _,ladder in Catalog.Pacing.Ladders do
	local crops=Catalog.Order[ladder.Category]
	local from
	for index,crop in crops do if crop.Id==ladder.From then from=index end end
	local previousRatio=0
	for index=from+1,#crops do
		local ratio=crops[index].Price/crops[index-1].Price
		assert(ratio>previousRatio,ladder.Category.." steps should keep growing at "..crops[index].Id)
		previousRatio=ratio
	end
end
assert(math.abs(grains[#grains].Price/grains[#grains-1].Price-5000)<50)
assert(grains[10].Price/grains[9].Price<7.1 and bushes[7].Price/bushes[6].Price<5.6)
for index=11,#grains do
	assert(grains[index].UnitPrice*grains[index].Yield/grains[index].Price<grains[index-1].UnitPrice*grains[index-1].Yield/grains[index-1].Price)
end

-- The Eclipse Tree: a 4x4 apex tree that costs 5000x the best grain and is the best earner per plot.
local eclipse=Catalog.Crops.EclipseTree
assert(eclipse.Apex and eclipse.Footprint==4 and eclipse==trees[#trees])
for _,list in {grains,bushes,trees} do
	for _,crop in list do assert(crop==eclipse or crop.Price<eclipse.Price) end
end
assert(math.abs(eclipse.Price/grains[#grains].Price-5000)<50)
assert(eclipse.Price<1e30,"Farm wallet limit is 1e33")
assert(eclipse.Harvests>=trees[#trees-1].Harvests and eclipse.Yield>trees[#trees-1].Yield)
assert(eclipse.UnitPrice*eclipse.Yield*eclipse.Harvests>=2.9*eclipse.Price)
for _,list in {grains,bushes,trees} do
	for _,crop in list do
		if crop~=eclipse then
			local plots=crop.Category=="Grains" and 1 or crop.Category=="Bushes" and 4 or 9
			assert(Catalog.UnitPrice(eclipse)*eclipse.Yield*eclipse.Harvests/16/(eclipse.Grow+eclipse.Harvests*eclipse.Ripen)
				>=Catalog.UnitPrice(crop)*crop.Yield*crop.Harvests/plots/(crop.Grow+crop.Harvests*crop.Ripen)*(crop.Price>1e9 and 1 or 0),
				"Per plot, the Eclipse Tree out-earns "..crop.Id)
		end
	end
end

-- Better crops cost more Rebirth Tokens: each crop in a list costs double the one before it, from the first.
local function tokens(id,rank,kind) return Catalog.BonusCost(rank,kind or "Price",Catalog.Crops[id]) end
for _,list in {grains,bushes,trees} do
	for index,crop in list do
		assert(Catalog.TierCost(crop)==2^(index-1),crop.Id)
		for _,kind in {"Price","Yield","Harvest"} do
			if index>1 then assert(Catalog.BonusCost(0,kind,crop)==Catalog.BonusCost(0,kind,list[index-1])*2,crop.Id.." "..kind) end
		end
	end
end
assert(tokens("Wheat",0)==2 and tokens("Barley",0)==4 and tokens("Oats",0)==8 and tokens("Wheat",0,"Yield")==3)
assert(tokens("Blueberry",0)==2 and tokens("Raspberry",0)==4 and tokens("Apple",0)==2 and tokens("Pear",0)==4)
assert(tokens("DragonAmaranth",0)==2*2^16 and tokens("EclipseTree",0)==2*2^17)
assert(tokens("DragonAmaranth",1)>tokens("DragonAmaranth",0))
assert(tokens("DragonAmaranth",0,"Harvest")>tokens("DragonAmaranth",0,"Yield"))
assert(Catalog.BonusCost(3,"Price")==Catalog.BonusCost(3,"Price",wheat))

-- Buy stall bonus: up to +100% buying power, so seeds cost half at the maximum rank.
assert(Catalog.BuyStallPrice(60,0)==60 and Catalog.BuyStallPrice(60,200)==30 and Catalog.BuyStallPrice(60,999)==30)
assert(Catalog.BuyStallPrice(10,100)==7 and Catalog.BuyStallPrice(1,200)==1)
assert(Catalog.BuyStallAttribute~=Catalog.GlobalSaleAttribute)

assert(Catalog.BonusCost(1,"Yield")>Catalog.BonusCost(0,"Yield"))
assert(Catalog.FormatCoins(.5)=="1")
assert(Catalog.FormatCoins(100)=="100")
assert(Catalog.RebirthTokens(9999999)==0 and Catalog.RebirthTokens(10000000)==5)
assert(Catalog.RebirthTokens(100000000)>5 and Catalog.BonusCost(1)>Catalog.BonusCost(0))
local rebirthRules={Minimum=10000000,StartTokens=1,IncomeMultiplier=1.1,TierGrowth=1.475,BonusBase={Price=1,Yield=1,Harvest=5}}
assert(FarmRebirth.Tokens(9999999,rebirthRules)==0)
assert(FarmRebirth.Tokens(10000000,rebirthRules)==1)
assert(FarmRebirth.Tokens(11000000,rebirthRules)==2)
assert(FarmRebirth.Tokens(100000000,rebirthRules)==25)
assert(FarmRebirth.Tokens(1000000000,rebirthRules)==49)
assert(FarmRebirth.Tokens(1000000000000,rebirthRules)==121)
assert(FarmRebirth.Tokens(4e25,rebirthRules)==450)
assert(FarmRebirth.Award(4e25,rebirthRules,true)==900)
assert(FarmRebirth.Tokens(1e33,rebirthRules)>FarmRebirth.Tokens(1e15,rebirthRules),"Awards continue to grow beyond 1e15 earned coins")
local dragonAmaranth=Catalog.Crops.DragonAmaranth
assert(FarmRebirth.BonusCost(0,"Price",dragonAmaranth,rebirthRules)==502)
assert(FarmRebirth.BonusCost(0,"Yield",dragonAmaranth,rebirthRules)==502)
assert(FarmRebirth.BonusCost(0,"Harvest",dragonAmaranth,rebirthRules)==2510)
assert(FarmRebirth.BonusCost(0,"Price",Catalog.Crops.EclipseTree,rebirthRules)==741)
assert(Catalog.Item("Seed:Wheat")==wheat and not Catalog.Item("Ore:Wheat") and not Catalog.Item(true))
assert(wheat.Name=="Bag of wheat seeds")
assert(Catalog.Plantable("Seed:Wheat")==wheat and Catalog.Plantable("Produce:Wheat")==wheat)
assert(Catalog.Plantable("Seed:Apple")==Catalog.Crops.Apple and not Catalog.Plantable("Produce:Apple"))
-- Jingles' candy crops: paid in candy canes, never sold at the stalls.
local candySpec={CandyCane={"Grains",1,0,180,3,1},CandyBush={"Bushes",100,600,120,10,25},CandyForest={"Saplings",10000,0,1200,15000,1}}
assert(#Catalog.Order.Candy==4)
for id,spec in candySpec do
	local crop=Catalog.Crops[id]
	assert(crop and crop.Candy and crop.Category==spec[1] and crop.CandyPrice==spec[2])
	assert(crop.Grow==spec[3] and crop.Ripen==spec[4] and crop.Yield==spec[5] and crop.Harvests==spec[6])
	assert(crop.Price==0 and Catalog.UnitPrice(crop)==0 and Catalog.Plantable("Seed:"..id)==crop)
	for _,category in {"Grains","Bushes","Saplings"} do assert(not table.find(Catalog.Order[category],crop)) end
end
assert(#Plots.Footprint(Plots.Index["2:0"],Catalog.Crops.CandyForest.Category)==9)
local gemTree=Catalog.Crops.ChristmasGemTree
assert(gemTree and gemTree.Candy and gemTree.Gem and gemTree.Footprint==4 and gemTree.CandyPrice==100000)
assert(gemTree.Grow==24*60*60 and gemTree.Ripen==300 and gemTree.Harvests==50 and gemTree.GemYield==20)
assert(Catalog.Item("Seed:ChristmasGemTree")==gemTree and Catalog.Plantable("Seed:ChristmasGemTree")==gemTree)
assert(#Plots.Footprint(Plots.Index["2:0"],gemTree.Category,gemTree.Footprint)==16)
-- Admin Farm view: real plots for every crop, grains then bushes then trees, in catalogue order.
do
	local Layout=require("../src/FarmViewLayout")
	local baseCount,baseIndex=Plots.Count,0
	for _ in Plots.Index do baseIndex+=1 end
	local view=Layout.Register(Plots,Catalog)
	assert(Layout.Register(Plots,Catalog)==view,"registering twice changes nothing")
	assert(Plots.Count==baseCount and #Plots.UnlockOrder==baseCount,"the farms' own tiles keep their IDs and count")
	assert(#view.Rows==3 and view.Rows[1].Category=="Grains" and view.Rows[2].Category=="Bushes" and view.Rows[3].Category=="Saplings")
	assert(view.Rows[1].Depth==1 and view.Rows[2].Depth==3 and view.Rows[3].Depth==4)
	local claimed={}
	for _,row in view.Rows do
		local crops=Catalog.Order[row.Category]
		assert(#row.Beds==#crops)
		local previousEdge=-math.huge
		for index,bed in row.Beds do
			assert(bed.Crop==crops[index],"beds follow catalogue order")
			assert(bed.Column>previousEdge,"beds in a row never overlap")
			previousEdge=bed.Column+bed.Tiles-1
			assert(#bed.Ids==bed.Tiles*bed.Tiles)
			for _,id in bed.Ids do
				assert(not claimed[id] and id>=Plots.AdminStart and Plots.Tiles[id].Admin)
				claimed[id]=true
			end
			-- Planting where the bed's anchor says must fit the crop's footprint inside its own bed.
			local footprint=Plots.Footprint(bed.AnchorId,bed.Crop.Category,bed.Crop.Footprint)
			assert(footprint,bed.Crop.Id.." fits its bed")
			for _,id in footprint do assert(table.find(bed.Ids,id),bed.Crop.Id.." stays inside its bed") end
			assert(#footprint==bed.Size*bed.Size or bed.Crop.Category=="Grains")
		end
	end
	assert(view.Rows[2].Line>=view.Rows[1].Line+view.Rows[1].Depth and view.Rows[3].Line>=view.Rows[2].Line+view.Rows[2].Depth)
	assert(view.Rows[3].Beds[#view.Rows[3].Beds].Crop==Catalog.Crops.EclipseTree)
	-- Admin plots belong to a profile only while the session sets AdminFarm.
	local adminTile=view.Rows[1].Beds[1].AnchorId
	assert(not Plots.Owns({Owned=Plots.Start,ExtraPlots={}},adminTile) and Plots.Owns({Owned=Plots.Start,ExtraPlots={},AdminFarm=true},adminTile))
	assert(Plots.Owns({Owned=Plots.Start,ExtraPlots={},AdminFarm=true},Plots.UnlockOrder[1]) and not Plots.Owns({Owned=1,ExtraPlots={},AdminFarm=true},Plots.UnlockOrder[2]))
end
-- Pip's offers: the same for everyone, the traded can is one of the first five, the half-price can is any.
do
	local order={}
	for index=1,10 do table.insert(order,"Can"..index) end
	local first=Catalog.PedlarOffer(481234,order)
	local again=Catalog.PedlarOffer(481234,order)
	assert(first.TradeCan==again.TradeCan and first.Crop==again.Crop and first.Count==again.Count and first.HalfCan==again.HalfCan)
	local trades,halves,crops,categories,changed={},{},{},{},false
	for seed=1,5000 do
		local offer=Catalog.PedlarOffer(seed,order)
		local index=table.find(order,offer.TradeCan)
		assert(index and index<=5,"traded can is one of the first five")
		assert(offer.Count==Catalog.PedlarTradeCounts[index])
		assert(Catalog.Crops[offer.Crop] and not Catalog.Crops[offer.Crop].Candy)
		assert(table.find(order,offer.HalfCan))
		trades[offer.TradeCan]=true;halves[offer.HalfCan]=true;crops[offer.Crop]=true
		categories[Catalog.Crops[offer.Crop].Category]=true
		if seed>1 and offer.TradeCan~=Catalog.PedlarOffer(seed-1,order).TradeCan then changed=true end
	end
	local function size(set) local n=0;for _ in set do n+=1 end;return n end
	assert(size(trades)==5 and size(halves)==10,"every first-five can can be traded and every can can be half price")
	assert(size(crops)>=50 and size(categories)==3 and changed,"any crop or fruit can be asked for, and each hour differs")
	local both=false
	for seed=1,5000 do local offer=Catalog.PedlarOffer(seed,order);if offer.TradeCan==offer.HalfCan then both=true;break end end
	assert(both,"the half-price can may be the traded one")
end
print("PASS: 10-coin wheat start, exponential crop catalogue, candy crops, terraces, 3×3 and 4×4 tree footprints, and rebirth pricing")

do
	local Rocks=require("../src/FarmRocks")
	local layout=Rocks.Build(Plots)
	assert(layout.ByTile[Plots.Index["2:-2"]].Key==Rocks.MovedCornerKey and layout.ByTile[Plots.Index["2:2"]].Key=="2:2")
	assert(not layout.ByTile[Plots.Index["2:1"]])
	local again=Rocks.Build(Plots)
	assert(#layout.List==#again.List and layout.List[1].Key==again.List[1].Key,"the rock layout is fixed")
	local squares,boulders={},0
	for _,rock in layout.List do
		squares[rock.Ledge]=(squares[rock.Ledge] or 0)+#rock.Cells
		assert(#rock.Cells==rock.Size*rock.Size and rock.Cost==rock.Ledge*20*#rock.Cells,"cost is 20 Gems per square per ledge")
		if rock.Size>1 then
			boulders+=1
			assert(rock.Ledge>=5,"boulders only on later ledges")
			local first=Plots.Tiles[rock.Cells[1]]
			for _,id in rock.Cells do
				assert(Plots.Tiles[id].Terrace==rock.Ledge and Plots.Tiles[id].Height==first.Height,"a boulder lies on one ledge")
			end
		end
		for _,id in rock.Cells do
			assert(Plots.Tiles[id].UnlockRank>Plots.Start and layout.ByTile[id]==rock,"no rock on the starting plots, none overlap")
		end
		assert(layout.ByKey[rock.Key]==rock)
	end
	for ledge=1,#Plots.Terraces do
		local expected=math.ceil(#Plots.Terraces[ledge]/6)
		assert(squares[ledge]==expected,"ledge "..ledge.." has one covered square per six plots, rounded up")
	end
	assert(squares[1]==2 and squares[4]==9)
	assert(boulders>0)
	assert(Rocks.Cost(3,1)==60 and Rocks.Cost(3,2)==240 and Rocks.Cost(13,2)==1040 and Rocks.Cost(20,2)==1600)
	print("PASS: rocks and boulders cover one square per six plots, cost 20 Gems per square per ledge")
end
