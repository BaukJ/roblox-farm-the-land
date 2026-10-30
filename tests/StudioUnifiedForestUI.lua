-- CLIENT disposable Play: camera/local character position only; no inventory grants.
local p=game.Players.LocalPlayer;local m=workspace.MiningValley;local f=m['Halloween forest']:GetAttribute('ForestFrame');local r=p.Character.HumanoidRootPart
_G.UnifiedForestPreview={Root=r.CFrame,Anchored=r.Anchored,Clock=game.Lighting.ClockTime,Camera=workspace.CurrentCamera.CFrame,Type=workspace.CurrentCamera.CameraType}
p.PlayerScripts.Welcome.Enabled=false;p.PlayerGui.Welcome.Enabled=false;p:SetAttribute('LocalTutorialActive',false)
r.Anchored=true;r.CFrame=f*CFrame.new(0,3,32)
workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable;workspace.CurrentCamera.CFrame=f*CFrame.lookAt(Vector3.new(10,10,20),Vector3.new(0,7,85))
task.wait(.9)
assert(p:GetAttribute('LocalHalloweenForest') and game.Lighting.ClockTime<1,'Local forest night')
for _,v in m:GetDescendants() do if v:IsA('BillboardGui') and v.Name=='EventTitle' then assert(v.Title.Text=='MINING VILLAGE','Forest return sign') end end
assert(p.PlayerScripts.Consume and p.PlayerScripts.ToolBar and p.PlayerScripts.Mining and p.PlayerGui.ForestTrader,'Full item controls and trader available')
local art=workspace:FindFirstChild('Forest spider graphics');assert(art and #art:GetChildren()>=13,'Spiders render in shared place')
print('PASS integrated forest client: night sky, MINING VILLAGE sign, all item controls/trader and spider graphics')
