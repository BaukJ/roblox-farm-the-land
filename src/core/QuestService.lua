local Rules=require(game.ReplicatedStorage.Mining.QuestRules)
local Config=require(game.ReplicatedStorage.Mining.Config)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Daily=require(game.ReplicatedStorage.Mining.DailyRewards)
local Profiles=require(script.Parent.ProfileStore)
local Commerce=require(script.Parent.CommerceService)
local Drinks=require(script.Parent.DrinkTools)
local Steps=require(script.Parent.QuestSteps)
local Service={}
local busy={};local connections={};local partial={};local walking={};local walkTime={}
local function write(player,state) player:SetAttribute("DailyQuests",Rules.Encode(state)) end
function Service.Options(player)
 local options={CanTemple=false,HasMiner=false};local level=Progression.PlayerLevel(player)
 for id in Config.PersonalUpgrades do
  local definition=Config.Upgrades[id]
  if not definition.Hidden and Progression.Level(player,id)<definition.MaxLevel and Progression.UpgradeRequiredLevel(player,id)<=level
   and (not definition.Requires or Progression.Level(player,definition.Requires)>0) then
   options.CanTemple=true
   local price=Progression.Price(player,id);options.TemplePrice=math.min(options.TemplePrice or price,price)
  end
 end
 local placements=player:FindFirstChild("Placements")
 if placements then for _,record in placements:GetChildren() do
  if not Config.WorkshopSpots[record.Name] and (record:GetAttribute("HeadDurability") or 0)>0 then options.HasMiner=true;break end
 end end
 return options
end
function Service.Ensure(player,now)
 if not player:GetAttribute("ProfileReady") then return end
 local today=Daily.Day(now or os.time());local state=Rules.Decode(player:GetAttribute("DailyQuests"))
 if not state or state.Day~=today then
  state=Rules.Generate(player.UserId,today,Progression.PlayerLevel(player),Service.Options(player));write(player,state)
  task.spawn(Profiles.Save,player,false)
 end
 return state
end
function Service.Record(player,kind,ore,amount,now)
 if typeof(amount)~="number" or amount<=0 or amount%1~=0 then return end
 local state=Service.Ensure(player,now);if not state then return end
 if Rules.Advance(state,kind,ore,amount) then write(player,state) end
end
function Service.CompleteAll(player)
 if not Config.Features.Crops then return end
 local state=Service.Ensure(player)
 if not state then return end
 for _,quest in state.Rows do quest.Progress=quest.Target end
 write(player,state)
 return "All daily quests are ready to claim."
end
function Service.CompleteNext(player)
 if not Config.Features.Crops then return false end
 local state=Service.Ensure(player)
 if not state then return false end
 for _,quest in state.Rows do
  if not quest.Claimed and quest.Progress<quest.Target then
   quest.Progress=quest.Target
   write(player,state)
   return true
  end
 end
 return false
