if Config.Features.ItemSpawnPoints then
	assert(#Config.ItemSpawnPoints.Points==8)
	for index,point in Config.ItemSpawnPoints.Points do
		assert(point.SpawnPointId=="FarmSilo"..index and point.AverageSeconds==7200 and point.Limit==2)
		assert(point.Items[1]=="WateringCanUses" and point.Items[#point.Items-1]=="JadeLotusWateringCanUses" and point.Items[#point.Items]=="TenGems")
	end
end
print("PASS: farm item spawn point configuration")
