local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Mining=require(script.Parent.MiningService)
local Economy=require(script.Parent.Economy)
local Items=require(script.Parent.BagItems)
local Miners={}
local function spotFor(id)
 if typeof(id)~="string" then return end
 local map=workspace:FindFirstChild("MiningValley")
 local spots=map and map:FindFirstChild("MinerSpots")
 return spots and spots:FindFirstChild(id)
end
function Miners.Swap(player,spotId,key)
 local spot=spotFor(spotId)
 if not spot or not Mining.Near(player,spot,Config.SpotRange) then return "Move closer to that miner spot." end
 if typeof(key)~="string" then return "Unknown miner." end
 local old=player.Placements:FindFirstChild(spotId)
 local inventory=key~="" and player.Miners:FindFirstChild(key)
 if key~="" and not inventory then return "That miner is not in your bag." end
 local build=inventory and Rules.Build(inventory:GetAttribute("Build"))
 if inventory and not build then return "Unknown miner build." end
 if build and Rules.Yield(Config.Heads[build.Head].Strength,spot:GetAttribute("OreType"))<1 then return "That drill head cannot mine this deposit." end
 if not old and key=="" then return "This spot is empty." end
 local stored=old and old:GetAttribute("Stored") or 0
 local returned=old and 1 or 0
 local consumed=key~="" and 1 or 0
 if Economy.Free(player)+consumed<stored+returned then return "Make room for the returned miner and its collected ore first." end
 -- Validate everything before consuming inventory or changing the installed miner.
 local buildKey=inventory and inventory:GetAttribute("Build")
 if consumed==1 then inventory:Destroy() end
 if old then
  player.Inventory[spot:GetAttribute("OreType")].Value+=stored
  Items.Miner(player,old:GetAttribute("Build"),old:GetAttribute("ItemId"))
  old:Destroy()
 end
 if key~="" then
  local record=Instance.new("Folder"); record.Name=spotId
  record:SetAttribute("Build",buildKey); record:SetAttribute("ItemId",key); record:SetAttribute("Stored",0); record:SetAttribute("Progress",0)
  record.Parent=player.Placements
 end
 return key=="" and "Miner returned to bag." or "Miner installed."
end
function Miners.Tick(player,dt)
 if not player:GetAttribute("ProfileReady") then return end
 for _,record in ipairs(player.Placements:GetChildren()) do
  local spot=spotFor(record.Name)
  local build=Rules.Build(record:GetAttribute("Build"))
  if spot and build then
   local ore=spot:GetAttribute("OreType")
   local capacity=Config.Baskets[build.Basket].Capacity
   local interval=Config.Engines[build.Engine].Interval
   local stored=record:GetAttribute("Stored") or 0
   local progress=record:GetAttribute("Progress") or 0
   -- Production only receives live server time. No wall-clock/offline catch-up.
   if stored<capacity then
    progress+=dt
    while progress>=interval and stored<capacity do
     progress-=interval
     stored=math.min(capacity,stored+Rules.Yield(Config.Heads[build.Head].Strength,ore))
    end
   end
   if stored>=capacity then progress=0 end
   if Mining.Near(player,spot,5) then
    local collected=math.min(stored,Economy.Free(player))
    if collected>0 then player.Inventory[ore].Value+=collected; stored-=collected end
   end
   record:SetAttribute("Stored",stored)
   record:SetAttribute("Progress",progress)
  end
 end
end
function Miners.Start()
 local elapsed=0
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  elapsed+=dt
  if elapsed<.2 then return end
  local delta=math.min(elapsed,5); elapsed=0
  for _,player in ipairs(game.Players:GetPlayers()) do Miners.Tick(player,delta) end
 end)
end
return Miners
