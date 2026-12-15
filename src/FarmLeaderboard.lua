local Config=require(game.ReplicatedStorage.Mining.Config)
local Players=game:GetService("Players")
local Stores=game:GetService("DataStoreService")
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Profiles=require(script.Parent.ProfileStore)
local Rules=require(game.ReplicatedStorage.Mining.WealthRules)
local Board=require(script.Parent.LeaderboardBoard)
local CrownRanks=require(script.Parent.WealthLeaderboard)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local EarningsScore=require(script.Parent.FarmEarningsScore)
local Service={}
local latest,levels,names,earnedTotals,profileReadAt,pending,lastWrite={},{},{},{},{},{},{}
local global,available,store,profileReader,started={},false,nil,nil,false
local rebirthStore
local pendingRebirths,lastRebirthWrite,lastRebirthValue={},{},{}
local nativeStore
local pendingNative,lastNativeWrite,lastNativeValue={},{},{}
local status="Loading…"
local flushing=false

local function score(value)
	if typeof(value)~="number" or value~=value or value<0 or value==math.huge then return 0 end
	local units=Config.Features.FractionalCoins and math.round(value*100) or value
	-- OrderedDataStore scores stay within its exact integer range while preserving
	-- ordering across Farm's very wide lifetime-earnings range.
	return math.floor(math.log10(units+1)*1e13)
end

function Service.Update(player,rebirthEarned,allTimeEarned)
	if not player or not player.UserId then return end
	latest[player.UserId]={AllTime=allTimeEarned}
	earnedTotals[player.UserId]=allTimeEarned
end

local function queue(id,value,release)
	if Run:IsStudio() then return end
	if store then pending[id]={Cash=score(value),Final=release==true} end
	local native=EarningsScore.Native(value)
	if nativeStore and (lastNativeValue[id]~=native or pendingNative[id]) then
		pendingNative[id]={Value=native,Final=release==true}
	end
end

function Service.Saved(id,_,release,_,rebirths)
	local entry=latest[id]
	if entry then queue(id,entry.AllTime,release) end
	if not Run:IsStudio() and rebirthStore and type(rebirths)=="number" and rebirths>=0
		and rebirths<=1e9 and rebirths==math.floor(rebirths)
		and (lastRebirthValue[id]~=rebirths or pendingRebirths[id]) then
		pendingRebirths[id]={Value=rebirths,Final=release==true}
	end
	if release then task.spawn(Service.Flush,true) else task.spawn(Service.Flush) end
	if release then latest[id]=nil end
end

function Service.Flush(final)
	if not store and not rebirthStore and not nativeStore then return end
	if final then
		local deadline=os.clock()+5
		while flushing and os.clock()<deadline do task.wait(.1) end
	end
	if flushing then return end
	flushing=true
	for id,snapshot in pending do
		if snapshot.Final or not lastWrite[id] or os.clock()-lastWrite[id]>=30 then
			local ok=pcall(function() store:SetAsync(tostring(id),snapshot.Cash) end)
			if ok then
				lastWrite[id]=os.clock()
				if pending[id]==snapshot then pending[id]=nil end
			end
		end
	end
	for id,snapshot in pendingRebirths do
		if snapshot.Final or not lastRebirthWrite[id] or os.clock()-lastRebirthWrite[id]>=30 then
			local ok=pcall(function() rebirthStore:SetAsync(tostring(id),snapshot.Value) end)
			if ok then
				lastRebirthWrite[id]=os.clock()
				lastRebirthValue[id]=snapshot.Value
				if pendingRebirths[id]==snapshot then pendingRebirths[id]=nil end
			end
		end
	end
	for id,snapshot in pendingNative do
		if snapshot.Final or not lastNativeWrite[id] or os.clock()-lastNativeWrite[id]>=30 then
			local ok=pcall(function() nativeStore:SetAsync(tostring(id),snapshot.Value) end)
			if ok then
				lastNativeWrite[id]=os.clock()
				lastNativeValue[id]=snapshot.Value
				if pendingNative[id]==snapshot then pendingNative[id]=nil end
			end
		end
	end
	flushing=false
end

function Service.ServerRows()
	local rows={}
	for _,player in Players:GetPlayers() do
		if player:GetAttribute("ProfileReady")==true then
			local earned=player:GetAttribute("RebirthEarned") or 0
			if Rules.Valid(player.UserId,score(earned)) then
				names[player.UserId]=player.Name
				table.insert(rows,{UserId=player.UserId,Name=player.Name,Cash=score(earned),Earned=earned,Level=player:GetAttribute("Rebirths") or 0})
			end
		end
	end
	return rows
end

function Service.Opened(player)
	return CrownRanks.Opened(player)
end

local function liveAllTimeRows()
	local rows={}
	for _,player in Players:GetPlayers() do
		if player:GetAttribute("ProfileReady")==true then
			local earned=player:GetAttribute("AllTimeEarned") or 0
			if Rules.Valid(player.UserId,score(earned)) then
				names[player.UserId]=player.Name
				earnedTotals[player.UserId]=earned
				table.insert(rows,{UserId=player.UserId,Name=player.Name,Cash=score(earned),Earned=earned,Level=player:GetAttribute("Rebirths") or 0})
			end
		end
	end
	return rows
