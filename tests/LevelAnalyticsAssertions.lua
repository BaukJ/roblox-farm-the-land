local function server()
 local profiles=newProfileStore()
 local analytics=newLevelAnalytics(profiles)
 Progression.OnLevelAdvanced(analytics.Advance)
 return profiles,analytics
end
local function join(profiles,analytics,id)
 local p=player()
 p.UserId=id;p.Parent=node("Players")
 p:SetAttribute("XP",0);p:SetAttribute("Level",1)
 local ok,isNew=profiles.Load(p)
 assert(ok)
 p:SetAttribute("ProfileReady",true)
 analytics.Bind(p,isNew)
 return p
end

local profiles,analytics=server()
duringUpdate=function() now+=5 end
local p=join(profiles,analytics,50)
duringUpdate=nil
assert(profiles.GetTotalPlayTime(p)==0 and now==5,"Loading time must be excluded")
flush()
assert(#events==1 and events[1].Step==1 and events[1].Fields.CustomField01=="New player")
profiles.Start()
now=65
Progression.SetEarnedXP(p,Progression.XPForLevel(2)-Config.Ores.Clay.Strength)
Progression.AddMiningXP(p,"Clay")
assert(p:GetAttribute("Level")==2 and #events==1,"Level is confirmed before deferred analytics")
now=66
flush()
assert(events[2].Step==2 and events[3].Level=="Level_2" and events[3].Seconds==60)
assert(coroutine.resume(autosaves[1],true))
assert(records.Player_50.Data.TotalPlayTime==61)

now=125
Progression.SetEarnedXP(p,Progression.XPForLevel(3))
Progression.SetEarnedXP(p,Progression.XPForLevel(3))
flush()
assert(#events==5 and events[4].Step==3 and events[5].Level=="Level_3" and events[5].Seconds==120)
assert(writes==2,"Analytics must add no profile writes")
assert(coroutine.resume(autosaves[1],true))
assert(records.Player_50.Data.TotalPlayTime==120,"Autosave must not add previously saved session time again")
now=135
p:SetAttribute("ProfileReady",false)
assert(profiles.Save(p,true) and records.Player_50.Data.TotalPlayTime==130)
now=200
profiles,analytics=server()
p=join(profiles,analytics,50)
analytics.Bind(p,false)
flush()
assert(#events==5 and p:GetAttribute("Level")==3 and profiles.GetTotalPlayTime(p)==130,"Rejoin must restore elapsed time and analytics history")
now=240.5
assert(profiles.GetTotalPlayTime(p)==170.5 and records.Player_50.Data.TotalPlayTime==130)
Progression.SetEarnedXP(p,Progression.XPForLevel(5))
flush()
assert(#events==9 and events[6].Step==4 and events[8].Step==5)
assert(events[7].Level=="Level_4" and events[7].Seconds==170.5)
assert(events[9].Level=="Level_5" and events[9].Seconds==170.5)

records.Player_51={Data={Version=2,XP=Progression.XPForLevel(10)}}
local legacy=join(profiles,analytics,51)
flush()
assert(profiles.GetTotalPlayTime(legacy)==0 and legacy:GetAttribute("Level")==10)
assert(#events==10 and events[10].Step==10 and events[10].Fields.CustomField01=="Existing player","Only a funnel baseline for existing XP")
now=300
Progression.SetEarnedXP(legacy,Progression.XPForLevel(22))
flush()
local index=11
for level=11,22 do
 if level<=20 then assert(events[index].Step==level);index+=1 end
 assert(events[index].Level=="Level_"..level and events[index].Seconds==59.5)
 index+=1
end
assert(index==#events+1)
failAnalytics=true
Progression.SetEarnedXP(legacy,Progression.XPForLevel(23))
flush()
assert(legacy:GetAttribute("Level")==23 and profiles.Save(legacy,false))
assert(records.Player_51.Data.LevelAnalyticsReached==23 and records.Player_51.Data.XP==Progression.XPForLevel(23))
failAnalytics=false

-- A retry takes time, but neither it nor a second release extends the session.
now=350
profiles.Start()
failedWrites=1
writeSeconds=3
shutdown()
assert(records.Player_50.Data.TotalPlayTime==280 and records.Player_51.Data.TotalPlayTime==109.5)
assert(records.Player_50.Session==nil and records.Player_51.Session==nil)
local afterShutdown=writes
assert(not profiles.Save(p,true) and not profiles.Save(legacy,true) and writes==afterShutdown)
now=400
profiles,analytics=server()
legacy=join(profiles,analytics,51)
flush()
assert(legacy:GetAttribute("Level")==23 and profiles.GetTotalPlayTime(legacy)==109.5 and #events==index-1)

-- An admin reset preserves the analytics high-water mark and the playtime total.
legacy:SetAttribute("XP",0);legacy:SetAttribute("Level",1)
assert(profiles.Save(legacy,true))
legacy=join(profiles,analytics,51)
Progression.SetEarnedXP(legacy,Progression.XPForLevel(2))
flush()
assert(legacy:GetAttribute("Level")==2 and #events==index-1)
print("PASS cumulative playtime, autosave, reconnect, migration, shutdown, confirmed level events and funnel cap")
