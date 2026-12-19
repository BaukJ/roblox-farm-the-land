local Analytics = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Mining.Config)
local Profiles = require(script.Parent.ProfileStore)
local Sprint = require(script.Parent.SprintService)

local FarmEnergy = {}
local sessions = {}
local fields = Enum.AnalyticsCustomFieldKeys
local isStudio = RunService:IsStudio()
local lowThreshold = .20
local guideThreshold = .10
local guideStopThreshold = .25
local prolongedSeconds = 90
local recentBlockSeconds = 60
local boosts = {Bread = true, Cake = true, EnergyDrink = true, HotChocolate = true}

local function emit(player, session, name, value, outcome, detail)
	if isStudio or player:GetAttribute("AdminEnabled") == true or player:GetAttribute("GameplayResetVersion") ~= nil then return end
	pcall(Analytics.LogCustomEvent, Analytics, player, name, value, {
		[fields.CustomField01.Name] = outcome,
		[fields.CustomField02.Name] = detail,
		[fields.CustomField03.Name] = session.Cohort,
	})
end

local function once(player, session, milestone, detail, value)
	if session.Reported[milestone] then return end
	session.Reported[milestone] = true
	emit(player, session, "FarmEnergyMilestone", value or 1, milestone, detail)
end

local function energyRatio(player)
	local maximum = player:GetAttribute("MaxEnergy")
	return maximum and maximum > 0 and Sprint.Balance(player) / maximum or 1
end

local function nearestBench(map, root)
	local closest, distance, fallback, fallbackDistance
	for _, seat in map:GetDescendants() do
		if seat:IsA("Seat") and seat:GetAttribute("EnergyRestBench") == true and not seat.Disabled then
			local range = (seat.Position - root.Position).Magnitude
			if not fallbackDistance or range < fallbackDistance then fallback, fallbackDistance = seat, range end
			if not seat.Occupant and (not distance or range < distance) then closest, distance = seat, range end
		end
	end
	return closest or fallback
end

local function recoveryRoute(player, recovery)
	if recovery.Boost == "EnergyDrink" or recovery.Boost == "HotChocolate" then return recovery.Boost end
	local now = os.time()
	local food = (player:GetAttribute("CakeUntil") or 0) > now and "Cake"
		or (player:GetAttribute("BreadUntil") or 0) > now and "Bread"
	if player:GetAttribute("Resting") == true then
		return food and "Bench + " .. food or "Bench"
	end
	return food or "Passive"
end

local function sample(player, session)
	if not player:GetAttribute("ProfileReady") then return end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root then
		session.LowSince = nil
		session.Recovery = nil
		session.LastBlock = nil
		return
	end

	session.Sampled = true
	local now = os.clock()
	local ratio = energyRatio(player)
	local resting = player:GetAttribute("Resting") == true
	if ratio < lowThreshold then
		session.LowSince = session.LowSince or now
		once(player, session, "Below 20%", player:GetAttribute("Sprinting") and "Running" or "Other")
		session.Recovery = session.Recovery or {Started = now}
		if session.Recovery.Route then session.Recovery.Boost = nil end
		session.Recovery.Route = nil
		if now - session.LowSince >= prolongedSeconds then
			local activity = resting and "On bench"
				or now - (session.LastFarmAction or -math.huge) <= 30 and "Recently farmed"
				or "No recent farm action"
			once(player, session, "Below 20% for 90s", activity)
		end
	else
		session.LowSince = nil
		if session.Recovery and not session.Recovery.Route then
			session.Recovery.Route = recoveryRoute(player, session.Recovery)
		end
	end
	if ratio <= 0 then once(player, session, "Empty", "Energy depleted") end

	if session.Guide then
		if resting or ratio >= guideStopThreshold then
			session.Guide = false
			player:SetAttribute("FarmRestTarget", nil)
		elseif now >= session.NextBenchCheck and (not session.Bench or not session.Bench.Parent or session.Bench.Occupant or session.Bench.Disabled) then
			session.NextBenchCheck = now + 2
			session.Bench = nearestBench(session.Map, root)
			player:SetAttribute("FarmRestTarget", session.Bench and session.Bench.Position)
		end
	elseif ratio <= guideThreshold and not resting and now >= session.NextBenchCheck and session.Runtime.Data.OnboardingFlags.FarmRestGuide ~= true then
		session.NextBenchCheck = now + 2
		local bench = nearestBench(session.Map, root)
		if bench then
			session.Runtime.Data.OnboardingFlags.FarmRestGuide = true
			session.Guide = true
			session.Bench = bench
			player:SetAttribute("FarmRestTarget", bench.Position)
			once(player, session, "Bench guide triggered", "10% energy")
			task.spawn(Profiles.Save, player, false)
		end
	end
end

function FarmEnergy.Bind(player, runtime, map, isNew)
	if not Config.Features.Energy then return end
	local session = {Runtime = runtime, Map = map, Cohort = isNew and "First visit" or "Returning", Reported = {}, NextBenchCheck = 0}
	sessions[player] = session
	session.Consumed = player:GetAttributeChangedSignal("ConsumedSequence"):Connect(function()
		local boost = player:GetAttribute("ConsumedKind")
		if not boosts[boost] then return end
		if session.Recovery and not session.Recovery.Route then session.Recovery.Boost = boost end
		once(player, session, "Used " .. boost, session.LowSince and "During low energy" or "Other")
	end)
	task.spawn(function()
		while sessions[player] == session and player.Parent do
			sample(player, session)
			task.wait(.25)
		end
	end)
end

function FarmEnergy.Blocked(player, action)
	local session = sessions[player]
	if not session then return end
	local now = os.clock()
	session.LastBlock = now
	session.Recovery = session.Recovery or {Started = now}
	once(player, session, "Action blocked", action)
end

function FarmEnergy.Farmed(player)
	local session = sessions[player]
	if not session then return end
	local now = os.clock()
	session.LastFarmAction = now
	session.LastBlock = nil
	local recovery = session.Recovery
	if recovery and energyRatio(player) >= lowThreshold then
		once(player, session, "Recovered and farmed", recovery.Route or recoveryRoute(player, recovery), math.round(now - recovery.Started))
		session.Recovery = nil
	end
end

function FarmEnergy.Release(player)
	local session = sessions[player]
	if not session then return end
	sessions[player] = nil
	session.Consumed:Disconnect()
	if not session.Sampled then return end
	local now = os.clock()
	local ratio = energyRatio(player)
	local lowSeconds = session.LowSince and now - session.LowSince or 0
	local lastFarmSeconds = now - (session.LastFarmAction or -math.huge)
	local outcome = session.LastBlock and now - session.LastBlock <= recentBlockSeconds and "Recently blocked"
		or ratio < lowThreshold and lowSeconds >= prolongedSeconds and "Prolonged low energy"
		or ratio < lowThreshold and "Low energy"
		or "At least 20% energy"
	local activity = player:GetAttribute("Resting") and "On bench"
		or lastFarmSeconds <= 60 and "Recently farmed"
		or "No recent farm action"
	emit(player, session, "FarmEnergyExit", math.round(lowSeconds), outcome, activity)
end

return FarmEnergy
