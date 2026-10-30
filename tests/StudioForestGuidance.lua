-- CLIENT disposable Play; no profile changes. Desktop or portrait.
local p=game.Players.LocalPlayer;local root=p.Character.HumanoidRootPart;local f=workspace.MiningValley['Halloween forest']:GetAttribute('ForestFrame');local c=workspace.CurrentCamera
root.Anchored=true;root.CFrame=f*CFrame.new(0,3,70);c.CameraType=Enum.CameraType.Scriptable;c.CFrame=f*CFrame.lookAt(Vector3.new(0,6,140),Vector3.new(0,30,0));task.wait(.8)
local words=p.PlayerGui['Forest home guidance'].Home
assert(words.Visible and words.Text=='MINING VILLAGE' and words.TextFits,'Readable return guidance beyond fog')
assert(words.AbsoluteSize.X<=c.ViewportSize.X*.93,'Phone width respected')
root.CFrame=f*CFrame.new(0,3,-5);task.wait(.8);assert(not words.Visible,'Home overlay hidden in village')
root.CFrame=f*CFrame.new(0,3,70);task.wait(.8);assert(words.Visible,'Home overlay returns on re-entry')
print('PASS projected home guidance: beyond fog, text fits, viewport width, village exit and forest re-entry')
