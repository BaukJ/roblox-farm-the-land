-- Run in the SERVER command bar during Studio Run (F8), with no real players.
-- Synthetic profiles use real Instances and actual service methods, not connections.
-- Never installed in the game/build. No DataStore, purchases, grants or live profiles.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsRunning(), "Studio Run only")
assert(#game.Players:GetPlayers()==0, "Use Run (F8), with no connected players")
assert(not workspace:FindFirstChild("LoadTestFixtures"), "A load test is already running")
local S=game.ServerScriptService
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Miners=require(S.MinersService)
local Mining=require(S.MiningService)
local Economy=require(S.Economy)
local Items=require(S.BagItems)
local Sprint=require(S.SprintService)
local Codec=require(S.ProfileCodec)
local Http=game:GetService("HttpService")
local Run=game:GetService("RunService")
local Stats=game:GetService("Stats")
local spots=workspace.MiningValley.MinerSpots:GetChildren()
table.sort(spots,function(a,b) return a.Name<b.Name end)
local root=Instance.new("Folder");root.Name="LoadTestFixtures";root.Parent=workspace
local allPlayers={}
local function folder(parent,name)
 local f=Instance.new("Folder");f.Name=name;f.Parent=parent;return f
end
local function value(parent,name,n)
 local v=Instance.new("IntValue");v.Name=name;v.Value=n;v.Parent=parent;return v
end
local wall=Instance.new("Part");wall.Name="LoadTestWall";wall.Anchored=true
wall.CanCollide=false;wall.CanTouch=false;wall.Transparency=1;wall.Size=Vector3.new(18,11,4)
wall.CFrame=CFrame.new(0,4,110);wall:SetAttribute("OreType","Clay");wall.Parent=root
local function playerFixture(i)
 local data=folder(root,"Synthetic"..i)
 local p={UserId=-i,Name=data.Name,Parent=root,_Data=data}
 function p:GetAttribute(k) return data:GetAttribute(k) end
 function p:SetAttribute(k,v) data:SetAttribute(k,v) end
 function p:FindFirstChild(k) return data:FindFirstChild(k) end
 for _,name in {"Inventory","Warehouse","Pickaxes","Miners","Placements","OwnedPickaxes","Shortcuts","leaderstats"} do p[name]=folder(data,name) end
 value(p.leaderstats,"Cash",1000000)
 for ore in pairs(Config.Ores) do value(p.Inventory,ore,0);value(p.Warehouse,ore,1000) end
 p:SetAttribute("ProfileReady",true);p:SetAttribute("XP",Progression.XPForLevel(100))
 for id,d in pairs(Config.Upgrades) do p:SetAttribute(id,d.MaxLevel) end
 p:SetAttribute("SecondBagLevel",-1)
 local c=Instance.new("Model");c.Name="SyntheticCharacter";c.Parent=data;p.Character=c
 local h=Instance.new("Humanoid");h.Parent=c
 local r=Instance.new("Part");r.Name="HumanoidRootPart";r.Anchored=true;r.CanCollide=false;r.CanTouch=false;r.Transparency=1;r.CFrame=wall.CFrame;r.Parent=c
 local kind=Config.PickaxeOrder[#Config.PickaxeOrder]
 local pick=folder(p.Pickaxes,"TestPickaxe");pick:SetAttribute("Kind",kind);pick:SetAttribute("Durability",Config.Pickaxes[kind].Durability)
 p:SetAttribute("EquippedPickaxeItem",pick.Name);p:SetAttribute("EquippedPickaxe",kind)
 local tool=Instance.new("Tool");tool.RequiresHandle=false;tool:SetAttribute("PickaxeId",kind);tool:SetAttribute("ItemId",pick.Name);tool.Parent=c
 -- Deliberately stronger than current level gates: every production pad must work,
 -- including endgame pads with heads currently locked above level 100.
 local head=Config.HeadOrder[#Config.HeadOrder]
 local key=head.."|"..Config.EngineOrder[#Config.EngineOrder].."|"..Config.BasketOrder[#Config.BasketOrder].."|F1"
 for _,spot in spots do
  local rec=folder(p.Placements,spot.Name)
  rec:SetAttribute("Build",key);rec:SetAttribute("ItemId","Test_"..spot.Name)
  rec:SetAttribute("Stored",0);rec:SetAttribute("Progress",0);rec:SetAttribute("HeadDurability",Config.Heads[head].Durability)
 end
 Sprint.Reset(p);Sprint.Request(p,true)
 return p
end
local function percentile(t,q)
 if #t==0 then return 0 end
 table.sort(t);return t[math.max(1,math.ceil(#t*q))]
end
local function summary(t)
 local sum=0;for _,v in t do sum+=v end
 return {n=#t,meanMs=#t>0 and sum/#t*1000 or 0,p95Ms=percentile(t,.95)*1000,p99Ms=percentile(t,.99)*1000,maxMs=percentile(t,1)*1000}
end
local activeHead=Config.Heads[Config.HeadOrder[#Config.HeadOrder]]
local interval=Config.Engines[Config.EngineOrder[#Config.EngineOrder]].Interval
local results={}
local hits,sales,repairs,captures=0,0,0,0
local function refresh(p,storm)
 -- Fixture maintenance deliberately excluded from measured service CPU time.
 -- Prevent baskets/wear/energy silently turning the workload idle in long tests.
 for _,rec in p.Placements:GetChildren() do
  rec:SetAttribute("Stored",0);rec:SetAttribute("HeadDurability",activeHead.Durability)
  if storm then rec:SetAttribute("Progress",interval-.1) end
 end
 for _,v in p.Inventory:GetChildren() do v.Value=0 end
 Sprint.Reset(p);Sprint.Request(p,true)
end
local function phase(count,mode,seconds)
 while #allPlayers>count do
  local p=table.remove(allPlayers);Sprint.Cleanup(p);Mining.Cleanup(p);p._Data:Destroy()
 end
 while #allPlayers<count do table.insert(allPlayers,playerFixture(#allPlayers+1)) end
 local times,minerTimes,actionTimes,frames,saveTimes={},{},{},{},{}
 local beforeHits,beforeSales,beforeRepairs=hits,sales,repairs
 local connection=Run.Heartbeat:Connect(function(dt) table.insert(frames,dt) end)
 local start=os.clock();local ticks=0;local memStart=Stats:GetTotalMemoryUsageMb()
 while os.clock()-start<seconds do
  ticks+=1
  for i=1,count do refresh(allPlayers[i],mode=="storm") end
  local t=os.clock()
  debug.profilebegin("LoadTest.Miners")
  for i=1,count do Miners.Tick(allPlayers[i],.2) end
  debug.profileend()
  local m=os.clock();table.insert(minerTimes,m-t)
  debug.profilebegin("LoadTest.Actions")
  for i=1,count do
   local p=allPlayers[i]
   -- Two sprint steps per miner tick preserves the service's 10 Hz workload.
   Sprint.Step(p,.1);Sprint.Step(p,.1)
   if mode~="miners" and (ticks+i)%2==0 then
    p.Character.HumanoidRootPart.CFrame=wall.CFrame
    local _,ok=Mining.Mine(p,wall)
    if ok then Sprint.SpendMining(p,Config.Pickaxes[Config.PickaxeOrder[#Config.PickaxeOrder]].Strength);Items.Wear(p,2);hits+=1 end
   end
   if mode~="miners" and ticks%5==0 then
    p.Inventory.Clay.Value=10
    Mining.Sell(p,wall,{Clay=5},"Bag");sales+=1
    Economy.Transfer(p,"Clay",5);Economy.Transfer(p,"Clay",-1)
    if i%5==0 then
     local spot=spots[1];p.Character.HumanoidRootPart.CFrame=spot.CFrame
     local rec=p.Placements[spot.Name];rec:SetAttribute("HeadDurability",activeHead.Durability-100)
     Miners.Repair(p,spot.Name);repairs+=1
    end
   end
  end
  debug.profileend()
  local finish=os.clock();table.insert(actionTimes,finish-m);table.insert(times,finish-t)
  -- Synchronized save-capture/JSON burst, more severe than staggered capture.
  -- Does not call ProfileStore/DataStore; cloud latency/budgets are untested.
  if mode~="miners" and ticks%25==0 then
   local saveStart=os.clock()
   for i=1,count do Http:JSONEncode(Codec.Capture(allPlayers[i]));captures+=1 end
   table.insert(saveTimes,os.clock()-saveStart)
  end
  task.wait(math.max(0,.2-(os.clock()-t)))
 end
 connection:Disconnect()
 local out={players=count,mode=mode,seconds=os.clock()-start,spotsPerPlayer=#spots,placements=count*#spots,ticks=ticks,
  service=summary(times),miners=summary(minerTimes),actions=summary(actionTimes),heartbeat=summary(frames),saveBurst=summary(saveTimes),
  memoryStartMB=memStart,memoryEndMB=Stats:GetTotalMemoryUsageMb(),hits=hits-beforeHits,sales=sales-beforeSales,repairs=repairs-beforeRepairs}
 table.insert(results,out);print("LOAD_RESULT "..Http:JSONEncode(out))
end
task.spawn(function()
 local ok,err=xpcall(function()
  local producing=0;for _,spot in spots do if not spot:GetAttribute("RepairOnly") then producing+=1 end end
  print("LOAD_BEGIN "..Http:JSONEncode({spots=#spots,producing=producing,head=Config.HeadOrder[#Config.HeadOrder],interval=interval,connectedPlayers=0}))
  phase(0,"baseline",8)
  for _,n in {10,25,50,75,100,150,200} do phase(n,"mixed",12) end
  phase(50,"storm",20)
  phase(50,"mixed",60)
  assert(hits>0 and sales>0 and repairs>0 and captures>0,"Mixed actions did not execute")
 end,debug.traceback)
 for _,p in allPlayers do Sprint.Cleanup(p);Mining.Cleanup(p) end
 root:Destroy();table.clear(allPlayers)
 _G.MiningLoadResults=results
 print("LOAD_DONE "..Http:JSONEncode({ok=ok,error=not ok and err or nil,hits=hits,sales=sales,repairs=repairs,captures=captures,fixturesRemoved=not workspace:FindFirstChild("LoadTestFixtures")}))
 if not ok then warn(err) end
end)
