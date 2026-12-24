local Tutorial={
	Buy=1,Plant=2,Harvest=3,CollectFirst=4,PlantTwo=5,HarvestTwo=6,
	CollectTwo=7,Replant=8,Sell=9,CollectFinal=10,Complete=11,
	Version=5,
}
local rewards={[Tutorial.CollectFirst]=10,[Tutorial.CollectTwo]=20,[Tutorial.CollectFinal]=35}
local goals={Barley="TutorialBarleyDone",Plot="TutorialPlotDone",Energy="TutorialEnergyDone",Upgrades="TutorialUpgradesDone",AdvancedFarming="TutorialAdvancedFarmingDone",Farmers="TutorialFarmersDone"}
local phases={Barley="TutorialBarleyPhase",Plot="TutorialPlotPhase",Energy="TutorialEnergyPhase",Upgrades="TutorialUpgradesPhase"}
local plotPrize=50
Tutorial.ItemPrizes={Barley="WateringCan",Energy="EnergyDrink",Upgrades="SuperBoost",AdvancedFarming="EnergyFudge",Farmers="SuperBoost"}
Tutorial.AdvancedRowSize=5
Tutorial.RunDestination="PickaxeShop"
Tutorial.RunDistance=18
Tutorial.Lessons={
	{Id="Welcome",Title="Welcome Tutorial",Description="Get started with your first crops and sale.",Prize="Coins"},
	{Id="Barley",Title="Grow Barley",Description="Buy Barley seed and plant it on your farm.",Prize="Watering Can"},
	{Id="Plot",Title="Expand your farm",Description="Buy a plot and grow four grains.",Prize=plotPrize.." coins"},
	{Id="Energy",Title="Energy and recovery",Description="Learn how bread and benches help you recover.",Prize="Energy Drink",Optional=true},
	{Id="Upgrades",Title="Running upgrade",Description="Buy your first upgrade and try running.",Prize="Super Boost sweet",Optional=true},
	{Id="AdvancedFarming",Title="Advanced farming",Description="Hold Plant and Harvest as you walk along a row.",Prize="3 Energy Fudge",Optional=true,Exitable=true,
		Requirements={
			{Key="Coins",Minimum=50,Label="Have 50 coins"},
			{Key="ClearTiles",Minimum=Tutorial.AdvancedRowSize,Label="First-row tiles owned and clear",ShowCount=true},
			{Key="BagSpace",Minimum=20,Label="Have 20 free Bag spaces"},
		}},
	{Id="Farmers",Title="Farmers",Description="Hire a farmer, assign a crop and make a sale.",Prize="Super Boost sweet",Optional=true,Exitable=true,
		Requirements={
			{Key="Rebirths",Minimum=1,Label="Rebirth at least once"},
			{Key="FarmerReady",Minimum=1,Label="Have a farmer or enough coins to hire a Farmhand"},
		}},
}
local lessons={}
for _,lesson in Tutorial.Lessons do lessons[lesson.Id]=lesson end

function Tutorial.MeetsRequirements(id,values)
	local lesson=lessons[id]
	for _,requirement in lesson and lesson.Requirements or {} do
		if ((values and values[requirement.Key]) or 0)<requirement.Minimum then return false end
	end
	return true
end

function Tutorial.CancelGoal(data)
	local lesson=lessons[data.TutorialGoal]
	if not lesson or not lesson.Exitable then return false end
	data.TutorialGoal=nil
	if lesson.Id=="AdvancedFarming" then data.TutorialAdvancedFarmingProgress=nil end
	return true
end

-- Crop transactions persist. The walk across the row starts over on each press.
function Tutorial.RowColumn(phase,count)
	if count<0 or count>=Tutorial.AdvancedRowSize then return nil end
	if phase=="Plant" then return count+1 end
	if phase=="Harvest" then return Tutorial.AdvancedRowSize-count end
end

