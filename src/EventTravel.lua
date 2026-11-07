-- All gate detection/destination choices are server-owned. Teleport data grants nothing.
local Players=game:GetService('Players');local Run=game:GetService('RunService');local Teleports=game:GetService('TeleportService')
local Config=require(script.Parent.EventConfig);local Profiles=require(script.Parent.ProfileStore);local Positions=require(script.Parent.PlayerPosition)
local Progression=require(game.ReplicatedStorage.Mining.Progression);local Access=require(game.ReplicatedStorage.Mining.AccessRules)
local Seasons=require(script.Parent.SeasonalService)
local Service={};local states={};local joined={};local started=false
local function mapAndGate()
 local map=workspace:FindFirstChild('MiningValley');return map,map and map:FindFirstChild('Halloween gate',true)
end
function Service.Handoff(player)
 local ok,data=pcall(player.GetJoinData,player);local source=ok and data and data.SourcePlaceId
 return source~=nil and source>0 and (source==Config.VillagePlaceId or Config.ForestPlaceId>0 and source==Config.ForestPlaceId)
end
function Service.Arrive(player,character,human,root)
 local map,gate=mapAndGate();if not map or not gate or map:GetAttribute('EventWorld') then return end
 local ok,data=pcall(player.GetJoinData,player)
 if not ok or not data or Config.ForestPlaceId<=0 or data.SourcePlaceId~=Config.ForestPlaceId or player:GetAttribute('EventArrivalDone') then return end
 player:SetAttribute('EventArrivalDone',true)
 local frame=gate:GetAttribute('ArrivalFrame');local p=frame.Position
 local at,yaw=Positions.Resolve(player,{X=p.X,Y=p.Y,Z=p.Z,Yaw=math.atan2(-frame.LookVector.X,-frame.LookVector.Z)},human,root)
 if at and character==player.Character and human.Health>0 then character:PivotTo(CFrame.new(at)*CFrame.Angles(0,yaw,0));root.AssemblyLinearVelocity=Vector3.zero;Positions.Capture(player) end
end
local function message(player,text)if player.Parent then game.ReplicatedStorage.Mining.Feedback:FireClient(player,text) end end
local function failed(player)
 local state=states[player];if not state or not state.Pending then return end
 state.Pending=false
 if state.OrbRefund then
  for a,n in state.OrbRefund do player:SetAttribute(a,(player:GetAttribute(a) or 0)+n) end
  state.OrbRefund=nil;task.spawn(Profiles.Save,player,false)
 end
 if state.Root and state.Root.Parent then state.Root.Anchored=state.Anchored end
 player:SetAttribute('Teleporting',false);message(player,'The gate could not open. Step back and try again.')
end
local function depart(player,destination,orb)
 local c=player.Character;local root=c and c:FindFirstChild('HumanoidRootPart');if not root then return end
 local state={Pending=true,Root=root,Anchored=root.Anchored,Destination=destination};states[player]=state
 if orb then
  local rules=require(game.ReplicatedStorage.Mining.Rules);local before={}
  for _,a in {'TeleportCrystals','TeleportOrbOneCharge','TeleportOrbTwoCharges'} do before[a]=player:GetAttribute(a) or 0 end
  if not rules.SpendOrb(player) then states[player]=nil;return end
  state.OrbRefund={};for a,n in before do state.OrbRefund[a]=n-(player:GetAttribute(a) or 0) end
 end
 player:SetAttribute('Teleporting',true);require(script.Parent.MiningController).Stop(player);root.Anchored=true
 task.spawn(function()
  if not Profiles.Save(player,false) or not player.Parent or player.Character~=c then failed(player);return end
  local options=Instance.new('TeleportOptions');options:SetTeleportData({SeasonalGate=true})
  local ok=pcall(Teleports.TeleportAsync,Teleports,destination,{player},options)
  if not ok then failed(player) end
 end)
end
function Service.UseOrb(player)
 if player:GetAttribute('ProfileReady')~=true or player:GetAttribute('Teleporting') then return 'The orb cannot open a portal just now.' end
 local c=player.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local root=c and c:FindFirstChild('HumanoidRootPart')
 if not h or h.Health<=0 or not root or root.Anchored or not require(script.Parent.DrinkTools).Equipped(player,'TeleportCrystalTool') or (player:GetAttribute('TeleportCrystals') or 0)<1 then return 'Equip a village teleport orb first.' end
 if Run:IsStudio() then return 'Your orb returns to the village in the published game.' end
 depart(player,Config.VillagePlaceId,true)
 return 'Your orb is opening a way home…'
