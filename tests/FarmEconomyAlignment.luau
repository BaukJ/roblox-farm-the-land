local roblox=require("@lune/roblox")
local sourcePath=require("../tools/SourcePath")
local catalog=require("../src/core/FarmCatalog")
local plots=require("../src/FarmPlots")
local priority=require("../src/FarmCropPriority")
local module={}
local environment=setmetatable(table.clone(roblox),{__index=getfenv()})
environment.script={Parent={FindFirstChild=function(_,name) return name=="FarmCatalog" and module or nil end}}
environment.require=function(target)
	if target==module then return catalog end
	return require(target)
end
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),"=FarmConfig")),environment)()

local function candidate(id,category,tier,value,at,candy)
	return {Id=id,At=at,Value=value,Crop={Category=category,Tier=tier,Candy=candy}}
end
local low=candidate(1,"Grains",1,1000,1)
local high=candidate(2,"Grains",2,10,5)
local tree=candidate(3,"Saplings",2,100,9)
assert(priority.Select({low,high},"HighestValue")==high,"higher grain tier wins even with a lower payout")
assert(priority.Select({low,high},"FirstReady")==low,"first ready preserves readiness order")
assert(priority.Select({low,high,tree},"HighestValue")==tree,"compare payouts after choosing the highest grain tier")
local oldTree=candidate(4,"Saplings",1,10000,1)
assert(priority.Select({oldTree,tree},"HighestValue")==tree,"higher tree tier wins")
local bush=candidate(5,"Bushes",1,200,15)
assert(priority.Select({tree,bush},"HighestValue")==bush,"compare bush and tree payouts")
local candy=candidate(6,"Grains",nil,0,2,true)
assert(priority.Select({candy,tree},"HighestValue")==candy,"different currencies retain ready order")

assert(#plots.PriceBases==#plots.Terraces)
assert(plots.Cost(1,0)==100 and plots.Cost(2,0)==500)
assert(plots.Cost(3,0)==5000 and plots.Cost(20,0)==30000000000000)
for terrace,ids in plots.Terraces do
	local start=terrace==1 and plots.Start or 0
	local last=#ids-start-1
	assert(plots.Cost(terrace,0)==plots.PriceBases[terrace])
	local base=plots.PriceBases[terrace]
	local nextBase=plots.PriceBases[terrace+1] or base*10
	local oldGrowth=math.min(1.065,(nextBase/base*.95)^(1/math.max(1,last)))
	for n=1,last do
		assert(plots.Cost(terrace,n)>plots.Cost(terrace,n-1),"plots rise within a terrace")
		assert(plots.Cost(terrace,n)==math.min(1e33,math.max(base+n,math.round(base*(1+(oldGrowth-1)/2)^n))),"tile growth is halved")
	end
	if terrace<#plots.Terraces then
		assert(plots.Cost(terrace,last)<plots.Cost(terrace+1,0),"plots rise between terraces")
	end
end
assert(plots.Cost(16,0)<config.FarmGrainPrices.DragonAmaranth.Buy)
assert(plots.Cost(20,0)<config.FarmPerennialPrices.EclipseTree.Buy)

local endpoints={BagCapacity=2e13,Run=4e18,Endurance=2e12,Recovery=2e11}
for id,target in endpoints do
	local upgrade=config.Upgrades[id]
	local final=upgrade.Price*upgrade.PriceGrowth^(upgrade.MaxLevel-1)
	assert(math.abs(final/target-1)<1e-9,id.." final rank price")
	assert(upgrade.Price>0 and upgrade.PriceGrowth>1,id.." price growth")
end
assert(config.Bread.Price==200 and config.FarmCake.Price==10000)
print("PASS: farmer value selection, plot prices and item upgrade prices align")
