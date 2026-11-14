local Profiles={};local failSave=false;local calls=0
function Profiles.GrantReward(_,grant) calls+=1;local accepted=grant();return accepted and not failSave end
local Drinks={Deliver=function() return 0 end}
local Commerce={RedeemGold=function(p) p.leaderstats.Cash.Value+=p:GetAttribute("GoldCredit") or 0;p:SetAttribute("GoldCredit",0) end}
local function fixture()
 local a={ProfileReady=true,XP=0,DailyClaimDay=-1,DailyCalendarDay=-1,DailyStreak=0}
 return {leaderstats={Cash={Value=0}},GetAttribute=function(_,k)return a[k] end,SetAttribute=function(_,k,v)a[k]=v end}
end
local function run(Service,Daily)
 local now=1000*86400+100;local clock=function()return now end
 local p=fixture()
 Service.Step(p,299,now);assert(not p:GetAttribute("DailyReady") and not p:GetAttribute("DailyTipTriggered"))
 local before=calls;local _,earlyAward=Service.Claim(p,clock);assert(earlyAward==nil);assert(calls==before and p:GetAttribute("XP")==0 and not p:GetAttribute("Gems"),"Early claim granted reward")
 Service.Step(p,1,now);assert(p:GetAttribute("DailyReady") and p:GetAttribute("DailyTipTriggered"),"First five minutes")
 local _,award=Service.Claim(p,clock);assert(award and award.Kind=="Gems" and award.Gems==5 and award.XP==0 and award.Coins==0 and award.Orbs==0,"Day one awards only five gems")
 assert(p:GetAttribute("Gems")==5 and p:GetAttribute("DailyClaimed"),"Day one claim")
 local _,repeatedAward=Service.Claim(p,clock);assert(p:GetAttribute("Gems")==5 and repeatedAward==nil,"Repeated claim must not celebrate again")
 local expectedGems={5,0,10,0,20,5,0,10,0,20}
 local expectedKinds={"Gems","XP","Gems","XP","SmallChest","Gems","XP","Gems","XP","Chest"}
 local gemTotal=5
 for day=2,10 do
  now+=86400;Service.Step(p,0,now)
  assert(p:GetAttribute("DailyStage")==day and p:GetAttribute("DailySeconds")==0 and not p:GetAttribute("DailyReady"),"Consecutive day or fresh timer")
  Service.Step(p,180,now);Service.Step(p,120,now)
  local reward=Daily.Reward(Progression.PlayerLevel(p),day)
  local xp=p:GetAttribute("XP");local coins=p.leaderstats.Cash.Value
  local _,actual=Service.Claim(p,clock)
  for _,key in {"XP","Coins","Gems","Orbs","Drinks","Bread"} do assert(actual[key]==reward[key],"Celebration differs from award: "..key) end
  assert(p:GetAttribute("XP")==xp+reward.XP and p.leaderstats.Cash.Value==coins+reward.Coins,"Level-at-collection reward")
  gemTotal+=expectedGems[day]
  assert(actual.Kind==expectedKinds[day] and actual.Gems==expectedGems[day] and p:GetAttribute("Gems")==gemTotal,"Daily gift sequence and gem payouts")
  assert((actual.XP>0)==(actual.Kind~="Gems") and (actual.Coins>0)==(day==5 or day==10),"Daily gift XP and coin payout")
  assert(p:GetAttribute("DailyStreak")==day and p:GetAttribute("DailyClaimed"),"Stage not claimed")
 end
 assert(p:GetAttribute("PendingTeleportCrystals")==4,"Daily chests must queue exactly four orbs in a full bag")
 assert(p:GetAttribute("PendingEnergyDrinks")==4 and p:GetAttribute("PendingBread")==8,"Both chest contents preserved")
 now+=86400;Service.Step(p,0,now);assert(p:GetAttribute("DailyStage")==1,"Completed track must restart")
 now+=86400;Service.Step(p,0,now);assert(p:GetAttribute("DailyStage")==1,"Missed day must restart")
 local q=fixture();Service.Step(q,300,now);failSave=true;Service.Claim(q,clock);failSave=false
 Service.Claim(q,clock);assert(q:GetAttribute("Gems")==5 and q:GetAttribute("DailyClaimed"),"Save retry duplicated reward")
 now+=86400;Service.Step(q,0,now);Service.Step(q,120,now)
 -- Same-day reconnect retains saved progress; new-day time never carries over.
 Service.Step(q,0,now);assert(q:GetAttribute("DailySeconds")==120)
 Service.Step(q,180,now);assert(q:GetAttribute("DailyReady"))
 local late=fixture();Service.Step(late,300,now)
 local originalGrant=Profiles.GrantReward
 Profiles.GrantReward=function(player,grant) now+=86400;return grant() end
 Service.Claim(late,clock);assert(not late:GetAttribute("Gems"),"Claim crossing midnight bypassed today's five minutes")
 Profiles.GrantReward=originalGrant
 for level=1,Config.MaxPlayerLevel do
  local small,big=Daily.Reward(level,5),Daily.Reward(level,10)
  assert(small.Orbs==1 and big.Orbs==3 and small.Drinks==1 and small.Bread==3 and big.Drinks==3 and big.Bread==5)
  assert(small.XP>0 and small.Coins>0 and big.XP>=small.XP and big.Coins>=small.Coins)
  for stage=1,10 do if stage~=5 and stage~=10 then assert(Daily.Reward(level,stage).Orbs==0,"Only chest days give orbs") end end
  assert(Daily.Reward(level,1).XP==0 and Daily.Reward(level,2).XP>0 and Daily.Reward(level,2).Coins==0)
 end
 -- A failed chest save retains the claim marker and pending supplies for retry.
 local chest=fixture();chest:SetAttribute("DailyClaimDay",Daily.Day(now)-1);chest:SetAttribute("DailyStreak",4)
 Service.Step(chest,300,now);failSave=true
 local text=Service.Claim(chest,clock);failSave=false
 assert(chest:GetAttribute("PendingTeleportCrystals")==1 and text:find("saving"))
 Service.Claim(chest,clock);assert(chest:GetAttribute("PendingTeleportCrystals")==1,"Failed save retry duplicated chest orb")
 local large=fixture();large:SetAttribute("DailyClaimDay",Daily.Day(now)-1);large:SetAttribute("DailyStreak",9)
 Service.Step(large,300,now);local largeAward;text,largeAward=Service.Claim(large,clock);assert(largeAward.Pending and largeAward.Orbs==3 and largeAward.Bread==5 and largeAward.Drinks==3)
 assert(large:GetAttribute("PendingTeleportCrystals")==3 and text:find("item shop"),"Full-bag large chest keeps three pending orbs and explains delivery")
 Service.Claim(large,clock);assert(large:GetAttribute("PendingTeleportCrystals")==3)
 -- Old shop stock must not make a later gem gift report overflow.
 local old=fixture();old:SetAttribute("PendingTeleportCrystals",1)
 Service.Step(old,300,now);local message,fresh=Service.Claim(old,clock)
 assert(not fresh.Pending and not message:find("item shop") and old:GetAttribute("PendingTeleportCrystals")==1,"Old orb falsely marked a non-supply gift as pending")
 -- A fully delivered chest also leaves older stock waiting without a warning.
 local deliver=Drinks.Deliver
 for _,moved in {5,4,0} do
  local chest=fixture();chest:SetAttribute("PendingTeleportCrystals",1);chest:SetAttribute("DailyClaimDay",Daily.Day(now)-1);chest:SetAttribute("DailyStreak",4)
  Drinks.Deliver=function(player,limits)
   local left=moved
   for _,key in {"EnergyDrinks","Bread","TeleportCrystals"} do local n=math.min(left,limits[key]);left-=n;player:SetAttribute("Pending"..key,player:GetAttribute("Pending"..key)-n) end
   return moved
  end
  Service.Step(chest,300,now);local _,award=Service.Claim(chest,clock)
  assert(award.Pending==(moved<5),"Only undelivered supplies in the current chest count")
  assert(chest:GetAttribute("PendingTeleportCrystals")>=1,"Old shop stock must be retained")
 end
 Drinks.Deliver=deliver
 print("PASS daily chest orb counts, non-chest exclusion, full-bag backlog and duplicate/failed-save guards")
 print("PASS DAILY: five-minute gate, reconnect/day boundaries, ten-day cycle, skipped day, duplicate/failed-save/midnight claims, level-based XP/coins and both chests")
end
