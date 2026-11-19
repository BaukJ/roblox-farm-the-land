local Players=game:GetService('Players');local Run=game:GetService('RunService')
local Tween=game:GetService('TweenService');local Debris=game:GetService('Debris')
local player=Players.LocalPlayer;local map=workspace:WaitForChild('MiningValley')
local Advent=require(game.ReplicatedStorage.Mining:WaitForChild('AdventRules'))
local Clock=require(game.ReplicatedStorage.Mining:WaitForChild('EventClock'))
local Schedule=require(game.ReplicatedStorage.Mining:WaitForChild('EventSchedule'))
local Walk=require(game.ReplicatedStorage.Mining:WaitForChild('ChristmasElfWalk'))
local giftGui=Instance.new('ScreenGui');giftGui.Name='Christmas present reward';giftGui.ResetOnSpawn=false;giftGui.DisplayOrder=80;giftGui.Parent=player:WaitForChild('PlayerGui')
local card=Instance.new('Frame');card.Name='Present';card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.48);card.Size=UDim2.new(1,-32,0,274);card.BackgroundColor3=Color3.fromRGB(26,68,49);card.Visible=false;card.Parent=giftGui
local limit=Instance.new('UISizeConstraint');limit.MaxSize=Vector2.new(340,274);limit.Parent=card
local corner=Instance.new('UICorner');corner.CornerRadius=UDim.new(0,16);corner.Parent=card
local rim=Instance.new('UIStroke');rim.Color=Color3.fromRGB(255,209,110);rim.Thickness=3;rim.Parent=card
local scale=Instance.new('UIScale');scale.Parent=card
local function caption(name,text,y,height,size,color)
 local label=Instance.new('TextLabel');label.Name=name;label.BackgroundTransparency=1;label.Position=UDim2.new(0,18,0,y);label.Size=UDim2.new(1,-36,0,height);label.Text=text;label.Font=Enum.Font.GothamBold;label.TextSize=size;label.TextColor3=color;label.TextWrapped=true;label.Parent=card;return label
end
local cream=Color3.fromRGB(255,245,218);local gold=Color3.fromRGB(255,209,110)
local dateLabel=caption('Date','',14,26,17,gold)
-- A small wrapped present, drawn with UI parts so it needs no external image.
local icon=Instance.new('Frame');icon.Name='Gift box';icon.Position=UDim2.new(.5,-23,0,52);icon.Size=UDim2.fromOffset(46,38);icon.BackgroundColor3=Color3.fromRGB(190,49,62);icon.BorderSizePixel=0;icon.Parent=card
for _,shape in {{20,-4,7,42},{-3,-4,52,8}} do local ribbon=Instance.new('Frame');ribbon.Position=UDim2.fromOffset(shape[1],shape[2]);ribbon.Size=UDim2.fromOffset(shape[3],shape[4]);ribbon.BackgroundColor3=gold;ribbon.BorderSizePixel=0;ribbon.Parent=icon end
for _,side in {-1,1} do local bow=Instance.new('Frame');bow.Size=UDim2.fromOffset(18,10);bow.Position=UDim2.fromOffset(23+side*9-9,-13);bow.Rotation=side*25;bow.BackgroundColor3=gold;bow.BorderSizePixel=0;bow.Parent=icon;local round=Instance.new('UICorner');round.CornerRadius=UDim.new(1,0);round.Parent=bow end
caption('Heading','A gift for you!',100,27,21,cream)
local rewardLabel=caption('Reward','',131,45,19,gold)
local nextLabel=caption('Next present','',177,40,14,cream)
local openedDay
local function nextPresentText(now)
 local _,today=Advent.Today(now)
 if not today then return 'More presents next December.' end
 if openedDay and today>openedDay then return "Today's present is ready!" end
 if today>=25 then return 'More presents next December.' end
 local seconds=math.ceil((math.floor(now/86400)+1)*86400-now)
 local function unit(value,name)return value..' '..name..(value==1 and '' or 's') end
 local first,second
 if seconds>=3600 then first=unit(math.floor(seconds/3600),'hour');second=unit(math.floor(seconds%3600/60),'minute')
 else first=unit(math.floor(seconds/60),'minute');second=unit(seconds%60,'second') end
 return 'Time to next present: '..first..' '..second
