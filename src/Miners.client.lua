local player=game.Players.LocalPlayer
local RunService=game:GetService("RunService")
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Audio=require(game.ReplicatedStorage.Mining.Audio)
local Model=require(game.ReplicatedStorage.Mining.MinerModel)
-- Owner-local geometry and positional audio. No other player's machines are created.
local placements=player:WaitForChild("Placements")
local folder=Instance.new("Folder");folder.Name="MyMinerVisuals";folder.Parent=workspace
local visuals={}
local function create(record,pad,build)
 local model=Instance.new("Model");model.Name=record.Name;model.Parent=folder;model:SetAttribute("Frame",build.Frame)
 Model.Populate(model,build)
 local drills={};local motor,piston
 for _,p in model:GetChildren() do
  local rest=p.CFrame;p.CFrame=pad.CFrame*rest;p.CanQuery=false
  if p:GetAttribute("Rotating") then table.insert(drills,{Part=p,Rest=rest,Center=p:GetAttribute("Spindle"),Color=p.Color,Tooth=p.Name=="Carbide cutter tooth"}) end
  if p.Name=="Engine block" then motor=p elseif p.Name=="Exhaust" then piston=p end
 end
 local fill=Instance.new("Part");fill.Name="CollectedOre";fill.Size=Vector3.new(1.35,.1,1.7);fill.Color=Config.Ores[pad:GetAttribute("OreType")].Color;fill.Material=Enum.Material.Slate
 fill.Anchored=true;fill.CanCollide=false;fill.CanTouch=false;fill.CanQuery=false;fill.Parent=model
 local board=Instance.new("BillboardGui");board.Name="MinerStatus";board.Size=UDim2.fromOffset(220,46);board.StudsOffset=Vector3.new(0,2.2,0);board.MaxDistance=26;board.Parent=motor
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundColor3=Color3.fromRGB(23,39,45);label.BackgroundTransparency=.18
 label.TextColor3=Color3.fromRGB(242,235,210);label.TextSize=13;label.Font=Enum.Font.GothamBold;label.TextWrapped=true;label.Parent=board;Instance.new("UICorner",label).CornerRadius=UDim.new(0,7)
 local dust=Instance.new("ParticleEmitter");dust.Name="Rock dust";dust.Color=ColorSequence.new(fill.Color);dust.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.12),NumberSequenceKeypoint.new(1,.4)})
 dust.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.4),NumberSequenceKeypoint.new(1,1)});dust.Lifetime=NumberRange.new(.2,.45);dust.Rate=10*Rules.HeadCount(build);dust.Speed=NumberRange.new(1,3);dust.SpreadAngle=Vector2.new(45,45);dust.Parent=drills[1].Part
 return {Model=model,Build=build.Key,Drills=drills,Piston=piston,PistonBase=piston.CFrame,Fill=fill,Label=label,Dust=dust,Hum=Audio.Miner(motor),Angle=0}
end
RunService.RenderStepped:Connect(function(dt)
 local map=workspace:FindFirstChild("MiningValley");local pads=map and map:FindFirstChild("MinerSpots");if not pads then return end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 for _,record in placements:GetChildren() do
  local pad=pads:FindFirstChild(record.Name);local build=Rules.Build(record:GetAttribute("Build"))
  if pad and build then
   local v=visuals[record.Name]
   if v and v.Build~=build.Key then v.Model:Destroy();visuals[record.Name]=nil;v=nil end
   if not v then v=create(record,pad,build);visuals[record.Name]=v end
   local stored=record:GetAttribute("Stored") or 0;local capacity=Config.Baskets[build.Basket].Capacity
   local durability=record:GetAttribute("HeadDurability") or Config.Heads[build.Head].Durability
   local fraction=durability/Config.Heads[build.Head].Durability
   local stage=durability<=0 and 3 or fraction<=.33 and 2 or fraction<=.66 and 1 or 0;v.Model:SetAttribute("WearStage",stage)
   local working=not pad:GetAttribute("RepairOnly") and durability>0 and stored<capacity and player:GetAttribute("ProfileReady")==true
   local distance=root and (root.Position-pad.Position).Magnitude or math.huge
   local nearby=distance<45
   if working and nearby then v.Angle+=dt*5*(4/Config.Engines[build.Engine].Interval) end
   for i,d in v.Drills do
    d.Part.Color=d.Color:Lerp(Color3.fromRGB(93,56,38),stage*.24)
    d.Part.Transparency=d.Tooth and (stage==3 or stage==2 and i%2==0) and 1 or 0
    local center=CFrame.new(d.Center,2.3,0)
    d.Part.CFrame=pad.CFrame*center*CFrame.Angles(0,0,v.Angle)*(center:Inverse()*d.Rest)
   end
   v.Piston.CFrame=v.PistonBase*CFrame.new(0,working and nearby and math.sin(v.Angle*2)*.05 or 0,0)
   v.Dust.Enabled=working and nearby
   local target=working and distance<30 and .48 or 0
   v.Hum.Volume+=(target-v.Hum.Volume)*math.min(1,dt*6)
   v.Hum.PlaybackSpeed=.65+.025*(table.find(Config.EngineOrder,build.Engine) or 1)
   if v.Hum.Volume>.005 then if not v.Hum.IsPlaying then v.Hum:Play() end elseif v.Hum.IsPlaying then v.Hum:Stop() end
   local height=math.max(.05,stored/capacity*(.9+(table.find(Config.BasketOrder,build.Basket) or 1)*.05))
   v.Fill.Size=Vector3.new(1.35,height,1.7);v.Fill.CFrame=pad.CFrame*CFrame.new(1.1,1.2+height/2,1.45);v.Fill.Transparency=stored==0 and 1 or 0
   v.Label.Text=(pad:GetAttribute("RepairOnly") and "Repair bay" or pad:GetAttribute("OreType").." "..stored.."/"..capacity).." • Drill "..math.floor(fraction*100).."%\n"..(durability<=0 and "BROKEN • needs wrench + ores" or pad:GetAttribute("RepairOnly") and "Open miner menu to repair" or working and (build.Frame=="F2" and "Twin drills • mines twice as fast" or "Drilling") or "Basket full • collect nearby")
  end
 end
 for id,v in visuals do if not placements:FindFirstChild(id) or not pads:FindFirstChild(id) then v.Model:Destroy();visuals[id]=nil end end
end)
