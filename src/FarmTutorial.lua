local Tutorial={
	Buy=1,Plant=2,Harvest=3,CollectFirst=4,PlantTwo=5,HarvestTwo=6,
	CollectTwo=7,Replant=8,Sell=9,CollectFinal=10,Complete=11,
	Version=5,
}
local rewards={[Tutorial.CollectFirst]=10,[Tutorial.CollectTwo]=20,[Tutorial.CollectFinal]=25}
local goals={Barley="TutorialBarleyDone",Plot="TutorialPlotDone",Energy="TutorialEnergyDone"}
local phases={Barley="TutorialBarleyPhase",Plot="TutorialPlotPhase",Energy="TutorialEnergyPhase"}
Tutorial.Lessons={
	{Id="Welcome",Title="Welcome Tutorial",Description="Get started with your first crops and sale.",Prize="Watering Can & coins"},
	{Id="Barley",Title="Grow Barley",Description="Buy Barley seed and plant it on your farm.",Prize="10 coins"},
	{Id="Plot",Title="Expand your farm",Description="Buy a plot and grow four grains.",Prize="10 coins"},
	{Id="Energy",Title="Energy and recovery",Description="Learn how bread and benches help you recover.",Prize="Energy Drink",Optional=true},
}

function Tutorial.Done(data,id)
	if id=="Welcome" then return data.Tutorial==Tutorial.Complete or data.TutorialSkipped==true end
	return data[goals[id]]==true
end

function Tutorial.BasicsDone(data)
	return Tutorial.Done(data,"Welcome") and Tutorial.Done(data,"Barley") and Tutorial.Done(data,"Plot")
end

function Tutorial.Adopt(data)
	data.Tutorial=Tutorial.Complete
	data.TutorialRewardClaimed=true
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
local goalReward=10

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
	data.TutorialRewardClaimed=data.TutorialRewardClaimed==true
	if data.TutorialCompletionPending==nil then
		data.TutorialCompletionPending=data.Tutorial==Tutorial.Complete and not data.TutorialSkipped and not data.TutorialRewardClaimed
	else
		data.TutorialCompletionPending=data.TutorialCompletionPending==true
	end
	if not goals[data.TutorialGoal] or data[goals[data.TutorialGoal]]==true then data.TutorialGoal=nil end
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
	local field=phases[goal or data.TutorialGoal]
	return field and (data[field] or "Buy")
end

function Tutorial.CanBuy(data,id)
	if data.TutorialGoal then return data.TutorialGoal=="Barley" and id=="Barley" and Tutorial.GoalPhase(data)=="Buy" end
	local step=Tutorial.Step(data)
	return step==Tutorial.Complete or step==Tutorial.Buy and id=="Wheat"
end

function Tutorial.CanPlant(data,kind,id,grain)
	if data.TutorialGoal then
		if Tutorial.GoalPhase(data)~="Plant" then return false end
		if data.TutorialGoal=="Plot" then return grain and kind=="Produce" and id==data.TutorialPlotGrain end
		return id=="Barley"
	end
	local step=Tutorial.Step(data)
	return step==Tutorial.Complete or id=="Wheat" and (step==Tutorial.Plant and kind=="Seed"
		or (step==Tutorial.PlantTwo or step==Tutorial.Replant) and kind=="Produce")
end

function Tutorial.CanHarvest(data,id,grain)
	if data.TutorialGoal then return grain and Tutorial.GoalPhase(data)=="Harvest" end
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
	local step=Tutorial.Step(data)
	if step==Tutorial.CollectFinal and data.TutorialOldFinal then return 20 end
	local prize=data.TutorialGoalPrize
	return rewards[step] or (prize and prize~="Energy" and goalReward or nil)
end
function Tutorial.ClaimCoins(data)
	if data.TutorialGoalPrize and data.TutorialGoalPrize~="Energy" then
		data[goals[data.TutorialGoalPrize]]=true
		data.TutorialGoalPrize=nil
		return goalReward
	end
	local step=Tutorial.Step(data)
	local amount=Tutorial.CoinReward(data)
	if not amount then return nil end
	data.Tutorial=step==Tutorial.CollectFirst and Tutorial.PlantTwo
		or step==Tutorial.CollectTwo and Tutorial.Replant or Tutorial.Complete
	data.TutorialOldFinal=nil
	return amount
end
function Tutorial.RewardReady(data)
	return data.Tutorial==Tutorial.Complete and not data.TutorialSkipped and not data.TutorialRewardClaimed
end
function Tutorial.CompletionVisible(data)
	return data.TutorialCompletionPending==true and not data.TutorialSkipped and data.TutorialGoal==nil
end
function Tutorial.SelectGoal(data,goal)
	if type(goal)~="string" or not goals[goal] or data[goals[goal]]==true then return false end
	if goal=="Energy" then
		if not Tutorial.BasicsDone(data) or data.TutorialGoal or data.TutorialGoalPrize then return false end
		data.TutorialGoal=goal
		return true
	end
	if not Tutorial.CompletionVisible(data) or data.Tutorial~=Tutorial.Complete or not data.TutorialRewardClaimed or data.TutorialGoalPrize then return false end
	data.TutorialGoal=goal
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

function Tutorial.ClaimEnergy(data)
	if data.TutorialGoalPrize~="Energy" then return false end
	data.TutorialGoalPrize=nil
	data.TutorialEnergyDone=true
	return true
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
