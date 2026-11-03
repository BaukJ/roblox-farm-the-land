local shared = game.ReplicatedStorage.Mining
local Checklist = require(shared.Checklist)
local Progression = require(shared.Progression)

local Service = {}

function Service.Record(player, event, amount)
 if not player:GetAttribute("ProfileReady") then return end
 local index = player:GetAttribute("ChecklistStep")
 local step = index and Checklist[index]
 if not step or (step.Event ~= event and not (step.Event == "EatBread" and event == "EatBreadOnBench")) then return end
 local progress = (player:GetAttribute("ChecklistCount") or 0) + (amount or 1)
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
  player:SetAttribute("XP", newXP)
  player:SetAttribute("Level", Progression.PlayerLevel(player))
 end
 if step.Coins then player.leaderstats.Cash.Value += step.Coins end
 player:SetAttribute("ChecklistCompletedStep", index)
 player:SetAttribute("ChecklistRewardXP", newXP - xp)
 player:SetAttribute("ChecklistCount", 0)
 local nextIndex = index + 1
 if index == 10 then
  nextIndex = player:GetAttribute("ChecklistResumeAfterSale") or nextIndex
  player:SetAttribute("ChecklistResumeAfterSale", nil)
 end
 player:SetAttribute("ChecklistStep", nextIndex)

 -- One-time upgrades may have been bought before the checklist asked for them.
 local nextStep = Checklist[nextIndex]
 if nextStep and nextStep.Upgrade and Progression.Level(player, nextStep.Event) > 0 then
  Service.Record(player, nextStep.Event)
 end
end

function Service.OnBench(player)
 local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local seat = humanoid and humanoid.SeatPart
 local map = workspace:FindFirstChild("MiningValley")
 return seat and map and seat:IsA("Seat") and seat.Occupant == humanoid
  and seat:GetAttribute("EnergyRestBench") == true and seat:IsDescendantOf(map)
end

return Service
