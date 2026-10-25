local Config=require(script.Parent.Config)
local Rules={}
-- Ten full investments in the best level-unlocked pickaxe; never under $5,000.
-- Includes ore trade-ins at their sale value. No XP or ore gates are bypassed.
function Rules.ChestGold(level)
 local investment=0
 for _,id in ipairs(Config.PickaxeOrder) do
  local pick=Config.Pickaxes[id]
  if pick.RequiredLevel<=level then
   local value=pick.Price
   for ore,n in pairs(pick.Costs) do value+=Config.Ores[ore].Value*n end
   investment=math.max(investment,value)
  end
 end
 return math.max(5000,math.ceil(investment*10))
end
function Rules.ShopChestGold(level,kind)
 local small=math.ceil(Rules.ChestGold(level)*.25)
 return kind=="SmallCoinChest" and small or kind=="LargeCoinChest" and small*4 or 0
end
return Rules
