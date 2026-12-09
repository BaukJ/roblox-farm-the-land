local Queue = require("../src/FarmWorkerQueue")
local Journey = require("../src/FarmerJourney")

local populations = {20, 100, 200, 400, 1000, 2000, 3000, 5000}
local route = Journey.Build({{0, 0, 0}, {0, 0, 18}, {8, 2, 25}, {20, 2, 25}})

for _, population in populations do
	local started = os.clock()
	local queue = Queue.new()
	local journeys = table.create(population)
	for id = 1, population do
		journeys[id] = route
		queue:Set(id, id % 12 == 0 and 10 or 5 + (id % 100) / 100, {Kind = id % 12 == 0 and "Sale" or "Arrival", Id = id})
	end
	for id = 1, population, 7 do queue:Remove(id) end
	local due = 0
	while queue:Peek() and queue:Peek().At <= 5.5 do
		local event = queue:Pop()
		local journey = journeys[event.Value.Id]
		if journey then Journey.At(journey, 1.25, 8) end
		due += 1
	end
	local elapsed = (os.clock() - started) * 1000
	print(string.format("Farmer primitive benchmark: %d population, %d due/cancelled workload, %d still queued, %.3fms", population, due, queue:Size(), elapsed))
	assert(queue:Size() <= population and due <= population, "benchmark event counts stay bounded")
end

print("NOTE: this measures the indexed scheduler and route interpolation in Luau; use Studio profiling for full game server/client capacity.")
