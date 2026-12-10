local ChecklistService = require(script.Parent.ChecklistService)
local Config=require(game.ReplicatedStorage.Mining.Config)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Sprint={}
local states={}
local E=Config.Energy
local function lowEnergy(player,energy)
 if not player:GetAttribute("ProfileReady") then return end
 local step=player:GetAttribute("EnergyChecklistStep") or 0
 if energy<5 and step==0 then
  player:SetAttribute("EnergyChecklistStep",1)
  player:SetAttribute("EnergyTipTriggered",true)
 elseif energy>=100 and step==3 then
  player:SetAttribute("EnergyChecklistStep",4)
 end
end
function Sprint.EatBread(player)
 if not Config.Features.Energy then return false end
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if not player:GetAttribute("ProfileReady") or not h or h.Health<=0 or (player:GetAttribute("BreadUntil") or 0)>os.time() or (player:GetAttribute("CakeUntil") or 0)>os.time() then return false end
 player:SetAttribute("BreadUntil",os.time()+Config.Bread.Duration)
 player:SetAttribute("QuestBread",(player:GetAttribute("QuestBread") or 0)+1);return true
end
function Sprint.EatCake(player)
 if not Config.Features.Cake or not Config.FarmCake or not Config.Features.Energy then return false end
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if not player:GetAttribute("ProfileReady") or not h or h.Health<=0 or (player:GetAttribute("BreadUntil") or 0)>os.time() or (player:GetAttribute("CakeUntil") or 0)>os.time() then return false end
 player:SetAttribute("CakeUntil",os.time()+Config.FarmCake.Duration)
 return true
end
function Sprint.ClearTemporaryBoosts(player)
 local now=os.time()
 local changed=false
 for _,name in {"BreadUntil","CakeUntil"} do
  if (player:GetAttribute(name) or 0)>now then
   player:SetAttribute(name,0)
   changed=true
  end
 end
 if Config.Features.Crops and (player:GetAttribute("SuperBoostUntil") or 0)>now then
  player:SetAttribute("SuperBoostUntil",0)
  changed=true
 end
 return changed
end
function Sprint.Balance(player)
 local s=states[player]
 return s and s.Energy or player:GetAttribute("Energy") or Progression.MaxEnergy(player),s and s.Exhausted or false
end
function Sprint.Reset(player,energy,exhausted)
 if not Config.Features.Energy then
  states[player]={Wanted=false}
  player:SetAttribute("SprintResetSequence",(player:GetAttribute("SprintResetSequence") or 0)+1)
  for _,name in {"Energy","MaxEnergy","EnergyExhausted","RestRecoveryMultiplier"} do player:SetAttribute(name,nil) end
  player:SetAttribute("Resting",false)
  player:SetAttribute("Sprinting",false)
  local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
  if h then h.WalkSpeed=Progression.WalkSpeed(player) end
  return
 end
 local maximum=Progression.MaxEnergy(player)
 energy=typeof(energy)=="number" and energy==energy and energy>=0 and energy<=1e9 and energy or maximum
 states[player]={Energy=energy,Wanted=false,Exhausted=energy==0 or exhausted==true and energy<20,LastDrain=-math.huge,Maximum=maximum}
 player:SetAttribute("SprintResetSequence",(player:GetAttribute("SprintResetSequence") or 0)+1)
 player:SetAttribute("Resting",false); player:SetAttribute("Energy",math.floor(energy*10+.5)/10); player:SetAttribute("MaxEnergy",maximum); player:SetAttribute("Sprinting",false)
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed=Progression.WalkSpeed(player) end
end
function Sprint.Request(player,wanted)
 if typeof(wanted)~="boolean" or not player:GetAttribute("ProfileReady") then return end
 local s=states[player]; if not s then Sprint.Reset(player); s=states[player] end
 if wanted and Progression.Level(player,"Run")==0 then return end
 if wanted and s.Exhausted and not ((player:GetAttribute("AutoRun") or 0)>0 and player:GetAttribute("AutoRunEnabled")==true) then return end
 s.Wanted=wanted
