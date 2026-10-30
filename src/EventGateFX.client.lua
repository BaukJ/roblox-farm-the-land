local Run=game:GetService('RunService');local map=workspace:WaitForChild('MiningValley');local titles={}
local function added(v)if v:IsA('BillboardGui') and v.Name=='EventTitle' then titles[v]=true end end
for _,v in map:GetDescendants() do added(v) end;map.DescendantAdded:Connect(added);map.DescendantRemoving:Connect(function(v)titles[v]=nil end)
Run.RenderStepped:Connect(function()
 local t=workspace:GetServerTimeNow();local camera=workspace.CurrentCamera;local available=camera and camera.ViewportSize.X-24 or 650
 for gui in titles do if gui.Parent then
  local base=gui:GetAttribute('TitleWidth') or 650;local height=gui:GetAttribute('TitleHeight') or 110
  local text=gui:FindFirstChild('Title');local far=0
  if camera and text and text.Text=='HALLOWEEN EVENT' and gui.Parent:IsA('BasePart') then
   local delta=camera.CFrame.Position-gui.Parent.Position
   local distance=Vector3.new(delta.X,0,delta.Z).Magnitude
   far=math.clamp((distance-35)/115,0,1);far=far*far*(3-2*far)
  end
  local scale=1-far*.5;local width=math.min(base,available*base/650)
  gui.Size=UDim2.fromOffset(width*scale,(available<500 and height*80/110 or height)*scale)
  gui.StudsOffsetWorldSpace=Vector3.new(0,far*10+math.sin(t*.85)*.55,0)
  if text then text.Rotation=math.sin(t*.65)*1.1;text.TextStrokeTransparency=.08+(.5+.5*math.sin(t*1.4))*.1 end
 end end
end)
