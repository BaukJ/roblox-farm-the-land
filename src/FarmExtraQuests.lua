local Shared=game.ReplicatedStorage.Mining
local Http=game:GetService("HttpService")
local Rules=require(Shared.FarmExtraQuestRules)
local Inventory=require(Shared.Rules)
local Progression=require(Shared.Progression)
local Catalog=require(Shared.FarmCatalog)
local Config=require(Shared.Config)
local Daily=require(Shared.DailyRewards)
local Profiles=require(script.Parent.ProfileStore)
local Sale=require(script.Parent.FarmSale)
local Extra={}

local function today(data)
	local state=data.ExtraQuests
	if state and state.Day==Daily.Day(os.time()) then return state end
	if state then data.ExtraQuests=nil end
end

local function stock(player,crop)
	return player.FarmBag:FindFirstChild("Produce:"..crop)
end

local function advanceLive(player,data,state,used,capacity)
	local grainKinds,grain,perennial
	for _,quest in state.Rows do
		local progress=quest.Progress
		if progress>=quest.Target then continue end
		if quest.Kind=="FullBag" then
			progress=used>=capacity and 1 or 0
		elseif quest.Kind=="MixedGrains" or quest.Kind=="MixedCrops" then
			if not grainKinds then
				grainKinds={}
				for _,entry in data.Crops do
					local crop=Catalog.Crops[entry.Kind]
					if not crop or crop.Candy then continue end
					if crop.Category=="Grains" then grainKinds[crop.Id]=true;grain=1
					elseif crop.Category=="Bushes" or crop.Category=="Saplings" then perennial=1 end
				end
			end
			if quest.Kind=="MixedCrops" then progress=(grain or 0)+(perennial or 0)
			else
				progress=0
				for _ in grainKinds do progress+=1 end
			end
		end
		if progress>=quest.Target then quest.Progress=quest.Target end
	end
	return grainKinds,grain,perennial
end

local function deliveryCrop(quest)
	-- An admin can complete the objective without moving any produce.
	if quest.Progress<quest.Target then return quest.Crop end
end

local function rewardFor(data,quest)
	if quest.Kind=="Delivery" then
		return {Coins=2*Sale.Quote(data,Catalog.Crops[quest.Crop],quest.Target)}
	end
	return quest.Reward
end

local function progress(player,quest,kinds,grain,perennial)
	local crop=deliveryCrop(quest)
	if crop then
		local produce=stock(player,crop)
		return math.min(quest.Target,produce and produce.Value or 0)
	end
	if quest.Progress>=quest.Target then return quest.Target end
	if quest.Kind=="MixedCrops" then return (grain or 0)+(perennial or 0) end
	if quest.Kind=="MixedGrains" then
		local count=0
		for _ in kinds or {} do count+=1 end
		return count
	end
	return quest.Progress
end

function Extra.Sync(player,data)
	local state=today(data)
	if not state then
		player:SetAttribute("ExtraQuestJournal",nil)
		return
	end
	local used,capacity=Inventory.BagUsed(player),Progression.Capacity(player)
	local kinds,grain,perennial=advanceLive(player,data,state,used,capacity)
	local rows={}
	for _,quest in state.Rows do
		local now=progress(player,quest,kinds,grain,perennial)
		local crop=deliveryCrop(quest)
		local reward=rewardFor(data,quest)
		local needsRoom=reward.Item~=nil and used>=capacity
		table.insert(rows,{Id=quest.Id,Text=Rules.Description(quest),Target=quest.Target,Progress=now,
			Reward=reward,Delivery=crop~=nil,NeedsRoom=needsRoom,
			Detail=quest.Kind=="FullBag" and now<quest.Target and ("Bag "..used.." / "..capacity) or nil})
	end
	local value=Http:JSONEncode({Day=state.Day,Rows=rows,Completed=state.Completed,FinalClaimed=state.FinalClaimed})
	if player:GetAttribute("ExtraQuestJournal")~=value then player:SetAttribute("ExtraQuestJournal",value) end
end

