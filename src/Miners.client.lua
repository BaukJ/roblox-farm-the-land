local player=game.Players.LocalPlayer
local RunService=game:GetService("RunService")
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local placements=player:WaitForChild("Placements")
local folder=Instance.new("Folder"); folder.Name="MyMinerVisuals"; folder.Parent=workspace
local visuals={}
local function create(record,pad,build)
 local model=Instance.new("Model"); model.Name=record.Name; model.Parent=folder
 local center=pad.Position+Vector3.new(0,.3,0)
 local function part(name,size,offset,color)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=center+offset; p.Color=color; p.Material=Enum.Material.Metal
  p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Parent=model; return p
 end
 part("Base",Vector3.new(4,.4,4),Vector3.new(0,.2,0),Color3.fromRGB(67,84,98))
 local drill=part("DrillHead",Vector3.new(1.6,2,1.6),Vector3.new(-.8,1.2,0),Config.Ores[pad:GetAttribute("OreType")].Color)
 drill.Shape=Enum.PartType.Cylinder
 part("Motor",Vector3.new(1.7,1.2,1.6),Vector3.new(-.8,2.6,0),Color3.fromRGB(76,127,157))
 local piston=part("Piston",Vector3.new(.3,1,.3),Vector3.new(-.8,3.4,0),Color3.fromRGB(184,193,199))
 part("BasketBase",Vector3.new(1.5,.2,2.1),Vector3.new(1,.4,0),Color3.fromRGB(160,115,65))
 for _,x in ipairs({.3,1.7}) do part("BasketWall",Vector3.new(.14,1.4,2.1),Vector3.new(x,1.1,0),Color3.fromRGB(160,115,65)) end
 for _,z in ipairs({-1,1}) do part("BasketWall",Vector3.new(1.5,1.4,.14),Vector3.new(1,1.1,z),Color3.fromRGB(160,115,65)) end
 local fill=part("CollectedOre",Vector3.new(1.2,.1,1.7),Vector3.new(1,.6,0),Config.Ores[pad:GetAttribute("OreType")].Color)
 local board=Instance.new("BillboardGui"); board.Size=UDim2.fromOffset(220,48); board.StudsOffset=Vector3.new(0,3.4,0); board.MaxDistance=48; board.Parent=piston
 local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundColor3=Color3.fromRGB(23,30,39); label.BackgroundTransparency=.15
 label.TextColor3=Color3.new(1,1,1); label.TextSize=14; label.Font=Enum.Font.GothamBold; label.TextWrapped=true; label.Parent=board
 return {Model=model,Drill=drill,DrillBase=drill.CFrame,Piston=piston,PistonBase=piston.Position,Fill=fill,Center=center,Label=label,Build=build.Key}
end
local elapsed=0
RunService.RenderStepped:Connect(function(dt)
 local map=workspace:FindFirstChild("MiningValley")
 if not map then return end
 elapsed+=dt
 for _,record in ipairs(placements:GetChildren()) do
  local pad=map.MinerSpots:FindFirstChild(record.Name)
  local build=Rules.Build(record:GetAttribute("Build"))
  if pad and build then
   local visual=visuals[record.Name]
   if visual and visual.Build~=build.Key then visual.Model:Destroy(); visuals[record.Name]=nil; visual=nil end
   if not visual then visual=create(record,pad,build); visuals[record.Name]=visual end
   local stored=record:GetAttribute("Stored") or 0
   local capacity=Config.Baskets[build.Basket].Capacity
   local working=stored<capacity and player:GetAttribute("ProfileReady")
   local speed=4/Config.Engines[build.Engine].Interval
   if working then
    visual.Drill.CFrame=visual.DrillBase*CFrame.Angles(0,elapsed*4*speed,0)
    visual.Piston.Position=visual.PistonBase+Vector3.new(0,math.sin(elapsed*6*speed)*.22,0)
   end
   local height=math.max(.05,stored/capacity*1.2)
   visual.Fill.Size=Vector3.new(1.2,height,1.7)
   visual.Fill.Position=visual.Center+Vector3.new(1,.55+height/2,0)
   visual.Fill.Transparency=stored==0 and 1 or 0
   visual.Label.Text=pad:GetAttribute("OreType").."  "..stored.."/"..capacity.."\n"..(working and "Working • walk up to collect" or "Basket full • paused")
  end
 end
 for id,visual in pairs(visuals) do if not placements:FindFirstChild(id) then visual.Model:Destroy(); visuals[id]=nil end end
end)
