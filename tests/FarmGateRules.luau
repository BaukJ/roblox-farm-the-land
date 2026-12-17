local roblox=require("@lune/roblox")
local sourcePath=require("../tools/SourcePath")
local catalog=require("../src/core/FarmCatalog")
local rules=require("../src/FarmGateRules")
local chunk=assert(loadstring(sourcePath.ConfigText(),"=FarmConfig"))
local config=setfenv(chunk,setmetatable(table.clone(roblox),{__index=getfenv()}))()
config.FarmEntranceGate.ConfigureCropRanks(catalog)

local function multiplier(id,kind,first,second,counts,canes)
	return rules.Multiplier(catalog.Crops[id],kind,first,second,counts or {},canes,catalog.Crops,config)
end
local function near(actual,expected)
	assert(math.abs(actual-expected)<1e-9,(`expected {expected}, got {actual}`))
end
near(multiplier("Wheat","Sell",nil,nil),1)
near(multiplier("Wheat","Sell",nil,"Wheat",{Wheat=100}),1.25)
near(multiplier("Wheat","Grow","Wheat","Barley",{Wheat=100,Barley=120}),1.25)
local snow=config.FarmSnowGate.Tiers[1]
near(multiplier("Wheat","Sell","SnowGate",nil,{},snow.CandyCanes),snow.SellMultiplier)
near(multiplier("Wheat","Grow","SnowGate",nil,{},snow.CandyCanes),1)
near(multiplier("CandyCane","Grow",nil,"SnowGate",{},snow.CandyCanes),snow.SpeedMultiplier)
near(multiplier("CandyCane","Harvest",nil,"SnowGate",{},snow.CandyCanes),snow.SpeedMultiplier)
print("PASS: shared farm gate multipliers")
