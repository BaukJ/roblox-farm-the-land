local fs = require("@lune/fs")
local Vector3 = require("@lune/roblox").Vector3

local time = 0
local energy = 100
local saves = 0
local studio = false
local events = {}
local poller
local onConsumed
local attributes = {ProfileReady = true, MaxEnergy = 100}
local root = {Position = Vector3.zero}
local humanoid = {Health = 100}
local function seat(distance, occupied)
	return {
		Parent = true, Position = Vector3.new(distance, 0, 0), Occupant = occupied,
		IsA = function(_, class) return class == "Seat" end,
		GetAttribute = function(_, key) return key == "EnergyRestBench" end,
	}
end
local near, free = seat(5, true), seat(12)
local map = {GetDescendants = function() return {near, free} end}
local player = {
	Parent = true,
	Character = {FindFirstChildOfClass = function() return humanoid end, FindFirstChild = function() return root end},
	GetAttribute = function(_, key) return attributes[key] end,
	SetAttribute = function(_, key, value) attributes[key] = value end,
	GetAttributeChangedSignal = function(_, key)
		assert(key == "ConsumedSequence")
		return {Connect = function(_, callback)
			onConsumed = callback
			return {Disconnect = function() onConsumed = nil end}
		end}
	end,
}
local analytics = {LogCustomEvent = function(_, _, name, value, fields)
	table.insert(events, {Name = name, Value = value, Phase = fields.Phase, Detail = fields.Detail, Cohort = fields.Cohort})
end}
local modules = {
	Config = {Features = {Energy = true}},
	ProfileStore = {Save = function() saves += 1 end},
	SprintService = {Balance = function() return energy end},
}
local source = assert(loadstring(fs.readFile("src/FarmEnergy.lua"), "=FarmEnergy"))
local service = setfenv(source, setmetatable({
	game = {ReplicatedStorage = {Mining = {Config = "Config"}}, GetService = function(_, name)
		if name == "AnalyticsService" then return analytics end
		return {IsStudio = function() return studio end}
	end},
	script = {Parent = {ProfileStore = "ProfileStore", SprintService = "SprintService"}},
	require = function(name) return assert(modules[name]) end,
	Enum = {AnalyticsCustomFieldKeys = {CustomField01 = {Name = "Phase"}, CustomField02 = {Name = "Detail"}, CustomField03 = {Name = "Cohort"}}},
	os = {clock = function() return time end, time = function() return time end},
	task = {
		spawn = function(callback, ...)
			if callback == modules.ProfileStore.Save then callback(...) else poller = coroutine.create(callback) end
		end,
		wait = coroutine.yield,
	},
}, {__index = getfenv()}))()

local function sample(at, balance)
	time, energy = at, balance
	assert(coroutine.resume(poller))
end

local function count(phase)
	local total = 0
	for _, event in events do if event.Phase == phase then total += 1 end end
	return total
end

local runtime = {Data = {OnboardingFlags = {}}}
service.Bind(player, runtime, map, true)
sample(1, 11)
assert(not attributes.FarmRestTarget and count("Below 20%") == 1)
sample(2, 10)
assert(attributes.FarmRestTarget == free.Position and runtime.Data.OnboardingFlags.FarmRestGuide and saves == 1)
sample(3, 0)
assert(count("Empty") == 1)
service.Blocked(player, "Harvest")
service.Blocked(player, "Harvest")
assert(count("Action blocked") == 1)
sample(90, 4)
assert(count("Below 20% for 90s") == 0)
sample(91, 4)
assert(count("Below 20% for 90s") == 1)
attributes.ConsumedKind = "EnergyDrink"
onConsumed()
sample(92, 100)
assert(not attributes.FarmRestTarget)
service.Farmed(player)
assert(events[#events].Phase == "Recovered and farmed" and events[#events].Detail == "EnergyDrink" and events[#events].Value == 91)
service.Release(player)
assert(events[#events].Phase == "At least 20% energy" and events[#events].Cohort == "First visit" and not onConsumed)

service.Bind(player, runtime, map, false)
sample(93, 8)
service.Blocked(player, "Plant")
service.Release(player)
assert(not attributes.FarmRestTarget and saves == 1)
assert(events[#events].Phase == "Recently blocked" and events[#events].Cohort == "Returning")

print("PASS Farm energy thresholds, free bench selection, one-time guide, continuous low energy, repeat blocks, boost recovery and exit outcomes")
