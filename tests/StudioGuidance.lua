local Route=require(game.ReplicatedStorage.Mining.TutorialRoute)
-- EDIT only. Disposable paths, arrow art, synthetic rig and level-lock UI.
assert(game:GetService('RunService'):IsStudio() and not game:GetService('RunService'):IsRunning())
local mining=game.ReplicatedStorage.Mining;local P=require(mining.Progression);local Access=require(mining.AccessRules);local Trail=require(mining.TutorialTrail)
local source=mining.UI:Clone();source.Parent=mining;local UI=require(source);source:Destroy()
local map=workspace.MiningValley
local old=workspace:FindFirstChild('GuidanceAcceptance');if old then old:Destroy() end
local oldGui=game.CoreGui:FindFirstChild('GuidancePopupPreview');if oldGui then oldGui:Destroy() end
local fixture=Instance.new('Folder');fixture.Name='GuidanceAcceptance';fixture:SetAttribute('PriorCamera',workspace.CurrentCamera.CFrame);fixture.Parent=workspace
local rig=Instance.new('Model');rig.Name='SyntheticAccessRig';rig.Parent=fixture
local root=Instance.new('Part');root.Name='HumanoidRootPart';root.Size=Vector3.new(2,2,1);root.Anchored=true;root.CanCollide=false;root.Parent=rig;rig.PrimaryPart=root
local h=Instance.new('Humanoid');h.HipHeight=2;h.Parent=rig
local attrs={ProfileReady=true,XP=P.XPForLevel(2)}
local p={Character=rig,Parent=true,UserId=0};function p:GetAttribute(k)return attrs[k]end;function p:SetAttribute(k,v)attrs[k]=v end
local oldModule=game.ServerScriptService:FindFirstChild('GuidanceEventFixture');if oldModule then oldModule:Destroy() end
local module=game.ServerScriptService.EventTravel:Clone();module.Name='GuidanceEventFixture';module.Source=module.Source:gsub("game.ReplicatedStorage.Mining.Feedback:FireClient%(player,Access.Message%('Halloween'%),'LevelLocked','Halloween'%)","player:SetAttribute('TestLockNotice',true)");module.Parent=game.ServerScriptService
local Event=require(module)
local forest=map['Halloween forest'];local frame=forest:GetAttribute('ForestFrame')
for _,point in {Vector3.new(0,3,1),Vector3.new(0,3,60),Vector3.new(30,3,160)} do
 rig:PivotTo(frame*CFrame.new(point));local before=root.Position;Event.Step(p,os.clock())
 local after=frame:PointToObjectSpace(root.Position)
 assert(after.Z< -3 and (root.Position-before).Magnitude>3 and attrs.TestLockNotice,'Level2 entered forest')
end
attrs.XP=P.XPForLevel(3);rig:PivotTo(frame*CFrame.new(0,3,1));local before=root.Position;Event.Step(p,os.clock());assert((root.Position-before).Magnitude<.01,'Level3 should walk through continuously')
rig:Destroy();module:Destroy()
local paths={};local origin=Vector3.new(0,3,110)
for step,event in {"Wooden","MineClay","SellClay","ContinuousMining","Bench","BuyBread","MineCopper","SellCopper","EatBreadOnBench"} do
 local target=assert(Route.ObjectiveTarget(map,Route.ObjectiveStage(event),origin),'Missing tutorial destination')
 local path=game:GetService('PathfindingService'):CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false,WaypointSpacing=5})
 path:ComputeAsync(origin,target+Vector3.new(0,3,0));assert(path.Status==Enum.PathStatus.Success,'No native tutorial path for step '..step)
 local points={origin};for _,v in path:GetWaypoints() do table.insert(points,v.Position) end
 local art=Instance.new('Folder');art.Name='Step'..step;art.Parent=fixture
 local count=Trail.Render(art,map,points);assert(count>2,'Missing floor arrows')
 for _,part in art:GetChildren() do assert(part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery,'Arrow affects gameplay') end
 paths[step]=points;origin=target+Vector3.new(0,3,0);path:Destroy()
end
assert(Route.ObjectiveStage("EatBread")==nil)
local gui=Instance.new('ScreenGui');gui.Name='GuidancePopupPreview';gui.IgnoreGuiInset=true;gui.Parent=game.CoreGui
local shade,title,message=UI.LevelLock(gui,function()end);shade.Visible=true
for _,width in {360,780} do for _,kind in {'Halloween','Miners'} do
 shade.Card.Size=UDim2.fromOffset(math.min(360,width-24),220);title.Text='LEVEL '..Access.Levels[kind]..' REQUIRED';message.Text=Access.Message(kind)
 task.wait(.1);assert(title.TextFits and message.TextFits,'Lock popup clipped at '..width)
end end
title.Text='LEVEL 3 REQUIRED';message.Text=Access.Message('Halloween')
print('PASS native level2 forest crossing/restored positions rejected, level3 continuous; checklist destinations, noncollision floor arrows and360/780 popup fit')
-- After screenshots: remove CoreGui.GuidancePopupPreview and Workspace.GuidanceAcceptance,
-- restoring CurrentCamera.CFrame from fixture.PriorCamera first.
