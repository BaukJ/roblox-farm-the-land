local Analytics=game:GetService("AnalyticsService")
local Run=game:GetService("RunService")
local Shared=game.ReplicatedStorage.Mining
local Catalog=require(Shared.FarmCatalog)
local Tutorial=require(Shared.FarmTutorial)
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
	{Name="Joined Farm the Land",After=Tutorial.Buy},
	{Name="Opened Buy stall",Flag="BuyShopOpened"},
	{Name="Bought Wheat seed",After=Tutorial.Plant},
	{Name="Reached own field",Flag="FieldEntered"},
	{Name="Planted Wheat",After=Tutorial.Harvest},
	{Name="Harvested Wheat",After=Tutorial.CollectFirst},
	{Name="Collected first coins",After=Tutorial.PlantTwo},
	{Name="Planted two Wheat",After=Tutorial.HarvestTwo},
	{Name="Harvested two Wheat",After=Tutorial.CollectTwo},
	{Name="Collected second coins",After=Tutorial.Replant},
	{Name="Replanted three Wheat",After=Tutorial.Sell},
	{Name="Sold leftover Wheat",After=Tutorial.CollectFinal},
	{Name="Collected final coins",After=Tutorial.Complete},
}
local followups={
	BarleyPlanted={Name="FarmFirstBarley",Label="Planted Barley"},
	PlotBought={Name="FarmFirstExpansion",Label="Bought a plot"},
}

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

local function syncFollowups(player,flags)
	for flag,funnel in followups do
		local step=flags[funnel.Name]
		if step~=1 and step~=2 then
			if not pcall(Analytics.LogFunnelStepEvent,Analytics,player,funnel.Name,nil,1,"Collected final coins") then continue end
			step=1
			flags[funnel.Name]=step
		end
		if step==1 and flags[flag]==true and pcall(Analytics.LogFunnelStepEvent,Analytics,player,funnel.Name,nil,2,funnel.Label) then
			flags[funnel.Name]=2
		end
	end
end

function Service.SyncTutorial(player,data)
	local flags=data.OnboardingFlags
	if not allowed(player) or flags.FarmTutorialV5~=true or data.TutorialSkipped then return end
	-- A successful purchase or planting also proves the player reached its location.
	if data.Tutorial>=Tutorial.Plant then flags.BuyShopOpened=true end
	if data.Tutorial>=Tutorial.Harvest then flags.FieldEntered=true end
	for index=data.OnboardingStep+1,#tutorialStages do
		local stage=tutorialStages[index]
		if stage.Flag and flags[stage.Flag]~=true or stage.After and data.Tutorial<stage.After then break end
		if not pcall(Analytics.LogFunnelStepEvent,Analytics,player,"FarmTutorialV5",nil,index,stage.Name) then break end
		data.OnboardingStep=index
	end
	if data.Tutorial==Tutorial.Complete then syncFollowups(player,flags) end
end

function Service.MarkTutorialCheckpoint(player,data,flag)
	local flags=data.OnboardingFlags
	if not allowed(player) or flags.FarmTutorialV5~=true or data.TutorialSkipped or flags[flag]==true then return false end
	if followups[flag] and data.Tutorial~=Tutorial.Complete then return false end
	flags[flag]=true
	Service.SyncTutorial(player,data)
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

function Service.Bind(player,data)
	if not allowed(player) then return end
	local flags=data.OnboardingFlags
	-- Start a fresh cohort without reporting earlier tutorial conversions again.
	if flags.FarmTutorialV5==nil and flags.FarmTutorialV4~=true and flags.Joined~=true and not data.WelcomeSeen and not data.TutorialSkipped and data.Tutorial==Tutorial.Buy then
		flags.FarmTutorialV5=true
		data.OnboardingStep=0
	end
	Service.SyncTutorial(player,data)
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
	rebirthReached[player]=nil
	earningsPower[player]=nil
end

return Service
