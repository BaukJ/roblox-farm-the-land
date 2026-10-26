local touched=false
local RunService={IsStudio=function() return false end}

local Shop={Give=function() touched=true end}
local Sprint={AddEnergy=function() touched=true end}
local function makeDebug()

local Drinks={Deliver=function(p) local free=p:GetAttribute("TestFullBag") and 0 or 1;local count=p:GetAttribute("PendingTeleportCrystals") or 0;local moved=math.min(free,count);p:SetAttribute("TeleportCrystals",(p:GetAttribute("TeleportCrystals") or 0)+moved);p:SetAttribute("PendingTeleportCrystals",count-moved) end}
