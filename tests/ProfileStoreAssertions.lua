local a,b=player(),player()
local A,B=factory(),factory()
assert(A.Load(a)); a.Cash=123
assert(not B.Load(b),"Concurrent session must be rejected")
assert(A.Save(a,true)); assert(backing.Player_42.Session==nil,"Release must clear lock")
assert(B.Load(b) and b.Cash==123,"Rejoin must restore saved state")
b.Cash=456; assert(B.Save(b,false)); assert(backing.Player_42.Data.Cash==456)
backing.Player_42.Session.Id="another-server"; b.Cash=999
assert(not B.Save(b,true) and b.Kicked and backing.Player_42.Data.Cash==456,"Lost lock must not overwrite")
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
