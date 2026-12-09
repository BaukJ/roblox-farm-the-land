-- Static performance budgets shared by server and clients.
-- Progression limits and pricing remain in FarmerCatalog.
return {
	Rendering = {
		EnterDistance = 276,
		ExitDistance = 300,
		LodHysteresis = 5,
		CheckInterval = .25,
		ChecksPerFrame = 256,
		MaxRendered = 96,
		MaxFullDetail = 48,
		FullDistance = 50,
		NearDistance = 100,
		MidDistance = 200,
		FullAnimationHz = 60,
		NearAnimationHz = 20,
		MidAnimationHz = 8,
		FarAnimationHz = 4,
		PoolPerType = 8,
		MaxPool = 48,
	},
	Server = {
		MaxDueEventsPerHeartbeat = 64,
	},
	Benchmark = {
		Populations = {20, 100, 200, 400, 1000, 2000, 3000, 5000},
		Enabled = false,
	},
	Debug = {
		Enabled = false,
	},
}
