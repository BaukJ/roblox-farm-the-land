local Profiles={};local failSave=false;local calls=0
function Profiles.GrantReward(_,grant) calls+=1;local accepted=grant();return accepted and not failSave end
local Drinks={Deliver=function() end}
local Commerce={RedeemGold=function(p) p.leaderstats.Cash.Value+=p:GetAttribute("GoldCredit") or 0;p:SetAttribute("GoldCredit",0) end}
local function fixture()
 local a={ProfileReady=true,XP=0,DailyClaimDay=-1,DailyCalendarDay=-1,DailyStreak=0}
 return {leaderstats={Cash={Value=0}},GetAttribute=function(_,k)return a[k] end,SetAttribute=function(_,k,v)a[k]=v end}
end
local function run(Service,Daily)
 local now=1000*86400+100;local clock=function()return now end
 local p=fixture()
 Service.Step(p,299,now);assert(not p:GetAttribute("DailyReady") and not p:GetAttribute("DailyTipTriggered"))
 local before=calls;Service.Claim(p,clock);assert(calls==before and p:GetAttribute("XP")==0,"Early claim granted reward")
 Service.Step(p,1,now);assert(p:GetAttribute("DailyReady") and p:GetAttribute("DailyTipTriggered"),"First five minutes")
 Service.Claim(p,clock);assert(p:GetAttribute("XP")==5 and p:GetAttribute("DailyClaimed"),"Day one XP")
 Service.Claim(p,clock);assert(p:GetAttribute("XP")==5,"Repeated claim")
 for day=2,10 do
  now+=86400;Service.Step(p,0,now)
  assert(p:GetAttribute("DailyStage")==day and p:GetAttribute("DailySeconds")==0 and not p:GetAttribute("DailyReady"),"Consecutive day or fresh timer")
  Service.Step(p,180,now);Service.Step(p,120,now)
  local reward=Daily.Reward(Progression.PlayerLevel(p),day)
  local xp=p:GetAttribute("XP");local coins=p.leaderstats.Cash.Value
  Service.Claim(p,clock)
  assert(p:GetAttribute("XP")==xp+reward.XP and p.leaderstats.Cash.Value==coins+reward.Coins,"Level-at-collection reward")
  assert(p:GetAttribute("DailyStreak")==day and p:GetAttribute("DailyClaimed"),"Stage not claimed")
 end
 assert(p:GetAttribute("PendingEnergyDrinks")==4 and p:GetAttribute("PendingBread")==8,"Both chest contents preserved")
 now+=86400;Service.Step(p,0,now);assert(p:GetAttribute("DailyStage")==1,"Completed track must restart")
 now+=86400;Service.Step(p,0,now);assert(p:GetAttribute("DailyStage")==1,"Missed day must restart")
 local q=fixture();Service.Step(q,300,now);failSave=true;Service.Claim(q,clock);failSave=false
 local xp=q:GetAttribute("XP");Service.Claim(q,clock);assert(q:GetAttribute("XP")==xp and q:GetAttribute("DailyClaimed"),"Save retry duplicated reward")
 now+=86400;Service.Step(q,0,now);Service.Step(q,120,now)
 -- Same-day reconnect retains saved progress; new-day time never carries over.
 Service.Step(q,0,now);assert(q:GetAttribute("DailySeconds")==120)
 Service.Step(q,180,now);assert(q:GetAttribute("DailyReady"))
 local late=fixture();Service.Step(late,300,now)
 local originalGrant=Profiles.GrantReward
 Profiles.GrantReward=function(player,grant) now+=86400;return grant() end
 Service.Claim(late,clock);assert(late:GetAttribute("XP")==0,"Claim crossing midnight bypassed today's five minutes")
 Profiles.GrantReward=originalGrant
 for level=1,100 do
  local small,big=Daily.Reward(level,5),Daily.Reward(level,10)
  assert(small.Drinks==1 and small.Bread==3 and big.Drinks==3 and big.Bread==5)
  assert(small.XP>0 and small.Coins>0 and big.XP>=small.XP and big.Coins>=small.Coins)
  assert(Daily.Reward(level,1).Coins==0 and Daily.Reward(level,2).XP==0)
 end
 print("PASS DAILY: five-minute gate, reconnect/day boundaries, ten-day cycle, skipped day, duplicate/failed-save/midnight claims, level-based XP/coins and both chests")
end
