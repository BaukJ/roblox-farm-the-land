-- Cosmetic only: the confirmed receipt supplies the deposit and actual bag award.
local shared=game.ReplicatedStorage.Mining
local Effects=require(shared.MiningEffects)
shared.MiningCycle.OnClientEvent:Connect(function(action,wall,amount)
 if action=="Hit" then Effects.Hit(wall,amount) end
end)
