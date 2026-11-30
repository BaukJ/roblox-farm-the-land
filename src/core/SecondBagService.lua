local Marketplace=game:GetService("MarketplaceService")
local Config=require(game.ReplicatedStorage.Mining.Config)
local Commerce=require(game.ReplicatedStorage.Mining.CommerceConfig)
local Shop=require(script.Parent.ShopService)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Economy=require(script.Parent.Economy)
local Service={}
local busy={}
function Service.Sync(player)
 local level=-1; local complete=true;local ownedNew=false
 local id=Commerce.Passes.SecondPouch.Id
 if id>0 then
  local ok,owned=pcall(Marketplace.UserOwnsGamePassAsync,Marketplace,player.UserId,id)
  if not ok then complete=false else ownedNew=owned end
 end
 for i,id in ipairs(Config.SecondBagPassIds) do if id>0 then
  local ok,owned=pcall(Marketplace.UserOwnsGamePassAsync,Marketplace,player.UserId,id)
  if not ok then complete=false elseif owned then level=math.max(level,i-1) end
 end end
 if not player.Parent then return false end
 if complete then
  player:SetAttribute("SecondPouchOwned",player:GetAttribute("GemPouchOwned")==true or ownedNew or level>=0)
  player:SetAttribute("SecondBagLevel",level)
 end
 player:SetAttribute("SecondBagVerified",complete)
 return complete
end
function Service.Request(player)
 if not Shop.Near(player,Config.UpgradeStall and Config.UpgradeStall.Shop or "UpgradeShop") then return Config.UpgradeStall and "Visit "..Config.UpgradeStall.Text or "Visit the Item Shop." end
 if busy[player] then return end
 if player:GetAttribute("SecondPouchOwned")==true then
  local rank=Progression.SecondBagStage(player)
  if rank>=Config.Upgrades.BagCapacity.MaxLevel then return "Second bag is fully upgraded." end
  local quote=Progression.SecondPouchQuote(player)
  if Progression.PlayerLevel(player)<quote.RequiredLevel then return "Requires level "..quote.RequiredLevel.."." end
  local paid,reason=Economy.SpendGems(player,quote.GemPrice)
  if not paid then return reason end
  player:SetAttribute("SecondPouchRank",rank+1)
  return "Second bag upgraded to rank "..(rank+1).."."
 end
 if not player:GetAttribute("SecondBagVerified") then
  busy[player]=true; local ok=Service.Sync(player); busy[player]=nil
  if not ok then return "Unable to check bag ownership. Please try again." end
  if player:GetAttribute("SecondPouchOwned")==true then return "Second bag ownership restored." end
  if not Shop.Near(player,Config.UpgradeStall and Config.UpgradeStall.Shop or "UpgradeShop") then return Config.UpgradeStall and "Visit "..Config.UpgradeStall.Text or "Visit the Item Shop." end
 end
 local paid,message=Economy.SpendGems(player,Commerce.Passes.SecondPouch.GemPrice)
 if not paid then return message end
 player:SetAttribute("GemPouchOwned",true)
 player:SetAttribute("SecondPouchOwned",true)
 player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
 return "Second bag unlocked."
end
function Service.Start()
 Marketplace.PromptGamePassPurchaseFinished:Connect(function(player,id,purchased)
  if not purchased then return end
  if id>0 and id==Commerce.Passes.SecondPouch.Id then task.spawn(function()
   local owned=player:GetAttribute("SecondPouchOwned")==true;Service.Sync(player)
   if not owned and player:GetAttribute("SecondPouchOwned")==true then player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1) end
  end);return end
  for _,passId in ipairs(Config.SecondBagPassIds) do if passId>0 and passId==id then
   task.spawn(Service.Sync,player); break
  end end
 end)
 game.Players.PlayerRemoving:Connect(function(player) busy[player]=nil end)
end
return Service
