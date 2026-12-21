local ChecklistService = require(script.Parent.ChecklistService)
local Marketplace=game:GetService("MarketplaceService")
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Config=require(game.ReplicatedStorage.Mining.CommerceConfig)
local Offers=require(game.ReplicatedStorage.Mining.CommerceRules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Profiles=require(script.Parent.ProfileStore)
local Sprint=require(script.Parent.SprintService)
local Shop=require(script.Parent.ShopService)
local Items=require(script.Parent.BagItems)
local Economy=require(script.Parent.Economy)
local NumberFormat=require(game.ReplicatedStorage.Mining.NumberFormat)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Drinks=require(script.Parent.DrinkTools)
local GameConfig=require(game.ReplicatedStorage.Mining.Config)
local QuestRules=require(game.ReplicatedStorage.Mining.QuestRules)
local Service={}
local merchants
local busy={}
local prompting={}
local feedback=game.ReplicatedStorage.Mining.Feedback
local CASH_MAX=GameConfig.CashMax
function Service.ClearQuote(player)
 player:SetAttribute("PendingGoldAmount",nil);player:SetAttribute("PendingGoldEncounter",nil);player:SetAttribute("PendingGoldProduct",nil)
end
function Service.RedeemGold(player)
 local credit=player:GetAttribute("GoldCredit") or 0
 local amount=math.min(credit,math.max(0,CASH_MAX-player.leaderstats.Cash.Value))
 if amount>0 then
  player.leaderstats.Cash.Value+=amount
  player:SetAttribute("GoldCredit",credit-amount)
  if GameConfig.Features.PaidCoinTracking then
   local paid=math.min(amount,player:GetAttribute("FarmPaidGoldCredit") or 0)
   player:SetAttribute("FarmPaidGoldCredit",(player:GetAttribute("FarmPaidGoldCredit") or 0)-paid)
   player:SetAttribute("FarmPaidCoins",(player:GetAttribute("FarmPaidCoins") or 0)+paid)
  end
 end
end
function Service.Sync(player)
 local all=true
 for _,kind in {"DoubleShelves","DoubleXP"} do
  local d=Config.Passes[kind]
  if d then
   local ok,owned=true,false
   if d.Id>0 then ok,owned=pcall(Marketplace.UserOwnsGamePassAsync,Marketplace,player.UserId,d.Id) end
   if not player.Parent then return false end
   if ok and d.Id>0 then player:SetAttribute(kind.."Owned",owned or (kind=="DoubleShelves" and player:GetAttribute("GemShelvesOwned")==true)) end
   player:SetAttribute(kind.."Verified",ok);all=all and ok
  end
 end
 return all
end
function Service.RequestShelves(player)
 if not player:GetAttribute("ProfileReady") or not Shop.Near(player,"WarehouseShop") then return "Visit the warehouse." end
 if player:GetAttribute("DoubleShelvesOwned")==true then return "Double shelves are already owned." end
 if busy[player] then return end
 if not player:GetAttribute("DoubleShelvesVerified") then
  busy[player]=true;Service.Sync(player);busy[player]=nil
  if not player:GetAttribute("DoubleShelvesVerified") then return "Unable to check shelf ownership. Please try again." end
  if player:GetAttribute("DoubleShelvesOwned") then return "Double shelves are already owned." end
  if not Shop.Near(player,"WarehouseShop") then return "Visit the warehouse." end
 end
 local paid,message=Economy.SpendGems(player,Config.Passes.DoubleShelves.GemPrice)
 if not paid then return message end
 player:SetAttribute("GemShelvesOwned",true)
 player:SetAttribute("DoubleShelvesOwned",true)
 player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
 task.spawn(Profiles.Save,player,false)
 return "Double shelves unlocked."
end
local function canCollectPickaxe(player,id)
 local pick=GameConfig.Pickaxes[id]
 if Progression.PlayerLevel(player)<pick.RequiredLevel then return "Requires level "..pick.RequiredLevel.."." end
 if Rules.BagUsed(player)>=Progression.Capacity(player) then return "Free one bag space for this pickaxe." end
end
local function deliverPickaxe(player,id)
 Items.Pickaxe(player,id)
 player.OwnedPickaxes:SetAttribute(id,true)
end
function Service.RequestPickaxe(player,id)
 local product=typeof(id)=="string" and Config.Products[id]
 if not product or not product.Pickaxe then return "Unknown pickaxe." end
 if not player:GetAttribute("ProfileReady") or not Shop.Near(player,"PickaxeShop") then return "Visit the pickaxe shop." end
 local blocked=canCollectPickaxe(player,id)
 if blocked then return blocked end
 local key="PendingPickaxe_"..id
 local pending=player:GetAttribute(key) or 0
 if pending>0 then
  deliverPickaxe(player,id)
  player:SetAttribute(key,pending-1)
  Shop.Give(player,true)
  task.spawn(Profiles.Save,player,false)
  return GameConfig.Pickaxes[id].Name.." added to your bag."
 end
 local paid,message=Economy.SpendGems(player,product.GemPrice)
 if not paid then return message end
 deliverPickaxe(player,id)
 Shop.Give(player,true)
 player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
 task.spawn(Profiles.Save,player,false)
 return GameConfig.Pickaxes[id].Name.." added to your bag."
end
function Service.RequestCoinChest(player,kind)
 if kind~="SmallCoinChest" and kind~="LargeCoinChest" then return end
 local _,message=Service.BuyWithGems(player,kind)
 return message
end
function Service.RequestOrb(player,kind)
 if not GameConfig.Features.Consumables then return end
 if kind~="TeleportCrystal" and kind~="TeleportCrystalPack" then return end
 if Rules.BagUsed(player)>=Progression.Capacity(player) then return "Your bag is full. Make room for a village teleport orb." end
 local _,message=Service.BuyWithGems(player,kind)
 return message
end
function Service.RequestBread(player,pedlar)
 if not GameConfig.Features.Consumables then return end
 if not player:GetAttribute("ProfileReady") then return "Your progress is still loading." end
 if not pedlar and not Shop.Near(player,"UpgradeShop") then return "Visit the item shop." end
 local definition=GameConfig.Bread
 if Progression.PlayerLevel(player)<definition.RequiredLevel then return "Bread requires level "..definition.RequiredLevel.."." end
 local price=pedlar and definition.Price/2 or definition.Price
 if player.leaderstats.Cash.Value<price then return "You need "..NumberFormat.Compact(price).." coins" end
 if Rules.BagUsed(player)>=Progression.Capacity(player) then return "Free one bag space for bread." end
 player:SetAttribute("Bread",(player:GetAttribute("Bread") or 0)+1)
 player.leaderstats.Cash.Value-=price
 ChecklistService.Record(player,"BuyBread")
 if pedlar then QuestRules.PedlarPurchase(player) end
 player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
 task.spawn(Profiles.Save,player,false)
 return "Bread added to your bag."
end
function Service.UseBread(player)
 if not GameConfig.Features.Consumables then return end
 if not player:GetAttribute("ProfileReady") or (player:GetAttribute("Bread") or 0)<1 then return "You have no bread." end
 if not Drinks.Equipped(player,"BreadTool") then return "Equip bread from your toolbelt first." end
 if not Sprint.EatBread(player) then
  local now=os.time()
  if (player:GetAttribute("CakeUntil") or 0)>now then return "Cake is already helping you recover. Save the bread for later." end
  if (player:GetAttribute("BreadUntil") or 0)>now then return "Bread is already helping you recover. Save this loaf for later." end
  return "You can't eat bread right now."
 end
 player:SetAttribute("Bread",player:GetAttribute("Bread")-1)
 ChecklistService.Record(player,ChecklistService.OnBench(player) and "EatBreadOnBench" or "EatBread")
 player:SetAttribute("BreadTipTriggered",true)
 player:SetAttribute("ConsumedKind","Bread")
 player:SetAttribute("ConsumedSequence",(player:GetAttribute("ConsumedSequence") or 0)+1)
 task.spawn(Profiles.Save,player,false)
 return "Bread eaten: 1.5× energy recovery for one minute."
end
function Service.RequestCake(player)
 local definition=GameConfig.FarmCake
 if not GameConfig.Features.Cake or not definition then return end
 if not player:GetAttribute("ProfileReady") then return "Your progress is still loading." end
 if not Shop.Near(player,"UpgradeShop") then return "Visit the item shop." end
 if (player:GetAttribute("Rebirths") or 0)<definition.RequiredRebirths then return "Cake requires "..definition.RequiredRebirths.." rebirths." end
 if player.leaderstats.Cash.Value<definition.Price then return "You need "..NumberFormat.Compact(definition.Price).." coins." end
 if Rules.BagUsed(player)>=Progression.Capacity(player) then return "Free one bag space for cake." end
 player:SetAttribute("Cake",(player:GetAttribute("Cake") or 0)+1)
 player.leaderstats.Cash.Value-=definition.Price
 player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
 task.spawn(Profiles.Save,player,false)
 return "Cake added to your bag."
end
function Service.UseCake(player)
 if not GameConfig.Features.Cake or not GameConfig.FarmCake then return end
 if not player:GetAttribute("ProfileReady") or (player:GetAttribute("Cake") or 0)<1 then return "You have no cake." end
 if not Drinks.Equipped(player,"CakeTool") then return "Equip cake from your toolbelt first." end
 if not Sprint.EatCake(player) then
  local now=os.time()
  if (player:GetAttribute("BreadUntil") or 0)>now then return "Bread is already helping you recover. Save this cake for later." end
  if (player:GetAttribute("CakeUntil") or 0)>now then return "Cake is already helping you recover. Save this cake for later." end
  return "You can't eat cake right now."
 end
 Rules.SpendCake(player)
 player:SetAttribute("ConsumedKind","Cake")
 player:SetAttribute("ConsumedSequence",(player:GetAttribute("ConsumedSequence") or 0)+1)
 task.spawn(Profiles.Save,player,false)
 return "Cake eaten: 2× energy recovery for 5 minutes."
end
function Service.RequestEnergyFudge(player,onPurchased)
 local definition=GameConfig.Features.EnergyFudge and GameConfig.Features.Energy and GameConfig.EnergyFudge
 if not definition or not player:GetAttribute("ProfileReady") then return end
 if not Shop.Near(player,"UpgradeShop") then return "Visit the item shop." end
 if Rules.BagUsed(player)>=Progression.Capacity(player) then return "Free one Bag space for Energy Fudge." end
 local paid,message=Economy.SpendGems(player,definition.GemPrice)
 if not paid then return message end
 player:SetAttribute("EnergyFudge",(player:GetAttribute("EnergyFudge") or 0)+1)
 player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
 if onPurchased then onPurchased(player) end
 task.spawn(Profiles.Save,player,false)
 return "Energy Fudge added to your Bag."
end
function Service.UseEnergyFudge(player)
 local definition=GameConfig.Features.EnergyFudge and GameConfig.Features.Energy and GameConfig.EnergyFudge
 if not definition or not player:GetAttribute("ProfileReady") then return end
 local count=player:GetAttribute("EnergyFudge") or 0
 if count<1 then return "You have no Energy Fudge." end
 if not Drinks.Equipped(player,"EnergyFudgeTool") then return "Equip Energy Fudge from your Bag first." end
 local before=player:GetAttribute("Energy") or 0
 if not Sprint.Drink(player,definition.Restore) then return "You don't need Energy Fudge right now." end
 player:SetAttribute("EnergyFudge",count-1)
 player:SetAttribute("ConsumedKind","EnergyFudge")
 player:SetAttribute("ConsumedSequence",(player:GetAttribute("ConsumedSequence") or 0)+1)
 task.spawn(Profiles.Save,player,false)
 local restored=math.round(((player:GetAttribute("Energy") or before)-before)*10)/10
 return "+"..restored.." energy"
end
function Service.RequestDoubleFrame(player)
 if not player:GetAttribute("ProfileReady") or not Shop.Near(player,"MinersShop") then return "Visit the miners workshop." end
 if Progression.PlayerLevel(player)<GameConfig.MinersLevel then return "The miners workshop unlocks at level 10." end
 local _,message=Service.BuyWithGems(player,"DoubleFrame");return message
end
function Service.RequestDrink(player,onPurchased)
 if not Shop.Near(player,"UpgradeShop") then return "Visit the item shop." end
 local _,message=Service.BuyWithGems(player,"EnergyDrink",nil,onPurchased)
 return message
end
function Service.CollectSupply(player,kind)
 local names={Bread="Bread",EnergyDrinks="Energy drink",TeleportCrystals="Village teleport orb"}
 if not names[kind] or not GameConfig.Features.Consumables and kind~="TeleportCrystals" then return end
 if not player:GetAttribute("ProfileReady") or not Shop.Near(player,"UpgradeShop") then return "Visit the item shop to collect your supplies." end
 if (player:GetAttribute("Pending"..kind) or 0)<1 then return "Those supplies have already been collected." end
 if Rules.BagUsed(player)>=Progression.Capacity(player) then return "Your bag is full. Make room, then collect your supplies here." end
 local moved=Drinks.Deliver(player,{[kind]=1})
 if moved==0 then return "Collect your supplies when you are back on your feet." end
 Drinks.Sync(player);task.spawn(Profiles.Save,player,false)
 return names[kind].." collected from the item shop."
end
function Service.UseDrink(player)
 if not GameConfig.Features.Consumables then return end
 if not player:GetAttribute("ProfileReady") or (player:GetAttribute("EnergyDrinks") or 0)<1 then return "You have no energy drinks." end
 if not Drinks.Equipped(player) then return "Equip an energy drink from your toolbelt first." end
 if not Sprint.Drink(player,Progression.MaxEnergy(player)) then return "You do not need an energy drink right now." end
 Rules.SpendDrink(player)
 player:SetAttribute("ConsumedKind","EnergyDrink")
 player:SetAttribute("ConsumedSequence",(player:GetAttribute("ConsumedSequence") or 0)+1)
 task.spawn(Profiles.Save,player,false)
 return "Energy fully restored."
end
function Service.UseHotChocolate(player)
 if not GameConfig.Features.Consumables then return end
 local sips=Rules.CocoaSips(player)
 if sips==0 or not Drinks.Equipped(player,"HotChocolateTool") then return "Equip hot chocolate from your toolbelt first." end
 if not Sprint.Drink(player,50) then return "Your energy is already full." end
 if sips==2 then
  player:SetAttribute("CocoaOneSip",1)
 else
  player:SetAttribute("HotChocolates",player:GetAttribute("HotChocolates")-1)
  player:SetAttribute("CocoaOneSip",player:GetAttribute("CocoaOneSip")-1)
 end
 player:SetAttribute("ConsumedKind","HotChocolate")
 player:SetAttribute("ConsumedSequence",(player:GetAttribute("ConsumedSequence") or 0)+1)
 task.spawn(Profiles.Save,player,false)
end
-- Merchant callers validate the encounter and supply the server-authored quote.
function Service.BuyWithGems(player,kind,amount,onPurchased)
 local definition=Config.Products[kind]
 if not definition or not definition.GemPrice then return false end
 local drink=kind=="EnergyDrink" or kind=="PedlarEnergyDrink"
 if not GameConfig.Features.Consumables and drink then return false end
 if kind=="PedlarTeleportCrystal" and Rules.BagUsed(player)>=Progression.Capacity(player) then return false,"Free one bag space for a teleport orb." end
 if drink and (Rules.BagUsed(player)>=Progression.Capacity(player) or (player:GetAttribute("PendingEnergyDrinks") or 0)>0) then return false,"Free one bag space for an energy drink." end
 local paid,message=Economy.SpendGems(player,definition.GemPrice)
 if not paid then return false,message end
 local result
 if kind=="DoubleFrame" then
  player:SetAttribute("DoubleFrames",(player:GetAttribute("DoubleFrames") or 0)+1)
  result="Double frame added."
 elseif definition.Crystals then
  player:SetAttribute("PendingTeleportCrystals",(player:GetAttribute("PendingTeleportCrystals") or 0)+definition.Crystals)
  Drinks.Deliver(player,{TeleportCrystals=definition.Crystals});Drinks.Sync(player)
  if kind=="PedlarTeleportCrystal" then QuestRules.PedlarPurchase(player) end
  local pending=(player:GetAttribute("PendingTeleportCrystals") or 0)>0
  if not GameConfig.Features.Consumables then
   result="Bought "..definition.Crystals.." teleport orb"..(definition.Crystals==1 and "." or "s.")
   if pending then result..=" Collect the remaining orbs at the item shop." end
  else
   result=pending and "Remaining orbs are waiting at the item shop." or "Village teleport orbs added to your bag."
  end
 elseif drink then
  player:SetAttribute("PendingEnergyDrinks",(player:GetAttribute("PendingEnergyDrinks") or 0)+1)
  Drinks.Deliver(player,{EnergyDrinks=1});Drinks.Sync(player)
  if kind=="PedlarEnergyDrink" then QuestRules.PedlarPurchase(player) end
  result="Energy drink added to your bag."
 else
  amount=amount or (GameConfig.Features.Crops and require(game.ReplicatedStorage.Mining.FarmCatalog).ChestCoins(kind,player:GetAttribute("RebirthEarned") or 0)
   or math.max(player:GetAttribute(kind.."OfferFloor") or 0,Offers.ShopChestGold(Progression.PlayerLevel(player),kind)))
  local before=player.leaderstats.Cash.Value
  player:SetAttribute("GoldCredit",(player:GetAttribute("GoldCredit") or 0)+amount)
  if GameConfig.Features.PaidCoinTracking then player:SetAttribute("FarmPaidGoldCredit",(player:GetAttribute("FarmPaidGoldCredit") or 0)+amount) end
  Service.RedeemGold(player)
  feedback:FireClient(player,"Gold chest purchased.","CoinPurchase",{Kind="CoinPurchase",Product=kind,Amount=amount,Before=before,After=player.leaderstats.Cash.Value})
 end
 player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
 if onPurchased then onPurchased(player) end
 task.spawn(Profiles.Save,player,false)
 return true,result
end
function Service.RequestGemPack(player,kind)
 local definition=typeof(kind)=="string" and Config.Products[kind]
 if not definition or not (definition.Gems or GameConfig.Features.CoinPacks and definition.Coins) or not player:GetAttribute("ProfileReady") then return end
 if busy[player] or prompting[player] then return "A purchase is already open." end
 if definition.Id==0 then return "That pack is unavailable." end
 if not Profiles.CanPurchase(player) then return "Purchases are unavailable right now. Please rejoin and try again." end
 prompting[player]={Kind=kind}
 local ok=pcall(Marketplace.PromptProductPurchase,Marketplace,player,definition.Id)
 if not ok then prompting[player]=nil;return "The Roblox purchase could not be opened." end
end
function Service.ProcessReceipt(receipt)
 local kind
 for name,definition in pairs(Config.Products) do if definition.Id>0 and definition.Id==receipt.ProductId then kind=name;break end end
 local pedlar=kind=="PedlarEnergyDrink"
 if pedlar then kind="EnergyDrink" end
 local player=Players:GetPlayerByUserId(receipt.PlayerId)
 if not kind or not player then return Enum.ProductPurchaseDecision.NotProcessedYet end
 -- Receipts can arrive before PlayerAdded finishes loading the profile. Roblox
 -- does not automatically retry on a timer, so wait for that initial load here.
 local deadline=os.clock()+30
 while player.Parent and not player:GetAttribute("ProfileReady") and os.clock()<deadline do task.wait(.1) end
 if not player.Parent then return Enum.ProductPurchaseDecision.NotProcessedYet end
 local awarded=false
 local celebration
 local pickaxe=Config.Products[kind].Pickaxe
 local pickaxeDelivered=false
 local encounter=player:GetAttribute("PendingGoldEncounter")
 local ok=Profiles.GrantPurchase(player,receipt.PurchaseId,function()
  if Config.Products[kind].Gems then
   player:SetAttribute("Gems",(player:GetAttribute("Gems") or 0)+Config.Products[kind].Gems)
  elseif pickaxe then
   if canCollectPickaxe(player,kind) then
    local key="PendingPickaxe_"..kind
    player:SetAttribute(key,(player:GetAttribute(key) or 0)+1)
   else
    deliverPickaxe(player,kind)
    pickaxeDelivered=true
   end
  elseif kind=="DoubleFrame" then
   player:SetAttribute("DoubleFrames",(player:GetAttribute("DoubleFrames") or 0)+1)
  elseif Config.Products[kind].Crystals then
   player:SetAttribute("PendingTeleportCrystals",(player:GetAttribute("PendingTeleportCrystals") or 0)+Config.Products[kind].Crystals);Drinks.Deliver(player,{TeleportCrystals=Config.Products[kind].Crystals})
  elseif kind=="EnergyDrink" then
   -- Honour a paid receipt even if the bag filled after the prompt opened.
   player:SetAttribute("PendingEnergyDrinks",(player:GetAttribute("PendingEnergyDrinks") or 0)+1);Drinks.Deliver(player,{EnergyDrinks=1})
  else
   local amount=Config.Products[kind].Coins or kind=="GoldChest" and math.max(player:GetAttribute("GoldOfferFloor") or 0,Offers.ChestGold(Progression.PlayerLevel(player)),player:GetAttribute("PendingGoldProduct")==receipt.ProductId and (player:GetAttribute("PendingGoldAmount") or 0) or 0) or math.max(player:GetAttribute(kind.."OfferFloor") or 0,Offers.ShopChestGold(Progression.PlayerLevel(player),kind))
   local before=player.leaderstats.Cash.Value
   player:SetAttribute("GoldCredit",(player:GetAttribute("GoldCredit") or 0)+amount)
   if GameConfig.Features.PaidCoinTracking then player:SetAttribute("FarmPaidGoldCredit",(player:GetAttribute("FarmPaidGoldCredit") or 0)+amount) end
   Service.RedeemGold(player);if kind=="GoldChest" then Service.ClearQuote(player) end
   celebration={Kind="CoinPurchase",Product=kind,Amount=amount,Before=before,After=player.leaderstats.Cash.Value}
  end
  if pedlar then QuestRules.PedlarPurchase(player) end
  awarded=true
  return true
 end)
 if awarded then
  player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
  Drinks.Sync(player)
  if prompting[player] and prompting[player].Kind==kind then prompting[player]=nil end
  if kind=="GoldChest" and merchants then merchants.Sold(player,encounter) end
  local message=kind=="EnergyDrink" and ((player:GetAttribute("PendingEnergyDrinks") or 0)>0 and "Your bag is full. Your paid energy drink is at the item shop for pickup." or "Energy drink added to your bag.") or "Your chest of gold coins is yours!"
  local gems=Config.Products[kind].Gems
  if gems then
   message="Purchase complete"
  elseif pickaxe then
   if pickaxeDelivered then Shop.Give(player,true) end
   local name=GameConfig.Pickaxes[kind].Name
   message=pickaxeDelivered and name.." added to your bag." or name.." is waiting for you at the pickaxe shop."
  elseif kind=="DoubleFrame" then message="Double frame saved at the workshop. Select it when building or editing one miner."
  elseif Config.Products[kind].Crystals then message=(player:GetAttribute("PendingTeleportCrystals") or 0)>0 and "Your bag is full. Your remaining village teleport orbs are at the item shop for pickup." or "Village teleport orbs added to your bag."
  elseif kind~="EnergyDrink" and (player:GetAttribute("GoldCredit") or 0)>0 then message="Your gold is safe. Gold above the wallet limit is saved and released as you spend." end
  feedback:FireClient(player,message,gems and "GemsAwarded" or celebration and "CoinPurchase" or nil,gems or celebration)
 end
 return ok and Enum.ProductPurchaseDecision.PurchaseGranted or Enum.ProductPurchaseDecision.NotProcessedYet
end
function Service.Start(merchantService)
 merchants=merchantService
 Marketplace.ProcessReceipt=Service.ProcessReceipt
 Marketplace.PromptGamePassPurchaseFinished:Connect(function(player,id,purchased)
  if purchased and id>0 and (id==Config.Passes.DoubleShelves.Id or Config.Passes.DoubleXP and id==Config.Passes.DoubleXP.Id) then task.spawn(function()
   local kind=id==Config.Passes.DoubleShelves.Id and "DoubleShelves" or "DoubleXP"
   local owned=player:GetAttribute(kind.."Owned")==true
   Service.Sync(player)
   if not owned and player:GetAttribute(kind.."Owned")==true then player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1) end
  end) end
 end)
 Marketplace.PromptProductPurchaseFinished:Connect(function(userId,id,purchased)
  local player=Players:GetPlayerByUserId(userId)
  local prompt=player and prompting[player]
  if prompt and id==Config.Products[prompt.Kind].Id then prompting[player]=nil end
  -- Completion closes the reservation on cancellation; only receipts grant goods.
  if player and id>0 and id==Config.Products.GoldChest.Id and not purchased then
   local encounter=player:GetAttribute("PendingGoldEncounter")
   Service.ClearQuote(player);task.spawn(Profiles.Save,player,false)
   merchants.CancelPurchase(player,encounter)
  end
 end)
 Players.PlayerRemoving:Connect(function(player) busy[player]=nil;prompting[player]=nil end)
 local elapsed=0
 RunService.Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<1 then return end;elapsed=0
  for _,player in Players:GetPlayers() do if player:GetAttribute("ProfileReady") then Service.RedeemGold(player) end end
 end)
end
return Service