end
function Sprint.Step(player,dt)
 local s=states[player]; if not s then return end
 local character=player.Character; local h=character and character:FindFirstChildOfClass("Humanoid"); local root=character and character:FindFirstChild("HumanoidRootPart")
 if not h or not root or h.Health<=0 then s.Wanted=false;s.BenchSeat=nil; return end
 -- Continuous mountain barriers are primary containment; this also recovers a physics fall.
 local bounds=Config.MapBounds
 local winter=workspace:FindFirstChild(Config.WorldName);winter=winter and winter:FindFirstChild("Christmas valley")
 local winterFrame=winter and winter:GetAttribute("SeasonFrame");local w=winterFrame and winterFrame:PointToObjectSpace(root.Position)
 local inWinter=w and w.X>=(winter:GetAttribute('SeasonMinX') or -180) and w.X<=(winter:GetAttribute('SeasonMaxX') or 180) and w.Z>=0 and w.Z<=380 and w.Y>=-5 and w.Y<=100
 if not inWinter and not (player:GetAttribute("StudioFlying")==true and (game:GetService("RunService"):IsStudio() or Config.AdminUserIds[player.UserId]==true)) and (root.Position.Y<bounds.MinY or root.Position.X<bounds.MinX or root.Position.X>bounds.MaxX or root.Position.Z<bounds.MinZ or root.Position.Z>bounds.MaxZ) then
  root.CFrame=CFrame.new(0,4,110); root.AssemblyLinearVelocity=Vector3.zero
  if not ((player:GetAttribute("AutoRun") or 0)>0 and player:GetAttribute("AutoRunEnabled")==true) then s.Wanted=false end
 end
  if player:GetAttribute("StudioFlying")==true and (game:GetService("RunService"):IsStudio() or Config.AdminUserIds[player.UserId]==true) then
  s.Wanted=false;player:SetAttribute("Sprinting",false);player:SetAttribute("Resting",false);return
 end
 local seat=h.SeatPart
 local map=workspace:FindFirstChild(Config.WorldName)
 local resting=seat~=nil and seat:IsA("Seat") and seat:GetAttribute("EnergyRestBench")==true and map~=nil and seat:IsDescendantOf(map)
 player:SetAttribute("Resting",resting)
 local occupied=resting and seat.Occupant==h and player:GetAttribute("ProfileReady")==true
 if not Config.Features.Energy then
  if occupied and s.BenchSeat~=seat then
   player:SetAttribute("QuestBenchRecovered",(player:GetAttribute("QuestBenchRecovered") or 0)+1)
  end
  s.BenchSeat=occupied and seat or nil
  local running=Progression.Level(player,"Run")>0 and not h.Sit and s.Wanted and player:GetAttribute("ProfileReady")==true
  h.WalkSpeed=running and Progression.RunSpeed(player) or Progression.WalkSpeed(player)
  player:SetAttribute("Sprinting",running)
  return
 end
 if occupied and seat:GetAttribute("BenchShopAccess")~=false and s.BenchSeat~=seat then
  local visits=math.min(3,(player:GetAttribute("BenchVisits") or 0)+1);player:SetAttribute("BenchVisits",visits)
  if visits>=3 then player:SetAttribute("BenchBrowseTipTriggered",true) end
 end
 if occupied then ChecklistService.Record(player,"Bench") end
 s.BenchSeat=occupied and seat or nil
 -- Sitting pauses running without clearing the selected running mode.
 local maximum=Progression.MaxEnergy(player)
 -- Losing a crown removes only its capacity, without refilling energy or deleting admin bonuses.
 if s.Maximum and maximum<s.Maximum then s.Energy=s.Energy>s.Maximum and s.Energy-(s.Maximum-maximum) or math.min(s.Energy,maximum) end
 s.Maximum=maximum;player:SetAttribute("MaxEnergy",maximum)
 local previousEnergy=s.Energy
 local benchRecovery=resting and seat:GetAttribute("EnergyRecoveryMultiplier")
 if type(benchRecovery)~="number" then benchRecovery=E.BenchRegenMultiplier end
 player:SetAttribute("RestRecoveryMultiplier",resting and benchRecovery or 1)
 local running=Progression.Level(player,"Run")>0 and not h.Sit and s.Wanted and not s.Exhausted and s.Energy>0 and player:GetAttribute("ProfileReady")==true
 local velocity=root.AssemblyLinearVelocity
 local moving=Vector3.new(velocity.X,0,velocity.Z).Magnitude>1
 if running and moving then
  s.Energy=math.max(0,s.Energy-E.Drain*dt); s.LastDrain=os.clock()
  if s.Energy==0 then s.Exhausted=true; if not ((player:GetAttribute("AutoRun") or 0)>0 and player:GetAttribute("AutoRunEnabled")==true) then s.Wanted=false end; running=false end
 elseif s.Energy<maximum and os.clock()-s.LastDrain>=E.RegenDelay then
  local foodMultiplier=1
  if (player:GetAttribute("CakeUntil") or 0)>os.time() and Config.Features.Cake and Config.FarmCake then foodMultiplier=Config.FarmCake.RecoveryMultiplier
  elseif (player:GetAttribute("BreadUntil") or 0)>os.time() then foodMultiplier=Config.Bread.RecoveryMultiplier end
  s.Energy=math.min(maximum,s.Energy+Progression.Recovery(player)*(resting and benchRecovery or 1)*foodMultiplier*dt)
 end
 if resting and seat.Occupant==h and previousEnergy<maximum and s.Energy>=maximum then player:SetAttribute("QuestBenchRecovered",(player:GetAttribute("QuestBenchRecovered") or 0)+1) end
 if s.Exhausted and s.Energy>=20 then s.Exhausted=false end
 local speed=running and Progression.RunSpeed(player) or Progression.WalkSpeed(player)
 -- The cart still uses the progression speed. Its handle can swing faster on tight turns.
 h.WalkSpeed=player:GetAttribute("PushingMinecart")==true and math.max(speed,15) or speed
 lowEnergy(player,s.Energy)
 player:SetAttribute("Sprinting",running); player:SetAttribute("Energy",math.floor(s.Energy*10+.5)/10)
