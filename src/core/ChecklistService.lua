local Config=require(game.ReplicatedStorage.Mining.Config)
local shared = game.ReplicatedStorage.Mining
local Checklist = require(shared.Checklist)
local Progression = require(shared.Progression)
local Rules = require(shared.Rules)
local Items = require(script.Parent.BagItems)

local Service = {}

function Service.DeliverNovice(player)
 if not player:GetAttribute("ProfileReady") or player:GetAttribute("ChecklistStep") ~= 22
  or player:GetAttribute("NovicePickaxeGranted") or Rules.BagUsed(player) >= Progression.Capacity(player) then return false end
 Items.Pickaxe(player, "Novice")
 player:SetAttribute("NovicePickaxeGranted", true)
 return true
end

function Service.Record(player, event, amount)
 if not player:GetAttribute("ProfileReady") then return end
 local energyStep = player:GetAttribute("EnergyChecklistStep")
 local objective = Checklist.Energy[energyStep]
 if objective and objective.Event == event then
  if event == "EatBreadOnBench" then
   local level = Progression.PlayerLevel(player)
   local xp = player:GetAttribute("XP") or 0
   local ceiling = Progression.XPForLevel(level + 1) - 1
   player:SetAttribute("XP", math.max(xp, math.min(xp + 20, ceiling)))
  end
  player:SetAttribute("EnergyChecklistStep", energyStep + 1)
 end
 local index = player:GetAttribute("ChecklistStep")
 local step = index and Checklist[index]
 if not step then return end
 if step.Pair then
  if event ~= "Mine"..step.Pair and event ~= "Sell"..step.Pair then return end
  local key = event == "Mine"..step.Pair and "ChecklistCount" or "ChecklistSold"
  local value = player:GetAttribute(key)
  player:SetAttribute(key, math.min(step.Count, (value or 0) + (amount or 1)))
  if (player:GetAttribute("ChecklistCount") or 0) < step.Count or (player:GetAttribute("ChecklistSold") or 0) < step.Count then return end
 elseif step.Event ~= event then return end
 local progress = step.Pair and step.Count or (player:GetAttribute("ChecklistCount") or 0) + (amount or 1)
 if progress < (step.Count or 1) then
  player:SetAttribute("ChecklistCount", progress)
  return
 end

 local xp = player:GetAttribute("XP") or 0
 local newXP = xp
 if step.Level then
  newXP = math.max(xp, Progression.XPForLevel(step.Level))
 elseif step.XP then
  newXP = math.max(xp, math.min(xp + step.XP, Progression.XPForLevel(step.Ceiling) - 1))
 end
 if newXP > xp then
  Progression.SetEarnedXP(player, newXP)
 end
 if step.Coins then player.leaderstats.Cash.Value += step.Coins end
 player:SetAttribute("ChecklistCompletedStep", index)
 player:SetAttribute("ChecklistRewardXP", newXP - xp)
 player:SetAttribute("ChecklistCount", 0)
 player:SetAttribute("ChecklistSold", 0)
 local nextIndex = step.Next or index + 1
 player:SetAttribute("ChecklistStep", nextIndex)

 -- One-time upgrades may have been bought before the checklist asked for them.
 local nextStep = Checklist[nextIndex]
 if nextStep and (nextStep.Upgrade and Progression.Level(player, nextStep.Event) > 0
  or nextStep.Event=="Bench" and (player:GetAttribute("BenchVisits") or 0)>0) then
  Service.Record(player, nextStep.Event)
 end
end

function Service.Resume(player)
 local index=player:GetAttribute("ChecklistStep")
 local step=Checklist[index]
 if not step or not step.Count then return end
 if index==16 then
  -- This objective is reached only after the Copper purchase.
  local xp=Progression.XPForLevel(Checklist[15].Level)
  if (player:GetAttribute("XP") or 0)<xp then Progression.SetEarnedXP(player,xp) end
 end
 local mined=player:GetAttribute("ChecklistCount") or 0
 if step.Pair then
  local sold=player:GetAttribute("ChecklistSold") or 0
  player:SetAttribute("ChecklistSold",math.min(step.Count,sold))
 end
 if mined>=step.Count then Service.Record(player,step.Event,0) end
end

function Service.OnBench(player)
 local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local seat = humanoid and humanoid.SeatPart
 local map = workspace:FindFirstChild(Config.WorldName)
 return seat and map and seat:IsA("Seat") and seat.Occupant == humanoid
  and seat:GetAttribute("EnergyRestBench") == true and seat:IsDescendantOf(map)
end

return Service
