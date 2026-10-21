return {
	Capacity = 30,
	MiningDuration = 0.7,
	ShopRange = 7,
	OreOrder = {"Clay", "Copper", "Coal"},
	UpgradeOrder = {"ContinuousMining", "MiningSpeed", "BagCapacity"},
	Upgrades = {
		ContinuousMining = {Name = "Continuous mining", Description = "Keep holding E to repeat mining.", MaxLevel = 1, Price = 75},
		MiningSpeed = {Name = "Mining speed", Description = "20% faster each level.", MaxLevel = 5, Price = 60},
		BagCapacity = {Name = "Bigger bag", Description = "+15 ore capacity each level.", MaxLevel = 3, Price = 50},
	},
	MiningRange = 13,
	Ores = {
		Clay = {Tier = 1, Value = 2, Color = Color3.fromRGB(178, 104, 72)},
		Copper = {Tier = 2, Value = 6, Color = Color3.fromRGB(204, 133, 65)},
		Coal = {Tier = 3, Value = 12, Color = Color3.fromRGB(48, 52, 60)},
	},
	PickaxeOrder = {"Wooden", "Copper", "Iron"},
	Pickaxes = {
		Wooden = {Tier = 1, Yield = 1, Price = 0, Color = Color3.fromRGB(161, 110, 56)},
		Copper = {Tier = 2, Yield = 1, Price = 40, Color = Color3.fromRGB(205, 125, 64)},
		Iron = {Tier = 3, Yield = 2, Price = 180, Color = Color3.fromRGB(177, 191, 202)},
	},
}