end
local close=Instance.new('TextButton');close.Name='Close';close.AnchorPoint=Vector2.new(.5,0);close.Position=UDim2.new(.5,0,0,222);close.Size=UDim2.fromOffset(150,40);close.BackgroundColor3=Color3.fromRGB(166,42,54);close.Text='Lovely!';close.Font=Enum.Font.GothamBold;close.TextSize=17;close.TextColor3=cream;close.Parent=card
local buttonCorner=Instance.new('UICorner');buttonCorner.CornerRadius=UDim.new(0,9);buttonCorner.Parent=close
close.Activated:Connect(function()card.Visible=false end)
game.ReplicatedStorage.Mining.Feedback.OnClientEvent:Connect(function(_,cue,reward)
 if cue~='AdventGift' or typeof(reward)~='table' then return end
 openedDay=reward.Day;dateLabel.Text=tostring(reward.Day)..' December';rewardLabel.Text=reward.Text;nextLabel.Text=nextPresentText(Clock.Now());card.Visible=true;scale.Scale=.8
 Tween:Create(scale,TweenInfo.new(.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
end)
local snow=Instance.new('Part');snow.Name='Local Christmas snowfall';snow.Size=Vector3.new(90,.1,90);snow.Anchored=true;snow.CanCollide=false;snow.CanTouch=false;snow.CanQuery=false;snow.Transparency=1;snow.Parent=workspace
local flakes=Instance.new('ParticleEmitter');flakes.Name='Falling snow';flakes.Texture='rbxasset://textures/particles/sparkles_main.dds';flakes.Color=ColorSequence.new(Color3.fromRGB(245,251,255));flakes.LightEmission=.4;flakes.Size=NumberSequence.new(.18);flakes.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.08,.12),NumberSequenceKeypoint.new(.85,.12),NumberSequenceKeypoint.new(1,1)});flakes.Lifetime=NumberRange.new(7,10);flakes.Rate=100;flakes.Speed=NumberRange.new(5,8);flakes.SpreadAngle=Vector2.new(12,12);flakes.EmissionDirection=Enum.NormalId.Bottom;flakes.Acceleration=Vector3.new(1,-.25,.3);flakes.Rotation=NumberRange.new(0,360);flakes.RotSpeed=NumberRange.new(-20,20);flakes.Enabled=false;flakes.Parent=snow
local world;local gifts={};local elves={};local lastSecond;local addedConnection
local function showOpened(box,record,claimed,animate)
 if not record.Lid or not record.Lid.Parent then return end
 local target=claimed and record.Closed*CFrame.new(0,2.4,2)*CFrame.Angles(math.rad(-75),0,0) or record.Closed
 local function move(part,cf)
  if animate then Tween:Create(part,TweenInfo.new(.65,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{CFrame=cf}):Play() else part.CFrame=cf end
 end
 move(record.Lid,target)
 for part,offset in record.Bows do if part.Parent then move(part,target*offset) end end
 if record.Glow then record.Glow.Enabled=claimed end
 if animate and claimed then
  local attachment=Instance.new('Attachment');attachment.Position=Vector3.new(0,2,0);attachment.Parent=box
  local sparks=Instance.new('ParticleEmitter');sparks.Texture='rbxasset://textures/particles/sparkles_main.dds';sparks.Color=ColorSequence.new(Color3.fromRGB(255,211,99),Color3.fromRGB(255,250,217));sparks.LightEmission=1;sparks.Lifetime=NumberRange.new(.7,1.4);sparks.Speed=NumberRange.new(5,10);sparks.SpreadAngle=Vector2.new(65,65);sparks.Acceleration=Vector3.new(0,-6,0);sparks.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(1,0)});sparks.Rate=0;sparks.Parent=attachment;sparks:Emit(40);Debris:AddItem(attachment,2)
 end
