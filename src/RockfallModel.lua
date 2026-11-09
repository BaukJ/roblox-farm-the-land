-- Visible boulders block uncleared gates; settled piles become solid after clearing.
local Rockfall={}
function Rockfall.Populate(parent,frame,api)
 api=api or {};local Instance=api.Instance or Instance;local Vector3=api.Vector3 or Vector3
 local CFrame=api.CFrame or CFrame;local Color3=api.Color3 or Color3;local Enum=api.Enum or Enum
 parent:SetAttribute("RockfallFrame",frame)
 local n=0
 local function stone(x,y,z,size,tier)
  n+=1
  local p=Instance.new("Part");p.Name="Fallen boulder";p.Shape=Enum.PartType.Ball
  p.Size=size;p.CFrame=frame*CFrame.new(x,y,z)*CFrame.Angles((n%3-1)*.12,n*.81,(n%5-2)*.08)
  p.Color=Color3.fromRGB(126+n%4*8,133+n%4*7,130+n%4*6);p.Material=Enum.Material.Rock
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p:SetAttribute("RubbleTier",tier);p.Parent=parent
  -- Dark seams sit on actual rock faces, rather than floating across an empty wall.
  for _,side in {-1,1} do
   local crack=Instance.new("Part");crack.Name="Boulder fracture";crack.Size=Vector3.new(.09,size.Y*.28,.035)
   crack.CFrame=p.CFrame*CFrame.new(0,0,side*(size.Z/2+.025))*CFrame.Angles(0,0,n%2==0 and .5 or -.5)
   crack.Color=Color3.fromRGB(46,44,37);crack.Material=Enum.Material.Slate
   crack.Anchored=true;crack.CanCollide=false;crack.CanTouch=false;crack.CanQuery=false;crack:SetAttribute("CrackStage",1+n%4);crack.Parent=parent
  end
 end
 for row=0,2 do
  local count=5-row
  for i=1,count do
   local x=(i-(count+1)/2)*6.4
   stone(x,3.2+row*5,((i+row)%2==0 and -1 or 1)*1.3,Vector3.new(7.7+(i%2),6.4+row*.6,7.2+(i%3)*.45),row)
  end
 end
 for _,side in {-1,1} do for i=1,6 do
  stone((i-3.5)*5.1,.85+(i%2)*.3,side*(4.8+(i%3)*.5),Vector3.new(2.5+(i%3)*.7,1.7+(i%2),2.7),0)
 end end
 -- Settled debris belongs to this player's cleared state, including on rejoin.
 -- Overlapping solid piles leave twelve studs for the roughly seven-stud-wide cart.
 for _,side in {-1,1} do for n=1,36 do
  local row=math.floor((n-1)/6);local slot=(n-1)%6
  local p=Instance.new(n%4==0 and 'WedgePart' or 'Part');p.Name='Settled rockfall rubble'
  if p:IsA('Part') then p.Shape=Enum.PartType.Ball end
  p.Size=Vector3.new(4.4+n%3*.4,2.6+n%4*.35,4+n%2*.45)
  local rotation=CFrame.Angles((n%3-1)*.12,n*.83,side*.08)
  -- Account for rotated corners so every shape stays outside the central lane.
  local halfWidth=(math.abs(rotation.RightVector.X)*p.Size.X+math.abs(rotation.UpVector.X)*p.Size.Y+math.abs(rotation.LookVector.X)*p.Size.Z)/2
  local x=side*(6+halfWidth+(row%3)*3.2);local z=(slot-2.5)*3+(row%2)*.65
  p.CFrame=frame*CFrame.new(x,p.Size.Y/2-.3+math.floor(row/3)*1.8,z)*rotation
  p.Color=Color3.fromRGB(111+n%5*9,117+n%5*8,113+n%5*7);p.Material=Enum.Material.Rock
  p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Transparency=1
  p:SetAttribute('ClearedRubble',true);p.Parent=parent
 end end
