local Run=game:GetService('RunService');local map=workspace:WaitForChild('MiningValley');local titles={}
local function added(v)if v:IsA('BillboardGui') and v.Name=='EventTitle' then titles[v]=true end end
for _,v in map:GetDescendants() do added(v) end;map.DescendantAdded:Connect(added);map.DescendantRemoving:Connect(function(v)titles[v]=nil end)
Run.RenderStepped:Connect(function()
 local t=workspace:GetServerTimeNow();local camera=workspace.CurrentCamera;local available=camera and camera.ViewportSize.X-24 or 650
 for gui in titles do if gui.Parent then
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
