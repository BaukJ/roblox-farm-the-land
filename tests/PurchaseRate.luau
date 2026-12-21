local PurchaseRate=require("../PurchaseRate")

local function profile(ready)
 return {GetAttribute=function(_,name)
  assert(name=="ProfileReady")
  return ready
 end}
end

local player=profile(true)
local otherPlayer=profile(true)
assert(not PurchaseRate.Allow(profile(false),0),"Loading profiles cannot buy")

-- A burst can arrive in one network frame, including clicks on different products.
for click=1,8 do
 assert(PurchaseRate.Allow(player,0),"Rejected burst click "..click)
end
assert(not PurchaseRate.Allow(player,0),"Burst is bounded")
assert(PurchaseRate.Allow(otherPlayer,0),"Each player has a separate budget")
assert(not PurchaseRate.Allow(player,.125),"A partial token cannot fund a purchase")
assert(PurchaseRate.Allow(player,.25),"Repeated requests still refill the budget")
assert(not PurchaseRate.Allow(player,.25),"Refilling one token funds only one purchase")

for click=1,8 do
 assert(PurchaseRate.Allow(player,100),"Idle time should restore the burst")
end
assert(not PurchaseRate.Allow(player,100),"Unused time cannot grow the burst")
print("PASS: repeat purchase burst, refill, and player isolation")
