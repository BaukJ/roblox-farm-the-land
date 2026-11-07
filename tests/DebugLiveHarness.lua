local touched=false
local dateCalls={}
local SeasonalService={SetDays=function(value)table.insert(dateCalls,value);return true end}
local RunService={IsStudio=function() return false end}

local Shop={Give=function() touched=true end}
local Sprint={AddEnergy=function() touched=true end}
local function makeDebug()

local Drinks={Deliver=function(p,limits) local key=limits and limits.EnergyDrinks and "EnergyDrinks" or "TeleportCrystals";local pending="Pending"..key;local free=p:GetAttribute("TestFullBag") and 0 or 1;local count=p:GetAttribute(pending) or 0;local moved=math.min(free,count);p:SetAttribute(key,(p:GetAttribute(key) or 0)+moved);p:SetAttribute(pending,count-moved) end}
