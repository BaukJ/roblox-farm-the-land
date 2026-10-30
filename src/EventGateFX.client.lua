local Run=game:GetService('RunService');local map=workspace:WaitForChild('MiningValley');local titles={}
local function added(v)if v:IsA('BillboardGui') and v.Name=='EventTitle' then titles[v]=true end end
for _,v in map:GetDescendants() do added(v) end;map.DescendantAdded:Connect(added);map.DescendantRemoving:Connect(function(v)titles[v]=nil end)
Run.RenderStepped:Connect(function()
 local t=workspace:GetServerTimeNow();local camera=workspace.CurrentCamera;local width=camera and math.min(650,camera.ViewportSize.X-24) or 650
 for gui in titles do if gui.Parent then gui.Size=UDim2.fromOffset(width,width<500 and 80 or 110);gui.StudsOffsetWorldSpace=Vector3.new(0,math.sin(t*.85)*.55,0);local text=gui:FindFirstChild('Title');if text then text.Rotation=math.sin(t*.65)*1.1;text.TextStrokeTransparency=.08+(.5+.5*math.sin(t*1.4))*.1 end end end
end)
