local attrs={ProfileReady=true}
local h={WalkSpeed=16,Health=100}
local root={Position={X=0,Y=4,Z=110},AssemblyLinearVelocity={X=0,Y=0,Z=0}}
local p={Character={FindFirstChildOfClass=function() return h end,FindFirstChild=function() return root end},SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
Vector3={new=function(x,y,z) return {Magnitude=math.sqrt(x*x+y*y+z*z)} end}
typeof=type
local map={FindFirstChild=function()end}
workspace={FindFirstChild=function() return map end}
workspace.GetServerTimeNow=function()return os.time()end
Sprint.Reset(p)
Sprint.Reset(p,47.375);local restored=Sprint.Balance(p);assert(restored==47.375 and Sprint.CanMine(p,47.375) and not Sprint.CanMine(p,47.376),"Restored energy retains exact server precision")
Sprint.Reset(p,0);assert(attrs.Energy==0 and not Sprint.CanMine(p,1),"Zero restored energy must not refill")
Sprint.Reset(p)
assert(Sprint.CanMine(p,100) and not Sprint.CanMine(p,101))
Sprint.SpendMining(p,2); assert(attrs.Energy==98,'Wooden hit costs two')
Sprint.SpendMining(p,6); assert(attrs.Energy==92,'Stronger hit costs six')
Sprint.Request(p,true); Sprint.Step(p,0); assert(h.WalkSpeed==16,"Running requires purchase")
attrs.Run=30;Sprint.Request(p,true);Sprint.Step(p,0);assert(h.WalkSpeed==((Config.RunSpeedCurve or {Last=81}).Last))
Sprint.Request(p,false); Sprint.Step(p,0); assert(h.WalkSpeed==16)
Sprint.Step(p,10); assert(attrs.Energy==93,'Regeneration is 0.1 per second')
Sprint.SpendMining(p,1000);assert(not Sprint.CanMine(p,2),'Empty energy cannot mine'); assert(attrs.Energy==0 and not attrs.Sprinting and h.WalkSpeed==16,'Energy clamps and stops running')
local seat={IsA=function(_,class) return class=="Seat" end,GetAttribute=function() return true end,IsDescendantOf=function(_,parent) return parent==map end}
h.SeatPart=seat; h.Sit=true
Sprint.Step(p,10); assert(attrs.Energy==10 and attrs.Resting,'Village bench regenerates ten times faster')
seat.GetAttribute=function() return false end
Sprint.Step(p,10); assert(attrs.Energy==11 and not attrs.Resting,'Other seats get normal regeneration')
h.SeatPart=nil; h.Sit=false
Sprint.Step(p,10); assert(attrs.Energy==12 and not attrs.Resting,'Standing restores normal rate')
Sprint.Reset(p); Sprint.Request(p,true)
h.SeatPart=seat; h.Sit=true
Sprint.Step(p,0); assert(h.WalkSpeed==16 and not attrs.Sprinting,'Running pauses while seated')
h.SeatPart=nil; h.Sit=false
Sprint.Step(p,0); assert(h.WalkSpeed==((Config.RunSpeedCurve or {Last=81}).Last) and attrs.Sprinting,'Running resumes after leaving a bench')
Sprint.Request(p,false); Sprint.Step(p,0); assert(h.WalkSpeed==16,'One toggle stops running after leaving a bench')
Sprint.Request(p,true); root.AssemblyLinearVelocity={X=24,Y=0,Z=0}
Sprint.Step(p,1); assert(attrs.Energy==98.8,'Running drains 1.25 energy per second, rounded for the HUD')
assert(Sprint.CanMine(p,98.75) and not Sprint.CanMine(p,98.751),'Fractional running drain preserves exact server energy')
print('PASS mining energy, bench recovery, running resumes after seating, single-toggle stop and slower running drain')
Sprint.Reset(p);Sprint.AddEnergy(p,10000);assert(attrs.Energy==10100,'Debug energy adds to current balance')
root.AssemblyLinearVelocity={X=0,Y=0,Z=0};Sprint.Step(p,10);assert(attrs.Energy==10100,'Bonus energy persists while idle')
Sprint.SpendMining(p,2);assert(attrs.Energy==10098,'Mining spends bonus energy normally')
Sprint.Request(p,true);root.AssemblyLinearVelocity={X=24,Y=0,Z=0};Sprint.Step(p,1);assert(attrs.Energy==10096.8,'Running spends bonus energy normally')
print('PASS additive debug energy above normal cap and normal bonus spending')
attrs.Endurance=9;Sprint.Reset(p);Sprint.SpendMining(p,150)
assert(Sprint.Drink(p,100) and attrs.Energy==230,'Drink adds 100 exact energy')
assert(Sprint.Drink(p,100) and attrs.Energy==280,'Drink caps at upgraded maximum')
assert(not Sprint.Drink(p,100) and attrs.Energy==280,'Full energy consumes nothing')
Sprint.AddEnergy(p,10000);assert(not Sprint.Drink(p,100) and attrs.Energy==10280,'Drinks never clamp away admin bonus energy')
h.Health=0;assert(not Sprint.Drink(p,100),'Dead players cannot drink');h.Health=100
attrs.Endurance=0
print('PASS capped energy drinks, full-energy rejection, death guards and preserved admin bonus')

attrs.Endurance=45;Sprint.Reset(p,0);assert(Sprint.Drink(p,Progression.MaxEnergy(p)) and attrs.Energy==1000,'Full refill reaches highest upgraded maximum from exhausted zero')
attrs.Endurance=0
attrs.Run=1;Sprint.Reset(p);Sprint.Request(p,true);Sprint.Step(p,0);assert(h.WalkSpeed==18)
attrs.Run=30;Sprint.Step(p,0);assert(h.WalkSpeed==((Config.RunSpeedCurve or {Last=81}).Last))
attrs.Endurance=45;attrs.Recovery=20;Sprint.Reset(p);assert(attrs.Energy==1000 and attrs.MaxEnergy==1000)
assert(math.abs(Progression.Recovery(p)-.1*11^1.5)<1e-8,"Maximum recovery must retain its previous rate")
root.AssemblyLinearVelocity={X=0,Y=0,Z=0};Sprint.Request(p,false);Sprint.SpendMining(p,50);Sprint.Step(p,1)
assert(math.abs(attrs.Energy-(950+Progression.Recovery(p)))<.051,"Upgraded recovery")
attrs.Run=0;Sprint.Request(p,true);Sprint.Step(p,0);assert(not attrs.Sprinting and h.WalkSpeed==16)
print("PASS 30 running ranks, 45 endurance ranks to1000, and20 recovery ranks retaining old maximum")

attrs.Endurance=0;attrs.Recovery=0;Sprint.Reset(p);Sprint.SpendMining(p,98.04)
assert(attrs.Energy==2 and not Sprint.CanMine(p,2),"Rounded-up HUD energy must not permit a hit")
Sprint.Step(p,1);assert(Sprint.CanMine(p,2),"Enough exact recovered energy should permit a hit")
print("PASS exact mining energy gates, including zero and rounded HUD boundaries")

attrs.Endurance=0;attrs.Recovery=0;Sprint.Reset(p);Sprint.SpendMining(p,96)
assert(attrs.EnergyTipTriggered==true,"Below-five energy triggers the first-use tip")
attrs.BreadUntil=0;assert(Sprint.EatBread(p));local expiry=attrs.BreadUntil
assert(not Sprint.EatBread(p) and attrs.QuestBread==1 and attrs.BreadUntil==expiry,"Bread cannot stack or extend itself")
local energy=attrs.Energy;Sprint.Step(p,1)
assert(math.abs(attrs.Energy-(energy+Progression.Recovery(p)*2))<.051,"Bread doubles recovery")
attrs.BreadUntil=os.time()-1;energy=attrs.Energy;Sprint.Step(p,1)
assert(math.abs(attrs.Energy-(energy+Progression.Recovery(p)))<.051,"Expired bread stops boosting")
attrs.BreadUntil=os.time()+60;attrs.CakeUntil=os.time()+120
local cropsEnabled=Config.Features.Crops;Config.Features.Crops=true;attrs.SuperBoostUntil=os.time()+180
assert(Sprint.ClearTemporaryBoosts(p),"Death clears active temporary boosts")
assert(attrs.BreadUntil==0 and attrs.CakeUntil==0 and attrs.SuperBoostUntil==0,"Death clears bread, cake and crop super-boost timers")
assert(not Sprint.ClearTemporaryBoosts(p),"Clearing already inactive boosts is idempotent")
Config.Features.Crops=cropsEnabled
assert(attrs.EnergyChecklistStep==1,"First energy drop below five releases recovery checklist")
attrs.EnergyChecklistStep=3
Sprint.Reset(p,99)
Sprint.Step(p,1)
assert(attrs.EnergyChecklistStep==3,"Recovery must reach 100")
Sprint.Step(p,20)
assert(attrs.EnergyChecklistStep==4,"Standing recovery can finish the checklist")
Sprint.SpendMining(p,99)
assert(attrs.EnergyChecklistStep==4,"Low energy does not reopen a completed checklist")
print("PASS low-energy checklist trigger and completion, bread recovery, no stacking and expiry")

attrs.AutoRun=1;attrs.AutoRunEnabled=true;attrs.Run=1;attrs.Endurance=0;attrs.Recovery=0
Sprint.Reset(p);Sprint.Request(p,true);root.AssemblyLinearVelocity={X=24,Y=0,Z=0}
Sprint.Step(p,80);assert(attrs.Energy==0 and not attrs.Sprinting)
Sprint.Step(p,100);assert(attrs.Energy==10 and not attrs.Sprinting,"Auto-run must wait for 20 energy")
Sprint.Step(p,100);Sprint.Step(p,0);assert(attrs.Sprinting,"Auto-run resumes after recovering")
Sprint.Request(p,false);Sprint.Step(p,0);assert(not attrs.Sprinting,"Closing input pauses auto-run")
Sprint.Request(p,true);h.Sit=true;Sprint.Step(p,0);assert(not attrs.Sprinting)
h.Sit=false;Sprint.Step(p,0);assert(attrs.Sprinting)
local generation=attrs.SprintResetSequence
Sprint.Reset(p);assert(attrs.SprintResetSequence==generation+1,"Respawn must invalidate the client sprint intent cache")
Sprint.Request(p,true);Sprint.Step(p,0);assert(attrs.Sprinting,"Auto-run can be reasserted after respawn reset")
Vector3.zero={X=0,Y=0,Z=0}
root.Position={X=Config.MapBounds.MinX-1,Y=4,Z=110};CFrame={new=function() return {} end}
Sprint.Step(p,0);assert(attrs.Sprinting,"Boundary recovery must retain selected auto-run input")
root.Position={X=0,Y=4,Z=110}
attrs.AutoRunEnabled=false;Sprint.Request(p,false)
print("PASS auto-run exhaustion recovery, menu pause and seated pause")

-- A rest quest needs a genuine occupied village bench and a natural refill.
attrs.Endurance=0;attrs.Recovery=0;attrs.BreadUntil=0;h.Sit=true;h.SeatPart=seat;seat.Occupant=h;seat.GetAttribute=function()return true end;root.AssemblyLinearVelocity={X=0,Y=0,Z=0}
Sprint.Reset(p,99);local before=attrs.QuestBenchRecovered or 0;Sprint.Step(p,2);assert(attrs.QuestBenchRecovered==before+1,"Bench refill quest")
Sprint.Step(p,2);assert(attrs.QuestBenchRecovered==before+1,"Full bench cannot repeat")
Sprint.Reset(p,99);Sprint.Drink(p,10);Sprint.Step(p,2);assert(attrs.QuestBenchRecovered==before+1,"Drink cannot masquerade as bench recovery")
Sprint.Reset(p,99);seat.Occupant=nil;Sprint.Step(p,2);assert(attrs.QuestBenchRecovered==before+1,"Unoccupied seat cannot complete rest quest")

-- Crowns change both walking/running and the upgraded energy capacity.
h.Sit=false;h.SeatPart=nil;attrs.Run=30;attrs.Endurance=45;root.AssemblyLinearVelocity={X=0,Y=0,Z=0}
for rank,values in {{1.3,1.3,1.3},{1.2,1.2,1.2},{1.1,1.1,1.1}} do
 attrs.WealthCrown=rank;Sprint.Reset(p)
 assert(math.abs(attrs.MaxEnergy-1000*values[2])<1e-8)
 assert(math.abs(h.WalkSpeed-16*values[1])<1e-8)
 Sprint.Request(p,true);Sprint.Step(p,0);assert(math.abs(h.WalkSpeed-((Config.RunSpeedCurve or {Last=81}).Last)*values[3])<1e-8)
 Sprint.Request(p,false);Sprint.Step(p,0);assert(math.abs(h.WalkSpeed-16*values[1])<1e-8)
 assert(math.abs(Progression.Recovery(p)-Config.Energy.Regen*values[1])<1e-8)
 attrs.PushingMinecart=true;Sprint.Step(p,0)
 assert(math.abs(Progression.WalkSpeed(p)-8*values[1])<1e-8 and h.WalkSpeed==15,"The cart keeps half speed while the follower can keep up with the handle")
 Sprint.Request(p,true);Sprint.Step(p,0);assert(math.abs(h.WalkSpeed-((Config.RunSpeedCurve or {Last=81}).Last)/2*values[1])<1e-8);attrs.PushingMinecart=false
end
attrs.WealthCrown=1;Sprint.Reset(p);Sprint.SpendMining(p,1250)
attrs.WealthCrown=0;Sprint.Step(p,0);assert(attrs.Energy==50,"Losing capacity must not spend existing energy below the new cap")
attrs.WealthCrown=1;Sprint.Reset(p);attrs.WealthCrown=0;Sprint.Step(p,0);assert(attrs.Energy==1000,"Lost crown removes excess capacity")
attrs.WealthCrown=1;Sprint.Step(p,0);assert(attrs.Energy==1000,"Regaining crown never refills energy")
attrs.WealthCrown=0;attrs.Endurance=0;attrs.Run=0;Sprint.Reset(p)
print("PASS crown walking/running multipliers, upgraded capacity, rank loss and no refill exploit")

-- Count entries into an occupied village bench, never repeated recovery ticks.
attrs.BenchVisits=0;attrs.BenchBrowseTipTriggered=false;h.SeatPart=nil;Sprint.Reset(p);Sprint.Step(p,0)
seat.GetAttribute=function()return true end;seat.Occupant=h
for visit=1,3 do
 h.SeatPart=seat;Sprint.Step(p,0);assert(attrs.BenchVisits==visit)
 for i=1,5 do Sprint.Step(p,0) end;assert(attrs.BenchVisits==visit)
 assert((attrs.BenchBrowseTipTriggered==true)==(visit==3),"Tutorial on exactly third sit")
 h.SeatPart=nil;Sprint.Step(p,0)
end
h.SeatPart=seat;Sprint.Step(p,0);assert(attrs.BenchVisits==3)
seat.Occupant=nil;h.SeatPart=nil;Sprint.Step(p,0);h.SeatPart=seat;Sprint.Step(p,0);assert(attrs.BenchVisits==3)
print("PASS third occupied bench visit tutorial, no tick duplication and capped counter")

-- Rough quarry stone seats recover at twice standing, not the village tenfold rate.
attrs.Endurance=0;attrs.Recovery=0;attrs.WealthCrown=0;attrs.BreadUntil=0;attrs.ProfileReady=true
root.AssemblyLinearVelocity={X=0,Y=0,Z=0};h.Sit=true;h.SeatPart=seat;seat.Occupant=h
seat.GetAttribute=function(_,k)if k=='EnergyRestBench' then return true elseif k=='EnergyRecoveryMultiplier' then return 2 elseif k=='BenchShopAccess' then return false end end
Sprint.Reset(p,0);local visits=attrs.BenchVisits;Sprint.Step(p,10);assert(attrs.Energy==2 and attrs.Resting,'Quarry bench exactly double recovery');assert(attrs.BenchVisits==visits,'Quarry seat does not trigger village browsing tutorial')
print('PASS rough quarry bench double recovery and separate village tutorial')

-- The winter clearing extends beyond the village bounds without disabling containment.
h.SeatPart=nil;h.Sit=false;root.Position={X=-500,Y=4,Z=95};root.CFrame=nil
local priorMapFind=map.FindFirstChild
map.FindFirstChild=function(_,name)if name=="Christmas valley" then return {GetAttribute=function(_,key)if key=="SeasonMinX" then return -95 elseif key=="SeasonMaxX" then return 180 elseif key=="SeasonFrame" then return {PointToObjectSpace=function()return {X=0,Y=4,Z=200}end} end end}end end
Sprint.Step(p,0);assert(root.CFrame==nil,"Winter floor must not trigger village out-of-bounds recovery")
map.FindFirstChild=priorMapFind
local priorFrame=CFrame;CFrame={new=function(x,y,z)return {X=x,Y=y,Z=z}end};Vector3.zero={X=0,Y=0,Z=0}
Sprint.Step(p,0);assert(root.CFrame and root.CFrame.X==0,"Ordinary out-of-bounds recovery must remain active")
CFrame=priorFrame;root.Position={X=0,Y=4,Z=110}
print("PASS winter region exception and ordinary map containment")

if Config.SprintOnlyAttribute then
 attrs.Run=1;Sprint.Reset(p)
 local runSpeed=Progression.RunSpeed(p)
 attrs[Config.SprintOnlyAttribute]=true
 Sprint.Step(p,0)
 assert(h.WalkSpeed==0,"a sprint-only lesson disables walking")
 Sprint.Request(p,true);Sprint.Step(p,0)
 assert(h.WalkSpeed==runSpeed,"sprint keeps its normal speed")
 Sprint.Request(p,false);Sprint.Step(p,0)
 assert(h.WalkSpeed==0,"releasing Run stops movement during the lesson")
 attrs[Config.SprintOnlyAttribute]=nil
 Sprint.Step(p,0)
 assert(h.WalkSpeed==Progression.WalkSpeed(p) and h.WalkSpeed>0,"walking resumes after the lesson")
 print("PASS sprint-only movement and restoring walking after the lesson")
end
