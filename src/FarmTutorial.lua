local Tutorial={Buy=1,Plant=2,Harvest=3,PlantTwo=4,HarvestTwo=5,PlantFour=6,HarvestFour=7,Replant=8,Sell=9,Complete=10}
-- Planting steps: how many harvested wheat to plant.
local batches={[Tutorial.PlantTwo]=2,[Tutorial.PlantFour]=4,[Tutorial.Replant]=4}
-- Planting steps whose plants must then be harvested, and how many.
local harvests={[Tutorial.PlantTwo]=2,[Tutorial.PlantFour]=4}

function Tutorial.Restore(data,seeds,wheat)
	if data.TutorialVersion==3 then
		data.Tutorial=math.clamp(math.floor(tonumber(data.Tutorial) or 1),Tutorial.Buy,Tutorial.Complete)
		for _,key in {"TutorialPlanted","TutorialHarvested"} do
			data[key]=math.clamp(math.floor(tonumber(data[key]) or 0),0,4)
		end
	elseif data.TutorialVersion==2 then
		-- Version 2 had no replanting step: its Sell and Complete moved up by one.
		local old=math.clamp(math.floor(tonumber(data.Tutorial) or 1),Tutorial.Buy,9)
		data.Tutorial=old>=8 and old+1 or old
		for _,key in {"TutorialPlanted","TutorialHarvested"} do
			data[key]=math.clamp(math.floor(tonumber(data[key]) or 0),0,4)
		end
		data.TutorialVersion=3
	else
		local old=math.clamp(math.floor(tonumber(data.Tutorial) or 1),1,5)
		data.Tutorial=old
		if old==5 then
			data.Tutorial=Tutorial.Complete
			data.TutorialRewardClaimed=true
		elseif old==4 and wheat<2 then
			data.Tutorial=seeds>0 and Tutorial.Plant or Tutorial.Buy
			for _,crop in data.Crops do
				if type(crop)=="table" and crop.Kind=="Wheat" then data.Tutorial=Tutorial.Harvest;break end
			end
		end
		data.TutorialVersion=3
		data.TutorialPlanted=0
		data.TutorialHarvested=0
	end
	data.TutorialRewardClaimed=data.TutorialRewardClaimed==true
end

function Tutorial.Step(data)
	return data.TutorialSkipped and Tutorial.Complete or data.Tutorial
end

-- Plants or harvests done so far in the current counted step, for the checklist.
function Tutorial.Progress(data)
	local step=Tutorial.Step(data)
	if batches[step] then return data.TutorialPlanted end
	if step==Tutorial.HarvestTwo or step==Tutorial.HarvestFour then return data.TutorialHarvested end
	return 0
end

function Tutorial.AnalyticsStep(data)
	local step=data.Tutorial
	return step==Tutorial.Complete and 5 or math.min(step,4)
end

function Tutorial.Bought(data,id)
	if id~="Wheat" or Tutorial.Step(data)~=Tutorial.Buy then return false end
	data.Tutorial=Tutorial.Plant
	return true
end

function Tutorial.CanPlant(data,kind)
	local step=Tutorial.Step(data)
	return step<=Tutorial.Plant or step==Tutorial.Complete or batches[step]~=nil and kind=="Produce"
end

function Tutorial.Planted(data,kind,entry)
	if entry.Kind~="Wheat" then return end
	local step=Tutorial.Step(data)
	if step==Tutorial.Plant then
		data.Tutorial=Tutorial.Harvest
	elseif batches[step] and kind=="Produce" then
		-- Wheat planted again at the end is only there to sell around; it is not a harvest round.
		if harvests[step] then entry.TutorialRound=step end
		data.TutorialPlanted+=1
		if data.TutorialPlanted==batches[step] then data.Tutorial=step+1 end
	end
end

function Tutorial.Harvested(data,entry)
	if entry.Kind~="Wheat" then return end
	local step=Tutorial.Step(data)
	if step==Tutorial.Harvest then
		data.Tutorial=Tutorial.PlantTwo
		return
	end
	local round=entry.TutorialRound
	local target=harvests[round]
	if not target or (step~=round and step~=round+1) then return end
	data.TutorialHarvested+=1
	if data.TutorialHarvested==target then
		data.Tutorial=round+2
		data.TutorialPlanted=0
		data.TutorialHarvested=0
	end
end

function Tutorial.Sold(data,id,remaining)
	if id~="Wheat" or remaining~=0 or Tutorial.Step(data)~=Tutorial.Sell then return false end
	data.Tutorial=Tutorial.Complete
	return true
end

function Tutorial.RewardReady(data)
	return data.Tutorial==Tutorial.Complete and not data.TutorialSkipped and not data.TutorialRewardClaimed
end

return Tutorial
