local fail=false;local saveCount=0
local Profiles={Save=function()saveCount+=1 end,GrantReward=function(_,grant)return grant() and not fail end}
local Commerce={RedeemGold=function(p)p.leaderstats.Cash.Value+=p:GetAttribute('GoldCredit');p:SetAttribute('GoldCredit',0)end}
local Drinks={Deliver=function()end};local task={spawn=function(fn,...)fn(...)end}
local function fixture(id,level)
 local a={ProfileReady=true,XP=Progression.XPForLevel(level or 1)}
 local p={UserId=id or 7,leaderstats={Cash={Value=0}},Warehouse={}}
 for ore in Config.Ores do p.Warehouse[ore]={Value=0} end
 function p:GetAttribute(k)return a[k]end
 function p:SetAttribute(k,v)a[k]=v end
 function p:FindFirstChild(k)return self[k]end
 return p
end
local function run(Service)
 for level=1,100 do for day=1000,1010 do
  local state=Rules.Generate(123,day,level);assert(#state.Rows==10)
  local allowed={};for _,ore in Rules.Ores(level) do allowed[ore]=true end
  local kinds={}
  for _,q in state.Rows do
   kinds[q.Kind]=true;assert(q.Target>0 and q.Reward>0)
   if q.Ore~='-' then assert(allowed[q.Ore],level..' requested a locked ore') end
  end
  assert(kinds.Mine and kinds.Ore and kinds.Send and kinds.Rest and kinds.Sell and kinds.Deposit and kinds.Play)
  assert(Rules.Encode(assert(Rules.Decode(Rules.Encode(state))))==Rules.Encode(state),'Round trip')
  assert(Rules.Encode(state)==Rules.Encode(Rules.Generate(123,day,level)),'Stable generation')
 end end
 assert(Rules.Encode(Rules.Generate(1,1000,1))~=Rules.Encode(Rules.Generate(2,1000,1)),'Personalised')
 local p=fixture();local now=1000*86400+20;local clock=function()return now end
 local state=Service.Ensure(p,now);local original=p:GetAttribute('DailyQuests');p:SetAttribute('XP',200000)
 Service.Ensure(p,now);assert(p:GetAttribute('DailyQuests')==original,'Level changes never reroll the day')
 Service.Claim(p,1,clock,999);assert(p.leaderstats.Cash.Value==0,"Stale journal day rejected")
 local earlyCash=p.leaderstats.Cash.Value;Service.Claim(p,'Chest',clock);assert(p.leaderstats.Cash.Value==earlyCash)
 for _,bad in {0,11,1.5,0/0,'1',{},true} do Service.Claim(p,bad,clock) end
 assert(p.leaderstats.Cash.Value==0)
 local sendIndex
 for i,q in state.Rows do if q.Kind=='Send' then sendIndex=i;break end end
 local send=state.Rows[sendIndex];p.Warehouse[send.Ore].Value=send.Target-1
 Service.Claim(p,sendIndex,clock);assert(p.leaderstats.Cash.Value==0,'Short warehouse cannot claim')
 p.Warehouse[send.Ore].Value=send.Target
 fail=true;Service.Claim(p,sendIndex,clock);fail=false
 assert(p.Warehouse[send.Ore].Value==0 and p.leaderstats.Cash.Value==send.Reward,'Send removes exactly once and awards')
 local earned=p.leaderstats.Cash.Value;p.Warehouse[send.Ore].Value=send.Target
 Service.Claim(p,sendIndex,clock);assert(p.leaderstats.Cash.Value==earned and p.Warehouse[send.Ore].Value==send.Target,'Failed-save retry cannot pay/remove twice')
 -- Reconnect with the actual encoded state: no reset or second reward.
 local rejoin=fixture();rejoin:SetAttribute('DailyQuests',p:GetAttribute('DailyQuests'));Service.Ensure(rejoin,now)
 assert(Rules.Decode(rejoin:GetAttribute('DailyQuests')).Rows[sendIndex].Claimed)
 Service.Record(p,'Mine','Clay',100,now);Service.Record(p,'Sell',nil,100,now);Service.Record(p,'Deposit',nil,100,now);Service.Record(p,'Play',nil,1000,now);Service.Record(p,'Rest',nil,1,now)
 state=Rules.Decode(p:GetAttribute('DailyQuests'))
 for i,q in state.Rows do
  if q.Kind=='Send' then p.Warehouse[q.Ore].Value=q.Target end
  Service.Claim(p,i,clock)
 end
 assert(Rules.Claimed(Rules.Decode(p:GetAttribute('DailyQuests')))==10)
 fail=true;local _,reward=Service.Claim(p,'Chest',clock);fail=false
 assert(reward and reward.Kind=='SmallChest' and reward.Orbs==1 and reward.Drinks==1 and reward.Bread==3)
 local final=p.leaderstats.Cash.Value;local xp=p:GetAttribute('XP');local _,twice=Service.Claim(p,'Chest',clock)
 assert(twice==nil and p.leaderstats.Cash.Value==final and p:GetAttribute('XP')==xp)
 assert(p:GetAttribute('PendingTeleportCrystals')==1 and p:GetAttribute('PendingBread')==3,'Full-bag supplies preserved')
 now+=86400;Service.Ensure(p,now);state=Rules.Decode(p:GetAttribute('DailyQuests'));assert(state.Day==1001 and Rules.Claimed(state)==0 and not state.Chest)
 -- Crossing midnight while waiting for a save lock cannot claim yesterday's reward.
 for _,q in state.Rows do q.Progress=q.Target end;p:SetAttribute('DailyQuests',Rules.Encode(state))
 local grant=Profiles.GrantReward;Profiles.GrantReward=function(_,fn)now+=86400;return fn()end
 Service.Claim(p,1,clock);assert(p.leaderstats.Cash.Value==final);Profiles.GrantReward=grant
 local cold=fixture();cold:SetAttribute('ProfileReady',false);assert(Service.Ensure(cold,now)==nil);Service.Record(cold,'Mine','Clay',100,now);assert(cold:GetAttribute('DailyQuests')==nil)
 assert(not Rules.Decode('bad') and not Rules.Decode(string.rep('x',5000)))
 local corrupt=Rules.Generate(1,1000,1);corrupt.Rows[1].Ore='Diamond';corrupt.Rows[1].Kind='Send';assert(not Rules.Decode(Rules.Encode(corrupt)))
 print('PASS daily quests: 100-level eligibility, ten varied goals, stable/rejoin state, exact warehouse spend, replay/failed-save guards, chest gating, full-bag supplies and midnight races')
end
