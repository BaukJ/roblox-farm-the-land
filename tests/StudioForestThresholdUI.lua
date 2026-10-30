local p=game.Players.LocalPlayer;local r=p.Character.HumanoidRootPart;local f=workspace.MiningValley['Halloween forest']:GetAttribute('ForestFrame')
_G.UnifiedForestPreview={Root=r.CFrame,Anchored=r.Anchored,Clock=game.Lighting.ClockTime,Camera=workspace.CurrentCamera.CFrame,Type=workspace.CurrentCamera.CameraType}
p.PlayerScripts.Welcome.Enabled=false;p.PlayerGui.Welcome.Enabled=false;p:SetAttribute('LocalTutorialActive',false)
r.Anchored=true;r.CFrame=f*CFrame.new(0,3,-8);workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable;workspace.CurrentCamera.CFrame=f*CFrame.lookAt(Vector3.new(0,9,-55),Vector3.new(0,10,60));task.wait(.8)
assert(not p:GetAttribute('LocalHalloweenForest') and game.Lighting.ClockTime>5,'Village side remains daylight');assert(not p.PlayerGui:FindFirstChild('SeasonalGateFade'),'No gate fade/teleport overlay')
print('PASS visible forest before the gate: daylight retained and no teleport overlay')
