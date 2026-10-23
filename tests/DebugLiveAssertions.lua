end
local debugTools=makeDebug()
local p={GetAttribute=function()return true end,leaderstats={Cash={Value=42}},OwnedPickaxes={SetAttribute=function()touched=true end},SetAttribute=function()touched=true end}
for _,action in ipairs({'Energy','Money','Pickaxe','Ores','Fly'}) do assert(debugTools.Execute(p,action)==nil) end
assert(not touched and p.leaderstats.Cash.Value==42,'Live debug requests must have no effect')
print('PASS all debug rewards rejected outside Studio')

RunService.IsStudio=function() return true end
local attrs={ProfileReady=true};local studio={GetAttribute=function(_,key)return attrs[key] end,SetAttribute=function(_,key,value)attrs[key]=value end}
assert(debugTools.Execute(studio,"Fly") and attrs.StudioFlying==true)
assert(debugTools.Execute(studio,"Fly") and attrs.StudioFlying==false)
attrs.ProfileReady=false;debugTools.Execute(studio,"Fly");assert(attrs.StudioFlying==false)
print("PASS Studio-only fly toggle and profile readiness guard")
