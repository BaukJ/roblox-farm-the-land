local Return=require("../src/FarmReturnRules")
local Clock=require("../src/FarmCropClock")
local crops={Wheat={Category="Grains"},Blueberry={Category="Bushes"},Apple={Category="Saplings"},Candy={Category="Candy"}}
local entries={
	{Kind="Wheat",GrowAt=110,ReadyAt=120,Left=1},
	{Kind="Wheat",GrowAt=90,ReadyAt=95,Left=1},
	{Kind="Blueberry",GrowAt=105,ReadyAt=150,Left=5},
	{Kind="Apple",GrowAt=130,ReadyAt=140,Left=10},
	{Kind="Candy",GrowAt=110,ReadyAt=120,Left=1},
	{Kind="Apple",GrowAt=105,ReadyAt=110,Left=0},
}
local function plain(_,at) return at end
local s=Return.Summary(entries,crops,100,120,plain)
assert(s.Known and s.Grains.Total==2 and s.Grains.Grown==1 and s.Grains.Ready==2)
assert(s.Bushes.Grown==1 and s.Bushes.Ready==0 and s.Saplings.Total==1 and s.Saplings.Grown==0)
local boundary=Return.Summary(entries,crops,110,120,plain)
assert(boundary.Grains.Grown==0 and boundary.Grains.Ready==2,"growth at departure is already grown")
local unknown=Return.Summary(entries,crops,nil,120,plain)
assert(not unknown.Known and unknown.Grains.Grown==0 and unknown.Grains.Ready==2)
assert(not Return.Summary(entries,crops,121,120,plain).Known,"future timestamps are unknown")
local boosted=Return.Summary({{Kind="Wheat",GrowAt=112,ReadyAt=116,Left=1}},crops,100,108,function(entry,at)
	return Clock.CropTime(at,100,{Duration=20,Multiplier=2},100,0,0,1)
end)
assert(boosted.Grains.Grown==1 and boosted.Grains.Ready==1,"watered growth uses the crop clock")
print("PASS: return summary counts plants, growth boundaries, ready crops, legacy saves and boosted time")
