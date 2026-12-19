local roblox=require("@lune/roblox")
local sourcePath=require("../tools/SourcePath")
local catalog=require("../src/core/FarmCatalog")
local rules=require("../src/FarmRebirthRules")
local config=setfenv(assert(loadstring(sourcePath.ConfigText(),"=FarmConfig")),setmetatable(table.clone(roblox),{__index=getfenv()}))()
local unlocks={[1]=true,[3]=true,[5]=true,[10]=true}
for _,crop in catalog.Crops do
 if not crop.Candy then unlocks[rules.CropRequiredRebirths(crop,config.FarmCropRebirthGates)]=true end
end
for _,offer in require("../src/FarmerCatalog").Order do unlocks[offer.RequiredRebirths]=true end
unlocks[config.FarmCake.RequiredRebirths]=true
assert(config.Upgrades.Endurance.RebirthUnlocks[1]==0)
assert(config.Upgrades.Recovery.RebirthUnlocks[1]==2)
for _,id in config.UpgradeOrder do
 local upgrade=config.Upgrades[id]
 local previous=-1
 for rank=1,upgrade.MaxLevel do
  local required=upgrade.RebirthUnlocks[rank]
  assert(required and required>=previous and required<=config.FarmUpgradeRebirthCap,id.." rank "..rank)
  previous=required
  unlocks[required]=true
 end
 assert(previous<=config.FarmUpgradeRebirthCap)
end
for rebirth=1,100 do assert(unlocks[rebirth],"Missing unlock at rebirth "..rebirth) end
assert(config.Upgrades.Endurance.RebirthUnlocks[config.Upgrades.Endurance.MaxLevel]==200 or
 config.Upgrades.Recovery.RebirthUnlocks[config.Upgrades.Recovery.MaxLevel]==200 or
 config.Upgrades.Run.RebirthUnlocks[config.Upgrades.Run.MaxLevel]==200 or
 config.Upgrades.BagCapacity.RebirthUnlocks[config.Upgrades.BagCapacity.MaxLevel]==200)
print("PASS: energy gates, ordered upgrade ranks and unlocks at every rebirth 1–100")
