local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Mining=require(script.Parent.MiningService)
local Economy=require(script.Parent.Economy)
local Items=require(script.Parent.BagItems)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Miners={}
local spotsById={}
local recordCache=setmetatable({}, {__mode="k"})
local PROGRESS_SYNC_INTERVAL=.5
local function spotFor(id)
 if typeof(id)~="string" then return end
 local cached=spotsById[id]
 if cached then return cached end
 local map=workspace:FindFirstChild("MiningValley")
 local spots=map and map:FindFirstChild("MinerSpots")
 return spots and spots:FindFirstChild(id)
end
function Miners.Swap(player,spotId,key)
 if Progression.PlayerLevel(player)<Config.MinersLevel then return "Miners unlock at level "..Config.MinersLevel.."." end
 local spot=spotFor(spotId)
 if not spot or not Mining.Near(player,spot,Config.SpotRange) then return "Move closer to that miner spot." end
 if typeof(key)~="string" then return "Unknown miner." end
 local old=player.Placements:FindFirstChild(spotId)
 local inventory=key~="" and player.Miners:FindFirstChild(key)
 if key~="" and not inventory then return "That miner is not in your bag." end
 if inventory and inventory:GetAttribute("Building") then return "Wait for this miner to finish building." end
 local build=inventory and Rules.Build(inventory:GetAttribute("Build"))
 if inventory and not build then return "Unknown miner build." end
 if build and not spot:GetAttribute("RepairOnly") and Rules.Yield(Config.Heads[build.Head].Strength,spot:GetAttribute("OreType"))<1 then return "That drill head cannot mine this deposit." end
 if not old and key=="" then return "This spot is empty." end
 local stored=old and old:GetAttribute("Stored") or 0
 local returned=old and 1 or 0
 local consumed=key~="" and 1 or 0
 if Economy.Free(player)+consumed<stored+returned then return "Make room for the returned miner and its collected ore first." end
 -- Validate everything before consuming inventory or changing the installed miner.
 local buildKey=inventory and inventory:GetAttribute("Build")
 local durability=inventory and inventory:GetAttribute("HeadDurability")
 local payments=inventory and Rules.Payments(inventory,true)
 if consumed==1 then inventory:Destroy() end
 if old then
  if stored>0 then player.Inventory[spot:GetAttribute("OreType")].Value+=stored end
  Items.Miner(player,old:GetAttribute("Build"),old:GetAttribute("ItemId"),old:GetAttribute("HeadDurability"),Rules.Payments(old,true))
  old:Destroy()
 end
 if key~="" then
  local record=Instance.new("Folder"); record.Name=spotId
  record:SetAttribute("Build",buildKey); record:SetAttribute("ItemId",key); record:SetAttribute("Stored",0); record:SetAttribute("Progress",0)
  record:SetAttribute("HeadDurability",durability)
  for kind,paid in payments do record:SetAttribute("Paid"..kind,paid) end
  record.Parent=player.Placements
  player:SetAttribute("MinerPlacedTipTriggered",true)
 end
 return key=="" and "Miner returned to bag." or "Miner installed."
end
function Miners.Repair(player,spotId)
 local spot=spotFor(spotId)
 if not spot or not Mining.Near(player,spot,Config.SpotRange) then return "Move closer to the miner to repair it." end
 local record=player.Placements:FindFirstChild(spotId);local build=record and Rules.Build(record:GetAttribute("Build"))
 if not build then return "Place a miner here first." end
 local charges=1
 if (player:GetAttribute("SpannerUses") or 0)<charges then return "You need a wrench use. Buy a wrench at the miners workshop." end
 local available={};for ore in pairs(Config.Heads[build.Head].Costs) do available[ore]=player.Inventory[ore].Value+player.Warehouse[ore].Value end
 local quote=Rules.Repair(build.Head,record:GetAttribute("HeadDurability") or Config.Heads[build.Head].Durability,available,Rules.HeadCount(build))
 if quote.Remaining==quote.Max then return "Drill head is already fully repaired." end
 if quote.Gain==0 then
  local missing={}
  for _,ore in Config.InventoryOreOrder do
   if Config.Heads[build.Head].Costs[ore] and available[ore]<Rules.HeadCount(build) then table.insert(missing,ore.." ×"..(Rules.HeadCount(build)-available[ore])) end
  end
  return "Repair needs "..table.concat(missing,", ").." (bag or warehouse)."
 end
 local paid,reason=Economy.Spend(player,{Cash=0,Ores=quote.Costs});if not paid then return reason end
 player:SetAttribute("SpannerUses",player:GetAttribute("SpannerUses")-charges)
 record:SetAttribute("HeadDurability",quote.Remaining+quote.Gain)
 return "Drill repaired to "..math.floor((quote.Remaining+quote.Gain)/quote.Max*100).."%."
