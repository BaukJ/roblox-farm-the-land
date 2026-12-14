local touched=false
local dateCalls={}
local itemSpawnCalls=0
local FarmService={ForceItemSpawn=function() itemSpawnCalls+=1;return 2,1 end}
local SeasonalService={SetDays=function(value)table.insert(dateCalls,value);return true end}
local RunService={IsStudio=function() return false end}

local Shop={Give=function() touched=true end}
local Sprint={AddEnergy=function(p,amount) p:SetAttribute("Energy",p:GetAttribute("Energy")+amount) end}
local BagItems={
 Best=function(p)return p.BestPickaxe end,
 Pickaxe=function(p,id)
  p.BestPickaxe={Name="AdminPickaxe",Kind=id,SetAttribute=function(item,key,value)item[key]=value end}
  return p.BestPickaxe
 end,
}
local function makeDebug()

local Drinks={Deliver=function(p,limits) local key=limits and limits.EnergyDrinks and "EnergyDrinks" or "TeleportCrystals";local pending="Pending"..key;local free=p:GetAttribute("TestFullBag") and 0 or 1;local count=p:GetAttribute(pending) or 0;local moved=math.min(free,count);p:SetAttribute(key,(p:GetAttribute(key) or 0)+moved);p:SetAttribute(pending,count-moved) end}
