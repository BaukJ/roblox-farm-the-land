local now=1;local Clock={Now=function()return now end};local month=12;local open=true;local obstructed=false;local failSave=false;local beforeGrant
DateTime={fromUnixTimestamp=function(n)return {ToUniversalTime=function()return {Year=2026+math.floor(n/1000),Month=month,Day=n%1000}end}end}
local vector={};vector.__index=function(v,k)if k=='Magnitude' then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z)end end
vector.__sub=function(a,b)return setmetatable({X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z},vector)end
local function V(x,y,z)return setmetatable({X=x,Y=y,Z=z},vector)end
local map={};local place={FindFirstChild=function(_,name)return name=='Christmas valley' and map end}
local workspace={MiningValley=place,Raycast=function()return obstructed and {} or nil end}
local RaycastParams={new=function()return {}end};local Enum={RaycastFilterType={Include=1}}
local Seasons={Open=function()return open end}
local Profiles={GrantReward=function(_,grant)if beforeGrant then beforeGrant()end;return grant() and not failSave end}
local Rules={BagUsed=function(p)return p.Used end}
local Items={Pickaxe=function(p,kind)p.Given=kind;p.Used+=1 end}
local Commerce={RedeemGold=function(p)p.leaderstats.Cash.Value+=p:GetAttribute('GoldCredit');p:SetAttribute('GoldCredit',0)end}
local Drinks={Sync=function()end};local Shop={Give=function()end}
local function fixture(level)
 local attrs={ProfileReady=true,XP=Progression.XPForLevel(level or 1)}
 local h={Health=100};local root={Position=V(0,3,0)}
 local p={Parent=true,Used=0,leaderstats={Cash={Value=0}},OwnedPickaxes={SetAttribute=function()end},Character={FindFirstChild=function()return root end,FindFirstChildOfClass=function()return h end},GetAttribute=function(_,k)return attrs[k]end,SetAttribute=function(_,k,v)attrs[k]=v end}
 local present={Position=V(0,1,0),GetAttribute=function()return now%1000 end,IsDescendantOf=function(_,parent)return parent==map end}
 return p,present,attrs,root,h
end
local function run(Service)
 for level=1,Config.MaxPlayerLevel do now=2;local dated,dateBox=fixture();Service.Claim(dated,2,dateBox);assert(dated:GetAttribute('AdventClaims')==2,"Advent claims must use the offset clock by default")
 for day=1,25 do
  local reward=Advent.Reward(level,day);assert(reward and reward.Text and reward.Spaces>=0)
  if reward.Pickaxe then
   assert(Config.Pickaxes[reward.Pickaxe].RequiredLevel<=level)
   for _,kind in Config.PickaxeOrder do if Config.Pickaxes[kind].RequiredLevel<=level then assert(Config.Pickaxes[kind].RequiredLevel<=Config.Pickaxes[reward.Pickaxe].RequiredLevel)end end
  end
 end end
 for day=1,25 do
  now=day;local p,box=fixture(30);local reward=Advent.Reward(30,day)
  local message,popup=Service.Claim(p,day,box,function()return now end)
  assert(popup and popup.Day==day and popup.Text==reward.Text and popup.Kind==reward.Kind,"Confirmed reward popup payload")
  assert(message:find('Your present:',1,true),message)
  assert(Advent.Claimed(p:GetAttribute('AdventYear'),p:GetAttribute('AdventClaims'),2026,day))
  if reward.Pickaxe then assert(p.Given==reward.Pickaxe)elseif reward.Attribute then assert(p:GetAttribute(reward.Attribute)==reward.Amount)elseif reward.XP then assert(p:GetAttribute('XP')==Progression.XPForLevel(30)+reward.XP)else assert(p.leaderstats.Cash.Value==reward.Coins)end
  local mask=p:GetAttribute('AdventClaims');Service.Claim(p,day,box,function()return now end);assert(p:GetAttribute('AdventClaims')==mask)
 end
 now=3;local p,box,attrs,root,h=fixture();local clock=function()return now end
 assert(Service.Claim(p,2,box,clock):find('2 December',1,true));assert(not attrs.AdventClaims)
 p.Used=Progression.Capacity(p);assert(Service.Claim(p,3,box,clock):find('Make room',1,true));assert(not attrs.AdventClaims)
 p.Used=0;root.Position=V(30,3,0);Service.Claim(p,3,box,clock);assert(not attrs.AdventClaims)
 root.Position=V(0,3,0);obstructed=true;Service.Claim(p,3,box,clock);assert(not attrs.AdventClaims);obstructed=false
 open=false;Service.Claim(p,3,box,clock);assert(not attrs.AdventClaims);open=true
 h.Health=0;Service.Claim(p,3,box,clock);assert(not attrs.AdventClaims);h.Health=100
 attrs.ProfileReady=false;Service.Claim(p,3,box,clock);assert(not attrs.AdventClaims);attrs.ProfileReady=true
 local desc=box.IsDescendantOf;box.IsDescendantOf=function()return false end;Service.Claim(p,3,box,clock);assert(not attrs.AdventClaims);box.IsDescendantOf=desc
 beforeGrant=function()now=4 end;Service.Claim(p,3,box,clock);assert(not attrs.AdventClaims);beforeGrant=nil;now=3
 failSave=true;Service.Claim(p,3,box,clock);assert(attrs.Bread==3 and attrs.AdventClaims);failSave=false
 Service.Claim(p,3,box,clock);assert(attrs.Bread==3,'Save retry duplicated reward')
 now=1003;Service.Claim(p,3,box,clock);assert(attrs.Bread==6 and attrs.AdventYear==2027,'New year must reopen each gift')
 month=11;local q,gift=fixture()
 for day=25,30 do
  now=day
  local message,popup=Service.Claim(q,1,gift,clock)
  assert(message=='Open this present on 1 December.' and not popup and not q:GetAttribute('AdventClaims'))
 end
 month=12;now=1
 local _,firstGift=Service.Claim(q,1,gift,clock)
 assert(firstGift and firstGift.Day==1 and q:GetAttribute('AdventClaims')==1)
 assert(not Service.Claim(q,'3',gift,clock));assert(not Service.Claim(q,1.5,gift,clock));assert(not Service.Claim(q,26,gift,clock))
 now=1;local capped,capBox=fixture();capped:SetAttribute('GoldCredit',1e15);Service.Claim(capped,1,capBox,clock);assert(not capped:GetAttribute('AdventClaims') and capped:GetAttribute('GoldCredit')==1e15,'Preserve saved coin credit at its cap')
 assert(Advent.Mark(2026,0,2026,25)==16777216 and Advent.Mark(2026,33554431,2027,1)==1)
 print('PASS all 25 advent rewards at 200 levels, best unlocked pickaxe, range/sight/profile/life/date/bag guards, duplicate/save retry, midnight recheck and yearly renewal')
end
