local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Config=require(game.ReplicatedStorage.Mining.CommerceConfig)
local Offers=require(game.ReplicatedStorage.Mining.CommerceRules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Plan=require(script.Parent.RoutePlan)
local Models=require(script.Parent.MerchantModel)
local Torches=require(script.Parent.TorchesService)
local remotes=game.ReplicatedStorage.Mining
local GameConfig=require(remotes.Config)
local FarmCatalog=require(remotes.FarmCatalog)
local Service={}
local actors={};local windows={};local throttle={}
local PurchaseRate=require(script.Parent.PurchaseRate)
local commerce,farm
local path={Vector3.new(0,0,0)}
for _,p in Plan.Rooms do table.insert(path,Vector3.new(table.unpack(p))) end
local function spotIsFarm()
 local map=workspace:FindFirstChild("MiningValley")
 return map and map:GetAttribute("FarmMarket")==true
end
local function root(player)
 local character=player.Character;local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 return player:GetAttribute("ProfileReady") and humanoid and humanoid.Health>0 and character:FindFirstChild("HumanoidRootPart") or nil
end
local function send(actor,player,action)
 local talk=actor.Holders[player]
 if action=="Open" and actor.Kind=="Pedlar" then player:SetAttribute("PedlarTipTriggered",true) end
 local trade=actor.Trades and actor.Trades[player.UserId]
 remotes.MerchantDialogue:FireClient(player,action,{Kind=actor.Kind,Encounter=actor.Id,Amount=talk and talk.Amount,
  Reserved=actor.Reserved~=nil,Buyer=actor.Reserved==player,Farm=actor.Trades~=nil,Trade=trade,HalfCan=actor.Offer and actor.Offer.HalfCan})
end
local function openDialogue(actor,player)
 for _,other in pairs(actors) do if other.Holders[player] then return end end
 if actor.Trades and not actor.Trades[player.UserId] then
  actor.Trades[player.UserId]={Can=actor.Offer.TradeCan,Crop=actor.Offer.Crop,Count=actor.Offer.Count}
 end
 actor.Holders[player]={Amount=actor.Kind=="Dwarf" and math.max(player:GetAttribute("GoldOfferFloor") or 0,Offers.ChestGold(Progression.PlayerLevel(player))) or nil}
 send(actor,player,"Open")
end
local function remove(actor)
 for player in pairs(actor.Holders) do if player.Parent then send(actor,player,"Close") end end
 actor.Model:Destroy();actors[actor.Kind]=nil
end
function Service.Spawn(kind,now)
 if kind~="Pedlar" and kind~="Dwarf" then return end
 if actors[kind] then return end
 now=now or os.time()
 local map=workspace:FindFirstChild("MiningValley")
 local spot=map and map:FindFirstChild("PedlarSpot")
 if spot and kind=="Dwarf" then return end
 local position=kind=="Dwarf" and path[2] or spot and spot.Position or Vector3.new(22,0,94)
 local frame=CFrame.lookAt(position,position+Vector3.new(0,0,1))
 local actor={Kind=kind,Id=Http:GenerateGUID(false),Position=position,Frame=frame,Expires=now+Config[kind].Duration,Holders={},Dismissed={},Target=3,Direction=1}
 local farmPedlar=kind=="Pedlar" and spotIsFarm()
 if farmPedlar then
  -- The hour picks the offers, so every player (and server) sees the same two.
  actor.Offer=FarmCatalog.PedlarOffer(math.floor(now/Config.Pedlar.Interval),GameConfig.FarmWateringOrder)
  actor.Trades={}
 end
 actor.Model=Models.Create(kind,frame,workspace,farmPedlar)
 actors[kind]=actor
 if farmPedlar then
  local prompt=Instance.new("ProximityPrompt")
  prompt.Name="TalkToPip"
  prompt.ActionText="Talk"
  prompt.ObjectText="Pip"
  prompt.MaxActivationDistance=6
  prompt.RequiresLineOfSight=false
  prompt.Parent=actor.Model.Body
  actor.Prompt=prompt
  prompt.Triggered:Connect(function(player)
   local r=root(player)
   if actors.Pedlar~=actor or not r or (r.Position-prompt.Parent.Position).Magnitude>prompt.MaxActivationDistance+1 then return end
   openDialogue(actor,player)
  end)
 end
 return actor
end
function Service.Sold(player,encounter)
 local actor=actors.Dwarf
 if actor and actor.Reserved==player and actor.Id==encounter then remove(actor) end
end
function Service.CancelPurchase(player,encounter)
 local actor=actors.Dwarf
 if actor and actor.Reserved==player and actor.Id==encounter then
  actor.Reserved=nil
  for viewer in pairs(actor.Holders) do send(actor,viewer,"Update") end
 end
end
function Service.Request(player,action,encounter,key)
 if typeof(action)~="string" or typeof(encounter)~="string" then return end
 local actor
 for _,candidate in pairs(actors) do if candidate.Id==encounter then actor=candidate;break end end
 if not actor or not actor.Holders[player] then return end
 if action=="Close" then
  actor.Holders[player]=nil;actor.Dismissed[player]=true;return
 end
 if action=="BuyBread" or action=="BuyTorch" or action=="BuyCan" then
  if not PurchaseRate.Allow(player) then return end
 elseif action=="Buy" or action=="TradeCan" then
  local now=os.clock()
  if (throttle[player] or 0)>now then return end
  throttle[player]=now+1
 else return end
 local r=root(player)
 if not r or (r.Position-actor.Position).Magnitude>Config.LeaveRange then return end
 if actor.Trades then
  if os.time()>=actor.Expires or (r.Position-actor.Position).Magnitude>Config.TalkRange then return end
  local trade=actor.Trades[player.UserId]
  local ok,message
  if action=="BuyCan" and key==actor.Offer.HalfCan then
   ok,message=farm.BuyPedlarCan(player,key)
  elseif action=="TradeCan" and trade and not trade.Claimed then
   ok,message=farm.BuyPedlarCan(player,trade.Can,trade)
   if ok then trade.Claimed=true;send(actor,player,"Update") end
  end
  if message then remotes.Feedback:FireClient(player,message) end
  return
 end
 if action=="BuyCan" or action=="TradeCan" then return end
 if action=="BuyTorch" then
  if actor.Kind=="Pedlar" and not spotIsFarm() then local message=Torches.Buy(player,true);if message then remotes.Feedback:FireClient(player,message) end end
  return
 end
 if action=="BuyBread" then
  if actor.Kind=="Pedlar" then local message=commerce.RequestBread(player,true);if message then remotes.Feedback:FireClient(player,message) end end
  return
 end
 if actor.Kind=="Dwarf" and actor.Reserved then remotes.Feedback:FireClient(player,"Another miner is claiming this chest.");return end
 local talk=actor.Holders[player]
 if actor.Kind=="Dwarf" then
  -- Reserve synchronously, before any save or Marketplace request can yield.
  actor.Reserved=player
  for viewer in pairs(actor.Holders) do send(actor,viewer,"Update") end
 end
 local ok,message=commerce.BuyWithGems(player,actor.Kind=="Dwarf" and "GoldChest" or actor.Prompt and "PedlarTeleportCrystal" or "PedlarEnergyDrink",talk.Amount)
 if message and player.Parent then remotes.Feedback:FireClient(player,message) end
 if actor.Kind=="Dwarf" then
  if ok then Service.Sold(player,actor.Id)
  elseif not ok then Service.CancelPurchase(player,actor.Id)
  elseif not player.Parent and actors.Dwarf==actor then remove(actor) end
 end
end
function Service.Step(dt,now)
 now=now or os.time()
 if #Players:GetPlayers()>0 then
  for _,kind in ipairs({"Pedlar","Dwarf"}) do
   local schedule=Config[kind];local window=math.floor(now/schedule.Interval)
   if now%schedule.Interval<schedule.Duration and windows[kind]~=window and not actors[kind] then
    windows[kind]=window
    local actor=Service.Spawn(kind,now)
    if actor then actor.Expires=(window*schedule.Interval)+schedule.Duration end
   end
  end
 end
 for _,actor in pairs(actors) do
  for _,player in Players:GetPlayers() do
   local r=root(player);local distance=r and (r.Position-actor.Position).Magnitude or math.huge
   if distance>Config.LeaveRange then
    actor.Dismissed[player]=nil
    if actor.Holders[player] then send(actor,player,"Close");actor.Holders[player]=nil end
   elseif not actor.Prompt and distance<=Config.TalkRange and not actor.Dismissed[player] then
    openDialogue(actor,player)
   end
  end
  local remaining=math.max(0,math.ceil(actor.Expires-now))
  if actor.DisplayedRemaining~=remaining then
   actor.DisplayedRemaining=remaining;Models.Countdown(actor.Model,remaining)
  end
  if actor.Trades and now>=actor.Expires then
   remove(actor)
  elseif not next(actor.Holders) and not actor.Reserved then
   if now>=actor.Expires then remove(actor)
   elseif actor.Kind=="Dwarf" then
    local target=path[actor.Target];local delta=target-actor.Position
    local step=math.min(delta.Magnitude,Config.Dwarf.Speed*dt)
    if delta.Magnitude>.01 then
     actor.Position+=delta.Unit*step
     local flat=Vector3.new(delta.X,0,delta.Z)
     if flat.Magnitude>.01 then actor.Frame=CFrame.lookAt(actor.Position,actor.Position+flat) end
     actor.Model:PivotTo(actor.Frame)
    end
    if delta.Magnitude<=step+.01 then
     if actor.Target==#path then actor.Direction=-1 elseif actor.Target==1 then actor.Direction=1 end
     actor.Target+=actor.Direction
    end
   end
  end
 end
end
function Service.Start(purchases,farmService)
 commerce=purchases;farm=farmService
 remotes.MerchantRequest.OnServerEvent:Connect(Service.Request)
 Players.PlayerRemoving:Connect(function(player)
  throttle[player]=nil
  for _,actor in pairs(actors) do
   actor.Holders[player]=nil;actor.Dismissed[player]=nil
   -- An outstanding paid offer survives in the buyer's profile. Retire this
   -- encounter rather than risk selling its reserved chest to a second buyer.
   if actor.Reserved==player then remove(actor) end
  end
 end)
 local elapsed=0
 RunService.Heartbeat:Connect(function(dt) elapsed+=dt;if elapsed<.1 then return end;local step=math.min(elapsed,.5);elapsed=0;Service.Step(step) end)
end
return Service
