local Config=require(script.Parent.Config)
local Access={Levels={Halloween=3,Miners=Config.MinersLevel}}
function Access.Allowed(level,kind) return level>=(Access.Levels[kind] or math.huge) end
function Access.Message(kind)
 return "You need to be level "..Access.Levels[kind].." to access "..(kind=="Halloween" and "the Halloween event." or "the miners shop.")
end
return Access
