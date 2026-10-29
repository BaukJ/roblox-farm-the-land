-- Each player has their own passage damage, cracks and collision.
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rockfall=require(game.ReplicatedStorage.Mining.RockfallModel)
local player=game.Players.LocalPlayer
local opened=player:WaitForChild("Shortcuts")
local map=workspace:WaitForChild("MiningValley")
local folder=Instance.new("Folder"); folder.Name="MyShortcutRocks"; folder.Parent=workspace
local barriers=map:WaitForChild("Shortcuts")
local states={}
local function add(barrier)
 if not barrier:IsA("BasePart") or states[barrier] then return end
 local block=barrier:Clone(); block:ClearAllChildren(); block.Name=barrier.Name; block.Transparency=0; block.CanCollide=false; block.CanQuery=false; block.Parent=folder
 local rubble
 if barrier:GetAttribute("Kind")=="MainRoad" then
  rubble=Instance.new("Model");rubble.Name=barrier.Name.."Rubble";rubble.Parent=folder
  Rockfall.Populate(rubble,barrier.CFrame*CFrame.new(0,-18,0))
 end
 local seal=Instance.new("Part");seal.Name=barrier.Name.."Collision";local height=barrier:GetAttribute("CollisionHeight") or 128;seal.Size=Vector3.new(32,height,7)
 local look=barrier.CFrame.LookVector;look=Vector3.new(look.X,0,look.Z).Unit
 seal.CFrame=CFrame.lookAt(barrier.Position,barrier.Position+look)*CFrame.new(0,height/2-26,0)
 seal.Anchored=true;seal.Transparency=1;seal.CanTouch=false;seal.CanQuery=false;seal:SetAttribute("AntiClimb",true)
 seal.CustomPhysicalProperties=PhysicalProperties.new(.7,0,0,100,100);seal.Parent=folder
 local cracks={}
 for _,side in ipairs({-1,1}) do
  for i=1,(rubble and 0 or 30) do
   local crack=Instance.new("Part"); crack.Name="Crack"..i; crack.Size=Vector3.new(.12+(i%3)*.045,1.6+(i%4)*.4,.08)
   crack.Anchored=true; crack.CanCollide=false; crack.CanTouch=false; crack.CanQuery=false; crack.Material=Enum.Material.Slate; crack.Color=Color3.fromRGB(35,43,40)
   local column=(i-1)%5; local row=math.floor((i-1)/5)
   crack.CFrame=barrier.CFrame*CFrame.new(-5+column*2.5,-8+row*3.1,side*(barrier.Size.Z/2+.06))*CFrame.Angles(0,0,(i%2==0 and .65 or -.55))
   crack.Parent=folder; table.insert(cracks,{Part=crack,Stage=math.ceil(i*Config.PassageHits/30)})
  end
 end
 local wasClear
 local function update()
  local clear=opened:GetAttribute(barrier.Name)==true
  local hits=opened:GetAttribute(barrier.Name.."Hits") or 0
  seal.CanCollide=not clear; block.Transparency=(clear or rubble) and 1 or 0
  if rubble then
   local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
   if clear and wasClear==false and root and (root.Position-barrier.Position).Magnitude<100 then Rockfall.Break(rubble) end
   Rockfall.Update(rubble,hits,clear)
  end
  wasClear=clear
  for _,crack in ipairs(cracks) do crack.Part.Transparency=not clear and crack.Stage<=(barrier:GetAttribute("Kind")=="Shortcut" and hits or math.max(1,hits+1)) and 0 or 1 end
  local sign=barrier:FindFirstChild("PassSign")
  if sign then
   sign.LocalTransparencyModifier=clear and 1 or 0
   for _,surface in ipairs(sign:GetChildren()) do if surface:IsA("SurfaceGui") then surface.Enabled=not clear end end
  end
 end
 states[barrier]={Block=block,Seal=seal,Rubble=rubble,Cracks=cracks,Connections={
  opened:GetAttributeChangedSignal(barrier.Name):Connect(update),
  opened:GetAttributeChangedSignal(barrier.Name.."Hits"):Connect(update),
  barrier.DescendantAdded:Connect(update),
 }}
 update()
end
barriers.ChildAdded:Connect(add)
barriers.ChildRemoved:Connect(function(barrier)
 local state=states[barrier];if not state then return end
 for _,connection in state.Connections do connection:Disconnect() end
 state.Block:Destroy();state.Seal:Destroy()
 if state.Rubble then state.Rubble:Destroy() end
 for _,crack in state.Cracks do crack.Part:Destroy() end
 states[barrier]=nil
end)
for _,barrier in barriers:GetChildren() do add(barrier) end
