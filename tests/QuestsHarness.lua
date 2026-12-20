local fail=false;local saveCount=0
local Profiles={Save=function()saveCount+=1 end,GrantReward=function(_,grant)return grant() and not fail end}
local Commerce={RedeemGold=function(p)p.leaderstats.Cash.Value+=p:GetAttribute('GoldCredit');p:SetAttribute('GoldCredit',0)end}
local Drinks={Deliver=function()return 0 end};local task={spawn=function(fn,...)fn(...)end}
local function fixture(id,level)
 local a={ProfileReady=true,XP=Progression.XPForLevel(level or 1)}
 local p={UserId=id or 7,leaderstats={Cash={Value=0}},Warehouse={}}
 for ore in Config.Ores do p.Warehouse[ore]={Value=0} end
 function p:GetAttribute(k)return a[k]end
 function p:SetAttribute(k,v)a[k]=v end
 function p:FindFirstChild(k)return self[k]end
 return p
end
-- A game that grows crops has its own ten daily quests and pays the chest in coins.
local function runFarm(Service)
 local state=Rules.Generate(123,1000,1)
 assert(state.Farm and #state.Rows==10,"Farm journals hold ten quests")
 local kinds={}
 for _,q in state.Rows do kinds[q.Kind]=true;assert(q.Target>0 and q.Reward>=15 and q.Progress==0 and not q.Claimed) end
 for _,kind in {"Plant","Harvest","Sell","BuyPlot","BuySeed","Walk","Rest","Play"} do assert(kinds[kind],kind.." never generated") end
 assert(Rules.Encode(Rules.Generate(1,1000,1))~=Rules.Encode(Rules.Generate(2,1000,1)),"Personalised")
 local encoded=Rules.Encode(state)
 local decoded=assert(Rules.Decode(encoded),"Farm journals reload");assert(Rules.Encode(decoded)==encoded,"Farm journals reload unchanged")
 assert(Rules.Decode((encoded:gsub("|Farm$","|2")))==nil,"Journals from the mining game are not reused")
 -- CompleteAll (an admin action) reads the real clock, so this journal does too.
 local p=fixture();local now=os.time();local clock=function()return now end
 assert(Service.Ensure(p,now));local original=p:GetAttribute("DailyQuests")
 Service.Ensure(p,now);assert(p:GetAttribute("DailyQuests")==original,"The day's quests never reroll")
 local cash=p.leaderstats.Cash.Value;Service.Claim(p,"Chest",clock);assert(p.leaderstats.Cash.Value==cash,"Chest needs every quest")
 Service.Claim(p,1,clock);assert(not p:GetAttribute("Gems"),"Unfinished quests pay nothing")
 assert(Service.CompleteNext(p) and Service.CompleteNext(p))
 local advanced=assert(Rules.Decode(p:GetAttribute("DailyQuests")))
 for i,q in advanced.Rows do assert(q.Progress==(i<=2 and q.Target or 0) and not q.Claimed) end
 assert(not p:GetAttribute("Gems"),"Completing an objective alone does not grant its reward")
 assert(Service.CompleteAll(p))
 assert(not Service.CompleteNext(p),"Skip quests already ready to claim")
 for i=1,10 do Service.Claim(p,i,clock) end
 assert(Rules.Claimed(Rules.Decode(p:GetAttribute("DailyQuests")))==10 and p:GetAttribute("Gems")>0)
 local xp=p:GetAttribute("XP");local before=p.leaderstats.Cash.Value;local gems=p:GetAttribute("Gems")
 local _,reward=Service.Claim(p,"Chest",clock)
 assert(reward and reward.Kind=="Gems" and reward.Gems==Rules.ChestGems and reward.Coins==0 and reward.Orbs==0 and reward.Drinks==0 and reward.Bread==0,"The finale is a plain pile of Gems")
 assert(p:GetAttribute("Gems")==gems+Rules.ChestGems and p.leaderstats.Cash.Value==before and p:GetAttribute("XP")==xp)
 local _,again=Service.Claim(p,"Chest",clock);assert(again==nil and p:GetAttribute("Gems")==gems+Rules.ChestGems,"The pile pays once")
 print("PASS farm daily quests: ten crop quests, personalised, reload, mining journals refused, finale pays a pile of Gems once")
end
local function run(Service)
 assert(Rules.RewardGems({Reward=1})==1 and Rules.RewardGems({Reward=1e12})==25)
 local seen={};local visitTargets={};local breadTargets={}
 assert(not table.find(Rules.Ores(4),"Copper") and table.find(Rules.Ores(5),"Copper"))
 assert(not table.find(Rules.Ores(10),"Coal") and table.find(Rules.Ores(12),"Coal"))
 local legacy=Rules.Generate(123,1000,100)
 legacy.Legacy=true
 legacy.Rows[1]={Kind="Ore",Ore="Diamond",Target=12,Reward=345,Progress=7,Claimed=false}
 local oldJournal=Rules.Encode(legacy)
 local decoded=assert(Rules.Decode(oldJournal))
 assert(decoded.Rows[1].Progress==7 and Rules.Encode(decoded)==oldJournal,"Existing daily objectives and progress survive the new schedule")
 for level=1,Config.MaxPlayerLevel do for day=1000,1010 do
  local options={CanTemple=level>=2,TemplePrice=100,HasMiner=level>=10}
  local state=Rules.Generate(123,day,level,options);assert(#state.Rows==10)
  local allowed={};for _,ore in Rules.Ores(level) do allowed[ore]=true end
  local kinds={}
  for _,q in state.Rows do
   kinds[q.Kind]=true;seen[q.Kind]=true;assert(q.Target>0 and Rules.RewardGems(q)>=1 and Rules.RewardGems(q)<=25)
   if q.Kind=='Ore' or q.Kind=='Send' then assert(allowed[q.Ore],level..' requested a locked ore') end
   if q.Kind=='Pickaxe' then assert(Config.Pickaxes[q.Ore].RequiredLevel<=level) end
   if q.Kind=='Temple' then assert(level>=2) end
   if q.Kind=='Bread' then assert(level>=3 and q.Target>=1 and q.Target<=5);breadTargets[q.Target]=true end
   if q.Kind=='Pedlar' then assert(level>=3 and q.Target==1) end
   if q.Kind=='Play' then
    visitTargets[q.Target]=true;local multiplier=({[900]=12,[1800]=28,[3600]=64})[q.Target]
    assert(multiplier,'Invalid new visit duration')
    local ores=Rules.Ores(level);local base=math.max(10,math.ceil(Config.Ores[ores[#ores]].Value*5))
    assert(q.Reward==base*multiplier,'Visit difficulty score')
   end
   if q.Kind=='Walk' then
    assert(q.Target>=400 and q.Target<=1600 and q.Target%4==0,'Walking distance doubled again')
    local ores=Rules.Ores(level);local base=math.max(10,math.ceil(Config.Ores[ores[#ores]].Value*5))
    assert(q.Reward==math.ceil(base+q.Target*.0125),'Walking difficulty uses the original step count')
   end
   if q.Kind=='Torch' then assert(allowed.Coal) end
   if q.Kind=='Collect' then assert(level>=10) end
  end
  assert(kinds.Walk,'Walking always included')
  assert(Rules.Encode(assert(Rules.Decode(Rules.Encode(state))))==Rules.Encode(state),'Round trip')
  assert(Rules.Encode(state)==Rules.Encode(Rules.Generate(123,day,level,options)),'Stable generation')
 end end
 for _,kind in {'Mine','Ore','Send','Rest','Sell','Deposit','Play','Walk','Temple','Pickaxe','Bread','Torch','Collect','Pedlar'} do assert(seen[kind],kind..' never generated') end
 for _,seconds in {900,1800,3600} do assert(visitTargets[seconds]) end
 for count=1,5 do assert(breadTargets[count]) end
 assert(Rules.Encode(Rules.Generate(1,1000,1))~=Rules.Encode(Rules.Generate(2,1000,1)),'Personalised')
 local p=fixture();local now=1000*86400+20;local clock=function()return now end
 local state=Service.Ensure(p,now);local original=p:GetAttribute('DailyQuests');p:SetAttribute('XP',200000)
 Service.Ensure(p,now);assert(p:GetAttribute('DailyQuests')==original,'Level changes never reroll the day')
 Service.Claim(p,1,clock,999);assert(p.leaderstats.Cash.Value==0,"Stale journal day rejected")
 local earlyCash=p.leaderstats.Cash.Value;Service.Claim(p,'Chest',clock);assert(p.leaderstats.Cash.Value==earlyCash)
 for _,bad in {0,11,1.5,0/0,'1',{},true} do Service.Claim(p,bad,clock) end
 assert(p.leaderstats.Cash.Value==0 and not p:GetAttribute("Gems"))
 local sendIndex
 for i,q in state.Rows do if q.Kind=='Send' then sendIndex=i;break end end
 local send=state.Rows[sendIndex];p.Warehouse[send.Ore].Value=send.Target-1
 Service.Claim(p,sendIndex,clock);assert(not p:GetAttribute('Gems'),'Short warehouse cannot claim')
 p.Warehouse[send.Ore].Value=send.Target
 fail=true;Service.Claim(p,sendIndex,clock);fail=false
 assert(p.Warehouse[send.Ore].Value==0 and p:GetAttribute('Gems')==Rules.RewardGems(send) and p.leaderstats.Cash.Value==0,'Send removes exactly once and awards')
 local earned=p:GetAttribute('Gems');p.Warehouse[send.Ore].Value=send.Target
 Service.Claim(p,sendIndex,clock);assert(p:GetAttribute('Gems')==earned and p.Warehouse[send.Ore].Value==send.Target,'Failed-save retry cannot pay/remove twice')
 -- Reconnect with the actual encoded state: no reset or second reward.
 local rejoin=fixture();rejoin:SetAttribute('DailyQuests',p:GetAttribute('DailyQuests'));Service.Ensure(rejoin,now)
 assert(Rules.Decode(rejoin:GetAttribute('DailyQuests')).Rows[sendIndex].Claimed)
 Service.Record(p,'Walk',nil,1000,now);Service.Record(p,'Pickaxe','Wooden',1,now)
 Service.Record(p,'Mine','Clay',100,now);Service.Record(p,'Sell',nil,100,now);Service.Record(p,'Deposit',nil,100,now);Service.Record(p,'Play',nil,10000,now);Service.Record(p,'Rest',nil,1,now)
 state=Rules.Decode(p:GetAttribute('DailyQuests'))
 for i,q in state.Rows do
  if q.Kind=='Send' then p.Warehouse[q.Ore].Value=q.Target end
  Service.Claim(p,i,clock)
 end
 assert(Rules.Claimed(Rules.Decode(p:GetAttribute('DailyQuests')))==10)
 local questGems=0
 for _,q in state.Rows do questGems+=Rules.RewardGems(q) end
 assert(p:GetAttribute('Gems')==questGems and p.leaderstats.Cash.Value==0,'Individual quests pay only gems')
 fail=true;local _,reward=Service.Claim(p,'Chest',clock);fail=false
 assert(reward and reward.Gems==100 and p:GetAttribute('Gems')==questGems+100 and reward.Kind=='SmallChest' and reward.Orbs==1 and reward.Drinks==1 and reward.Bread==3)
 local final=p.leaderstats.Cash.Value;local xp=p:GetAttribute('XP');local _,twice=Service.Claim(p,'Chest',clock)
 assert(twice==nil and p:GetAttribute('Gems')==questGems+100 and p.leaderstats.Cash.Value==final and p:GetAttribute('XP')==xp)
 assert(p:GetAttribute('PendingTeleportCrystals')==1 and p:GetAttribute('PendingBread')==3,'Full-bag supplies preserved')
 local deliver=Drinks.Deliver
 for _,moved in {5,4,0} do
  local customer=fixture();local ready=Rules.Generate(customer.UserId,Daily.Day(now),1)
  for _,q in ready.Rows do q.Claimed=true end
  customer:SetAttribute('DailyQuests',Rules.Encode(ready));customer:SetAttribute('PendingTeleportCrystals',1)
  Drinks.Deliver=function(player,limits)
   local left=moved
   for _,key in {'EnergyDrinks','Bread','TeleportCrystals'} do local n=math.min(left,limits[key]);left-=n;player:SetAttribute('Pending'..key,player:GetAttribute('Pending'..key)-n) end
   return moved
  end
  local _,award=Service.Claim(customer,'Chest',clock)
  assert(award and award.Pending==(moved<5),'Quest chest warning must describe this award only')
  assert(customer:GetAttribute('PendingTeleportCrystals')>=1,'Old quest shop stock retained')
 end
 Drinks.Deliver=deliver
 now+=86400;Service.Ensure(p,now);state=Rules.Decode(p:GetAttribute('DailyQuests'));assert(state.Day==1001 and Rules.Claimed(state)==0 and not state.Chest)
 -- Crossing midnight while waiting for a save lock cannot claim yesterday's reward.
 for _,q in state.Rows do q.Progress=q.Target end;p:SetAttribute('DailyQuests',Rules.Encode(state))
 local grant=Profiles.GrantReward;Profiles.GrantReward=function(_,fn)now+=86400;return fn()end
 Service.Claim(p,1,clock);assert(p.leaderstats.Cash.Value==final);Profiles.GrantReward=grant
 local cold=fixture();cold:SetAttribute('ProfileReady',false);assert(Service.Ensure(cold,now)==nil);Service.Record(cold,'Mine','Clay',100,now);assert(cold:GetAttribute('DailyQuests')==nil)
 assert(not Rules.Decode('bad') and not Rules.Decode(string.rep('x',5000)))
 local corrupt=Rules.Generate(1,1000,1);corrupt.Rows[1].Ore='Diamond';corrupt.Rows[1].Kind='Send';assert(not Rules.Decode(Rules.Encode(corrupt)))
 local veteran=fixture(99,100);for id in Config.PersonalUpgrades do veteran:SetAttribute(id,Config.Upgrades[id].MaxLevel) end
 assert(not Service.Options(veteran).CanTemple,'Maxed temple excluded')
 local beginner=fixture(88,1);assert(not Service.Options(beginner).CanTemple and not Service.Options(beginner).HasMiner)
 assert(Service.Options(fixture(88,2)).CanTemple)
 local match=Rules.Generate(1,1000,4);match.Rows[1]={Kind='Pickaxe',Ore='Copper',Target=1,Reward=20,Progress=0,Claimed=false}
 Rules.Advance(match,'Pickaxe','Wooden',1);assert(match.Rows[1].Progress==0,'Wrong pickaxe must not count')
 Rules.Advance(match,'Pickaxe','Copper',1);assert(match.Rows[1].Progress==1)
 local legacy={Day=1000,Level=1,Chest=false,Rows={}}
 for _,kind in {'Mine','Mine','Ore','Ore','Send','Send','Rest','Sell','Deposit','Play'} do
  table.insert(legacy.Rows,{Kind=kind,Ore=(kind=='Ore' or kind=='Send') and 'Clay' or '-',Target=kind=='Rest' and 1 or 20,Reward=30,Progress=0,Claimed=false})
 end
 local legacyEncoded=Rules.Encode(legacy);p:SetAttribute('DailyQuests',legacyEncoded);Service.Ensure(p,1000*86400+10)
 assert(p:GetAttribute('DailyQuests')==legacyEncoded,'Existing published daily sets stay intact')
 local gemsBeforeLegacyClaim=p:GetAttribute('Gems')
 clock=function() return 1000*86400+10 end
 Service.Record(p,'Mine','Clay',20,clock())
 Service.Claim(p,1,clock)
 assert(p:GetAttribute('Gems')==gemsBeforeLegacyClaim+Rules.RewardGems(legacy.Rows[1]) and p.leaderstats.Cash.Value==final,'Saved coin-era quests now pay gems')
 local customer=fixture(99,3);local journal=Rules.Generate(99,1000,3)
 journal.Rows[1]={Kind='Pedlar',Ore='-',Target=1,Reward=50,Progress=0,Claimed=false}
 customer:SetAttribute('DailyQuests',Rules.Encode(journal));Rules.PedlarPurchase(customer,1001*86400)
 assert(Rules.Decode(customer:GetAttribute('DailyQuests')).Rows[1].Progress==0,'Wrong-day purchase')
 customer:SetAttribute('ProfileReady',false);Rules.PedlarPurchase(customer,1000*86400);customer:SetAttribute('ProfileReady',true)
 assert(Rules.Decode(customer:GetAttribute('DailyQuests')).Rows[1].Progress==0,'Unready purchase')
 Rules.PedlarPurchase(customer,1000*86400);assert(Rules.Decode(customer:GetAttribute('DailyQuests')).Rows[1].Progress==1,'Synchronous purchase progress')
 journal=Rules.Decode(customer:GetAttribute('DailyQuests'));journal.Rows[2]={Kind='Bread',Ore='-',Target=5,Reward=150,Progress=0,Claimed=false}
 Rules.Advance(journal,'Bread',nil,4);assert(journal.Rows[2].Progress==4)
 Rules.Advance(journal,'Bread',nil,1);assert(journal.Rows[2].Progress==5 and Rules.Decode(Rules.Encode(journal)))
 assert(Rules.Description(journal.Rows[2])=='Eat 5 loaves of bread')
 journal.Rows[2].Target=6;assert(not Rules.Decode(Rules.Encode(journal)))
 print('PASS daily quests: 14 eligible types, 15/30/60-minute increasing prizes, 1–5 bread, synchronous pedlar progress, 200 levels, preserved sets and claim guards')
end
