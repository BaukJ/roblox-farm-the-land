-- A player can tap faster than the sustained purchase rate for a short burst.
-- Spend one token per request before running the normal transaction checks.
local RequestBudget=require(script.Parent.RequestBudget)
return {Allow=RequestBudget.New(8,5)}
