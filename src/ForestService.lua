local Players=game:GetService('Players');local Run=game:GetService('RunService')
local Config=require(game.ReplicatedStorage.Mining.Config);local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Rules=require(game.ReplicatedStorage.Mining.Rules);local Forest=require(game.ReplicatedStorage.Mining.ForestRules)
local Mining=require(script.Parent.MiningService);local Items=require(script.Parent.BagItems);local Energy=require(script.Parent.SprintService)
local Seasons=require(script.Parent.SeasonalService)
local Service={};local spiders={};local random=Random.new();local started=false
local Access=require(game.ReplicatedStorage.Mining.AccessRules)
local function forestMap()
 local m=workspace:FindFirstChild('MiningValley');return m and (m:GetAttribute('EventWorld') and m or m:FindFirstChild('Halloween forest'))
end
local function localPoint(map,p)return (map:GetAttribute('ForestFrame') or CFrame.identity):PointToObjectSpace(p) end
local function alive(player)
 local c=player.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local root=c and c:FindFirstChild('HumanoidRootPart')
 return root,h,c
end
function Service.Check(player,target)
 if not Seasons.Open('Halloween') then return false,'The Halloween event is closed.' end
 local level=Progression.PlayerLevel(player)
 if not Access.Allowed(level,'Halloween') then return false,Access.Message('Halloween') end
 local s=spiders[target];local root,h=alive(player)
 if not s or s.Red or s.Legs<=0 or not target.Parent then return false,'This spider has no legs left.' end
 if player:GetAttribute('ProfileReady')~=true or player:GetAttribute('Teleporting') or not root or not h or h.Health<=0 or h.Sit then return false end
 if not Mining.Near(player,target,Config.MiningRange) then return false,'Move closer to the black spider.' end
 local tool=player.Character:FindFirstChildOfClass('Tool');local pick=tool and Config.Pickaxes[tool:GetAttribute('PickaxeId')]
 if not pick then return false,'Equip a pickaxe from your toolbelt.' end
 local locked=Mining.PickaxeLevelMessage(pick,level)
 if locked then return false,locked end
 if not Items.CanHit(player,4) then return false,'Choose another pickaxe from your bag.' end
 if Rules.BagUsed(player)>=Progression.Capacity(player) then return false,'Your bag is full.' end
 if not Energy.CanMine(player,pick.EnergyCost or pick.Strength) then return false,'Not enough energy to mine.' end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={workspace.MiningValley};params.RespectCanCollide=true
 if workspace:Raycast(root.Position,target.Position-root.Position,params) then return false,'Move around the tree to reach the spider.' end
 return true
end
function Service.Hit(player,target)
 local valid,message=Service.Check(player,target);if not valid then return message end
 local s=spiders[target];local pick=Config.Pickaxes[player.Character:FindFirstChildOfClass('Tool'):GetAttribute('PickaxeId')]
 local n,left,damage=Forest.Hit(s.Legs,s.Damage,pick.Strength,Progression.Capacity(player)-Rules.BagUsed(player))
 s.Legs=left;s.Damage=damage;target:SetAttribute('Legs',left)
 -- Keep a just-hit spider still briefly so a short swing can finish a leg.
 s.NextMove=os.clock()+1.3;s.Moving=false;target:SetAttribute('Moving',false)
 if n>0 then player:SetAttribute('SpiderLegs',(player:GetAttribute('SpiderLegs') or 0)+n) end
 if left==0 then s.DeadUntil=os.clock()+Forest.CorpseSeconds;target:SetAttribute('Dead',true);target.CanQuery=false end
 return n>0 and ('+'..n..' Spider '..(n==1 and 'leg' or 'legs')) or 'Keep hitting to collect a leg.',true
end
function Service.Trade(player,action)
 if not Seasons.Open('Halloween') then return 'The Halloween event is closed.' end
 if not Access.Allowed(Progression.PlayerLevel(player),'Halloween') then return Access.Message('Halloween') end
 local map=forestMap();local man=map and map:FindFirstChild('ForestTrader')
 local root,h=alive(player)
 if not map or not man or not root or not h or h.Health<=0 or player:GetAttribute('ProfileReady')~=true or player:GetAttribute('Teleporting') or not Mining.Near(player,man,12) then return 'Visit the man by the forest gate.' end
 local legs=player:GetAttribute('SpiderLegs') or 0;local cost,coins,orbs,torches=Forest.Trade(action,legs)
 if cost<1 then return action=='Torch' and 'Bring me 10 spider legs for a torch.' or action=='Orb' and 'Bring me 30 spider legs for an orb.' or 'Bring me some spider legs.' end
 -- Exchanging legs frees more space than the single reward needs.
 local torchCount,torchWear=Rules.TorchRead(player)
 player:SetAttribute('SpiderLegs',legs-cost)
 if coins>0 then player.leaderstats.Cash.Value+=coins end
 if torches and torches>0 then Rules.TorchWrite(player,torchCount+torches,torchWear);require(script.Parent.TorchesService).Update(player) end
 if orbs>0 then player:SetAttribute('TeleportCrystals',(player:GetAttribute('TeleportCrystals') or 0)+orbs);require(script.Parent.DrinkTools).Deliver(player) end
 task.spawn(require(script.Parent.ProfileStore).Save,player,false)
 return torches and torches>0 and 'A fresh torch, as promised. Hold it to light your way, or use it to place it.' or orbs>0 and 'A teleport orb, as promised. It will take you home.' or ('Sold '..cost..' spider '..(cost==1 and 'leg' or 'legs')..' for ◉ '..coins..'.')
