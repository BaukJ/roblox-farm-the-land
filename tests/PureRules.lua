-- Included by RunCore.ps1 after the shared modules, with lightweight Roblox value stubs.
assert(#Config.OreOrder>=20 and #Config.PickaxeOrder>=10)
assert(#Config.HeadOrder>=10 and #Config.EngineOrder>=10 and #Config.BasketOrder>=10)
for index,id in ipairs(Config.OreOrder) do assert(Config.Ores[id].Strength==index+1) end
for index,id in ipairs(Config.PickaxeOrder) do assert(Config.Pickaxes[id].Strength==index+1) end
assert(Rules.Yield(2,"Clay")==1 and Rules.Yield(3,"Clay")==1)
assert(Rules.Yield(4,"Clay")==2 and Rules.Yield(6,"Clay")==3)
assert(Rules.Yield(2,"Copper")==0 and Rules.Yield(3,"Copper")==1)
for _,ore in ipairs(Config.OreOrder) do assert(Rules.Yield(Config.Pickaxes[Config.PickaxeOrder[#Config.PickaxeOrder]].Strength,ore)>=1) end
assert(Rules.Build("H1|E1|B1") and not Rules.Build("H999|E1|B1"))
assert(not Rules.Build("H1|E1|B1|H2"))
local quote=Rules.Quote("H1|E1|B1")
assert(quote.Cash==100 and quote.Ores.Clay==8 and quote.Ores.Copper==2)
assert(not Rules.Integer(0/0) and not Rules.Integer(math.huge) and not Rules.Integer(-1) and not Rules.Integer(.5))
print("PASS catalog, strength/ore yield, complete progression, miner keys/quotes, integer validation")

for _,id in ipairs(Config.PickaxeOrder) do assert(id:match('^[%w_]+$'),'Pickaxe IDs must be valid attribute names') end
