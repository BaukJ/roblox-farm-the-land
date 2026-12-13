local Analytics=game:GetService("AnalyticsService")
local Run=game:GetService("RunService")
local Shared=game.ReplicatedStorage.Mining
local Catalog=require(Shared.FarmCatalog)
local Service={}

local fields=Enum.AnalyticsCustomFieldKeys
local field1=fields.CustomField01.Name
local field2=fields.CustomField02.Name
local field3=fields.CustomField03.Name
local rebirthMilestones={1,2,3,5,10,25,50,100,200}
local cropJourneys={Grains="FarmGrainProgress",Bushes="FarmBushProgress",Saplings="FarmTreeProgress"}
local cropJourneyById={}
for category,journeyName in cropJourneys do
	for index,crop in Catalog.Order[category] do
		cropJourneyById[crop.Id]=index<=10 and journeyName or journeyName.."Late"
	end
end
for _,crop in Catalog.Order.Candy do cropJourneyById[crop.Id]="FarmCandyProgress" end
local tutorialStages={
	"Joined Farm the Land",
	"Walked onto field",
	"Opened buy shop",
	"Bought wheat seed",
	"Planted wheat",
	"Harvested wheat",
	"Planted two wheat",
	"Harvested two wheat",
	"Planted four wheat",
	"Harvested four wheat",
	"Replanted four wheat",
	"Sold wheat",
}
local tutorialFlags={
	"Joined","FieldEntered","BuyShopOpened","WheatBought","WheatPlanted","WheatHarvested",
	"TwoWheatPlanted","TwoWheatHarvested","FourWheatPlanted","FourWheatHarvested","FourWheatReplanted","WheatSold",
}

local tutorialReached={}
local tutorialSkipped={}
local rebirthReached={}
local earningsPower={}

local function allowed(player)
	return player~=nil and player.Parent~=nil and not Run:IsStudio()
		and player:GetAttribute("AdminEnabled")~=true and player:GetAttribute("GameplayResetVersion")==nil
end

local function custom(player,name,value,customFields)
	if not allowed(player) then return end
	pcall(Analytics.LogCustomEvent,Analytics,player,name,value,customFields)
end

local function journey(player,name,node,customFields)
	if not allowed(player) then return end
	pcall(Analytics.LogJourneyEvent,Analytics,player,name,node,nil,customFields)
end

local function cropJourney(crop)
	return cropJourneyById[crop.Id]
end

local function recordCrop(player,crop,status)
	if not allowed(player) then return end
	local cropId=crop.Id
	local path=cropJourney(crop)
	if path then
		journey(player,path,"Crop_"..cropId,{
			[field1]="Crop - "..cropId,
			[field2]="Status - "..status,
		})
	end
end

local function checkpointStep(data)
	local step=0
	for index,flag in tutorialFlags do
		if data.OnboardingFlags[flag]~=true then break end
		step=index
	end
	return step
end

local function syncTutorial(player,data)
	local step=checkpointStep(data)
	data.OnboardingStep=step
	local previous=tutorialReached[player] or 0
	for index=previous+1,step do
		pcall(Analytics.LogOnboardingFunnelStepEvent,Analytics,player,index,tutorialStages[index])
	end
	tutorialReached[player]=math.max(previous,step)
end

function Service.SyncTutorial(player,data,tutorialStep)
	if not allowed(player) or data.TutorialSkipped or tutorialSkipped[player] then return end
	local flags=data.OnboardingFlags
	if tutorialStep>=2 then flags.WheatBought=true end
	if tutorialStep>=3 then flags.WheatPlanted=true end
	if tutorialStep>=4 then flags.WheatHarvested=true end
	if tutorialStep>=5 then flags.TwoWheatPlanted=true end
	if tutorialStep>=6 then flags.TwoWheatHarvested=true end
	if tutorialStep>=7 then flags.FourWheatPlanted=true end
	if tutorialStep>=8 then flags.FourWheatHarvested=true end
	if tutorialStep>=9 then flags.FourWheatReplanted=true end
	if tutorialStep>=10 then flags.WheatSold=true end
	syncTutorial(player,data)
end

function Service.MarkTutorialCheckpoint(player,data,flag)
	if not allowed(player) or not table.find(tutorialFlags,flag) or data.OnboardingFlags[flag]==true then return false end
	data.OnboardingFlags[flag]=true
	syncTutorial(player,data)
	return true
end

local function rebirthNode(rebirths)
	local reached
	for _,milestone in rebirthMilestones do
		if milestone>rebirths then break end
		reached=milestone
	end
	return reached
end

function Service.SyncRebirths(player,rebirths)
	if not allowed(player) then return end
	rebirths=math.max(0,math.floor(tonumber(rebirths) or 0))
	local reached=rebirthNode(rebirths)
	if reached then
		journey(player,"FarmRebirthProgression","Rebirth_"..reached,{[field1]="Rebirth - "..reached})
	end
	rebirthReached[player]=rebirths
