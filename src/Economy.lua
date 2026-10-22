local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Economy={}
function Economy.Free(player) return math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)) end
function Economy.Stack(player,key,delta)
 local stack=player.Miners:FindFirstChild(key)
 if not stack and delta>0 then stack=Instance.new("IntValue"); stack.Name=key; stack.Parent=player.Miners end
 if not stack or stack.Value+delta<0 then return false end
 stack.Value+=delta
 if stack.Value==0 then stack:Destroy() end
 return true
end
function Economy.Transfer(player,ore,amount)
 if not Config.Ores[ore] or typeof(amount)~="number" or amount~=amount or math.abs(amount)>1e9 or amount%1~=0 then return "Invalid transfer." end
 local bag,warehouse=player.Inventory[ore],player.Warehouse[ore]
 if amount>0 then
  amount=math.min(amount,bag.Value,math.max(0,Progression.WarehouseCapacity(player)-Rules.Count(player.Warehouse)))
 else
  amount=-math.min(-amount,warehouse.Value,Economy.Free(player))
 end
 bag.Value-=amount; warehouse.Value+=amount
 return amount==0 and "No room or no ore to transfer." or (amount>0 and "Deposited " or "Withdrew ")..math.abs(amount).." "..ore
end
-- Stable ore order makes partial deposits predictable when the warehouse is nearly full.
-- Miners stay in the bag; only ore stacks use this delivery entrance.
function Economy.DepositAll(player)
 local free=math.max(0,Progression.WarehouseCapacity(player)-Rules.Count(player.Warehouse))
 local total=0
 for _,ore in ipairs(Config.OreOrder) do
  local amount=math.min(player.Inventory[ore].Value,free)
  player.Inventory[ore].Value-=amount; player.Warehouse[ore].Value+=amount
  free-=amount; total+=amount
 end
 return total
end
function Economy.Afford(player,quote)
 if player.leaderstats.Cash.Value<quote.Cash then return false,"Not enough cash." end
 for ore,n in pairs(quote.Ores) do
  if player.Inventory[ore].Value+player.Warehouse[ore].Value<n then return false,"Need more "..ore.." (bag + warehouse)." end
 end
 return true
end
function Economy.PurchaseMiner(player,key)
 local quote=Rules.Quote(key)
 if not quote then return "Invalid miner configuration." end
 local valid,reason=Economy.Afford(player,quote)
 if not valid then return reason end
 local spentBag=0
 for ore,n in pairs(quote.Ores) do spentBag+=math.min(n,player.Inventory[ore].Value) end
 if Rules.BagUsed(player)-spentBag+1>Progression.Capacity(player) then return "Free one bag space for this miner." end
 -- Atomic transaction: all validation above, no yields or client-supplied prices.
 Economy.Spend(player,quote)
 Economy.Stack(player,key,1)
 return "Miner built and added to inventory."
end
-- Shared, server-priced payment for tools and miners. Validate all costs before changing anything.
function Economy.Spend(player,quote)
 local valid,reason=Economy.Afford(player,quote)
 if not valid then return false,reason end
 player.leaderstats.Cash.Value-=quote.Cash
 for ore,n in pairs(quote.Ores) do
  local fromBag=math.min(n,player.Inventory[ore].Value)
  player.Inventory[ore].Value-=fromBag
  player.Warehouse[ore].Value-=n-fromBag
 end
 return true
end
return Economy
