local SourcePath=require('../tools/SourcePath')
local fs=require('@lune/fs')
local r=require('@lune/roblox')
local V=r.Vector3
local function loadModule(name,env)
 local chunk=assert(loadstring(name=='Config' and SourcePath.ConfigText() or fs.readFile(assert(SourcePath.Find(name..'.lua'),name)),'='..name))
 setfenv(chunk,setmetatable(env,{__index=getfenv()}))
 return chunk()
end

local model=loadModule('SnowballModel',table.clone(r))
local walk=loadModule('ChristmasElfWalk',table.clone(r))
local place=r.deserializePlace(fs.readFile('FarmTheLand.rbxlx'))
local map=place:GetService('Workspace').MiningValley
local winter=map['Christmas valley']
local mounds=winter['Snow mounds']
local frame=winter:GetAttribute('SeasonFrame')
assert(#mounds:GetChildren()==35)
for _,mound in mounds:GetChildren() do
 assert(mound.CanCollide and mound.CanQuery and mound:GetAttribute('SnowMound')==true)
 local at=frame:PointToObjectSpace(mound.CFrame.Position)
 local rear=at.Z>380
 local approach=frame*V.new(math.clamp(at.X,rear and -83 or -79,rear and 168 or 164),3,math.min(at.Z,365))
 for _,obstacle in mounds:GetChildren() do
  local localPoint=obstacle.CFrame:PointToObjectSpace(approach)
  assert((localPoint/(obstacle.Size/2)).Magnitude>1,'Approach is inside a mound')
 end
 assert((model.Surface(mound,approach)-approach).Magnitude<=13,'Mound cannot be reached from inside the perimeter')
end
local tool=r.Instance.new('Tool')
local handle=model.Add(tool,r.CFrame.new(),1.05,false)
assert(handle.Name=='Handle' and not handle.Anchored and #tool:GetChildren()==10)
for _,part in tool:GetChildren() do
 assert(part.Material==r.Enum.Material.Snow and not part.CanCollide and not part.CanQuery)
 if part~=handle then assert(part:FindFirstChildOfClass('WeldConstraint').Part0==handle) end
end
print('PASS all 35 baked snow mounds in range and textured snowball tool construction')

local time,heartbeat=0,nil
local currentHit,lastCast,release,trail,impulse
local splats,releases={},{}
local function player(count,energy)
 local attrs={ProfileReady=true,Snowballs=count,Energy=energy}
 local root={Position=V.new(4,3,2),CFrame=r.CFrame.lookAt(V.zero,V.new(1,.4,0)),AssemblyMass=3,ApplyImpulse=function(_,force)impulse=force end}
 local held={GetAttribute=function(_,name)return name=='SnowballTool' end}
 local rig={Head={Position=V.new(4,4,2)},HumanoidRootPart=root,Humanoid={Health=100},Tool=held}
 function rig:GetAttribute()return nil end
 function rig:FindFirstChild(name)return self[name] end
 rig.FindFirstChildOfClass=rig.FindFirstChild
 return {Character=rig,GetAttribute=function(_,name)return attrs[name] end,SetAttribute=function(_,name,value)attrs[name]=value end}
end
local source,target=player(4,3),player(0,5)
local parts={GetServerTimeNow=function()return time end,Raycast=function(_,from,delta,params)
 lastCast={From=from,Delta=delta,Exclude=params.FilterDescendantsInstances}
 return currentHit
end}
local services={
 RunService={Heartbeat={Connect=function(_,step)heartbeat=step;return {Disconnect=function()heartbeat=nil end}end}},
 Players={GetPlayerFromCharacter=function(_,rig)if rig==target.Character then return target end end},
}
local energy={
 CanMine=function(p,n)return p:GetAttribute('Energy')>=n end,
 SpendMining=function(p,n)p:SetAttribute('Energy',math.max(0,p:GetAttribute('Energy')-n)) end,
}
local config=loadModule('Config',{Color3=r.Color3})
local rulesEnv={script={Parent={Config=config}},require=function(module)return module end}
local progression=loadModule('Progression',table.clone(rulesEnv))
local rules=loadModule('Rules',table.clone(rulesEnv))
local stockClock={GetServerTimeNow=function()return time end}
local deposits=loadModule('DepositService',{
 game={ReplicatedStorage={Mining={Config=config,DepositRules=require('../src/core/DepositRules')}}},
 require=rulesEnv.require,workspace=stockClock,
})
local inSeason,wearCost=false,0
local mining=loadModule('MiningService',{
 game={ReplicatedStorage={Mining={Config=config,Rules=rules,Progression=progression,SnowballModel=model}}},
 script={Parent={ChecklistService={Record=function()error('Snow credited Copper progress')end},
  BagItems={CanHit=function(_,cost)wearCost=cost;return true end},SprintService=energy,BenchAccess={},DepositService=deposits,
  SeasonalService={Open=function(event)assert(event=="Christmas");return inSeason end}}},
 require=rulesEnv.require,Vector3=V,workspace={FindFirstChild=function()return map end},
})
local miner=player(0,100)
function miner:FindFirstChild()return nil end
local pickaxe='Wooden'
miner.Character.Tool.GetAttribute=function(_,key)if key=='PickaxeId' then return pickaxe end end
local mound=mounds:GetChildren()[1]
local at=frame:PointToObjectSpace(mound.CFrame.Position)
miner.Character.HumanoidRootPart.Position=frame*V.new(-79,3,at.Z)
local copper=config.Ores.Copper
assert(select(2,mining.Check(miner,mound))=='Christmas Valley is closed.')
inSeason=true
assert(select(2,mining.Check(miner,mound)):find('level '..copper.RequiredLevel,1,true))
local startingXP=progression.XPForLevel(copper.RequiredLevel)
miner:SetAttribute('XP',startingXP)
assert(select(2,mining.Check(miner,mound))=='This deposit needs a stronger pickaxe.')
pickaxe='Copper';miner:SetAttribute('Energy',0)
assert(select(2,mining.Check(miner,mound))=='Not enough energy to mine.')
miner:SetAttribute('Energy',100);miner:SetAttribute('Snowballs',progression.Capacity(miner))
assert(not mining.Check(miner,mound),'A full bag accepted more snow')
miner:SetAttribute('Snowballs',0)
local note,success,amount=mining.Mine(miner,mound)
assert(success and amount==rules.Yield(config.Pickaxes.Copper.Strength,'Copper') and note=='+1 Snowball')
assert(miner:GetAttribute('Snowballs')==amount and miner:GetAttribute('XP')==startingXP+copper.XP)
assert(wearCost==copper.WearCost and deposits.Remaining(mound)==300-amount)
print('PASS real snow mining checks, Copper tuning, XP, shared stock and bag capacity')

local throwModel={Add=function()return {} end,ThrowDuration=model.ThrowDuration,ReleaseDelay=model.ReleaseDelay}
local winds,startles=0,0
local startlePosition
local home=r.CFrame.new(10,2.5,4)
local elf={Parent=true,PrimaryPart=true,Pose=home}
function elf:GetAttribute(name)return name=='ChristmasElf' or self[name] end
function elf:SetAttribute(name,value)self[name]=value end
function elf:GetPivot()return self.Pose end
function elf:PivotTo(pose)self.Pose=pose end
function elf:IsDescendantOf()return true end
local cycle={FireAllClients=function(_,action,character,start)
 if action=='SnowballThrow' then
  assert(character==source.Character and start==time);winds+=1
 elseif action=='SnowballRelease' then
  table.insert(releases,character)
 elseif action=='ElfStartle' then
  startlePosition=character;startles+=1
 else
  assert(action=='SnowballSplat' and character==currentHit.Position and start==currentHit.Normal)
  table.insert(splats,character)
 end
end}
local snowballs=loadModule('SnowballService',{
 game={GetService=function(_,kind)return services[kind] end,ReplicatedStorage={Mining={SnowballModel=throwModel,ChristmasElfWalk=walk,MiningCycle=cycle}}},
 script={Parent={SprintService=energy}},require=function(module)return module end,
 workspace=parts,Vector3=V,CFrame=r.CFrame,Color3=r.Color3,Vector2=r.Vector2,
 NumberRange=r.NumberRange,NumberSequence=r.NumberSequence,ColorSequence=r.ColorSequence,Enum=r.Enum,
 RaycastParams={new=function()return {} end},os={clock=function()return time end},
 task={delay=function(seconds,callback)assert(seconds==model.ReleaseDelay);release=callback end},
 Instance={new=function(kind)
  local item={Destroy=function()end,PivotTo=function()end,Emit=function(_,count)assert(count>0)end,ClassName=kind}
  if kind=='Trail' then trail=item end
  return item
 end},
})
assert(model.ThrowPitch(0)==0 and model.ThrowPitch(.13)<-.7)
assert(model.ThrowPitch(model.ReleaseDelay)>1.5 and model.ThrowPitch(model.ThrowDuration)==0)
local function finishWindup()local callback=release;release=nil;callback()end
local held=source.Character.Tool
snowballs.Throw(source);source.Character.Tool=nil;finishWindup();source.Character.Tool=held
assert(source:GetAttribute('Snowballs')==4 and source:GetAttribute('Energy')==3 and not heartbeat and #releases==0,'Unequipping during wind-up cancels the throw and release sound')
time+=1
snowballs.Throw(source,V.new(0,1,0))
assert(release and winds==2 and not heartbeat and source:GetAttribute('Snowballs')==4,'Wind-up keeps the snowball in hand')
snowballs.Throw(source);assert(winds==2,'Throw cooldown must reject duplicates')
finishWindup()
assert(heartbeat and trail and trail.Attachment0 and trail.Attachment1 and source:GetAttribute('Snowballs')==3 and source:GetAttribute('Energy')==2)
local mouth=V.new(5.2,3.65,3.05)
assert(#releases==1 and (releases[1]-mouth).Magnitude<.001 and #splats==0)
heartbeat(.05);assert((lastCast.From-mouth).Magnitude<.001 and (lastCast.Delta-V.new(2.1,0,0)).Magnitude<.001 and lastCast.Exclude[1]==source.Character)
currentHit={Instance={FindFirstAncestorOfClass=function()return target.Character end},Position=V.new(10,4,2),Normal=V.new(-1,0,0)}
heartbeat(.05)
assert((lastCast.From-(mouth+V.new(2.1,0,0))).Magnitude<.001 and not heartbeat and #splats==1)
assert(target:GetAttribute('Energy')==3 and impulse==V.new(27,6,0),'Player strike must drain two energy and push once')
time+=1;impulse=nil
currentHit.Instance={FindFirstAncestorOfClass=function()return nil end}
snowballs.Throw(source);finishWindup()
assert(#releases==2 and #splats==2 and not heartbeat and not impulse and target:GetAttribute('Energy')==3,'Terrain stops the throw')
time+=1;currentHit=nil
snowballs.Throw(source);finishWindup();heartbeat(15)
assert(lastCast.Delta==V.new(600,0,0) and not heartbeat and #releases==3 and #splats==2,'A missed throw must expire without a splat')
time+=1
assert(snowballs.Throw(source)=='You need 1 energy to throw a snowball.' and source:GetAttribute('Snowballs')==1 and not heartbeat)
time+=1;source:SetAttribute('Energy',10);snowballs.Throw(source);finishWindup()
currentHit={Instance={FindFirstAncestorOfClass=function()return elf end},Position=home.Position,Normal=V.new(-1,0,0)}
heartbeat(.1)
assert(startles==1 and startlePosition==home.Position and #splats==3 and elf.SnowballHopping and target:GetAttribute('Energy')==3)
heartbeat(.24)
assert(elf.Pose.Position.X>home.Position.X+1 and elf.Pose.Position.Y>home.Position.Y+1,'Elf must move back and rise')
heartbeat(.25)
assert(math.abs(elf.Pose.Position.Y-home.Position.Y)<.001 and elf.Pose.Position.X>home.Position.X+2,'Elf lands behind its starting point')
heartbeat(.5)
assert(elf.Pose==home and not elf.SnowballHopping and not heartbeat,'Elf must return to its authored position')
print('PASS snowball wind-up, flight, splash events, energy costs, elf hop and return')

local elves=0
for _,actor in winter:GetChildren() do
 if not actor:GetAttribute('ChristmasElf') then continue end
 elves+=1
 local route=assert(walk.Route(actor,frame))
 local t=-route.Phase+.6
 local pose,stride=walk.Pose(route,t)
 assert(math.abs(stride)>.1 and (pose.Position-route.Legs[1].Start).Magnitude>1)
 assert((walk.Pose(route,t+route.Duration).Position-pose.Position).Magnitude<.001)
 for _,part in actor:GetChildren() do if part:IsA('BasePart') then
  assert(not part.CanCollide and part.CanQuery==(part.Name=='Snowball target'))
 end end
end
assert(elves==7)

local baked=winter['Christmas elf 1']
local hitbox=setmetatable({},{__index=function(self,key) if key=='Position' then return self.CFrame.Position end end})
local route=walk.Route(baked,frame)
function elf:FindFirstChild() return hitbox end
function elf:GetAttribute(name)
 if name=='ChristmasElf' then return true end
 return self[name] or baked:GetAttribute(name)
end
local visible=true
local world={
 GetAttribute=function()return frame end,GetChildren=function()return {elf} end,
 IsDescendantOf=function()return visible end,
}
snowballs.WalkElves(world)
local update=heartbeat
time+=1;update(.1)
local normal=walk.Pose(route,time)
assert(hitbox.CFrame==normal*r.CFrame.new(0,3.35,0))
currentHit.Position=hitbox.CFrame.Position
source:SetAttribute('Snowballs',1)
snowballs.Throw(source);finishWindup()
assert(startles==2 and startlePosition==currentHit.Position and elf.ElfHopAt==time)
time+=.24;update(.1)
normal=walk.Pose(route,time)
assert(hitbox.CFrame.Position.Y>normal.Position.Y+1.4)
time+=1;update(.1)
assert(hitbox.CFrame==walk.Pose(route,time)*r.CFrame.new(0,3.35,0))
visible=false;local last=hitbox.CFrame;time+=1;update(.1)
assert(hitbox.CFrame==last)
print('PASS seven loops, noncolliding elf art, moving server snowball target, hop and route resume')
