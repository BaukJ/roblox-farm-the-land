local Config=require(script.Parent.Config)
local Access={Levels={Halloween=3,Miners=Config.MinersLevel,Warehouse=5,OreDropOff=7}}
Access.OreDropOffPrice=500
function Access.Allowed(level,kind) return level>=(Access.Levels[kind] or math.huge) end
function Access.Message(kind)
 return "You need to be level "..Access.Levels[kind].." to access "..(kind=="Halloween" and "the Halloween event." or kind=="Warehouse" and "the warehouse." or "the miners shop.")
end
return Access
