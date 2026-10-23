local touched=false
local RunService={IsStudio=function() return false end}
local Config={PickaxeOrder={'Best'},AdminUserIds={[5868545923]=true}}
local Shop={Give=function() touched=true end}
local Sprint={AddEnergy=function() touched=true end}
local function makeDebug()