end
-- Exact server balance, not the rounded HUD attribute, decides whether a hit can start/finish.
function Sprint.CanMine(player,strength)
 if not Config.Features.Energy then return false end
 local s=states[player];if not s then Sprint.Reset(player);s=states[player] end
 return typeof(strength)=="number" and strength>0 and s.Energy>=strength
end
-- Only completed, server-validated swings spend energy. Interrupted swings are free.
function Sprint.SpendMining(player,strength)
 if not Config.Features.Energy then return end
 local s=states[player]; if not s then Sprint.Reset(player); s=states[player] end
 s.Energy=math.max(0,s.Energy-strength); s.LastDrain=os.clock();lowEnergy(player,s.Energy)
 if s.Energy==0 then
  s.Exhausted=true; if not ((player:GetAttribute("AutoRun") or 0)>0 and player:GetAttribute("AutoRunEnabled")==true) then s.Wanted=false end
  local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
  if h then h.WalkSpeed=Progression.WalkSpeed(player) end
  player:SetAttribute("Sprinting",false)
 end
 player:SetAttribute("Energy",math.floor(s.Energy*10+.5)/10)
end
function Sprint.Cleanup(player) states[player]=nil end
function Sprint.Drink(player,amount)
 if not Config.Features.Energy then return false end
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local s=states[player]
 if not s or not humanoid or humanoid.Health<=0 or not player:GetAttribute("ProfileReady") then return false end
 local maximum=Progression.MaxEnergy(player)
 if s.Energy>=maximum then return false end
 s.Energy=math.min(maximum,s.Energy+amount)
 if s.Energy>=20 then s.Exhausted=false end
 player:SetAttribute("Energy",math.floor(s.Energy*10+.5)/10)
 return true
end
function Sprint.AddEnergy(player,amount)
 if not Config.Features.Energy then return end
 local s=states[player]
 if not s then Sprint.Reset(player); s=states[player] end
 s.Energy+=amount; s.Exhausted=false
 player:SetAttribute("Energy",math.floor(s.Energy*10+.5)/10)
end
function Sprint.Start()
 local elapsed=0
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  elapsed+=dt; if elapsed<.1 then return end
  local step=math.min(elapsed,.5); elapsed=0
  for _,player in ipairs(game.Players:GetPlayers()) do Sprint.Step(player,step) end
 end)
 game.ReplicatedStorage.Mining.SprintRequest.OnServerEvent:Connect(Sprint.Request)
end
return Sprint