end
function Miners.Tick(player,dt)
 if not player:GetAttribute("ProfileReady") then return end
 for _,record in ipairs(player.Placements:GetChildren()) do
  local buildKey=record:GetAttribute("Build")
  local cached=recordCache[record]
  if not cached or cached.BuildKey~=buildKey then
   cached={BuildKey=buildKey,Build=Rules.Build(buildKey),Spot=spotFor(record.Name),Progress=nil,ProgressSync=0}
   recordCache[record]=cached
  end
  local spot,build=cached.Spot,cached.Build
  if spot and build then
   local ore=spot:GetAttribute("OreType")
   local capacity=Config.Baskets[build.Basket].Capacity
   local interval=Config.Engines[build.Engine].Interval
   local stored=record:GetAttribute("Stored") or 0
   local progress=cached.Progress
   if progress==nil then progress=record:GetAttribute("Progress") or 0;cached.Progress=progress end
   local durability=record:GetAttribute("HeadDurability") or Config.Heads[build.Head].Durability
   if durability<=0 then player:SetAttribute("MinerCareTipTriggered",true) end
   -- Production only receives live server time. No wall-clock/offline catch-up.
   if not spot:GetAttribute("RepairOnly") and durability>0 and stored<capacity then
    progress+=dt
    while progress>=interval and stored<capacity and durability>0 do
     progress-=interval
     stored=math.min(capacity,stored+Rules.Yield(Config.Heads[build.Head].Strength,ore)*Rules.HeadCount(build))
     durability=math.max(0,durability-Config.Ores[ore].WearCost)
    end
   end
   if stored>=capacity or durability==0 or spot:GetAttribute("RepairOnly") then progress=0 end
   if Mining.Near(player,spot,5) then
    local collected=math.min(stored,Economy.Free(player))
    if collected>0 then
     player.Inventory[ore].Value+=collected; stored-=collected
     player:SetAttribute("QuestCollected",(player:GetAttribute("QuestCollected") or 0)+collected)
    end
   end
   if record:GetAttribute("Stored")~=stored then record:SetAttribute("Stored",stored) end
   if record:GetAttribute("HeadDurability")~=durability then record:SetAttribute("HeadDurability",durability) end
   cached.Progress=progress
   cached.ProgressSync+=dt
   -- Progress is only consumed by profile saving, not by clients. Publish it
   -- twice per second instead of on every production tick to cut attribute traffic.
   if cached.ProgressSync>=PROGRESS_SYNC_INTERVAL or (progress==0 and record:GetAttribute("Progress")~=0) then
    record:SetAttribute("Progress",progress)
    cached.ProgressSync=0
   end
  end
 end
end
function Miners.Start()
 local map=workspace:FindFirstChild("MiningValley")
 local spots=map and map:FindFirstChild("MinerSpots")
 if spots then
  table.clear(spotsById)
  for _,spot in ipairs(spots:GetChildren()) do spotsById[spot.Name]=spot end
 end
 local elapsed=0
 local queue,cursor,step={},1,0
 RunService.Heartbeat:Connect(function(dt)
  elapsed+=dt
  if cursor>#queue and elapsed>=.2 then
   step=math.min(elapsed,5);elapsed=0
   queue=Players:GetPlayers();cursor=1
  end
  if cursor>#queue then return end
  -- Spread the same ~5 Hz per-player work over roughly ten frames instead of
  -- processing every connected profile in one Heartbeat spike.
  local batchSize=math.max(1,math.ceil(#queue/10))
  local finish=math.min(#queue,cursor+batchSize-1)
  for index=cursor,finish do
   local player=queue[index]
   if player.Parent and player:GetAttribute("ProfileReady") then Miners.Tick(player,step) end
  end
  cursor=finish+1
 end)
end
return Miners
