local roblox=require('@lune/roblox')
local sourcePath=require('../tools/SourcePath')
local catalog=require('../src/core/FarmCatalog')
local original={}
for id,crop in catalog.Crops do original[id]={Grow=crop.Grow,Ripen=crop.Ripen} end
local module={}
local env=setmetatable(table.clone(roblox),{__index=getfenv()})
env.script={Parent={FindFirstChild=function(_,name) return name=='FarmCatalog' and module or nil end}}
env.require=function(target) if target==module then return catalog end return require(target) end
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),'=FarmConfig')),env)()
assert(config.FarmPerennialTiming.GrowPercent==200 and config.FarmPerennialTiming.HarvestPercent==120)
assert(catalog.Crops.Wheat.Grow==5 and catalog.Crops.Wheat.Ripen==3,'Wheat timing')
for id,crop in catalog.Crops do
	local base=original[id]
	if crop.UnlockPrice then
		assert(crop.Grow==base.Grow*2 and crop.Ripen==math.ceil(base.Ripen*6/5),'Perennial timing: '..id)
	else
		assert(crop.Grow==(config.FarmCropGrowSeconds[id] or base.Grow) and crop.Ripen==base.Ripen,'Other crop timing: '..id)
	end
end
print('PASS: wheat grows in 5 seconds, perennial timing scales, other crop timings retain their defaults')
