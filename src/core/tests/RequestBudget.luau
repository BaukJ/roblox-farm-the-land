local RequestBudget=require("../RequestBudget")
local purchase=RequestBudget.New(8,5)

local function profile(ready)
 return {GetAttribute=function(_,name)
  assert(name=="ProfileReady")
  return ready
 end}
end

local player=profile(true)
local otherPlayer=profile(true)
assert(not purchase(profile(false),0),"Loading profiles cannot buy")

-- A burst can arrive in one network frame, including clicks on different products.
for click=1,8 do
 assert(purchase(player,0),"Rejected burst click "..click)
end
assert(not purchase(player,0),"Burst is bounded")
assert(purchase(otherPlayer,0),"Each player has a separate budget")
assert(not purchase(player,.125),"A partial token cannot fund a purchase")
assert(purchase(player,.25),"Repeated requests still refill the budget")
assert(not purchase(player,.25),"Refilling one token funds only one purchase")

for click=1,8 do
 assert(purchase(player,100),"Idle time should restore the burst")
end
assert(not purchase(player,100),"Unused time cannot grow the burst")
local farm=RequestBudget.New(6,1/.08)
for action=1,6 do assert(farm(player,100),"Farm work has its own burst allowance") end
assert(not farm(player,100),"Farm burst is bounded")
assert(farm(player,100.09),"Farm work refills at its normal pace")
print("PASS: request bursts, refill, player isolation, and independent farm and purchase budgets")
