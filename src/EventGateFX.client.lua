local Run=game:GetService('RunService');local map=workspace:WaitForChild('MiningValley');local titles={}
-- Draw the return words in screen space: Roblox distance fog can cull even
-- AlwaysOnTop billboards beyond FogEnd. Projection keeps their real perspective.
local homeGui=Instance.new('ScreenGui');homeGui.Name='Forest home guidance';homeGui.IgnoreGuiInset=true;homeGui.ResetOnSpawn=false;homeGui.DisplayOrder=1;homeGui.Parent=game.Players.LocalPlayer:WaitForChild('PlayerGui')
local home=Instance.new('TextLabel');home.Name='Home';home.BackgroundTransparency=1;home.AnchorPoint=Vector2.new(.5,.5);home.Text='MINING VILLAGE';home.TextScaled=true;home.Visible=false;home.Parent=homeGui
local function added(v)if v:IsA('BillboardGui') and v.Name=='EventTitle' then titles[v]=true end end
for _,v in map:GetDescendants() do added(v) end;map.DescendantAdded:Connect(added);map.DescendantRemoving:Connect(function(v)titles[v]=nil end)
Run.RenderStepped:Connect(function()
 home.Visible=false
 local t=workspace:GetServerTimeNow();local camera=workspace.CurrentCamera;local available=camera and camera.ViewportSize.X-24 or 650
 for gui in titles do if gui.Parent then
  local returning=game.Players.LocalPlayer:GetAttribute('LocalHalloweenForest')==true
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
   gui.Size=UDim2.fromScale(worldWidth,gui:GetAttribute('WorldTitleHeight') or 13.5)
  else
   local base=gui:GetAttribute('TitleWidth') or 650;local height=gui:GetAttribute('TitleHeight') or 110
   gui.Size=UDim2.fromOffset(math.min(base,available*base/650),available<500 and height*80/110 or height)
  end
  gui.StudsOffsetWorldSpace=Vector3.new(0,math.sin(t*.85)*.55,0)
  local text=gui:FindFirstChild('Title');if text then if map:FindFirstChild('Halloween forest') then text.Text=game.Players.LocalPlayer:GetAttribute('LocalHalloweenForest') and 'MINING VILLAGE' or 'HALLOWEEN EVENT' end;text.Rotation=math.sin(t*.65)*1.1;text.TextStrokeTransparency=.08+(.5+.5*math.sin(t*1.4))*.1 end
 end end
end)
