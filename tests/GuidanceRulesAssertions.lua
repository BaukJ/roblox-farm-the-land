for level=1,Config.MaxPlayerLevel do
 assert(Access.Allowed(level,'Halloween')==(level>=3))
 assert(Access.Allowed(level,'Miners')==(level>=10))
 assert(Access.Allowed(level,'Warehouse')==(level>=5))
 assert(Access.Allowed(level,'OreDropOff')==(level>=7))
end
assert(not Access.Allowed(100,'Unknown'))
assert(Access.Message('Halloween')=='You need to be level 3 to access the Halloween event.')
local destinations={
 Wooden='PickaxeShop',Copper='PickaxeShop',MineClay='CopperWall',MineCopper='CopperOutcrop2_3',
 SellClay='SellShop',SellCopper='SellShop',ContinuousMining='TempleShop',Run='TempleShop',
 BuyBread='UpgradeShop',Bench='VillageBenchSeat',EatBreadOnBench='VillageBenchSeat',
}
for event,destination in destinations do assert(Trail.ObjectiveStage(event)==destination,event) end
assert(Trail.ObjectiveStage('EatBread')==nil)
local find=map.FindFirstChild
gateFrame.LookVector=Vector3.new(0,0,-1);gateFrame.PointToWorldSpace=function(_,p)return p end
local integrated={GetAttribute=function(_,key)if key=='ForestFrame' then return gateFrame else return true end end}
map.FindFirstChild=function(_,name)if name=='Halloween forest' then return integrated else return gate end end
attrs.TestLevel=2;attrs.Teleporting=false;root.Anchored=false;root.Position=Vector3.new(0,3,3)
local moves=0;local pivot=character.PivotTo;character.PivotTo=function(self,frame)moves+=1;pivot(self,frame)end
Service.Step(player,100)
assert(moves==1 and not attrs.Teleporting and not root.Anchored,'Under-level continuous crossing must return to village without teleport or anchor')
attrs.TestLevel=3;Service.Step(player,104)
assert(moves==1,'Level 3 walk-through must remain continuous')
attrs.TestLevel=2;root.Position=Vector3.new(0,3,-15);Service.Step(player,105)
assert(moves==1,'Village side must not reposition under-level players')
attrs.ProfileReady=false;root.Position=Vector3.new(0,3,30);Service.Step(player,106)
assert(moves==1,'Loading profiles must not be moved')
attrs.ProfileReady=true;attrs.TestLevel=100;root.Position=Vector3.new(0,3,30);SeasonOpen=false
Service.Step(player,110);assert(moves==2,'Closed season ejects even fully levelled players')
SeasonOpen=true;root.Position=Vector3.new(0,3,30);Service.Step(player,114);assert(moves==2,'Reopened season allows access')
map.FindFirstChild=find
print('PASS access levels, checklist destinations and server-owned continuous forest restriction')

for _,count in {1,3,5,64} do
 local beat=Trail.ArrowSeconds
 for index=1,count do
  local start=(index-1)*beat
  assert(Trail.Opacity(index,count,start)<1e-6)
  assert(math.abs(Trail.Opacity(index,count,start+.5*beat)-.5)<1e-6)
  assert(math.abs(Trail.Opacity(index,count,start+2*beat)-1)<1e-6)
  assert(math.abs(Trail.Opacity(index,count,start+3.5*beat)-.5)<1e-6)
  assert(math.abs(Trail.Opacity(index,count,start+Trail.TrainBeats*beat+.5*beat)-.5)<1e-6,'Seamless repeated trains')
 end
end
assert(Trail.Opacity(1,5,.9-.001)>Trail.Opacity(1,5,.9+.001),'Arrow1 fades out as arrow4 fades in')
assert(Trail.Opacity(4,5,.9-.001)<Trail.Opacity(4,5,.9+.001))
for _,time in {0,.15,.9,1.5,2.4,2.55,12} do
 assert(math.abs(Trail.Opacity(1,64,time)-Trail.Opacity(9,64,time))<1e-6,'Multiple trains along long routes')
 assert(Trail.Opacity(1,5,time)==Trail.Opacity(1,64,time),'Path length cannot reset train phase')
end
assert(Trail.Opacity(5,64,2.4-.001)>Trail.Opacity(5,64,2.4+.001))
assert(Trail.Opacity(1,64,2.4-.001)<Trail.Opacity(1,64,2.4+.001),'Restart as arrow5 finishes fading out')
print('PASS sequential arrow fade, three-arrow overlap, repeated trains and stable path-length phase')
