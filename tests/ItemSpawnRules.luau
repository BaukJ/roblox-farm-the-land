local Rules=require("../ItemSpawnRules")
local function close(a,b,tolerance)
	return math.abs(a-b)<=tolerance
end

assert(Rules.ValidPoint({SpawnPointId="test",Items={"can"},AverageSeconds=7200,Limit=2}))
assert(not Rules.ValidPoint({SpawnPointId="test",Items={},AverageSeconds=7200,Limit=2}))
assert(not Rules.ValidPoint({SpawnPointId="test",Items={"can"},AverageSeconds=0,Limit=2}))
assert(not Rules.ValidPoint({SpawnPointId="test",Items={"can"},AverageSeconds=7200,Limit=1.5}))
assert(Rules.ValidPoint({SpawnPointId="test",Items={"can"},AverageSeconds=3600,Limit=2,BootSpawnChance=.5}))
assert(not Rules.ValidPoint({SpawnPointId="test",Items={"can"},AverageSeconds=3600,Limit=2,BootSpawnChance=1.1}))
assert(not Rules.BootSpawn(nil,0) and not Rules.BootSpawn(0,0))
assert(Rules.BootSpawn(.5,.49) and not Rules.BootSpawn(.5,.5))
assert(Rules.BootSpawn(1,1) and not Rules.BootSpawn(2,0))
assert(close(Rules.Delay(7200,.5),7200*math.log(2),1e-6))
assert(Rules.Delay(7200,1)>7200*20)
assert(Rules.Choose({"a","b","c"},1)=="a")
assert(Rules.Choose({"a","b","c"},4)=="a")
local weighted={SpawnPointId="test",Items={"a","b","c"},ItemWeights={b=2,c=.5},AverageSeconds=3600,Limit=2}
assert(Rules.ValidPoint(weighted))
for _,invalid in {{b=0},{b=-1},{b=math.huge},{b=0/0},{b="2"},{other=1}} do
	local point=table.clone(weighted)
	point.ItemWeights=invalid
	assert(not Rules.ValidPoint(point))
end
assert(Rules.ChooseWeighted(weighted.Items,nil,.34)=="b","omitting weights keeps equal odds")
assert(Rules.ChooseWeighted(weighted.Items,weighted.ItemWeights,0)=="a")
assert(Rules.ChooseWeighted(weighted.Items,weighted.ItemWeights,1/3.5-1e-9)=="a")
assert(Rules.ChooseWeighted(weighted.Items,weighted.ItemWeights,1/3.5)=="b")
assert(Rules.ChooseWeighted(weighted.Items,weighted.ItemWeights,3/3.5-1e-9)=="b")
assert(Rules.ChooseWeighted(weighted.Items,weighted.ItemWeights,3/3.5)=="c")
assert(Rules.ChooseWeighted(weighted.Items,weighted.ItemWeights,1)=="c")
assert(Rules.CanSpawn(0,2) and Rules.CanSpawn(1,2) and not Rules.CanSpawn(2,2))
local offsetX,offsetZ=Rules.AreaOffset(16,12,2,4,1,0,.5)
assert(close(offsetX,6.5,1e-9) and close(offsetZ,-3.5,1e-9),"item footprint and padding stay inside the spawn area")
offsetX,offsetZ=Rules.AreaOffset(4,4,8,8,.5,.5,0)
assert(offsetX==0 and offsetZ==0,"oversized items safely fall back to the area center")
local attempts={}
local immediate,full=Rules.ForceSpawn({
	{SpawnPointId="open",Limit=2},{SpawnPointId="capped",Limit=2},{SpawnPointId="missing",Limit=2},
},function(id) return ({open=1,capped=2})[id] end,function(point) table.insert(attempts,point.SpawnPointId);return true end)
assert(immediate==1 and full==1 and #attempts==1 and attempts[1]=="open","force spawn tries each available point once and skips full/missing points")

-- A deterministic uniform stream checks the exponential sampler's expected interval.
local total,seed=0,17
for _=1,100000 do
	seed=(seed*48271)%2147483647
	total+=Rules.Delay(7200,seed/2147483647)
end
assert(close(total/100000,7200,.02*7200),"exponential arrivals should average the configured interval")
assert(close(1-math.exp(-8*1800/7200),1-math.exp(-2),1e-12))
print("PASS: core item spawn rules")