end
local function spawn(map,red,index)
 local target=Instance.new('Part');target.Name=red and 'Red spider' or 'Black spider';target.Size=red and Vector3.new(6,3,7) or Vector3.new(3.6,1.8,4.5)
 target.Anchored=true;target.Transparency=1;target.CanCollide=false;target.CanTouch=false;target.CanQuery=not red
 local at=Vector3.new(random:NextNumber(-60,60),red and 1.8 or 1,random:NextNumber(red and 110 or 48,220))
 at=(map:GetAttribute('ForestFrame') or CFrame.identity):PointToWorldSpace(at);target.CFrame=CFrame.new(at);target:SetAttribute('SpiderTarget',not red);target:SetAttribute('RedSpider',red);target:SetAttribute('Legs',8);target:SetAttribute('SpiderSeed',index);target.Parent=map
 spiders[target]={Red=red,Legs=8,Damage=0,NextMove=os.clock()+random:NextNumber(.2,2),Moving=false,Goal=at}
 return target
end
local function clear(map,from,to)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
 local delta=to-from;if delta.Magnitude<.001 then return true end
 local side=Vector3.new(-delta.Z,0,delta.X).Unit*2.3
 for _,offset in {Vector3.zero,side,-side} do if workspace:Raycast(from+offset,delta,params) then return false end end
 local floor=workspace:Raycast(to+Vector3.new(0,5,0),Vector3.new(0,-10,0),params)
 return floor and floor.Normal.Y>.65
end
function Service.Touch(player,target)
 if not Seasons.Open('Halloween') then return false end
 local s=spiders[target];if not s or not s.Red or not target.Parent then return false end
 local root,h=alive(player)
 if not root or not h or h.Health<=0 or player:GetAttribute('ProfileReady')~=true or player:GetAttribute('Teleporting') or localPoint(target.Parent,root.Position).Z<=42 or math.abs(root.Position.Y-target.Position.Y)>=4.5 then return false end
 local p=target.CFrame:PointToObjectSpace(root.Position)
 if math.abs(p.X)<3.5 and math.abs(p.Z)<4.3 and clear(workspace.MiningValley,target.Position,Vector3.new(root.Position.X,target.Position.Y,root.Position.Z)) then h.Health=0;return true end
 return false
end
function Service.Step(dt,now,roster)
 if not Seasons.Open('Halloween') then return end
 roster=roster or Players:GetPlayers()
 local map=forestMap();if not map then return end
 for target,s in spiders do
  if not target.Parent then spiders[target]=nil;continue end
  if s.DeadUntil then if now>=s.DeadUntil then spiders[target]=nil;target:Destroy();spawn(map,false,random:NextInteger(1,10000)) end;continue end
  local point=target.Position;local chased
  if s.Red then
   local best=50
   for _,player in roster do local root,h=alive(player)
    if root and h and h.Health>0 and player:GetAttribute('ProfileReady') and not player:GetAttribute('Teleporting') and not player:GetAttribute('StudioFlying') and localPoint(map,root.Position).Z>42 then
     local distance=(root.Position-point).Magnitude
     if distance<best and clear(map,point,Vector3.new(root.Position.X,point.Y,root.Position.Z)) then best=distance;chased=root;s.Goal=Vector3.new(root.Position.X,point.Y,root.Position.Z) end
    end
   end
  end
  local speed=s.Red and (chased and 12 or 2.5) or 10
  if chased then s.Moving=true
  elseif now>=s.NextMove then
   s.Moving=not s.Moving;s.NextMove=now+random:NextNumber(s.Moving and .65 or .5,s.Moving and 1.5 or 1.2)
   if s.Moving then local p=localPoint(map,point);s.Goal=(map:GetAttribute('ForestFrame') or CFrame.identity):PointToWorldSpace(Vector3.new(math.clamp(p.X+random:NextNumber(-22,22),-100,100),p.Y,math.clamp(p.Z+random:NextNumber(-22,22),s.Red and 55 or 43,265))) end
  end
  local delta=s.Goal-point
  if s.Moving and delta.Magnitude>.2 then
   local nextPoint=point+delta.Unit*math.min(speed*dt,delta.Magnitude)
   if clear(map,point,nextPoint) then target.CFrame=CFrame.lookAt(nextPoint,nextPoint+delta.Unit) else s.Moving=false;s.NextMove=now+.25 end
  end
  target:SetAttribute('Moving',s.Moving)
  if s.Red then for _,player in roster do Service.Touch(player,target) end end
 end
end
function Service.Start()
 if started then return end;local map=forestMap();if not map then return end;started=true
 for i=1,12 do spawn(map,false,i) end;spawn(map,true,99)
 local elapsed=0;Run.Heartbeat:Connect(function(dt)elapsed+=dt;if elapsed<.1 then return end;local step=math.min(elapsed,.2);elapsed=0;Service.Step(step,os.clock()) end)
end
return Service
