local touched=false
local RunService={IsStudio=function() return false end}
local Config={PickaxeOrder={'Best'}}
local Shop={Give=function() touched=true end}
local Sprint={AddEnergy=function() touched=true end}
local function makeDebug()
