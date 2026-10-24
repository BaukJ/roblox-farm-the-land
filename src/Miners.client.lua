local player=game.Players.LocalPlayer
local RunService=game:GetService("RunService")
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Audio=require(game.ReplicatedStorage.Mining.Audio)
-- Read only LocalPlayer placements: other players never receive miner visuals or hums here.
local placements=player:WaitForChild("Placements")
local folder=Instance.new("Folder"); folder.Name="MyMinerVisuals"; folder.Parent=workspace
local visuals={}
local function create(record,pad,build)
 local model=Instance.new("Model"); model.Name=record.Name; model:SetAttribute("Frame",build.Frame); model.Parent=folder
 local frame=pad.CFrame
 local headColor=Config.Pickaxes[Config.PickaxeOrder[Config.Heads[build.Head].Strength-1]].Color
 local function part(name,size,offset,color,material)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=frame*CFrame.new(offset); p.Color=color; p.Material=material or Enum.Material.Metal
  p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Parent=model; return p
 end
 part("Steel chassis",Vector3.new(4,.4,4.4),Vector3.new(0,.5,.2),Color3.fromRGB(57,75,81))
 for _,x in ipairs({-1.7,1.7}) do
  part("Crawler tread",Vector3.new(.7,.7,3.9),Vector3.new(x,.65,.4),Color3.fromRGB(44,48,47),Enum.Material.DiamondPlate)
  for z=-1,2 do part("Track cleat",Vector3.new(.85,.16,.2),Vector3.new(x,1.05,z),Color3.fromRGB(101,108,104)) end
 end
 part("Drill support",Vector3.new(.8,2.2,.8),Vector3.new(0,1.6,-1),Color3.fromRGB(93,111,115))
 local motor=part("Engine casing",Vector3.new(2,1.6,2),Vector3.new(0,1.6,.25),Color3.fromRGB(63,113,124))
 for i=1,5 do part("Cooling fins",Vector3.new(2.15,.12,1.8),Vector3.new(0,1+i*.23,.25),Color3.fromRGB(44,66,72)) end
 part("Fuel tank",Vector3.new(1.1,.8,1.4),Vector3.new(-1,1.6,1.9),Color3.fromRGB(175,137,67))
 local piston=part("Exhaust",Vector3.new(.3,1.5,.3),Vector3.new(-.7,2.7,.6),Color3.fromRGB(66,71,72))
 part("Exhaust cap",Vector3.new(.6,.16,.6),Vector3.new(-.7,3.5,.6),Color3.fromRGB(43,48,48))
 local drills={}
 for i,spec in ipairs({{1.3,2.2,-2.9},{1,.6,-3.45},{.65,.45,-3.75},{.32,.22,-3.94}}) do
  local drill=part("Drill cutter "..i,Vector3.new(spec[2],spec[1],spec[1]),Vector3.new(0,2.32,spec[3]),headColor)
  drill.Shape=Enum.PartType.Cylinder; drill.CFrame*=CFrame.Angles(0,math.pi/2,0)
  table.insert(drills,{Part=drill,Rest=drill.CFrame})
 end
 for i=1,6 do
  local angle=i*math.pi/3
  local tooth=part("Cutter tooth",Vector3.new(.22,.22,.45),Vector3.new(math.sin(angle)*.57,2.32+math.cos(angle)*.57,-3.2),Color3.fromRGB(208,210,194))
  table.insert(drills,{Part=tooth,Rest=tooth.CFrame,Tooth=true})
 end
 part("Basket base",Vector3.new(1.7,.2,1.8),Vector3.new(1,1.1,1.65),Color3.fromRGB(151,112,61),Enum.Material.WoodPlanks)
 for _,x in ipairs({.2,1.8}) do part("Basket wall",Vector3.new(.12,1.1,1.8),Vector3.new(x,1.7,1.65),Color3.fromRGB(151,112,61),Enum.Material.WoodPlanks) end
 for _,z in ipairs({.8,2.5}) do part("Basket wall",Vector3.new(1.7,1.1,.12),Vector3.new(1,1.7,z),Color3.fromRGB(151,112,61),Enum.Material.WoodPlanks) end
 local fill=part("CollectedOre",Vector3.new(1.4,.1,1.4),Vector3.new(1,1.25,1.65),Config.Ores[pad:GetAttribute("OreType")].Color,Enum.Material.Slate)
 local board=Instance.new("BillboardGui"); board.Size=UDim2.fromOffset(210,44); board.StudsOffset=Vector3.new(0,2.2,0); board.MaxDistance=28; board.Parent=motor
 local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundColor3=Color3.fromRGB(28,41,43); label.BackgroundTransparency=.2
 label.TextColor3=Color3.fromRGB(242,235,210); label.TextSize=13; label.Font=Enum.Font.GothamBold; label.TextWrapped=true; label.Parent=board
 local dust=Instance.new("ParticleEmitter"); dust.Name="Rock dust"; dust.Color=ColorSequence.new(Config.Ores[pad:GetAttribute("OreType")].Color); dust.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.14),NumberSequenceKeypoint.new(1,.5)})
 dust.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(1,1)}); dust.Lifetime=NumberRange.new(.2,.5); dust.Rate=10; dust.Speed=NumberRange.new(1,3); dust.SpreadAngle=Vector2.new(45,45); dust.Parent=drills[#drills-6].Part
 local cracks={}
 for i=1,5 do
  local crack=part("Drill damage crack",Vector3.new(.1,.65,.07),Vector3.new(-.45+i*.15,2.2,-4.06),Color3.fromRGB(28,27,25))
  crack.CFrame*=CFrame.Angles(0,0,i%2==0 and .6 or -.55);crack.Transparency=1;table.insert(cracks,crack)
 end
 return {Hum=Audio.Miner(motor),Model=model,Drills=drills,Cracks=cracks,HeadColor=headColor,Piston=piston,PistonBase=piston.CFrame,Fill=fill,Frame=frame,Label=label,Build=build.Key,Dust=dust,Angle=0}
end
RunService.RenderStepped:Connect(function(dt)
 local map=workspace:FindFirstChild("MiningValley"); if not map or not map:FindFirstChild("MinerSpots") then return end
 for _,record in ipairs(placements:GetChildren()) do
  local pad=map.MinerSpots:FindFirstChild(record.Name); local build=Rules.Build(record:GetAttribute("Build"))
  if pad and build then
   local visual=visuals[record.Name]
   if visual and visual.Build~=build.Key then visual.Model:Destroy(); visuals[record.Name]=nil; visual=nil end
   if not visual then visual=create(record,pad,build); visuals[record.Name]=visual end
   local stored=record:GetAttribute("Stored") or 0; local capacity=Config.Baskets[build.Basket].Capacity
   local durability=record:GetAttribute("HeadDurability") or Config.Heads[build.Head].Durability
   local fraction=durability/Config.Heads[build.Head].Durability
   local stage=durability<=0 and 3 or fraction<=.33 and 2 or fraction<=.66 and 1 or 0
   visual.Model:SetAttribute("WearStage",stage)
   local working=not pad:GetAttribute("RepairOnly") and durability>0 and stored<capacity and player:GetAttribute("ProfileReady")
   if working then visual.Angle+=dt*5*(4/Config.Engines[build.Engine].Interval) end
   local angle=visual.Angle
   for index,drill in ipairs(visual.Drills) do
    drill.Part.Color=visual.HeadColor:Lerp(Color3.fromRGB(94,63,43),stage*.25)
    drill.Part.Transparency=drill.Tooth and (stage==3 or stage==2 and index%2==0) and 1 or 0
    if drill.Tooth then
     local localRest=visual.Frame:ToObjectSpace(drill.Rest)
     local p=localRest.Position; local y=p.Y-2.32
     drill.Part.CFrame=visual.Frame*CFrame.new(p.X*math.cos(angle)-y*math.sin(angle),2.32+p.X*math.sin(angle)+y*math.cos(angle),p.Z)*CFrame.Angles(0,0,angle)
    else drill.Part.CFrame=drill.Rest*CFrame.Angles(angle,0,stage==3 and .45 or 0) end
   end
   for i,crack in ipairs(visual.Cracks) do crack.Transparency=stage>0 and i<=stage*2 and 0 or 1 end
   visual.Piston.CFrame=visual.PistonBase*CFrame.new(0,working and math.sin(angle*2)*.06 or 0,0)
   visual.Dust.Enabled=working
   local hum=visual.Hum;hum.Volume+=( (working and .16 or 0)-hum.Volume)*math.min(1,dt*5)
   if hum.Volume>.005 then if not hum.IsPlaying then hum:Play() end elseif hum.IsPlaying then hum:Stop() end
   local height=math.max(.05,stored/capacity*.85); visual.Fill.Size=Vector3.new(1.4,height,1.4); visual.Fill.CFrame=visual.Frame*CFrame.new(1,1.25+height/2,1.65); visual.Fill.Transparency=stored==0 and 1 or 0
   visual.Label.Text=(pad:GetAttribute("RepairOnly") and "Repair bay" or pad:GetAttribute("OreType").." "..stored.."/"..capacity).." • Drill "..math.floor(fraction*100).."%\n"..(durability<=0 and "BROKEN • F to repair" or pad:GetAttribute("RepairOnly") and "Idle • F to repair" or working and "Drilling • F to repair" or "Basket full • F to repair")
  end
 end
 for id,visual in pairs(visuals) do
  if not placements:FindFirstChild(id) or not map.MinerSpots:FindFirstChild(id) then
   visual.Model:Destroy(); visuals[id]=nil
  end
 end
end)
