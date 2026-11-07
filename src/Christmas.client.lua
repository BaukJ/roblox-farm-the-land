local Players=game:GetService('Players');local Run=game:GetService('RunService')
local player=Players.LocalPlayer;local map=workspace:WaitForChild('MiningValley')
local Advent=require(game.ReplicatedStorage.Mining:WaitForChild('AdventRules'))
local Clock=require(game.ReplicatedStorage.Mining:WaitForChild('EventClock'))
local Schedule=require(game.ReplicatedStorage.Mining:WaitForChild('EventSchedule'))
local snow=Instance.new('Part');snow.Name='Local Christmas snowfall';snow.Size=Vector3.new(90,.1,90);snow.Anchored=true;snow.CanCollide=false;snow.CanTouch=false;snow.CanQuery=false;snow.Transparency=1;snow.Parent=workspace
local flakes=Instance.new('ParticleEmitter');flakes.Name='Falling snow';flakes.Texture='rbxasset://textures/particles/sparkles_main.dds';flakes.Color=ColorSequence.new(Color3.fromRGB(245,251,255));flakes.LightEmission=.4;flakes.Size=NumberSequence.new(.18);flakes.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.08,.12),NumberSequenceKeypoint.new(.85,.12),NumberSequenceKeypoint.new(1,1)});flakes.Lifetime=NumberRange.new(7,10);flakes.Rate=100;flakes.Speed=NumberRange.new(5,8);flakes.SpreadAngle=Vector2.new(12,12);flakes.EmissionDirection=Enum.NormalId.Bottom;flakes.Acceleration=Vector3.new(1,-.25,.3);flakes.Rotation=NumberRange.new(0,360);flakes.RotSpeed=NumberRange.new(-20,20);flakes.Enabled=false;flakes.Parent=snow
local world;local gifts={};local elves={};local lastSecond;local addedConnection
local function added(v)
 if not world or not v:IsDescendantOf(world) then return end
 if v:IsA('BasePart') and v:GetAttribute('AdventDay') then
  local lid=v.Parent:FindFirstChild('Present lid')
  gifts[v]={Day=v:GetAttribute('AdventDay'),Prompt=v:FindFirstChildOfClass('ProximityPrompt'),Lid=lid,Closed=lid and lid.CFrame}
  lastSecond=nil
 elseif v:IsA('Model') and v:GetAttribute('ChristmasElf') and v.PrimaryPart then elves[v]=v:GetPivot() end
end
local function bind(model)
 for elf,origin in elves do if elf.Parent then elf:PivotTo(origin) end end
 for _,record in gifts do if record.Lid and record.Lid.Parent then record.Lid.CFrame=record.Closed end end
 if addedConnection then addedConnection:Disconnect();addedConnection=nil end
 world=model;gifts={};elves={};lastSecond=nil
 if not model then return end
 for _,v in model:GetDescendants() do added(v) end
 addedConnection=model.DescendantAdded:Connect(function(v)
  if v.Name=='Advent present' or v.Name:match('^Christmas elf ') then task.defer(added,v) end
 end)
end
bind(map:FindFirstChild('Christmas valley'))
map.ChildAdded:Connect(function(v)if v.Name=='Christmas valley' then task.defer(function()if v.Parent==map then bind(v) end end) end end)
map.ChildRemoved:Connect(function(v)if v==world then bind(nil);flakes.Enabled=false;flakes:Clear();player:SetAttribute('LocalChristmasValley',false) end end)
Run.Heartbeat:Connect(function()
 local now=workspace:GetServerTimeNow();local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 local frame=world and world:GetAttribute('SeasonFrame');local at=root and frame and frame:PointToObjectSpace(root.Position)
 local inside=at~=nil and math.abs(at.X)<180 and at.Z>=0 and at.Z<380
 player:SetAttribute('LocalChristmasValley',inside)
 local camera=workspace.CurrentCamera;local eye=camera and camera.CFrame.Position or root and root.Position
 local cameraAt=eye and frame and frame:PointToObjectSpace(eye)
 local snowy=cameraAt~=nil and math.abs(cameraAt.X)<180 and cameraAt.Z>=0 and cameraAt.Z<380
 if snowy then
  local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={world};params.RespectCanCollide=true
  snowy=workspace:Raycast(eye,Vector3.new(0,45,0),params)==nil
 end
 if not snowy and flakes.Enabled then flakes:Clear() end
 flakes.Enabled=snowy
 if snowy then snow.CFrame=CFrame.new(eye+Vector3.new(0,28,0)) end
 for elf,origin in elves do
  if elf.Parent and eye and (eye-origin.Position).Magnitude<220 then elf:PivotTo(origin*CFrame.new(0,math.sin(now*1.7+origin.Position.X)*.08,0)*CFrame.Angles(0,math.sin(now*.7+origin.Position.X)*.06,0)) end
 end
 local date=Clock.Now();local second=math.floor(date);if second==lastSecond then return end;lastSecond=second
 local year,today=Advent.Today(date);local open=Schedule.State('Christmas',date).Open
 for box,record in gifts do if box.Parent then
  local claimed=year and Advent.Claimed(player:GetAttribute('AdventYear'),player:GetAttribute('AdventClaims'),year,record.Day)
  local available=open and today==record.Day and not claimed and player:GetAttribute('ProfileReady')==true
  if record.Prompt then record.Prompt.Enabled=available end
  local gui=box:FindFirstChild('Advent number');local label=gui and gui:FindFirstChild('Title')
  if label then label.Text=claimed and (record.Day..' ✓') or tostring(record.Day);label.TextColor3=available and Color3.fromRGB(255,221,105) or Color3.fromRGB(201,215,224) end
  if record.Lid then record.Lid.CFrame=claimed and record.Closed*CFrame.new(0,1,1.4)*CFrame.Angles(math.rad(-55),0,0) or record.Closed end
 end end
end)
for _,key in {'AdventYear','AdventClaims','ProfileReady'} do player:GetAttributeChangedSignal(key):Connect(function()lastSecond=nil end) end