function Tutorial.AdvancedColumn(data)
	if data.TutorialGoal~="AdvancedFarming" then return nil end
	return Tutorial.RowColumn(Tutorial.GoalPhase(data),(data.TutorialAdvancedFarmingProgress or 0)%Tutorial.AdvancedRowSize)
end

function Tutorial.RowStep(data,hold,column)
	if not hold or data.TutorialGoal~="AdvancedFarming" or hold.Phase~=Tutorial.GoalPhase(data) then return end
	if not column or column~=Tutorial.RowColumn(hold.Phase,hold.Count) then return end
	local worked=data.TutorialAdvancedFarmingProgress%Tutorial.AdvancedRowSize
	if hold.Count<worked then return "Retrace" end
	if hold.Count==worked then return hold.Phase end
end

function Tutorial.AdvanceFarming(data)
	local progress=(data.TutorialAdvancedFarmingProgress or 0)+1
	if progress==3*Tutorial.AdvancedRowSize then
		data.TutorialAdvancedFarmingProgress=nil
		data.TutorialGoal=nil
		data.TutorialGoalPrize="AdvancedFarming"
	else
		data.TutorialAdvancedFarmingProgress=progress
	end
end

function Tutorial.Done(data,id)
	if id=="Welcome" then return data.Tutorial==Tutorial.Complete or data.TutorialSkipped==true end
	return data[goals[id]]==true
end

function Tutorial.BasicsDone(data)
	return Tutorial.Done(data,"Welcome") and Tutorial.Done(data,"Barley") and Tutorial.Done(data,"Plot")
end

function Tutorial.Adopt(data)
	data.Tutorial=Tutorial.Complete
	data.TutorialBarleyDone=true
	data.TutorialPlotDone=true
	data.TutorialCompletionPending=false
	data.TutorialGoal=nil
	data.TutorialGoalPrize=nil
end

function Tutorial.SkipBasics(data)
	if data.TutorialGoal or data.TutorialGoalPrize or not Tutorial.Done(data,"Welcome") or Tutorial.CoinReward(data) then return false end
	if Tutorial.BasicsDone(data) then return false end
	Tutorial.Adopt(data)
	return true
end