end
-- Seasonal gates inside the main place move the existing character; no cross-place handoff.
function Service.LocalStep(player,now,map,forest)
 local c=player.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local root=c and c:FindFirstChild('HumanoidRootPart')
 if not h or h.Health<=0 or not root or player:GetAttribute('ProfileReady')~=true then return end
 local active=states[player];if active and (active.Pending or now<(active.Until or 0)) then return end
 if h.Sit or root.Anchored or h.FloorMaterial==Enum.Material.Air or player:GetAttribute('Teleporting') then return end
 local village=map:FindFirstChild('Seasonal event path');local villageGate=village and village:FindFirstChild('Halloween gate');local forestGate=forest:FindFirstChild('Halloween gate')
 if not villageGate or not forestGate then return end
 for _,pair in {{villageGate,forestGate},{forestGate,villageGate}} do
  local frame=pair[1]:GetAttribute('GateFrame');local at=frame:PointToObjectSpace(root.Position)
  if Vector3.new(at.X,0,at.Z).Magnitude>Config.TriggerDistance or math.abs(at.Y)>7 then continue end
  local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
  if workspace:Raycast(root.Position,frame.Position+Vector3.new(0,3,0)-root.Position,params) then return end
  local landing=pair[2]:GetAttribute('ArrivalFrame');local p=landing.Position;local yaw=math.atan2(-landing.LookVector.X,-landing.LookVector.Z)
  local point=Positions.Resolve(player,{X=p.X,Y=p.Y,Z=p.Z,Yaw=yaw},h,root);if not point then return end
  local state={Pending=true,Until=now+3};states[player]=state
  local anchored=root.Anchored;root.Anchored=true;player:SetAttribute('Teleporting',true);player:SetAttribute('GateCrossing',true);require(script.Parent.MiningController).Stop(player)
  task.spawn(function()
   task.wait(.2)
   if workspace.StreamingEnabled then pcall(player.RequestStreamAroundAsync,player,point,3) end
   if player.Parent and player:GetAttribute('ProfileReady')==true and player.Character==c and root.Parent and h.Health>0 then
    local safe=Positions.Resolve(player,{X=point.X,Y=point.Y,Z=point.Z,Yaw=yaw},h,root)
    if safe then c:PivotTo(CFrame.new(safe)*CFrame.Angles(0,yaw,0));root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero end
   end
   if root.Parent then root.Anchored=anchored end
   player:SetAttribute('Teleporting',false);player:SetAttribute('GateCrossing',false);state.Pending=false;Positions.Capture(player)
  end)
  return
 end
end
function Service.Step(player,now)
 local map,gate=mapAndGate();if not Config.Enabled or not map then return end
 local forest=map:FindFirstChild('Halloween forest') or Seasons.Forest();if forest then
  if not Service.ForestAccess(player,now,forest) then return end
  if not forest:GetAttribute('WalkThrough') then Service.LocalStep(player,now,map,forest) end;return
 end
 if not gate or not Seasons.Open('Halloween') and not map:GetAttribute('EventWorld') then return end
 joined[player]=joined[player] or now
 local c=player.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local root=c and c:FindFirstChild('HumanoidRootPart')
 if not root or not h or h.Health<=0 then return end
 local frame=gate:GetAttribute('GateFrame');local at=frame:PointToObjectSpace(root.Position)
 local distance=Vector3.new(at.X,0,at.Z).Magnitude
 local state=states[player]
 if distance>12 and state and not state.Pending then states[player]=nil;state=nil end
 if state or now-joined[player]<Config.ArrivalGrace or distance>Config.TriggerDistance or math.abs(at.Y)>7 or h.Sit or h.FloorMaterial==Enum.Material.Air or player:GetAttribute('Teleporting') or player:GetAttribute('ProfileReady')~=true then return end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
 if workspace:Raycast(root.Position,frame.Position+Vector3.new(0,3,0)-root.Position,params) then return end
 local destination=map:GetAttribute('EventWorld') and Config.VillagePlaceId or Config.ForestPlaceId
 states[player]={Pending=false}
 if not map:GetAttribute('EventWorld') and not Access.Allowed(Progression.PlayerLevel(player),'Halloween') then
  game.ReplicatedStorage.Mining.Feedback:FireClient(player,Access.Message('Halloween'),'LevelLocked','Halloween');return
 end
 if destination<=0 then message(player,'The Halloween gate is getting ready. Come back soon.');return end
 if Run:IsStudio() then message(player,'The gate is ready. Travel opens in the published game.');return end
 depart(player,destination,false)
end
-- The continuous entrance has no shared collision wall: only under-level players
-- are returned to the village side, including saved positions inside the forest.
function Service.ForestAccess(player,now,forest)
 if player:GetAttribute('ProfileReady')~=true then return false end
 local open=Seasons.Open('Halloween')
 if open and Access.Allowed(Progression.PlayerLevel(player),'Halloween') then return true end
 local c=player.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local root=c and c:FindFirstChild('HumanoidRootPart')
 local frame=forest:GetAttribute('ForestFrame');if not root or not h or h.Health<=0 or not frame then return false end
 local at=frame:PointToObjectSpace(root.Position)
 if math.abs(at.X)>120 or at.Z< -3 or at.Z>280 then return false end
 local p=frame:PointToWorldSpace(Vector3.new(math.clamp(at.X,-5,5),3,-8))
 local safe,yaw=Positions.Resolve(player,{X=p.X,Y=p.Y,Z=p.Z,Yaw=math.atan2(frame.LookVector.X,frame.LookVector.Z)},h,root)
 if not safe then safe=Vector3.new(0,4,110);yaw=0 end
 h.Sit=false;c:PivotTo(CFrame.new(safe)*CFrame.Angles(0,yaw,0));root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
 require(script.Parent.MiningController).Stop(player);Positions.Capture(player)
 local state=states[player]
 if not state or now>=(state.LockUntil or 0) then
  states[player]={LockUntil=now+3}
  if open then game.ReplicatedStorage.Mining.Feedback:FireClient(player,Access.Message('Halloween'),'LevelLocked','Halloween')
  else message(player,'The Halloween event is closed.') end
 end
 return false
end
function Service.Start()
 if started then return end;started=true
 Teleports.TeleportInitFailed:Connect(function(player,_,_,placeId) local state=states[player];if state and state.Destination==placeId then failed(player) end end)
 Players.PlayerRemoving:Connect(function(p)states[p]=nil;joined[p]=nil end)
 local elapsed=0;Run.Heartbeat:Connect(function(dt)elapsed+=dt;if elapsed<.2 then return end;elapsed=0;for _,p in Players:GetPlayers() do Service.Step(p,os.clock()) end end)
end
return Service
