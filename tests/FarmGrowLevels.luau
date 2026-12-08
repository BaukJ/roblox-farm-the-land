local roblox=require("@lune/roblox")
local sourcePath=require("../tools/SourcePath")
local chunk=assert(loadstring(sourcePath.ConfigText(),"=FarmConfig"))
local config=setfenv(chunk,setmetatable(table.clone(roblox),{__index=getfenv()}))()

assert(config.FarmGrainGrowLevelMinimums.Millet==1,"Millet is plantable from level 1")
assert(config.FarmGrainGrowLevelMinimums.Corn==2,"Corn keeps its level 2 gate")
print("PASS: Millet unlocks one level earlier without changing other grain gates")
