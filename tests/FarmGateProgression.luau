local roblox=require("@lune/roblox")
local sourcePath=require("../tools/SourcePath")
local catalog=require("../src/core/FarmCatalog")
local chunk=assert(loadstring(sourcePath.ConfigText(),"=FarmConfig"))
local config=setfenv(chunk,setmetatable(table.clone(roblox),{__index=getfenv()}))()
local gate=config.FarmEntranceGate
gate.ConfigureCropRanks(catalog)
assert(gate.RankFor("Wheat")==1 and gate.RankFor("Barley")==2 and gate.RankFor("Oats")==3)
assert(gate.RankFor("Blueberry")==1 and gate.RankFor("Raspberry")==2 and gate.RankFor("Boysenberry")==3)
assert(gate.RankFor("Apple")==1 and gate.RankFor("Pear")==2 and gate.RankFor("Apricot")==3)
assert(gate.RankFor("CandyCane")==1,"seasonal crops use their independent gate")
assert(gate.SecondUnlockGemPrice==5000)
local targets={100,1000,10000,100000,1000000}
local cropMultipliers={1.5,2,5,10,20}
assert(#gate.Tiers==5)
assert(gate.TierFor(0)==0)
assert(gate.MultiplierFor(0)==1)
for tier,target in targets do
	assert(gate.Tiers[tier].Harvests==target)
	assert(gate.Tiers[tier].Multiplier==cropMultipliers[tier],"fixed per-crop multiplier")
	assert(gate.TierFor(target-1)==tier-1)
	assert(gate.TierFor(target)==tier)
	for rank in {1,2,3} do
		local boost=gate.BoostFor(tier,rank)
		local percent=({.5,1,1.5,2,2.5})[tier]*rank
		assert(boost.CropMultiplier==cropMultipliers[tier],"per-crop multiplier does not scale with crop number")
		assert(gate.MultiplierFor(gate.ThresholdFor(rank,tier),rank)==cropMultipliers[tier],"per-crop multiplier stays fixed across ranks")
		assert(boost.GrowPercent==percent,"crop group grow speed")
		assert(boost.HarvestPercent==(tier>=2 and percent or 0),"crop group harvest speed")
		assert(boost.SellPercent==(tier>=3 and percent or 0),"crop group sale price")
		assert(boost.AllCrops==(tier==5),"only five stars affect all crops")
	end
	assert(gate.HeightScaleFor(tier)==.8+(tier-1)*.2 and gate.LegScaleFor(tier)==tier)
end
for _,rank in {1,2,3} do
	local start=100+(rank-1)*20
	for tier in targets do
		local threshold=start*10^(tier-1)
		assert(gate.ThresholdFor(rank,tier)==threshold,"crop rank threshold")
		assert(gate.TierFor(threshold-1,rank)==tier-1,"crop rank lower boundary")
		assert(gate.TierFor(threshold,rank)==tier,"crop rank unlock boundary")
	end
end
assert(gate.ThresholdFor(2,1)==120 and gate.ThresholdFor(2,2)==1200 and gate.ThresholdFor(2,3)==12000)
assert(gate.ThresholdFor(2,4)==120000 and gate.ThresholdFor(2,5)==1200000)
assert(gate.HeightScaleFor(0)==.8 and gate.LegScaleFor(0)==1)
assert(gate.HeightScaleFor(5)==1.6 and gate.HeightScaleFor(5)==gate.HeightScaleFor(1)*2)
local snow=assert(config.FarmSnowGate)
local snowSell={1.01,1.05,1.1,1.15,1.2}
local snowMultipliers={1.5,2,5,10,20}
for tier,target in targets do
	assert(snow.Tiers[tier].CandyCanes==target)
	assert(snow.Tiers[tier].SellMultiplier==snowSell[tier])
	assert(snow.Tiers[tier].SpeedMultiplier==snowMultipliers[tier])
	assert(snow.TierFor(target-1)==tier-1)
	assert(snow.TierFor(target)==tier and snow.SellMultiplierFor(target)==snowSell[tier])
	assert(snow.SpeedMultiplierFor(target)==snowMultipliers[tier])
end
print("PASS: five crop gate stars, thresholds, boosts and gate scaling")
