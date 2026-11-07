local Schedule=require(game.ReplicatedStorage.Mining:WaitForChild('EventSchedule'))
local Clock=require(game.ReplicatedStorage.Mining:WaitForChild('EventClock'))
local Run=game:GetService('RunService');local map=workspace:WaitForChild('MiningValley');local titles={}
-- Draw the return words in screen space: Roblox distance fog can cull even
-- AlwaysOnTop billboards beyond FogEnd. Projection keeps their real perspective.
local homeGui=Instance.new('ScreenGui');homeGui.Name='Forest home guidance';homeGui.IgnoreGuiInset=true;homeGui.ResetOnSpawn=false;homeGui.DisplayOrder=1;homeGui.Parent=game.Players.LocalPlayer:WaitForChild('PlayerGui')
local lastSecond;local captions={};local seasons={}
local home=Instance.new('TextLabel');home.Name='Home';home.BackgroundTransparency=1;home.AnchorPoint=Vector2.new(.5,.5);home.Text='MINING VILLAGE';home.TextScaled=true;home.Visible=false;home.Parent=homeGui
local function added(v)if v:IsA('BillboardGui') and v.Name=='EventTitle' then titles[v]=true end end
for _,v in map:GetDescendants() do added(v) end;map.DescendantAdded:Connect(added);map.DescendantRemoving:Connect(function(v)titles[v]=nil end)
Run.RenderStepped:Connect(function()
 home.Visible=false
 local t=workspace:GetServerTimeNow();local date=Clock.Now();local second=math.floor(date)
 if second~=lastSecond then
  lastSecond=second;for id in Schedule.Events do captions[id],seasons[id]=Schedule.Caption(id,date) end
 end
 local camera=workspace.CurrentCamera;local available=camera and camera.ViewportSize.X-24 or 650
 for gui in titles do if gui.Parent then
  local id='Halloween';local ancestor=gui
  while ancestor and ancestor~=map do local key=ancestor:GetAttribute('EventId');if key then id=key;break end;ancestor=ancestor.Parent end
  local season=seasons[id];local caption=captions[id] or ''
  if not season then continue end
  local returning=id=='Halloween' and game.Players.LocalPlayer:GetAttribute('LocalHalloweenForest')==true or id=='Christmas' and game.Players.LocalPlayer:GetAttribute('LocalChristmasValley')==true
  gui.AlwaysOnTop=returning;gui.MaxDistance=returning and 800 or 400;gui.Enabled=not returning
  if returning and camera then
   local anchor=gui.Adornee or gui.Parent
   if anchor and anchor:IsA('BasePart') then
    local point,onScreen=camera:WorldToViewportPoint(anchor.Position+gui.StudsOffsetWorldSpace)
    if onScreen and point.Z>0 then
     local focal=camera.ViewportSize.Y/(2*math.tan(math.rad(camera.FieldOfView)/2))
     home.Position=UDim2.fromOffset(point.X,point.Y)
     local width=focal*(gui:GetAttribute('WorldTitleWidth') or 132)/point.Z;local height=focal*(gui:GetAttribute('WorldTitleHeight') or 22.275)/point.Z
     local fit=math.min(1,camera.ViewportSize.X*.92/width);home.Size=UDim2.fromOffset(width*fit,height*fit)
     local title=gui:FindFirstChild('Title');if title then home.Font=title.Font;home.TextColor3=title.TextColor3;home.TextStrokeColor3=title.TextStrokeColor3;home.TextStrokeTransparency=title.TextStrokeTransparency;home.Rotation=title.Rotation end
     home.Visible=true
    end
   end
  end
  local worldWidth=gui:GetAttribute('WorldTitleWidth')
  if worldWidth then
   local fit=1;local anchor=gui.Adornee or gui.Parent
   if camera and anchor:IsA('BasePart') then
    local point=camera:WorldToViewportPoint(anchor.Position)
    if point.Z>0 then local focal=camera.ViewportSize.Y/(2*math.tan(math.rad(camera.FieldOfView)/2));fit=math.min(1,available*point.Z/(focal*worldWidth)) end
   end
   gui.Size=UDim2.fromScale(worldWidth*fit,(gui:GetAttribute('WorldTitleHeight') or 13.5)*fit)
  else
   local base=gui:GetAttribute('TitleWidth') or 650;local height=gui:GetAttribute('TitleHeight') or 110
   gui.Size=UDim2.fromOffset(math.min(base,available*base/650),available<500 and height*80/110 or height)
  end
  gui.StudsOffsetWorldSpace=Vector3.new(0,-4+math.sin(t*.85)*.55,0)
  local countdown=gui:FindFirstChild('Countdown')
  if not countdown then
   countdown=Instance.new('TextLabel');countdown.Name='Countdown';countdown.BackgroundTransparency=1;countdown.TextScaled=true;countdown.Font=Enum.Font.GothamBold;countdown.TextColor3=Color3.fromRGB(255,210,106);countdown.TextStrokeColor3=Color3.fromRGB(52,20,70);countdown.TextStrokeTransparency=.1;countdown.Size=UDim2.fromScale(1,.22);countdown.Position=UDim2.fromScale(0,.78);countdown.Parent=gui
  end
  countdown.Text=caption;countdown.Visible=not returning and caption~=''
  gui.Enabled=not returning and season.Visible
  local text=gui:FindFirstChild('Title');if text then text.Size=UDim2.fromScale(1,countdown.Visible and .75 or 1); text.Text=returning and 'MINING VILLAGE' or Schedule.Events[id].Title;text.Rotation=math.sin(t*.65)*1.1;text.TextStrokeTransparency=.08+(.5+.5*math.sin(t*1.4))*.1 end
 end end
end)
