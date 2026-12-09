local roblox=require("@lune/roblox")
local sourcePath=require("../tools/SourcePath")
local chunk=assert(loadstring(sourcePath.ConfigText(),"=FarmConfig"))
local config=setfenv(chunk,setmetatable(table.clone(roblox),{__index=getfenv()}))()
local gate=config.FarmEntranceGate
local targets={100,1000,10000,100000,1000000}
local multipliers={1.5,2,5,10,20}
assert(#gate.Tiers==5)
assert(gate.TierFor(0)==0 and gate.MultiplierFor(0)==1)
for tier,target in targets do
	assert(gate.Tiers[tier].Harvests==target)
	assert(gate.Tiers[tier].Multiplier==multipliers[tier])
	assert(gate.TierFor(target-1)==tier-1)
	assert(gate.TierFor(target)==tier and gate.MultiplierFor(target)==multipliers[tier])
	assert(gate.HeightScaleFor(tier)==.8+(tier-1)*.2 and gate.LegScaleFor(tier)==tier)
end
assert(gate.HeightScaleFor(0)==.8 and gate.LegScaleFor(0)==1)
assert(gate.HeightScaleFor(5)==1.6 and gate.HeightScaleFor(5)==gate.HeightScaleFor(1)*2)
print("PASS: five crop gate stars, thresholds, boosts and gate scaling")
