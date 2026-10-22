end
local debugTools=makeDebug()
local p={GetAttribute=function()return true end,leaderstats={Cash={Value=42}},OwnedPickaxes={SetAttribute=function()touched=true end},SetAttribute=function()touched=true end}
for _,action in ipairs({'Energy','Money','Pickaxe','Ores'}) do assert(debugTools.Execute(p,action)==nil) end
assert(not touched and p.leaderstats.Cash.Value==42,'Live debug requests must have no effect')
print('PASS all debug rewards rejected outside Studio')
