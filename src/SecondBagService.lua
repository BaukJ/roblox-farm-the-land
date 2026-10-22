local Marketplace=game:GetService("MarketplaceService")
local RunService=game:GetService("RunService")
local Config=require(game.ReplicatedStorage.Mining.Config)
local Shop=require(script.Parent.ShopService)
local Service={}
local busy={}
function Service.Sync(player)
 local level=-1; local complete=true
 for i,id in ipairs(Config.SecondBagPassIds) do if id>0 then
  local ok,owned=pcall(Marketplace.UserOwnsGamePassAsync,Marketplace,player.UserId,id)
  if not ok then complete=false elseif owned then level=math.max(level,i-1) end
 end end
 if not player.Parent then return false end
 if complete then player:SetAttribute("SecondBagLevel",level) end
 player:SetAttribute("SecondBagVerified",complete)
 return complete
end
function Service.Request(player)
 if not Shop.Near(player,"UpgradeShop") then return "Visit the Tinkerer's Workshop." end
 if busy[player] then return end
 local level=player:GetAttribute("SecondBagLevel") or -1
 if level>=Config.Upgrades.BagCapacity.MaxLevel then return "Left hip bag is fully upgraded." end
 local id=Config.SecondBagPassIds[level+2] or 0
 if id==0 then
  -- Preview only: no purchase prompt or currency deduction in Studio.
  if RunService:IsStudio() then player:SetAttribute("SecondBagLevel",level+1); return "Studio preview: left bag stage "..(level+1)..". No Robux charged." end
  return "The Robux bag is not available yet."
 end
 if not player:GetAttribute("SecondBagVerified") then
  busy[player]=true; local ok=Service.Sync(player); busy[player]=nil
  if not ok then return "Unable to check bag ownership. Please try again." end
  if (player:GetAttribute("SecondBagLevel") or -1)~=level then return "Bag ownership updated. Check the next upgrade." end
 end
 busy[player]=true
 local ok=pcall(Marketplace.PromptGamePassPurchase,Marketplace,player,id)
 busy[player]=nil
 if not ok then return "The Robux purchase could not be opened. Please try again." end
end
function Service.Start()
 Marketplace.PromptGamePassPurchaseFinished:Connect(function(player,id,purchased)
  if not purchased then return end
  for _,passId in ipairs(Config.SecondBagPassIds) do if passId>0 and passId==id then
   task.spawn(Service.Sync,player); break
  end end
 end)
 game.Players.PlayerRemoving:Connect(function(player) busy[player]=nil end)
end
return Service
