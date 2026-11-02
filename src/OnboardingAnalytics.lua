-- New profiles enter the ordered funnel; all players' new contextual tips are
-- tracked independently so out-of-order feature discovery cannot complete it.
local Config=require(game.ReplicatedStorage.Mining.Config)
local Profiles=require(script.Parent.ProfileStore)
local Run=game:GetService("RunService")
local Analytics=game:GetService("AnalyticsService")
local Service={}
local states={}
local names={"Profile ready","First pickaxe purchased","First ore mined","First ore sold"}
local function enqueue(player,state,step)
 table.insert(state.Queue,step)
 if state.Sending then return end
 state.Sending=true
 task.spawn(function()
  while #state.Queue>0 do
   local nextStep=table.remove(state.Queue,1)
   if not Run:IsStudio() then
    local ok,message
    for attempt=1,3 do
     if typeof(nextStep)=="number" then
      ok,message=pcall(Analytics.LogOnboardingFunnelStepEvent,Analytics,player,nextStep,names[nextStep])
     else
      ok,message=pcall(Analytics.LogCustomEvent,Analytics,player,"TutorialMessage",1,{
       CustomField01=nextStep.Tip,CustomField02=nextStep.Phase,
       CustomField03=state.Tracked and "Tracked newcomer" or "Existing player",
      })
     end
     if ok then break end
     if attempt<3 then task.wait(attempt) end
    end
    if not ok then warn("Onboarding analytics delayed: "..tostring(message)) end
   end
  end
  state.Sending=false
 end)
end
function Service.Advance(player,step)
 local state=states[player]
 if not state or not state.Tracked or not player:GetAttribute("ProfileReady") or player:GetAttribute("AdminEnabled") or player:GetAttribute("GameplayResetVersion") then return end
 local previous=player:GetAttribute("OnboardingAnalyticsStep")
 if step~=previous+1 or step<2 or step>4 then return end
 player:SetAttribute("OnboardingAnalyticsStep",step)
 enqueue(player,state,step)
 task.spawn(Profiles.Save,player,false)
end
function Service.Bind(player)
 if states[player] or not player:GetAttribute("ProfileReady") or player:GetAttribute("AdminEnabled") then return end
 local step=player:GetAttribute("OnboardingAnalyticsStep")
 local tracked=typeof(step)=="number" and step>=0 and step<=4 and step%1==0
 local state={Connections={},Queue={},Tracked=tracked,Messages={},Values=player:GetAttributes()};states[player]=state
 table.insert(state.Connections,player.AttributeChanged:Connect(function(attribute)
  local value=player:GetAttribute(attribute);local before=state.Values[attribute];state.Values[attribute]=value
  if not player:GetAttribute("ProfileReady") or player:GetAttribute("AdminEnabled") or player:GetAttribute("GameplayResetVersion") then return end
  local tip=attribute:match("^([%w_]+)TipTriggered$");local phase=tip and "Unlocked"
  if not tip then tip=attribute:match("^([%w_]+)TipSeen$");phase=tip and "Acknowledged" end
  if tip then
   if #tip>64 or value~=true or before==true or (phase=="Acknowledged" and player:GetAttribute(tip.."TipTriggered")~=true) then return end
  elseif (attribute=="TutorialStep" or attribute=="TutorialSeenStep") and typeof(value)=="number" and value>=0 and value<=100 and value%1==0 and value>(typeof(before)=="number" and before or -1) then
   tip="MainStep"..value;phase=attribute=="TutorialStep" and "Unlocked" or "Acknowledged"
  else return end
  local key=tip..":"..phase;if state.Messages[key] then return end;state.Messages[key]=true
  enqueue(player,state,{Tip=tip,Phase=phase})
 end))
 if not tracked then return end
 if step==0 then step=1;player:SetAttribute("OnboardingAnalyticsStep",step);task.spawn(Profiles.Save,player,false) end
 -- Replay only milestones this tracked cohort actually completed. Roblox deduplicates
 -- one-time funnel steps; this also retries a prior session's failed analytics calls.
 for index=1,step do enqueue(player,state,index) end
 local function watch(attribute,milestone)
  local previous=player:GetAttribute(attribute) or 0
  table.insert(state.Connections,player:GetAttributeChangedSignal(attribute):Connect(function()
   local current=player:GetAttribute(attribute) or 0;local increased=current>previous;previous=current
   if increased then Service.Advance(player,milestone) end
  end))
 end
 for _,id in Config.PickaxeOrder do watch("QuestBought_"..id,2) end
 for _,id in Config.InventoryOreOrder do watch("QuestMined_"..id,3) end
 watch("QuestSold",4)
end
function Service.Cleanup(player)
 local state=states[player];if not state then return end
 for _,connection in state.Connections do connection:Disconnect() end
 states[player]=nil
end
return Service
