local Profiles=require(script.Parent.ProfileStore)
local Analytics=game:GetService("AnalyticsService")
local Run=game:GetService("RunService")
local levelField=Enum.AnalyticsCustomFieldKeys.CustomField01.Name
local Service={}
local lastFunnelLevel=20

local function send(method,...)
 local ok,message=pcall(method,Analytics,...)
 if not ok then warn("Level analytics failed: "..tostring(message)) end
end

local function funnel(player,level,fields)
 -- A nil session ID makes this one funnel per user across visits.
 send(Analytics.LogFunnelStepEvent,player,"LevelProgression",nil,level,"Level "..level,fields)
end

function Service.Bind(player,isNew)
 if Run:IsStudio() or not player:GetAttribute("ProfileReady") or player:GetAttribute("LevelAnalyticsReached") then return end
 local level=player:GetAttribute("Level")
 player:SetAttribute("LevelAnalyticsReached",level)
 -- Roblox credits skipped earlier steps. Loaded levels are a funnel baseline only.
 local fields={[levelField]=isNew and "New player" or "Existing player"}
 task.defer(funnel,player,math.min(level,lastFunnelLevel),fields)
end

function Service.Advance(player,previous,level)
 if Run:IsStudio() or not player:GetAttribute("ProfileReady") then return end
 local reached=math.max(previous,player:GetAttribute("LevelAnalyticsReached") or previous)
 if level<=reached then return end
 local seconds=Profiles.GetTotalPlayTime(player)
 if seconds==nil then return end
 player:SetAttribute("LevelAnalyticsReached",level)
 task.defer(function()
  for unlocked=reached+1,level do
   if unlocked<=lastFunnelLevel then funnel(player,unlocked) end
   send(Analytics.LogCustomEvent,player,"PlayerLevelUp",seconds,{[levelField]="Level_"..unlocked})
  end
 end)
end

return Service
