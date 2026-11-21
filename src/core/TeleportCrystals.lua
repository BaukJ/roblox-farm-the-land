local Config=require(game.ReplicatedStorage.Mining.Config)
-- Server owns crystal pickup, timing, consumption and the fixed village destination.
local Players=game:GetService("Players")
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Drinks=require(script.Parent.DrinkTools)
local Profiles=require(script.Parent.ProfileStore)
local Positions=require(script.Parent.PlayerPosition)
local Pickups=require(script.Parent.Pickups)
local Mining=require(script.Parent.MiningService)
local Crystal=require(script.Parent.CrystalModel)
local Service={}
local busy={}
local feedback=game.ReplicatedStorage.Mining.Feedback
function Service.Collect(player,pile)
 if not player:GetAttribute("ProfileReady") or not pile.Parent or pile:GetAttribute("Collected") or not pile:GetAttribute("TeleportCrystalPickup") then return false end
 if Rules.BagUsed(player)>=Progression.Capacity(player) or not Mining.Near(player,pile,4) then return false end
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if not humanoid or humanoid.Health<=0 then return false end
 pile:SetAttribute("Collected",true)
 player:SetAttribute("TeleportCrystals",(player:GetAttribute("TeleportCrystals") or 0)+1)
 pile:Destroy();feedback:FireClient(player,"Village teleport orb found! Equip it to return to the village.","ChestPickup")
 task.spawn(Profiles.Save,player,false);return true
end
function Service.Spawn()
 local map=workspace:FindFirstChild(Config.WorldName);local meadow=map and map:FindFirstChild(Config.OrbFloor,true)
 if not meadow then return end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
 local random=Random.new()
 for attempt=1,80 do
  local point=meadow.Position+Vector3.new(random:NextNumber(-125,125),0,random:NextNumber(-95,105))
  local hit=workspace:Raycast(point+Vector3.new(0,45,0),Vector3.new(0,-60,0),params)
  if hit and hit.Instance==meadow and hit.Material==Enum.Material.Grass then
   local pile=Instance.new("Part");pile.Name="Village teleport orb";pile.Size=Vector3.new(3,2,3);pile.CFrame=CFrame.new(hit.Position+Vector3.new(0,1,0));pile.Transparency=1;pile.Anchored=true;pile.CanCollide=false;pile.CanQuery=false
   local handle=Instance.new("Part");handle.Name="Crystal center";handle.CFrame=pile.CFrame;handle.Anchored=true;handle.CanCollide=false;handle.CanTouch=false;handle.CanQuery=false;handle.Parent=pile
   Crystal.Add(pile,handle,true)
   pile:SetAttribute("TeleportCrystalPickup",true);pile.Parent=map;Pickups.Bind(pile,Service.Collect);return pile
  end
 end
end
local function effect(player,phase,position)
 player:SetAttribute("TeleportFXPosition",position);player:SetAttribute("TeleportPhase",phase)
 player:SetAttribute("TeleportSequence",(player:GetAttribute("TeleportSequence") or 0)+1)
end
function Service.Use(player)
 if busy[player] or player:GetAttribute("Teleporting") then return "Your orb is already opening a way home." end
 if not player:GetAttribute("ProfileReady") or (player:GetAttribute("TeleportCrystals") or 0)<1 then return "You have no village teleport orbs." end
 if not Drinks.Equipped(player,"TeleportCrystalTool") then return "Equip a village teleport orb first." end
 local character=player.Character;local root=character and character:FindFirstChild("HumanoidRootPart");local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local map=workspace:FindFirstChild(Config.WorldName);local spawn=map and map:FindFirstChild(Config.OrbHome)
 if not root or not humanoid or humanoid.Health<=0 or not spawn or root.Anchored then return "The orb cannot open a portal just now." end
 local destination=Positions.Resolve(player,{X=spawn.Position.X,Y=spawn.Position.Y+3,Z=spawn.Position.Z,Yaw=0},humanoid,root)
 if not destination then return "The way home is blocked. Try again shortly." end
 local token={};busy[player]=token;player:SetAttribute("Teleporting",true)
 root.Anchored=true;effect(player,"Depart",root.Position)
 task.spawn(function()
  local began=os.clock()
  if workspace.StreamingEnabled then pcall(player.RequestStreamAroundAsync,player,destination,2) end
  task.wait(math.max(0,2-(os.clock()-began)))
  local valid=busy[player]==token and player.Parent and player:GetAttribute("ProfileReady") and player:GetAttribute("Teleporting") and player.Character==character and root.Parent and humanoid.Health>0 and (player:GetAttribute("TeleportCrystals") or 0)>0
  if valid then
   local safe=Positions.Resolve(player,{X=destination.X,Y=destination.Y,Z=destination.Z,Yaw=0},humanoid,root)
   if safe then
    Rules.SpendOrb(player)
    character:PivotTo(CFrame.new(safe));root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
    effect(player,"Arrive",safe);Positions.Forget(player)
   else valid=false end
  end
  if root.Parent then root.Anchored=false end
  if busy[player]==token then busy[player]=nil;player:SetAttribute("Teleporting",false) end
  if valid then Positions.Capture(player);Drinks.Deliver(player);task.spawn(Profiles.Save,player,false) end
 end)
 return "Your orb is opening a way home…"
end
function Service.Start()
 local elapsed=0
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  if #Players:GetPlayers()==0 then elapsed=0;return end
  elapsed+=dt;if elapsed>=1800 then elapsed-=1800;Service.Spawn() end
 end)
 Players.PlayerRemoving:Connect(function(player)busy[player]=nil end)
end
return Service