end
local function added(v)
 if not world or not v:IsDescendantOf(world) then return end
 if v:IsA('BasePart') and v:GetAttribute('AdventDay') then
  local lid=v.Parent:FindFirstChild('Present lid')
  local bows={};if lid then for _,part in v.Parent:GetChildren() do if part.Name=='Ribbon bow' or part.Name=='Lid ribbon' then bows[part]=lid.CFrame:ToObjectSpace(part.CFrame) end end end
  local glow=Instance.new('PointLight');glow.Name='Opened present glow';glow.Color=Color3.fromRGB(255,210,102);glow.Range=9;glow.Brightness=1.5;glow.Enabled=false;glow.Parent=v
  gifts[v]={Day=v:GetAttribute('AdventDay'),Prompt=v:FindFirstChildOfClass('ProximityPrompt'),Lid=lid,Closed=lid and lid.CFrame,Bows=bows,Glow=glow}
  lastSecond=nil
 elseif v:IsA('Model') and v:GetAttribute('ChristmasElf') and v.PrimaryPart then
  elves[v]=Walk.Bind(v,world:GetAttribute('SeasonFrame'))
 end
end
local function bind(model)
 for elf,record in elves do
  if elf.Parent then Walk.Draw(record,record.Origin,0) end
 end
 for box,record in gifts do showOpened(box,record,false,false);if record.Glow then record.Glow:Destroy() end end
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
 local inside=at~=nil and at.X>(world:GetAttribute('SeasonMinX') or -180) and at.X<(world:GetAttribute('SeasonMaxX') or 180) and at.Z>=0 and at.Z<380
 player:SetAttribute('LocalChristmasValley',inside)
 local camera=workspace.CurrentCamera;local eye=camera and camera.CFrame.Position or root and root.Position
 local cameraAt=eye and frame and frame:PointToObjectSpace(eye)
 local snowy=cameraAt~=nil and cameraAt.X>(world:GetAttribute('SeasonMinX') or -180) and cameraAt.X<(world:GetAttribute('SeasonMaxX') or 180) and cameraAt.Z>=0 and cameraAt.Z<380
 if snowy then
  local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={world};params.RespectCanCollide=true
  snowy=workspace:Raycast(eye,Vector3.new(0,45,0),params)==nil
 end
 if not snowy and flakes.Enabled then flakes:Clear() end
 flakes.Enabled=snowy
 if snowy then snow.CFrame=CFrame.new(eye+Vector3.new(0,28,0)) end
 for elf,record in elves do
  if elf.Parent and eye and (eye-record.Origin.Position).Magnitude<270 then
   local pose,stride=Walk.Pose(record.Route,now,elf:GetAttribute('ElfHopAt'),elf:GetAttribute('ElfHopDirection'))
   Walk.Draw(record,pose*CFrame.new(0,2.5,0),stride)
  end
 end
 local date=Clock.Now();local second=math.floor(date);if second==lastSecond then return end;lastSecond=second
 if card.Visible then nextLabel.Text=nextPresentText(date) end
 local year,today=Advent.Today(date);local open=Schedule.State('Christmas',date).Open
 for box,record in gifts do if box.Parent then
  local claimed=year and Advent.Claimed(player:GetAttribute('AdventYear'),player:GetAttribute('AdventClaims'),year,record.Day)
  local available=open and today==record.Day and not claimed and player:GetAttribute('ProfileReady')==true
  if record.Prompt then record.Prompt.Enabled=available end
  local gui=box:FindFirstChild('Advent number');local label=gui and gui:FindFirstChild('Title')
  if label then label.Text=claimed and (record.Day..' ✓') or tostring(record.Day);label.TextColor3=available and Color3.fromRGB(255,221,105) or Color3.fromRGB(201,215,224) end
  claimed=claimed==true
  if record.Claimed~=claimed then showOpened(box,record,claimed,record.Claimed==false and claimed);record.Claimed=claimed end
 end end
end)
for _,key in {'AdventYear','AdventClaims','ProfileReady'} do player:GetAttributeChangedSignal(key):Connect(function()lastSecond=nil end) end