-- Convert older tutorial steps without removing crops or replaying completed rewards.
function Tutorial.Restore(data,seeds,wheat)
	if data.TutorialVersion~=Tutorial.Version and data.TutorialVersion~=4 then
		local version=data.TutorialVersion
		local old=math.floor(tonumber(data.Tutorial) or 1)
		if version~=2 and version~=3 then
			old=math.clamp(old,1,5)
			if old==5 then
				old=10
				data.TutorialRewardClaimed=true
			elseif old==4 and wheat<2 then
				old=seeds>0 and 2 or 1
				for _,crop in data.Crops or {} do
					if type(crop)=="table" and crop.Kind=="Wheat" then old=3;break end
				end
			end
		elseif version==2 then
			old=math.clamp(old,1,9)
			if old>=8 then old+=1 end
		end
		old=math.clamp(old,1,10)
		local planted=math.clamp(math.floor(tonumber(data.TutorialPlanted) or 0),0,4)
		local harvested=math.clamp(math.floor(tonumber(data.TutorialHarvested) or 0),0,4)
		local map={[1]=1,[2]=2,[3]=3,[4]=Tutorial.CollectFirst,[5]=Tutorial.HarvestTwo,
			[6]=Tutorial.Replant,[7]=Tutorial.Replant,[8]=Tutorial.Replant,[9]=Tutorial.Sell,[10]=Tutorial.Complete}
		data.Tutorial=map[old]
		data.TutorialPlanted=0
		data.TutorialHarvested=0
		if old==4 and planted>0 then
			data.Tutorial=Tutorial.PlantTwo
			data.TutorialPlanted=math.min(planted,1)
			data.TutorialHarvested=math.min(harvested,1)
		elseif old==5 then
			data.TutorialHarvested=math.min(harvested,1)
		elseif old==8 then
			data.TutorialPlanted=math.min(planted,2)
			if data.TutorialPlanted==2 then data.Tutorial=Tutorial.Sell;data.TutorialPlanted=0 end
		end
		for _,crop in data.Crops or {} do
			if type(crop)=="table" then
				crop.TutorialRound=crop.TutorialRound==4 and Tutorial.PlantTwo or nil
			end
		end
	end
	if data.TutorialVersion~=Tutorial.Version then
		if data.Tutorial==Tutorial.CollectFinal then data.TutorialOldFinal=true end
		if data.Tutorial==Tutorial.Sell then
			local planted=0
			for _,entry in data.Crops or {} do
				if type(entry)=="table" and entry.Kind=="Wheat" then planted+=1 end
			end
			if planted<3 and planted+wheat>=3 then
				data.Tutorial=Tutorial.Replant
				data.TutorialPlanted=planted
			end
		end
		data.TutorialVersion=Tutorial.Version
	end
	data.Tutorial=math.clamp(math.floor(tonumber(data.Tutorial) or 1),1,Tutorial.Complete)
	data.TutorialPlanted=math.clamp(math.floor(tonumber(data.TutorialPlanted) or 0),0,2)
	data.TutorialHarvested=math.clamp(math.floor(tonumber(data.TutorialHarvested) or 0),0,2)
	data.TutorialSold=math.clamp(math.floor(tonumber(data.TutorialSold) or 0),0,2)
	if data.TutorialCompletionPending==nil then
		data.TutorialCompletionPending=data.Tutorial==Tutorial.Complete and not data.TutorialSkipped and not Tutorial.BasicsDone(data)
	else
		data.TutorialCompletionPending=data.TutorialCompletionPending==true
	end
	if not goals[data.TutorialGoal] or data[goals[data.TutorialGoal]]==true then data.TutorialGoal=nil end
	if data.TutorialGoal=="AdvancedFarming" then
		data.TutorialAdvancedFarmingProgress=math.clamp(math.floor(tonumber(data.TutorialAdvancedFarmingProgress) or 0),0,3*Tutorial.AdvancedRowSize-1)
	else
		data.TutorialAdvancedFarmingProgress=nil
	end
	if not goals[data.TutorialGoalPrize] or data[goals[data.TutorialGoalPrize]]==true then data.TutorialGoalPrize=nil end
end

function Tutorial.Step(data)
	return data.TutorialSkipped and Tutorial.Complete or data.Tutorial
end
function Tutorial.Progress(data)
	local step=Tutorial.Step(data)
	if step==Tutorial.PlantTwo or step==Tutorial.Replant then return data.TutorialPlanted end
	if step==Tutorial.HarvestTwo then return data.TutorialHarvested end
	if step==Tutorial.Sell then return data.TutorialSold end
	return 0
end
function Tutorial.AnalyticsStep(data)
	return Tutorial.Step(data)==Tutorial.Complete and 5 or math.min(Tutorial.Step(data),4)
end
function Tutorial.Bought(data,id)
	if id~="Wheat" or Tutorial.Step(data)~=Tutorial.Buy then return false end
	data.Tutorial=Tutorial.Plant
	return true
end
function Tutorial.GoalPhase(data,goal)
	goal=goal or data.TutorialGoal
	if goal=="AdvancedFarming" then
		local progress=data.TutorialAdvancedFarmingProgress or 0
		return progress<Tutorial.AdvancedRowSize and "Buy" or progress<2*Tutorial.AdvancedRowSize and "Plant" or "Harvest"
	end
	if goal=="Farmers" then
		if not next(data.Farmers or {}) then return "Hire" end
		return next(data.FarmerPlots or {}) and "Sell" or "Assign"
	end
	local field=phases[goal]
	return field and (data[field] or "Buy")
end

