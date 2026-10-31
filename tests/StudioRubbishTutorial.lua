-- Disposable Play: run on SERVER first to prepare the authoritative position,
-- then CLIENT to test automatic first-open introduction. No possessions changed.
assert(game:GetService('RunService'):IsStudio())
if game:GetService('RunService'):IsServer() then
 local p=game.Players:GetPlayers()[1];local root=p.Character.HumanoidRootPart
 root.Anchored=true;root.CFrame=CFrame.new(-31,3.2,143)
 assert(require(game.ServerScriptService.SharedBinService).Near(p)=='BinLeft')
 print('Rubbish tutorial preview positioned; run same fixture on Client next');return
end
local p=game.Players.LocalPlayer
p.PlayerScripts.Daily.Enabled=false;local daily=p.PlayerGui:FindFirstChild('Daily');if daily then daily.Enabled=false end
p:SetAttribute('CrownTipSeen',true);p:SetAttribute('LeaderboardTipSeen',true);p:SetAttribute('TutorialSeenStep',3);p:SetAttribute('LocalDailyActive',false);p:SetAttribute('EnergyTipSeen',true)
p:RequestStreamAroundAsync(Vector3.new(-31,3.2,143))
local root=p.Character.HumanoidRootPart;root.Anchored=true;root.CFrame=CFrame.new(-31,3.2,143)
task.wait(1.5)
local gui=p.PlayerGui.Welcome;local expected="Put items in the rubbish bin you no longer want, they will disappear eventually. Maybe someone else might want it too... One man's trash is another man's gold!"
assert(p:GetAttribute('LocalMenuMode')=='SharedBin' and p:GetAttribute('RubbishBinTipTriggered'),'First opening did not request bin introduction')
assert(gui.Enabled,'First-open rubbish tutorial hidden')
local found=false
for _,v in gui:GetDescendants() do if v:IsA('TextLabel') and v.Text==expected then assert(v.TextFits,'Rubbish bin introduction clipped');found=true end end
assert(found,'Exact tutorial text missing')
assert(p.PlayerGui.GameInterface.MainPanel.ShopHeading.Text:find('RUBBISH BIN',1,true))
print('PASS first-open Rubbish Bin: native server trigger, exact tutorial copy, text fit and menu title; preview only',p.PlayerGui.GameInterface.AbsoluteSize)
