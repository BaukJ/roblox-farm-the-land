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