-- Players can earn coins and grow crops while learning to use farmers.
function Tutorial.BlocksFarmWork(data)
	return data.TutorialGoal~=nil and data.TutorialGoal~="Farmers"
end

function Tutorial.CanBuy(data,id)
	if data.TutorialGoal=="AdvancedFarming" then return id=="Wheat" and Tutorial.GoalPhase(data)=="Buy" end
	if Tutorial.BlocksFarmWork(data) then return data.TutorialGoal=="Barley" and id=="Barley" and Tutorial.GoalPhase(data)=="Buy" end
	local step=Tutorial.Step(data)
	return step==Tutorial.Complete or step==Tutorial.Buy and id=="Wheat"
end

function Tutorial.CanPlant(data,kind,id,grain)
	if Tutorial.BlocksFarmWork(data) then
		if Tutorial.GoalPhase(data)~="Plant" then return false end
		if data.TutorialGoal=="AdvancedFarming" then return id=="Wheat" and kind=="Seed" end
		if data.TutorialGoal=="Plot" then return grain and kind=="Produce" and id==data.TutorialPlotGrain end
		return id=="Barley"
	end
	local step=Tutorial.Step(data)
	return step==Tutorial.Complete or id=="Wheat" and (step==Tutorial.Plant and kind=="Seed"
		or (step==Tutorial.PlantTwo or step==Tutorial.Replant) and kind=="Produce")
end

function Tutorial.CanHarvest(data,id,grain)
	if data.TutorialGoal=="AdvancedFarming" then return id=="Wheat" and Tutorial.GoalPhase(data)=="Harvest" end
	if Tutorial.BlocksFarmWork(data) then return grain and Tutorial.GoalPhase(data)=="Harvest" end
	local step=Tutorial.Step(data)
	return step==Tutorial.Complete or id=="Wheat" and (step==Tutorial.Harvest or step==Tutorial.PlantTwo or step==Tutorial.HarvestTwo)
end
function Tutorial.Planted(data,kind,entry)
	if entry.Kind~="Wheat" then return end
	local step=Tutorial.Step(data)
	if step==Tutorial.Plant then
		data.Tutorial=Tutorial.Harvest
	elseif (step==Tutorial.PlantTwo or step==Tutorial.Replant) and kind=="Produce" then
		if step==Tutorial.PlantTwo then entry.TutorialRound=Tutorial.PlantTwo end
		data.TutorialPlanted+=1
		if data.TutorialPlanted==(step==Tutorial.Replant and 3 or 2) then
			data.Tutorial=step==Tutorial.PlantTwo and Tutorial.HarvestTwo or Tutorial.Sell
			data.TutorialPlanted=0
		end
	end
end
function Tutorial.Harvested(data,entry)
	if entry.Kind~="Wheat" then return end
	local step=Tutorial.Step(data)
	if step==Tutorial.Harvest then data.Tutorial=Tutorial.CollectFirst;return end
	if entry.TutorialRound==Tutorial.PlantTwo and (step==Tutorial.PlantTwo or step==Tutorial.HarvestTwo) then
		entry.TutorialRound=nil
		data.TutorialHarvested+=1
		if data.TutorialHarvested==2 then
			data.Tutorial=Tutorial.CollectTwo
			data.TutorialHarvested=0
		end
	end
end
function Tutorial.Sold(data,id,amount)
	if id~="Wheat" or Tutorial.Step(data)~=Tutorial.Sell then return false end
	if not amount or amount<1 then return false end
	data.Tutorial=Tutorial.CollectFinal
	data.TutorialCompletionPending=true
	return true
end
function Tutorial.CoinReward(data)
	if data.TutorialGoal=="Upgrades" then return nil end
	if data.TutorialGoalPrize then return data.TutorialGoalPrize=="Plot" and plotPrize or nil end
	local step=Tutorial.Step(data)
	if step==Tutorial.CollectFinal and data.TutorialOldFinal then return 20 end
	return rewards[step]
