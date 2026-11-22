local Config=require(script.Parent.Config)
local Rules={}
-- Round awards upward to three significant figures, retaining minimum promises.
local function roundGold(amount)
 local step=10^math.max(0,math.floor(math.log10(math.max(1,amount)))-2)
 return math.ceil(amount/step)*step
end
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
 return roundGold(math.max(5000,math.ceil(investment*10))) * (Config.FarmCoinScale or 1)
end
function Rules.ShopChestGold(level,kind)
 local small=roundGold(math.ceil(Rules.ChestGold(level)*.25))
 return kind=="SmallCoinChest" and small or kind=="LargeCoinChest" and roundGold(small*4) or 0
end
return Rules
