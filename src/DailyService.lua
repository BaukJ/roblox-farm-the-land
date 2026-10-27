local Daily=require(game.ReplicatedStorage.Mining.DailyRewards)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Profiles=require(script.Parent.ProfileStore)
local Drinks=require(script.Parent.DrinkTools)
local Commerce=require(script.Parent.CommerceService)
local Service={}
local busy={}
local partial={}
function Service.Step(player,seconds,now)
 if not player:GetAttribute("ProfileReady") then return end
 local today=Daily.Day(now)
 if player:GetAttribute("DailyCalendarDay")~=today then player:SetAttribute("DailyCalendarDay",today);player:SetAttribute("DailySeconds",0) end
 player:SetAttribute("DailySeconds",math.min(300,(player:GetAttribute("DailySeconds") or 0)+seconds))
 local lifetime=math.min(300,(player:GetAttribute("FirstPlaySeconds") or 0)+seconds)
 player:SetAttribute("FirstPlaySeconds",lifetime)
 if lifetime>=300 then player:SetAttribute("DailyTipTriggered",true) end
 local stage,claimed=Daily.Stage(player:GetAttribute("DailyClaimDay") or -1,player:GetAttribute("DailyStreak") or 0,today)
 player:SetAttribute("DailyStage",stage);player:SetAttribute("DailyClaimed",claimed)
 player:SetAttribute("DailyReady",not claimed and (player:GetAttribute("DailySeconds") or 0)>=300)
end
function Service.Claim(player,clock)
 if busy[player] or not player:GetAttribute("ProfileReady") then return end
 local now=clock and clock() or os.time()
 Service.Step(player,0,now)
 if player:GetAttribute("DailyClaimed") then return "Today's gift is already yours. Come back tomorrow!" end
 if not player:GetAttribute("DailyReady") then return "Enjoy five minutes in the valley to earn today's gift." end
 busy[player]=true
 local awarded=false
 local grantedReward
 local ok=Profiles.GrantReward(player,function()
  now=clock and clock() or os.time()
  local today=Daily.Day(now)
  local stage,claimed=Daily.Stage(player:GetAttribute("DailyClaimDay") or -1,player:GetAttribute("DailyStreak") or 0,today)
  if claimed or player:GetAttribute("DailyCalendarDay")~=today or (player:GetAttribute("DailySeconds") or 0)<300 then return false end
  local reward=Daily.Reward(Progression.PlayerLevel(player),stage)
  player:SetAttribute("DailyClaimDay",today);player:SetAttribute("DailyStreak",stage)
  player:SetAttribute("XP",math.min(1e12,(player:GetAttribute("XP") or 0)+reward.XP));player:SetAttribute("Level",Progression.PlayerLevel(player))
  player:SetAttribute("GoldCredit",math.min(1e15,(player:GetAttribute("GoldCredit") or 0)+reward.Coins));Commerce.RedeemGold(player)
  player:SetAttribute("PendingEnergyDrinks",(player:GetAttribute("PendingEnergyDrinks") or 0)+reward.Drinks)
  player:SetAttribute("PendingBread",(player:GetAttribute("PendingBread") or 0)+reward.Bread)
  player:SetAttribute("PendingTeleportCrystals",(player:GetAttribute("PendingTeleportCrystals") or 0)+reward.Orbs)
  Drinks.Deliver(player,{EnergyDrinks=reward.Drinks,Bread=reward.Bread,TeleportCrystals=reward.Orbs});Service.Step(player,0,now);awarded=true;grantedReward=reward
  return true
 end)
 busy[player]=nil
 if awarded then
  local waiting=(player:GetAttribute("PendingTeleportCrystals") or 0)+(player:GetAttribute("PendingBread") or 0)+(player:GetAttribute("PendingEnergyDrinks") or 0)>0
  grantedReward.Pending=waiting
  return ok and ("Today's reward is yours!"..(waiting and " Your bag is full. Collect the rest of your supplies at the item shop." or "")) or "Today's reward is yours. Your journal is still saving.",grantedReward
 end
 return "Your journal is busy. Try collecting your gift again in a moment."
end
function Service.Start()
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  for _,player in game.Players:GetPlayers() do
   if player:GetAttribute("ProfileReady") then
    partial[player]=(partial[player] or 0)+dt
    if partial[player]>=1 then local seconds=math.floor(partial[player]);partial[player]-=seconds;Service.Step(player,seconds,os.time()) end
   else partial[player]=nil end
  end
 end)
end
function Service.Cleanup(player) busy[player]=nil;partial[player]=nil end
return Service
