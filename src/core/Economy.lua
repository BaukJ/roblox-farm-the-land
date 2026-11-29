local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local NumberFormat=require(game.ReplicatedStorage.Mining.NumberFormat)
local Items=require(script.Parent.BagItems)
local Economy={}
function Economy.SpendGems(player,price)
 if not player:GetAttribute("ProfileReady") then return false,"Your progress is still loading." end
 local balance=player:GetAttribute("Gems") or 0
 if balance<price then
  game.ReplicatedStorage.Mining.Feedback:FireClient(player,"You need "..price.." gems.","OpenGemOffers")
  return false
 end
 player:SetAttribute("Gems",balance-price)
 return true
end
function Economy.Free(player) return math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)) end
function Economy.Transfer(player,ore,amount)
 if not Config.Ores[ore] or typeof(amount)~="number" or amount~=amount or math.abs(amount)>1e9 or amount%1~=0 then return "Invalid transfer." end
 local bag,warehouse=player.Inventory[ore],player.Warehouse[ore]
 if amount>0 then
  if Rules.Count(player.Warehouse)>=Progression.WarehouseCapacity(player) then return "Warehouse full" end
  amount=math.min(amount,bag.Value,math.max(0,Progression.WarehouseCapacity(player)-Rules.Count(player.Warehouse)))
 else
  amount=-math.min(-amount,warehouse.Value,Economy.Free(player))
 end
 bag.Value-=amount; warehouse.Value+=amount
 if amount>0 then player:SetAttribute("QuestDeposited",(player:GetAttribute("QuestDeposited") or 0)+amount) end
 return amount==0 and "No room or no ore to transfer." or (amount>0 and "Deposited " or "Withdrew ")..math.abs(amount).." "..ore
end
-- Stable ore order makes partial deposits predictable when the warehouse is nearly full.
-- Miners stay in the bag; only ore stacks use this delivery entrance.
function Economy.DepositAll(player)
 local free=math.max(0,Progression.WarehouseCapacity(player)-Rules.Count(player.Warehouse))
 local total=0
 for _,ore in ipairs(Config.InventoryOreOrder) do
  local amount=math.min(player.Inventory[ore].Value,free)
  player.Inventory[ore].Value-=amount; player.Warehouse[ore].Value+=amount
  free-=amount; total+=amount
 end
 if total>0 then player:SetAttribute("QuestDeposited",(player:GetAttribute("QuestDeposited") or 0)+total) end
 return total,free==0 and "Warehouse full" or nil
end
function Economy.Afford(player,quote)
 if Progression.PlayerLevel(player)<(quote.RequiredLevel or 1) then return false,"Requires level "..quote.RequiredLevel.."." end
 if (player:GetAttribute("DoubleFrames") or 0)<(quote.DoubleFrames or 0) then return false,"Buy a double frame at the workshop first." end
 local missing={}
 for _,ore in ipairs(Config.InventoryOreOrder) do
  local required=quote.Ores[ore]
  if required and player.Inventory[ore].Value+player.Warehouse[ore].Value<required then
   table.insert(missing,"You need "..required.." "..ore.." in your bag or warehouse")
  end
 end
 if player.leaderstats.Cash.Value<quote.Cash then
  table.insert(missing,"You need "..NumberFormat.Compact(quote.Cash).." coins")
 end
 if #missing>0 then return false,table.concat(missing,"\n") end
 return true
end
function Economy.PurchaseMiner(player,key)
 if Progression.PlayerLevel(player)<Progression.BuildRequiredLevel(key) then return "Requires level "..Progression.BuildRequiredLevel(key).." to use the miners workshop or these parts." end
 local quote=Rules.Quote(key)
 if not quote then return "Invalid miner configuration." end
 local valid,reason=Economy.Afford(player,quote)
 if not valid then return reason end
 local spentBag=0
 for ore,n in pairs(quote.Ores) do spentBag+=math.min(n,player.Inventory[ore].Value) end
 if Rules.BagUsed(player)-spentBag+1>Progression.Capacity(player) then return "Free one bag space for this miner." end
 -- Atomic transaction: all validation above, no yields or client-supplied prices.
 Economy.Spend(player,quote)
 local item=Items.Miner(player,key)
 return "Miner built and added to your bag.",item
end
function Economy.EditMiner(player,id,key)
 if Progression.PlayerLevel(player)<Progression.BuildRequiredLevel(key) then return "Requires level "..Progression.BuildRequiredLevel(key).." to use the miners workshop or these parts." end
 if typeof(id)~="string" then return "Choose a miner in your bag." end
 local item=player.Miners:FindFirstChild(id)
 if not item then return "That miner is no longer in your bag." end
 if item:GetAttribute("Building") then return "Wait for this miner to finish building." end
 local old=Rules.Build(item:GetAttribute("Build"));local build=Rules.Build(key)
 local quote,changed=Rules.EditQuote(item:GetAttribute("Build"),key)
 if not quote then return "Invalid miner configuration." end
 if not changed then return "Choose a different component first." end
 local paid,reason=Economy.Spend(player,quote);if not paid then return reason end
 local payments=Rules.Payments(item,true);local nextPayments=Rules.PartPayments(build)
 for kind in nextPayments do if old[kind]~=build[kind] or kind=="Head" and old.Frame~=build.Frame then payments[kind]=nextPayments[kind] end end
 for kind,paid in payments do item:SetAttribute("Paid"..kind,paid) end
 item:SetAttribute("Build",key)
 if old.Head~=build.Head or old.Frame~=build.Frame then item:SetAttribute("HeadDurability",Config.Heads[build.Head].Durability) end
 return "Miner upgraded."
end
-- Shared, server-priced payment for tools and miners. Validate all costs before changing anything.
function Economy.Spend(player,quote)
 local valid,reason=Economy.Afford(player,quote)
 if not valid then return false,reason end
 player.leaderstats.Cash.Value-=quote.Cash
 if (quote.DoubleFrames or 0)>0 then player:SetAttribute("DoubleFrames",player:GetAttribute("DoubleFrames")-quote.DoubleFrames) end
 player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
 for ore,n in pairs(quote.Ores) do
  local fromBag=math.min(n,player.Inventory[ore].Value)
  player.Inventory[ore].Value-=fromBag
  player.Warehouse[ore].Value-=n-fromBag
 end
 return true
end
function Economy.BuySpanner(player)
 local d=Config.Spanner;local q={Cash=d.Price,Ores=d.Costs,RequiredLevel=d.RequiredLevel}
 local ok,reason=Economy.Afford(player,q);if not ok then return reason end
 local spent=0;for ore,n in d.Costs do spent+=math.min(n,player.Inventory[ore].Value) end
 local uses=player:GetAttribute("SpannerUses") or 0
 if Rules.BagUsed(player)-spent+1>Progression.Capacity(player) then return "Free one bag space for a wrench." end
 Economy.Spend(player,q);player:SetAttribute("SpannerUses",uses+d.Uses);player:SetAttribute("SpannerTipTriggered",true)
 return "Wrench added to your bag: 10 repairs."
end
function Economy.SellMiner(player,id)
 if typeof(id)~="string" then return "Choose a miner in your bag." end
 local item=player.Miners:FindFirstChild(id)
 if not item or item:GetAttribute("Building") then return "That miner is unavailable." end
 local value=Rules.Resale(item)
 if player.leaderstats.Cash.Value+value>Config.CashMax then return "Spend some coins before selling this miner." end
 item:Destroy();player.leaderstats.Cash.Value+=value
 return "Miner sold for ◉ "..value..". No ores or gems returned."
end
return Economy