function Extra.CompleteNext(player,data)
	local state=today(data)
	if not state then return "Claim today's daily Gem pile and open Extra Quests first." end
	local used,capacity=Inventory.BagUsed(player),Progression.Capacity(player)
	local kinds,grain,perennial=advanceLive(player,data,state,used,capacity)
	for _,quest in state.Rows do
		if progress(player,quest,kinds,grain,perennial)<quest.Target then
			quest.Progress=quest.Target
			Extra.Sync(player,data)
			return "Next extra quest is ready to claim.",true
		end
	end
	if #state.Rows>0 then return "Claim an extra quest reward to open the next quest." end
	return "All extra quests are complete."
end

function Extra.Record(data,event,count,cropId)
	local state=today(data)
	if not state then return end
	local changed=false
	for _,quest in state.Rows do
		if Rules.Record(quest,event,count,cropId) then changed=true end
	end
	return changed
end

function Extra.HasPending(data,event)
	local state=today(data)
	if state then
		for _,quest in state.Rows do
			if quest.Event==event and quest.Progress<quest.Target then return true end
		end
	end
	return false
end

local function addRow(state,quest)
	table.insert(state.Rows,quest)
	state.Next+=1
	if quest.Kind=="ItemShopGems" then state.ItemShopQuestIssued=true end
end

local function release(state,context)
	while #state.Rows<Rules.Slots and state.Next<=Rules.Total do
		addRow(state,assert(Rules.Next(state.Next,context,state.Rows,nil,state.ItemShopQuestIssued)))
	end
end

function Extra.Start(player,data,allowed,context)
	if today(data) then Extra.Sync(player,data);return end
	if not allowed() then return "Collect today's daily quest reward first." end
	Profiles.GrantReward(player,function()
		local day=allowed()
		if today(data) or not day then return false end
		local state={Day=day,Rows={},Completed=0,Next=1,FinalClaimed=false}
		release(state,context())
		data.ExtraQuests=state
		Extra.Sync(player,data)
		return true
	end)
end

function Extra.Claim(player,data,id,day,context,take,stillActive)
	if id~="Finale" and (typeof(id)~="number" or id%1~=0 or id<1 or id>Rules.Total) then return end
	local message="This extra quest is no longer available."
	local gems
	local applied
	Profiles.GrantReward(player,function()
		local state=today(data)
		if not state or state.Day~=day or not stillActive() then return false end
		if id=="Finale" then
			if state.Completed~=Rules.Total or state.FinalClaimed then return false end
			state.FinalClaimed=true
			gems=Rules.FinalGems
		else
			local quest,index
			for i,row in state.Rows do if row.Id==id then quest,index=row,i;break end end
			if not quest then return false end
			local used,capacity=Inventory.BagUsed(player),Progression.Capacity(player)
			local kinds,grain,perennial=advanceLive(player,data,state,used,capacity)
			if progress(player,quest,kinds,grain,perennial)<quest.Target then
				message=quest.Crop and "You need the produce in your Bag." or "Finish the extra quest first."
				return false
			end
			local crop=deliveryCrop(quest)
			local reward=rewardFor(data,quest)
			if reward.Item and used>=capacity then
				message="Make room in your Bag for the reward."
				return false
			end
			local nextQuest
			if state.Next<=Rules.Total then
				local remaining=table.clone(state.Rows)
				table.remove(remaining,index)
				nextQuest=assert(Rules.Next(state.Next,context(),remaining,quest.Kind,state.ItemShopQuestIssued))
			end
			if crop then take(crop,quest.Target) end
			table.remove(state.Rows,index)
			state.Completed+=1
			if nextQuest then addRow(state,nextQuest) end
			gems=reward.Gems
			if reward.Coins then
				local cash=player.leaderstats.Cash
				local paid=math.min(reward.Coins,math.max(0,Config.CashMax-cash.Value))
				cash.Value+=paid
				local overflow=reward.Coins-paid
				if overflow>0 then
					player:SetAttribute("GoldCredit",(player:GetAttribute("GoldCredit") or 0)+overflow)
				end
				message="You got ◉ "..Catalog.FormatCoins(reward.Coins).."."
			elseif reward.Item then
				local item=reward.Item
				player:SetAttribute(item,(player:GetAttribute(item) or 0)+1)
				message="You got "..reward.Name.."."
			end
		end
		if gems then
			player:SetAttribute("Gems",(player:GetAttribute("Gems") or 0)+gems)
			message=id=="Finale" and "Extra quests complete!" or "Extra quest reward collected."
		end
		applied=true
		Extra.Sync(player,data)
		return true
	end)
	return message,applied and gems or nil
end

return Extra