end
function Service.Claim(player,index,clock,expectedDay)
 if busy[player] or not player:GetAttribute("ProfileReady") then return "Your quest journal is busy. Try again in a moment." end
 if index~="Chest" and (typeof(index)~="number" or index%1~=0 or index<1 or index>10) then return "Choose a quest reward." end
 local now=clock and clock() or os.time()
 if expectedDay~=nil and expectedDay~=Daily.Day(now) then return "A new day of quests has begun. Check your journal." end
 Service.Ensure(player,now)
 busy[player]=true
 local awarded=false;local reward;local chest=index=="Chest";local gemPile=chest and Config.Features.QuestGemPile==true
 local ok=Profiles.GrantReward(player,function()
  local state=Rules.Decode(player:GetAttribute("DailyQuests"));local today=Daily.Day(clock and clock() or os.time())
  if not state or state.Day~=today then return false end
  if chest then
   if state.Chest or Rules.Claimed(state)~=10 then return false end
   state.Chest=true
   if gemPile then reward={Kind="Gems",Gems=Rules.ChestGems,XP=0,Coins=0,Orbs=0,Drinks=0,Bread=0}
   else
    reward=Daily.Reward(state.Level,5)
    reward.Gems=Rules.ChestGems
    if Config.Features.CoinRewards then reward.XP=0;reward.Coins=Daily.FarmQuestChestCoins else Progression.SetEarnedXP(player,math.min(1e12,(player:GetAttribute("XP") or 0)+reward.XP)) end
    for key,n in {PendingEnergyDrinks=reward.Drinks,PendingBread=reward.Bread,PendingTeleportCrystals=reward.Orbs} do player:SetAttribute(key,(player:GetAttribute(key) or 0)+n) end
   end
  else
   local q=state.Rows[index]
   if q.Claimed or Rules.Progress(q,player:FindFirstChild("Warehouse"))<q.Target then return false end
   if q.Kind=="Send" then player.Warehouse[q.Ore].Value-=q.Target end
   q.Claimed=true;reward={Gems=Rules.RewardGems(q)}
  end
  write(player,state)
  player:SetAttribute("Gems",(player:GetAttribute("Gems") or 0)+reward.Gems)
  if chest and not gemPile then
   player:SetAttribute("GoldCredit",math.min(1e15,(player:GetAttribute("GoldCredit") or 0)+reward.Coins));Commerce.RedeemGold(player)
   local delivered=Drinks.Deliver(player,{EnergyDrinks=reward.Drinks,Bread=reward.Bread,TeleportCrystals=reward.Orbs})
   reward.Pending=delivered<reward.Drinks+reward.Bread+reward.Orbs
  end
  awarded=true;return true
 end)
 busy[player]=nil
 if not awarded then return chest and (Config.Features.QuestGemPile and "Claim all ten quest rewards to unlock the pile of Gems." or "Claim all ten quest rewards to unlock the chest.") or "This quest is not ready, or its reward is already yours." end
 local message=ok and (chest and (gemPile and "Your pile of Gems is yours!" or "Your quest chest is yours!") or "Quest reward collected") or "Reward collected. Your journal is still saving."
 return message,chest and reward or nil,ok and not chest and reward.Gems or nil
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
 for _,id in Config.PickaxeOrder do watch("QuestBought_"..id,"Pickaxe",id) end
 watch("QuestSold","Sell");watch("QuestDeposited","Deposit");watch("QuestBenchRecovered","Rest")
 watch("QuestTemple","Temple");watch("QuestBread","Bread");watch("QuestTorch","Torch");watch("QuestCollected","Collect")
 Service.Ensure(player)
end
function Service.Cleanup(player)
 for _,c in connections[player] or {} do c:Disconnect() end
 connections[player]=nil;partial[player]=nil;busy[player]=nil;walking[player]=nil;walkTime[player]=nil
end
function Service.Walk(player,dt)
 local character=player.Character;local h=character and character:FindFirstChildOfClass("Humanoid")
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local sample
 if h and root then
  sample={Root=root,X=root.Position.X,Y=root.Position.Y,Z=root.Position.Z,Speed=h.WalkSpeed,
   Active=player:GetAttribute("ProfileReady")==true and h.Health>0 and not h.Sit and not h.SeatPart and h.FloorMaterial~=Enum.Material.Air
    and not player:GetAttribute("Teleporting") and not player:GetAttribute("StudioFlying")}
 end
 local nextState,count=Steps.Sample(walking[player],sample,dt);walking[player]=nextState
 if count>0 then Service.Record(player,"Walk",nil,count) end
end
function Service.Start()
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  for _,p in game.Players:GetPlayers() do
   if p:GetAttribute("ProfileReady") then
    Service.Bind(p);partial[p]=(partial[p] or 0)+dt
    walkTime[p]=(walkTime[p] or 0)+dt
    if walkTime[p]>=.25 then local elapsed=walkTime[p];walkTime[p]=0;Service.Walk(p,elapsed) end
    if partial[p]>=1 then local seconds=math.floor(partial[p]);partial[p]-=seconds;Service.Record(p,"Play",nil,seconds) end
   else partial[p]=nil;walking[p]=nil;walkTime[p]=nil end
  end
 end)
end
return Service