end

function Service.RebirthCompleted(player,rebirths)
	if not allowed(player) then return end
	rebirths=math.max(0,math.floor(tonumber(rebirths) or 0))
	custom(player,"FarmRebirthProgress",rebirths,{[field1]="Rebirth - "..rebirths})
	local previous=rebirthReached[player] or 0
	for _,milestone in rebirthMilestones do
		if milestone>previous and milestone<=rebirths then
			journey(player,"FarmRebirthProgression","Rebirth_"..milestone,{[field1]="Rebirth - "..milestone})
		end
	end
	rebirthReached[player]=rebirths
end

local function logEarnings(player,previousPower,power)
	if previousPower<0 then
		journey(player,"FarmEarningsProgression","FirstSale",{[field1]="Earnings - First sale"})
	end
	for milestone=math.max(1,previousPower+1),power do
		local journeyName=milestone<=9 and "FarmEarningsProgression"
			or (milestone<=18 and "FarmEarningsProgressionLate2")
			or (milestone<=27 and "FarmEarningsProgressionLate3")
			or "FarmEarningsProgressionLate4"
		journey(player,journeyName,"Earned_1e"..milestone,{[field1]="Earnings band - 1e"..milestone})
	end
end

function Service.SyncEarnings(player,total)
	if not allowed(player) then return end
	total=math.max(0,tonumber(total) or 0)
	if total<=0 then earningsPower[player]=-1;return end
	local power=math.clamp(math.floor(math.log10(total)),0,33)
	local previous=earningsPower[player]
	if previous==nil then
		logEarnings(player,-1,power)
	elseif power>previous then
		logEarnings(player,previous,power)
	end
	earningsPower[player]=math.max(previous or -1,power)
end

function Service.CropReached(player,crop,status)
	recordCrop(player,crop,status)
end

function Service.SkipTutorial(player)
	tutorialSkipped[player]=true
	tutorialReached[player]=nil
end

function Service.Bind(player,data,tutorialStep)
	if not allowed(player) then return end
	tutorialReached[player]=0
	tutorialSkipped[player]=data.TutorialSkipped==true
	data.OnboardingFlags=type(data.OnboardingFlags)=="table" and data.OnboardingFlags or {}
	for _,flag in tutorialFlags do data.OnboardingFlags[flag]=data.OnboardingFlags[flag]==true end
	data.OnboardingFlags.Joined=true
	-- Earlier saved tutorial progress proves these actions happened before this funnel update.
	if not data.TutorialSkipped then
		if tutorialStep>=2 then data.OnboardingFlags.BuyShopOpened=true end
		if tutorialStep>=3 then data.OnboardingFlags.FieldEntered=true end
	end
	Service.SyncTutorial(player,data,tutorialStep)
	-- Replay saved milestones so Roblox can recover funnel events missed before a rejoin.
	syncTutorial(player,data)
	rebirthReached[player]=nil
	Service.SyncRebirths(player,data.Rebirths)
	earningsPower[player]=nil
	Service.SyncEarnings(player,data.AllTimeEarned)
	data.AnalyticsCropBaselineLogged=type(data.AnalyticsCropBaselineLogged)=="table" and data.AnalyticsCropBaselineLogged or {}
end

function Service.SpendRebirthTokens(player,data,cost,sku,category,item,rank)
	if not allowed(player) or cost<=0 then return end
	local customFields={
		[field1]="Category - "..category,
		[field2]="Upgrade - "..item,
		[field3]="Rank - "..tostring(rank),
	}
	pcall(Analytics.LogEconomyEvent,Analytics,player,Enum.AnalyticsEconomyFlowType.Sink,
		"RebirthTokens",cost,math.max(0,data.Tokens),Enum.AnalyticsEconomyTransactionType.Shop.Name,sku,customFields)
end

function Service.GrantRebirthTokens(player,data,amount,earned,doubleTokens)
	if not allowed(player) or amount<=0 then return end
	local power=earned>0 and math.clamp(math.floor(math.log10(earned)),0,33) or 0
	pcall(Analytics.LogEconomyEvent,Analytics,player,Enum.AnalyticsEconomyFlowType.Source,
		"RebirthTokens",amount,math.max(0,data.Tokens),Enum.AnalyticsEconomyTransactionType.Gameplay.Name,"RebirthAward",{
			[field1]="Rebirth - "..tostring(data.Rebirths),
			[field2]="Earnings band - 1e"..power,
			[field3]=doubleTokens and "Award - Double" or "Award - Normal",
		})
end

function Service.Cleanup(player)
	tutorialReached[player]=nil
	tutorialSkipped[player]=nil
	rebirthReached[player]=nil
	earningsPower[player]=nil
end

return Service
