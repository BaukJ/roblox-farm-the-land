-- Absorb short bursts while bounding the sustained request rate per player.
local RequestBudget={}

function RequestBudget.New(burst,perSecond)
 local budgets=setmetatable({},{__mode="k"})
 return function(player,now)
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
end

return RequestBudget
