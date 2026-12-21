if Config.Features.ItemSpawnPoints then
	assert(#Config.ItemSpawnPoints.Points==8)
	local expectedWeights={
		WateringCanUses=4,LargeWateringCanUses=3,CopperBloomWateringCanUses=1,
		FrostglassWateringCanUses=1,JadeLotusWateringCanUses=1,TenGems=2,
		MacheteUses=.5,AxeUses=.1,SuperBoosts=3,EnergyFudge=3,CoinPile=4,
	}
	for index,point in Config.ItemSpawnPoints.Points do
		assert(Rules.ValidPoint(point))
		assert(point.SpawnPointId=="FarmSilo"..index and point.AverageSeconds==3600 and point.Limit==2)
		assert(point.BootSpawnChance==.5)
		local remaining=table.clone(expectedWeights)
		for _,id in point.Items do
			assert((point.ItemWeights[id] or 1)==remaining[id],"Unexpected silo item or weight: "..id)
			remaining[id]=nil
		end
		assert(next(remaining)==nil,"Missing silo items")
	end
	assert(Config.FarmSiloCoinAmount==20)
	assert(Config.FarmClearingTools.MacheteUses.Gems==200)
	assert(Config.FarmClearingTools.AxeUses.Gems==400)
end
print("PASS: farm item spawn point configuration")
