-- A player can tap faster than the sustained purchase rate for a short burst.
-- Spend one token per request before running the normal transaction checks.
local PurchaseRate={}
local burst=8
local perSecond=5
local budgets=setmetatable({},{__mode="k"})

function PurchaseRate.Allow(player,now)
 if not player:GetAttribute("ProfileReady") then return false end
 now=now or os.clock()
 local budget=budgets[player]
 if not budget then
  budget={Remaining=burst,UpdatedAt=now}
  budgets[player]=budget
 end
 budget.Remaining=math.min(burst,budget.Remaining+(now-budget.UpdatedAt)*perSecond)
 budget.UpdatedAt=now
 if budget.Remaining<1 then return false end
 budget.Remaining-=1
 return true
end

return PurchaseRate