end

function Service.Refresh()
	if not store then return false end
	local ok,result=pcall(function() return store:GetSortedAsync(false,50,0):GetCurrentPage() end)
	if not ok then status="All-time earnings unavailable";return false end
	local rows={}
	for _,entry in result do
		local id=tonumber(entry.key)
		if Rules.Valid(id,entry.value) then table.insert(rows,{UserId=id,Cash=entry.value}) end
	end
	global=rows
	available=true
	status="No farmers yet"
	for rank,row in Rules.Top(global,liveAllTimeRows(),50+#Players:GetPlayers()) do
		if not names[row.UserId] then
			local found,name=pcall(Players.GetNameFromUserIdAsync,Players,row.UserId)
			if found then names[row.UserId]=name end
		end
		if rank<=50 and not earnedTotals[row.UserId] and profileReader
			or rank<=50 and profileReader and (not profileReadAt[row.UserId] or os.clock()-profileReadAt[row.UserId]>=300) then
			profileReadAt[row.UserId]=os.clock()
			local found,record=pcall(profileReader.GetAsync,profileReader,"Player_"..row.UserId)
			if found and record and record.Data then
				local farmSave=record.Data.FarmSave
				local data
				if type(farmSave)=="table" then
					data=farmSave
				elseif type(farmSave)=="string" and farmSave~="" then
					local decoded,result=pcall(Http.JSONDecode,Http,farmSave)
					if decoded then data=result end
				end
				if type(data)=="table" then
					levels[row.UserId]=data.Rebirths
					local amount=tonumber(data.AllTimeEarned)
					if amount and amount>=0 and amount<math.huge then earnedTotals[row.UserId]=amount end
				end
			end
		end
	end
	return true
end

function Service.Render()
	local map=workspace:FindFirstChild(Config.WorldName)
	local board=map and map:FindFirstChild("Village leaderboard")
	if not board then return end
	local server=Rules.Top({},Service.ServerRows(),1000)
	local all=available and Rules.Top(global,liveAllTimeRows(),50+#server) or {}
	board.Server.Notice.Status.Text="Waiting for farmers…"
	board.Server.Notice.Status.Visible=#server==0
	board.AllTime.Notice.Status.Text=status
	board.AllTime.Notice.Status.Visible=#all==0
	local function payload(rows,globalList)
		local out={}
		for _,row in rows do
			local player=Players:GetPlayerByUserId(row.UserId)
			local amount=player and player:GetAttribute(globalList and "AllTimeEarned" or "RebirthEarned") or earnedTotals[row.UserId]
			table.insert(out,{RankKnown=not globalList or #global<50 or row.Cash>global[#global].Cash,UserId=row.UserId,Name=row.Name or names[row.UserId] or "Unknown farmer",Earned=amount,Level=row.Level or levels[row.UserId]})
		end
		return Http:JSONEncode(out)
	end
	board:SetAttribute("ServerRows",payload(server,false))
	board:SetAttribute("AllTimeRows",payload(all,true))
	board:SetAttribute("AllTimeAvailable",available)
	CrownRanks.AssignCrowns(server,board)
end

function Service.Start()
	if started then return end
	started=true
	local map=workspace:WaitForChild(Config.WorldName)
	local board=map:FindFirstChild("Village leaderboard")
	local frame,scale=require(script.Parent.FarmMarket).LeaderboardPlacement({CFrame=CFrame,Vector3=Vector3})
	if not board or board:GetAttribute("FarmEarningsBoard")~=true or board:GetAttribute("BoardFrame")~=frame then
		Board.Upgrade(map,{Frame=frame,Scale=scale,Farm=true})
	end
	Profiles.OnSaved(Service.Saved)
	if Run:IsStudio() then status="All-time earnings unavailable"
	else
		local ok,result=pcall(Stores.GetOrderedDataStore,Stores,Config.EarningsDataStore)
		if ok then store=result else status="All-time earnings unavailable" end
		local rebirthOk,rebirthResult=pcall(Stores.GetOrderedDataStore,Stores,Config.RebirthsDataStore)
		if rebirthOk then rebirthStore=rebirthResult end
		local nativeOk,nativeResult=pcall(Stores.GetOrderedDataStore,Stores,Config.TotalCoinsEarnedDataStore)
		if nativeOk then nativeStore=nativeResult end
		local readable,reader=pcall(Stores.GetDataStore,Stores,Config.ProfileDataStore)
		if readable then profileReader=reader end
	end
	task.spawn(function() while true do Service.Render();task.wait(2) end end)
	task.spawn(function()
		local elapsed=60
		while true do
			Service.Flush()
			if elapsed>=60 then Service.Refresh();elapsed=0 end
			task.wait(15);elapsed+=15
		end
	end)
end

return Service
