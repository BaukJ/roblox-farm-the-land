local R=DepositRules
local function first() return 1 end
assert(R.Blocks==15 and R.PerBlock==20 and R.RespawnSeconds==300)
local state=R.New(first);assert(R.Total(state)==300)
assert(R.Take(state,19,10)==19 and state.Remaining[1]==1)
assert(R.Take(state,5,20)==5 and state.Remaining[1]==0 and state.Remaining[2]==16 and state.ReadyAt[1]==320)
assert(not R.Refresh(state,319.999) and R.Total(state)==276)
assert(R.Refresh(state,320) and state.Remaining[1]==20 and R.Total(state)==296)
assert(R.Take(state,1,321)==1 and state.Remaining[2]==15 and state.Remaining[1]==20,"Respawn must not change active block mid-stream")
local all=R.New(first);assert(R.Take(all,1000,100)==300 and R.Total(all)==0)
assert(R.Take(all,5,399.999)==0)
assert(R.Take(all,5,400)==5 and R.Total(all)==295,"Exactly five minutes restores stock")
local staggered=R.New(first);R.Take(staggered,20,100);R.Take(staggered,20,150)
R.Refresh(staggered,400);assert(staggered.Remaining[1]==20 and staggered.Remaining[2]==0)
R.Refresh(staggered,450);assert(staggered.Remaining[2]==20)
for _,invalid in {0,-1,.5,0/0,math.huge} do local fresh=R.New();assert(R.Take(fresh,invalid,1)==0 and R.Total(fresh)==300) end
-- Conservation across many staggered hits and respawns.
local stress=R.New()
local starts={};for _=1,100 do starts[R.New().Active]=true end
local variety=0;for _ in starts do variety+=1 end;assert(variety>1,"Deposits must not all start with the same block")
local picks={15,2,7};local draw=0
local randomized=R.New(function(_,maximum)draw+=1;return math.min(picks[draw] or 1,maximum)end)
assert(randomized.Active==15);R.Take(randomized,21,0)
assert(randomized.Remaining[15]==0 and randomized.Remaining[2]==19,"Cross-block hits must choose the next block randomly")
R.Refresh(randomized,300);R.Take(randomized,1,300)
assert(randomized.Remaining[2]==18,"Regeneration must not interrupt the current randomized block")
for now=1,10000 do
 R.Refresh(stress,now)
 local before=R.Total(stress);local got=R.Take(stress,now%11+1,now)
 assert(got==math.min(before,now%11+1) and R.Total(stress)==before-got)
 for i=1,R.Blocks do assert(stress.Remaining[i]>=0 and stress.Remaining[i]<=20) end
end
local clock=0
local workspace={GetServerTimeNow=function() return clock end}
local tick,added
local function wall()
 local attrs={OreType="Clay"}
 return {Parent=true,GetAttribute=function(_,key)return attrs[key]end,SetAttribute=function(_,key,value)attrs[key]=value end,IsA=function(_,class)return class=="BasePart"end,IsDescendantOf=function(self)return self.Parent~=nil end}
end
local first,second=wall(),wall()
local map={GetChildren=function()return {first,second}end,ChildAdded={Connect=function(_,fn)added=fn end}}
local storage={}
local game={GetService=function(_,kind)if kind=="ServerStorage" then return storage end;return {Heartbeat={Connect=function(_,fn)tick=fn end}} end}
local service=serviceFactory(workspace,game,{Ores={Clay=true}})
service.Start(map);service.Start(map)
assert(first:GetAttribute("OreRemaining")==300 and second:GetAttribute("OreRemaining")==300)
assert(service.Take(first,299)==299)
-- Two players completing hits sequentially in the same scheduler tick share one last ore.
assert(service.Take(first,5)==1 and service.Take(first,5)==0 and first:GetAttribute("OreRemaining")==0)
assert(service.Remaining(second)==300,"Separate deposits must retain independent stock")
clock=299.99;tick(1);assert(service.Remaining(first)==0)
clock=300;tick(1);assert(first:GetAttribute("OreRemaining")==300 and first:GetAttribute("OreBlock1")==20)
local late=wall();added(late);assert(late:GetAttribute("OreRemaining")==300)
service.Take(late,20);late.Parent=nil;clock=600;tick(1)
assert(late:GetAttribute("OreRemaining")==280,"Removed deposits must release their records without regeneration writes")
local snow=wall();snow:SetAttribute("SnowMound",true);snow.Parent=map
function snow:IsDescendantOf(parent)return self.Parent==parent end
assert(service.Take(snow,20)==20)
snow.Parent=storage;clock=700;tick(1)
assert(service.Remaining(snow)==280,"Hiding Christmas must preserve mound stock")
clock=900;tick(1);assert(snow:GetAttribute("OreRemaining")==300,"Hidden mounds regenerate on real time")
print("PASS shared deposit cross-block awards, exact/independent five-minute respawns, active block continuity, stock conservation, last-ore contention, separate walls, replication, late addition and removal")
