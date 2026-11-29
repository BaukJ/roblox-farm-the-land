local DepositRules=require(game.ReplicatedStorage.Mining.DepositRules)
local Config=require(game.ReplicatedStorage.Mining.Config)
local DepositService={}
local records={}
local started=false
local function publish(wall,state)
 for i=1,DepositRules.Blocks do
  local key="OreBlock"..i
  if wall:GetAttribute(key)~=state.Remaining[i] then wall:SetAttribute(key,state.Remaining[i]) end
 end
 wall:SetAttribute("OreRemaining",DepositRules.Total(state))
end
local function record(wall)
 local state=records[wall]
 if not state then state=DepositRules.New();records[wall]=state;publish(wall,state) end
 if DepositRules.Refresh(state,workspace:GetServerTimeNow()) then publish(wall,state) end
 return state
end
function DepositService.Remaining(wall)
 return DepositRules.Total(record(wall))
end
-- No yields between checking shared stock, reserving it and awarding inventory.
function DepositService.Take(wall,requested)
 local state=record(wall)
 local amount=DepositRules.Take(state,requested,workspace:GetServerTimeNow())
 if amount>0 then publish(wall,state) end
 return amount
end
function DepositService.Start(map)
 if started then return end
 started=true
 local function register(wall)
  if wall:IsA("BasePart") and Config.Ores[wall:GetAttribute("OreType")] then record(wall) end
 end
 for _,wall in map:GetChildren() do register(wall) end
 map.ChildAdded:Connect(register)
 local elapsed=0
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<1 then return end;elapsed=0
  local now=workspace:GetServerTimeNow()
  for wall,state in records do
   local storedSnow=wall:GetAttribute("SnowMound")==true and wall:IsDescendantOf(game:GetService("ServerStorage"))
   if not wall:IsDescendantOf(map) and not storedSnow then records[wall]=nil
   elseif DepositRules.Refresh(state,now) then publish(wall,state) end
  end
 end)
end
return DepositService
