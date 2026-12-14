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
assert(#gate.Tiers==5)
assert(gate.TierFor(0)==0)
for tier,target in targets do
	assert(gate.Tiers[tier].Harvests==target)
	assert(gate.TierFor(target-1)==tier-1)
	assert(gate.TierFor(target)==tier)
	for rank in {1,2,3} do
		local boost=gate.BoostFor(tier,rank)
		local specific=({0,25,50,100,200,500})[tier+1]
		local group=({0,0,1,2,3,4})[tier+1]*rank
		local allCrops=tier>=4 and (tier-3)*rank or 0
		assert(boost.SpecificPercent==specific,"fixed named crop boost")
		assert(boost.GroupPercent==group,"crop category boost scales with gate number")
		assert(boost.AllCropsPercent==allCrops,"all-crop boost")
	end
	assert(gate.HeightScaleFor(tier)==.8+(tier-1)*.2 and gate.LegScaleFor(tier)==tier)
end
local wheat={Id="Wheat",Category="Grains"}
local oats={Id="Oats",Category="Grains"}
local berry={Id="Blueberry",Category="Bushes"}
local wheatStar4=gate.BoostFor(4,1)
local wheatStar5=gate.BoostFor(5,1)
assert(gate.PercentFor(wheatStar4,wheat,wheat)==200,"specific crop boost wins over the category boost")
assert(gate.PercentFor(wheatStar4,oats,wheat)==3,"category boost wins over global at four stars")
assert(gate.PercentFor(wheatStar4,berry,wheat)==1,"global boost applies outside the gate category at four stars")
assert(wheatStar5.SpecificPercent==500,"five-star specific crop boost")
assert(gate.PercentFor(wheatStar5,wheat,wheat)==500,"specific crop boost wins without adding overlapping boosts")
assert(gate.PercentFor(wheatStar5,oats,wheat)==4,"global boost does not add to the category boost")
assert(gate.PercentFor(wheatStar5,berry,wheat)==2,"global boost applies to other categories at five stars")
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
