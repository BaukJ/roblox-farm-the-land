local a,b=player(),player()
local A,B=factory(),factory()
local published={}
A.OnSaved(function(id,cash,release,xp)table.insert(published,{Id=id,Cash=cash,Release=release,XP=xp})end)
A.OnSaved(function()error('Optional leaderboard failure')end)
local bPublished={};B.OnSaved(function(id,cash)table.insert(bPublished,cash)end)
assert(A.Load(a)); a.Cash=123;a.XP=597
assert(not B.Load(b),"Concurrent session must be rejected")
assert(A.Save(a,true)); assert(backing.Player_42.Session==nil,"Release must clear lock")
assert(#published==1 and published[1].XP==597 and published[1].Cash==123 and published[1].Release,'Publish exact successfully saved cash, including final release; listener failure must not fail a profile save')
assert(B.Load(b) and b.Cash==123,"Rejoin must restore saved state")
b.Cash=456; assert(B.Save(b,false)); assert(backing.Player_42.Data.Cash==456)
assert(#bPublished==1 and bPublished[1]==456)
backing.Player_42.Session.Id="another-server"; b.Cash=999
assert(not B.Save(b,true) and b.Kicked and backing.Player_42.Data.Cash==456,"Lost lock must not overwrite")
assert(#bPublished==1,'Lost sessions must not publish leaderboard scores')
fail=true; local c=player(); assert(not factory().Load(c),"Load failure must fail closed")
assert(backing.Player_42.Data.Cash==456)
print("PASS save/reload, lock exclusion, release, lost-session protection and failed-load protection")
fail=false
local buyer=player();buyer.UserId=43
local purchases=factory();assert(purchases.Load(buyer));buyer.ProfileReady=true
local grants=0
local function grant() grants+=1;buyer.Cash+=5000;return true end
assert(purchases.GrantPurchase(buyer,"receipt-1",grant))
assert(buyer.Cash==5000 and backing.Player_43.Data.Purchases['receipt-1'])
assert(purchases.GrantPurchase(buyer,"receipt-1",grant) and grants==1,'Receipt replay grants once')
fail=true
assert(not purchases.GrantPurchase(buyer,"receipt-2",grant) and grants==2)
assert(backing.Player_43.Data.Cash==5000,'Failed save is not acknowledged')
fail=false
assert(purchases.GrantPurchase(buyer,"receipt-2",grant) and grants==2,'Retry persists existing reward without repeating it')
assert(purchases.Save(buyer,true))
local rejoin=player();rejoin.UserId=43;local nextServer=factory();assert(nextServer.Load(rejoin));rejoin.ProfileReady=true
assert(nextServer.GrantPurchase(rejoin,"receipt-2",function()error('Must not grant a saved receipt again')end))
assert(rejoin.Cash==10000,'Durable receipt replay survives rejoin')
rejoin.ProfileReady=false
assert(not nextServer.GrantPurchase(rejoin,"receipt-3",grant),'Unready profiles cannot receive purchases')
print('PASS atomic purchase/reward saving, duplicate receipts, failed-save retry and cross-session receipt replay')
local oldCapture,oldApply=Codec.Capture,Codec.Apply
Codec.Capture=function(p)local data=oldCapture(p);data.DailyClaimDay=p.DailyClaimDay;return data end
Codec.Apply=function(p,data)p.DailyClaimDay=data and data.DailyClaimDay;return oldApply(p,data) end
local daily=player();daily.UserId=44;local journal=factory();assert(journal.Load(daily));daily.ProfileReady=true
local function gift()
 if daily.DailyClaimDay==20000 then return false end
 daily.DailyClaimDay=20000;daily.Cash+=500;return true
end
fail=true;assert(not journal.GrantReward(daily,gift));assert(daily.Cash==500 and daily.DailyClaimDay==20000)
fail=false;assert(not journal.GrantReward(daily,gift) and daily.Cash==500,'Failed daily save cannot grant twice')
assert(journal.Save(daily,true))
local again=player();again.UserId=44;assert(factory().Load(again))
assert(again.Cash==500 and again.DailyClaimDay==20000,'Daily marker and reward must persist together')
print('PASS atomic daily marker/reward persistence, failed-save retry and reconnect')
studio=true;fail=true
local previewBuyer=player();previewBuyer.UserId=45
local previewStore=factory();assert(previewStore.Load(previewBuyer));previewBuyer.ProfileReady=true
local previewPublished=false;previewStore.OnSaved(function()previewPublished=true end)
assert(not previewStore.IsDurable(previewBuyer) and previewStore.CanPurchase(previewBuyer))
local previewGrants=0
local function previewGrant()previewGrants+=1;previewBuyer.Cash+=1250;return true end
assert(previewStore.GrantPurchase(previewBuyer,'studio-receipt',previewGrant))
assert(previewStore.GrantPurchase(previewBuyer,'studio-receipt',previewGrant) and previewGrants==1)
assert(previewBuyer.Cash==1250 and backing.Player_45==nil,'Studio purchases never write cloud profiles')
assert(not previewPublished,'Preview must not publish durable leaderboard scores')
studio=false;assert(not previewStore.CanPurchase(previewBuyer) and not previewStore.GrantPurchase(previewBuyer,'live-preview',previewGrant),'Live failure must remain closed')
fail=false
print('PASS official Studio receipt delivery once in temporary preview; live persistence guard retained')

-- New gate server waits for the old server's final release; it never steals a lock.
local source,destination=player(),player();source.UserId=56;destination.UserId=56
local Origin,Target=factory(),factory();assert(Origin.Load(source));source.Cash=9876
local waited=0;local priorWait=task.wait;task.wait=function()waited+=1;if waited==2 then assert(Origin.Save(source,true)) end end
assert(Target.Load(destination,true) and waited==2 and destination.Cash==9876,'Gate arrival must wait for source snapshot/release')
assert(Target.Save(destination,true));task.wait=priorWait
local held,blocked=player(),player();held.UserId=57;blocked.UserId=57
local Held,Blocked=factory(),factory();assert(Held.Load(held));waited=0;task.wait=function()waited+=1 end
assert(not Blocked.Load(blocked,true) and waited==15,'Gate wait bounded; never steals an active session');task.wait=priorWait
assert(Held.Save(held,true));print('PASS cross-place profile handoff waits for final source save and refuses live locks')