end
function Tutorial.ClaimCoins(data)
	if data.TutorialGoalPrize=="Plot" then
		data.TutorialPlotDone=true
		data.TutorialGoalPrize=nil
		return plotPrize
	end
	local step=Tutorial.Step(data)
	local amount=Tutorial.CoinReward(data)
	if not amount then return nil end
	data.Tutorial=step==Tutorial.CollectFirst and Tutorial.PlantTwo
		or step==Tutorial.CollectTwo and Tutorial.Replant or Tutorial.Complete
	data.TutorialOldFinal=nil
	return amount
end
function Tutorial.CompletionVisible(data)
	return data.TutorialCompletionPending==true and not data.TutorialSkipped and data.TutorialGoal==nil
end
function Tutorial.SelectGoal(data,goal,ownsRun,requirements)
	if type(goal)~="string" or not goals[goal] or Tutorial.Done(data,goal) or data.TutorialGoal or data.TutorialGoalPrize then return false end
	if not Tutorial.MeetsRequirements(goal,requirements) then return false end
	if goal=="AdvancedFarming" or goal=="Energy" or goal=="Farmers" then
		if not Tutorial.BasicsDone(data) then return false end
	elseif goal=="Upgrades" then
		if ownsRun or not Tutorial.BasicsDone(data) then return false end
	elseif not Tutorial.Done(data,"Welcome") then return false end
	data.TutorialGoal=goal
	if goal=="AdvancedFarming" then data.TutorialAdvancedFarmingProgress=0 end
	return true
end

function Tutorial.EnergyStep(data,from,to)
	if data.TutorialGoal~="Energy" or Tutorial.GoalPhase(data)~=from then return false end
	if to then
		data.TutorialEnergyPhase=to
	else
		data.TutorialGoal=nil
		data.TutorialEnergyPhase=nil
		data.TutorialGoalPrize="Energy"
	end
	return true
end

function Tutorial.UpgradeStep(data,from,to)
	if data.TutorialGoal~="Upgrades" or Tutorial.GoalPhase(data)~=from then return false end
	data.TutorialUpgradesPhase=to
	if not to then
		data.TutorialGoal=nil
		data.TutorialGoalPrize="Upgrades"
	end
	return true
end

function Tutorial.FarmerSold(data)
	if data.TutorialGoal~="Farmers" then return false end
	data.TutorialGoal=nil
	data.TutorialGoalPrize="Farmers"
	return true
end

function Tutorial.ClaimItem(data)
	local goal=data.TutorialGoalPrize
	local item=Tutorial.ItemPrizes[goal]
	if not item then return nil end
	data.TutorialGoalPrize=nil
	data[goals[goal]]=true
	return item
end

function Tutorial.GoalPurchased(data,goal,needsHarvest)
	if data.TutorialGoal~=goal or Tutorial.GoalPhase(data)~="Buy" then return false end
	data[phases[goal]]=needsHarvest and "Harvest" or "Plant"
	return true
end

function Tutorial.GoalHarvested(data,id)
	if Tutorial.GoalPhase(data)~="Harvest" then return end
	if data.TutorialGoal=="Plot" then data.TutorialPlotGrain=id end
	data[phases[data.TutorialGoal]]="Plant"
end

function Tutorial.GoalPlanted(data,id,plantedGrains,grainInBag)
	local goal=data.TutorialGoal
	if Tutorial.GoalPhase(data)~="Plant" then return false end
	if goal=="Plot" and plantedGrains<4 then
		if not grainInBag then
			data[phases.Plot]="Harvest"
			data.TutorialPlotGrain=nil
		end
		return false
	end
	if goal=="Barley" and id~="Barley" then return false end
	data.TutorialGoal=nil
	data[phases[goal]]=nil
	if goal=="Plot" then data.TutorialPlotGrain=nil end
	data.TutorialGoalPrize=goal
	return true
end
return Tutorial