end
-- Owner-local physics: collide with the floor, never characters or the overlapping pile.
function Rockfall.Break(model)
 local frame=model:GetAttribute("RockfallFrame");if not frame then return end
 local Tween=game:GetService("TweenService")
 local effect=Instance.new("Model");effect.Name="Rockfall break effect";effect.Parent=workspace
 local stones={};local connections={}
 local function exclude(a,b)
  local c=Instance.new("NoCollisionConstraint");c.Part0=a;c.Part1=b;c.Parent=effect
 end
 for _,stone in model:GetChildren() do if stone.Name=="Fallen boulder" and stone:IsA("BasePart") then
  local p=stone:Clone();p:ClearAllChildren();p.Name="Breaking boulder";p.Transparency=0
  p.CustomPhysicalProperties=PhysicalProperties.new(1,.65,.12,100,100)
  p.CanTouch=false;p.CanQuery=false;p.Parent=effect
  for _,other in stones do exclude(p,other) end
  table.insert(stones,p)
 end end
 local function character(char)
  local function part(p)
   if p:IsA("BasePart") then for _,stone in stones do exclude(stone,p) end end
  end
  for _,p in char:GetDescendants() do part(p) end
  table.insert(connections,char.DescendantAdded:Connect(part))
 end
 local function player(p)
  if p.Character then character(p.Character) end
  table.insert(connections,p.CharacterAdded:Connect(character))
 end
 local Players=game:GetService("Players")
 for _,p in Players:GetPlayers() do player(p) end
 table.insert(connections,Players.PlayerAdded:Connect(player))
 effect.Destroying:Connect(function() for _,c in connections do c:Disconnect() end end)
 for n,p in stones do
  local at=frame:PointToObjectSpace(p.Position)
  local side=at.X==0 and (n%2==0 and 1 or -1) or math.sign(at.X)
  p.CanCollide=true;p.Anchored=false
  p.AssemblyLinearVelocity=frame:VectorToWorldSpace(Vector3.new(side*(5+n%4),1+n%3,(n%5-2)*2))
  p.AssemblyAngularVelocity=frame:VectorToWorldSpace(Vector3.new((n%3-1)*1.4,side*.7,-side*(1+n%3*.4)))
 end
 task.delay(10,function()
  if not effect.Parent then return end
  for _,p in stones do
   Tween:Create(p,TweenInfo.new(2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Transparency=1}):Play()
  end
 end)
 local puff=Instance.new("Part");puff.Name="Rock dust";puff.Size=Vector3.new(24,7,5);puff.CFrame=frame*CFrame.new(0,5,0)
 puff.Anchored=true;puff.Transparency=1;puff.CanCollide=false;puff.CanQuery=false;puff.CanTouch=false;puff.Parent=effect
 local dust=Instance.new("ParticleEmitter");dust.Texture="rbxasset://textures/particles/smoke_main.dds"
 dust.Color=ColorSequence.new(Color3.fromRGB(146,139,121));dust.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(1,1)})
 dust.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,2.5),NumberSequenceKeypoint.new(1,7)})
 dust.Lifetime=NumberRange.new(1.4,2.8);dust.Speed=NumberRange.new(4,12);dust.SpreadAngle=Vector2.new(100,100);dust.Rate=0;dust.Parent=puff;dust:Emit(32)
 game:GetService("Debris"):AddItem(effect,12.2)
 return effect
end
function Rockfall.Update(model,hits,clear)
 for _,p in model:GetChildren() do if p:IsA("BasePart") then
  local stage=p:GetAttribute("CrackStage")
  if p:GetAttribute('ClearedRubble') then
   p.Transparency=clear and 0 or 1;p.CanCollide=clear==true;p.CanQuery=clear==true
  else
   p.Transparency=clear and 1 or stage and (hits>=stage and 0 or 1) or 0
   if p.Name=="Fallen boulder" then p.CanCollide=not clear;p.CanQuery=not clear end
  end
 end end
end
return Rockfall
