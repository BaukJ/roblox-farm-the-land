local Rules=require(game.ReplicatedStorage.Mining.QuestRules)
local Config=require(game.ReplicatedStorage.Mining.Config)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Daily=require(game.ReplicatedStorage.Mining.DailyRewards)
local Profiles=require(script.Parent.ProfileStore)
local Commerce=require(script.Parent.CommerceService)
local Drinks=require(script.Parent.DrinkTools)
local Service={}
local busy={};local connections={};local partial={}
local function write(player,state) player:SetAttribute("DailyQuests",Rules.Encode(state)) end
function Service.Ensure(player,now)
 if not player:GetAttribute("ProfileReady") then return end
 local today=Daily.Day(now or os.time());local state=Rules.Decode(player:GetAttribute("DailyQuests"))
 if not state or state.Day~=today then
  state=Rules.Generate(player.UserId,today,Progression.PlayerLevel(player));write(player,state)
  task.spawn(Profiles.Save,player,false)
 end
 return state
end
function Service.Record(player,kind,ore,amount,now)
 if typeof(amount)~="number" or amount<=0 or amount%1~=0 then return end
 local state=Service.Ensure(player,now);if not state then return end
 if Rules.Advance(state,kind,ore,amount) then write(player,state) end
end
function Service.Claim(player,index,clock,expectedDay)
 if busy[player] or not player:GetAttribute("ProfileReady") then return "Your quest journal is busy. Try again in a moment." end
 if index~="Chest" and (typeof(index)~="number" or index%1~=0 or index<1 or index>10) then return "Choose a quest reward." end
 local now=clock and clock() or os.time()
 if expectedDay~=nil and expectedDay~=Daily.Day(now) then return "A new day of quests has begun. Check your journal." end
 Service.Ensure(player,now)
 busy[player]=true
 local awarded=false;local reward;local chest=index=="Chest"
 local ok=Profiles.GrantReward(player,function()
  local state=Rules.Decode(player:GetAttribute("DailyQuests"));local today=Daily.Day(clock and clock() or os.time())
  if not state or state.Day~=today then return false end
  if chest then
   if state.Chest or Rules.Claimed(state)~=10 then return false end
   state.Chest=true;reward=Daily.Reward(state.Level,5)
   player:SetAttribute("XP",math.min(1e12,(player:GetAttribute("XP") or 0)+reward.XP));player:SetAttribute("Level",Progression.PlayerLevel(player))
   for key,n in {PendingEnergyDrinks=reward.Drinks,PendingBread=reward.Bread,PendingTeleportCrystals=reward.Orbs} do player:SetAttribute(key,(player:GetAttribute(key) or 0)+n) end
  else
   local q=state.Rows[index]
   if q.Claimed or Rules.Progress(q,player:FindFirstChild("Warehouse"))<q.Target then return false end
   if q.Kind=="Send" then player.Warehouse[q.Ore].Value-=q.Target end
   q.Claimed=true;reward={Coins=q.Reward}
  end
  write(player,state)
  player:SetAttribute("GoldCredit",math.min(1e15,(player:GetAttribute("GoldCredit") or 0)+reward.Coins));Commerce.RedeemGold(player)
  if chest then Drinks.Deliver(player,{EnergyDrinks=reward.Drinks,Bread=reward.Bread,TeleportCrystals=reward.Orbs}) end
  awarded=true;return true
 end)
 busy[player]=nil
 if not awarded then return chest and "Claim all ten quest rewards to unlock the chest." or "This quest is not ready, or its reward is already yours." end
 if chest then
  reward.Pending=(player:GetAttribute("PendingEnergyDrinks") or 0)+(player:GetAttribute("PendingBread") or 0)+(player:GetAttribute("PendingTeleportCrystals") or 0)>0
 end
 return ok and (chest and "Your quest chest is yours!" or "Quest reward collected: ◉ "..reward.Coins) or "Reward collected. Your journal is still saving.",chest and reward or nil
end
function Service.Bind(player)
 if connections[player] then return end
 local list={};connections[player]=list
 local function watch(attribute,kind,ore)
  local previous=player:GetAttribute(attribute) or 0
  table.insert(list,player:GetAttributeChangedSignal(attribute):Connect(function()
   local current=player:GetAttribute(attribute) or 0;local delta=current-previous;previous=current
   if delta>0 then Service.Record(player,kind,ore,delta) end
  end))
 end
 for _,ore in Config.InventoryOreOrder do watch("QuestMined_"..ore,"Mine",ore) end
 watch("QuestSold","Sell");watch("QuestDeposited","Deposit");watch("QuestBenchRecovered","Rest")
 Service.Ensure(player)
end
function Service.Cleanup(player)
 for _,c in connections[player] or {} do c:Disconnect() end
 connections[player]=nil;partial[player]=nil;busy[player]=nil
end
function Service.Start()
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  for _,p in game.Players:GetPlayers() do
   if p:GetAttribute("ProfileReady") then
    Service.Bind(p);partial[p]=(partial[p] or 0)+dt
    if partial[p]>=1 then local seconds=math.floor(partial[p]);partial[p]-=seconds;Service.Record(p,"Play",nil,seconds) end
   else partial[p]=nil end
  end
 end)
end
return Service
