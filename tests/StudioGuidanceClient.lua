-- CLIENT disposable Play, cosmetic local preview only. Stop discards all changes.
assert(game:GetService('RunService'):IsStudio() and game.Players.LocalPlayer)
local p=game.Players.LocalPlayer;local P=require(game.ReplicatedStorage.Mining.Progression)
for _,name in {'Welcome','Daily','Hud'} do p.PlayerScripts[name].Enabled=false;local gui=p.PlayerGui:FindFirstChild(name);if gui then gui.Enabled=false end end
for _,key in {'LocalTutorialActive','LocalDailyActive','LocalGiftActive','LocalMerchantActive','LocalSettingsActive','LocalLevelActive'} do p:SetAttribute(key,false) end
p:SetAttribute('WorkshopTipSeen',true)
local root=p.Character.HumanoidRootPart;root.Anchored=true
local map=workspace.MiningValley;local panel=p.PlayerGui.GameInterface.MainPanel;local lock=p.PlayerGui.GameInterface.LevelLock
p:SetAttribute('XP',0);p:SetAttribute('ChecklistStep',1);root.CFrame=CFrame.new(0,3.5,110)
local arrows=workspace:WaitForChild('Tutorial floor arrows')
local function waitFor(fn,message)
 local deadline=os.clock()+12;repeat task.wait(.1) until fn() or os.clock()>deadline;assert(fn(),message)
end
waitFor(function()return arrows:GetAttribute('Destination')=='PickaxeShop' and #arrows:GetChildren()>0 end,'Initial pickaxe route missing')
p:SetAttribute('ChecklistStep',2)
waitFor(function()return arrows:GetAttribute('Destination')=='CopperWall' and #arrows:GetChildren()>0 end,'Purchase did not switch to the willow-side Clay route')
p:SetAttribute('ChecklistStep',0);task.wait(.7);assert(#arrows:GetChildren()==0,'Arrows stayed after the checklist was cleared')
p:RequestStreamAroundAsync(Vector3.new(-146,3,95))
local frame=map['Halloween forest']:GetAttribute('ForestFrame');root.CFrame=frame*CFrame.new(0,3,-10)
waitFor(function()return lock.Visible end,'Halloween lock not shown')
assert(not panel.Visible and lock.Card.Message.Text=='You need to be level 3 to access the Halloween event.')
p:SetAttribute('XP',P.XPForLevel(3));task.wait(.7);assert(not lock.Visible,'Halloween lock did not release at3')
local workshop=map:FindFirstChild('MinersShop');if not workshop then p:RequestStreamAroundAsync(Vector3.new(60,3,152));workshop=map:WaitForChild('MinersShop',8) end
assert(workshop,'Workshop not streamed');root.CFrame=workshop.CFrame*CFrame.new(0,0,-4)
p:SetAttribute('XP',P.XPForLevel(9))
waitFor(function()return lock.Visible and lock.Card.Heading.Text=='LEVEL 10 REQUIRED' end,'Workshop lock not shown')
assert(not panel.Visible and lock.Card.Message.Text=='You need to be level 10 to access the miners shop.')
for _,label in lock.Card:GetChildren() do if label:IsA('TextLabel') then assert(label.TextFits,'Lock text clipped') end end
p:SetAttribute('XP',P.XPForLevel(10));task.wait(.7)
assert(not lock.Visible and panel.Visible and panel:FindFirstChild('NewMiner',true),'Workshop did not unlock at10')
p:SetAttribute('XP',P.XPForLevel(9));task.wait(.3)
print('PASS actual client pickaxe->willow-side Clay arrows and clearing, event lock/release3, workshop popup/release10, text fit')
