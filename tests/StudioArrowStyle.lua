local Route=require(game.ReplicatedStorage.Mining.TutorialRoute)
-- EDIT preview: native floor clearance, larger layered art and disposable real route.
assert(game:GetService('RunService'):IsStudio() and not game:GetService('RunService'):IsRunning())
local module=game.ReplicatedStorage.Mining.TutorialTrail:Clone();module.Parent=game.ReplicatedStorage.Mining;local Trail=require(module);module:Destroy()
local folder=Instance.new('Folder');folder.Name='ArrowStyleAcceptance';folder:SetAttribute('Camera',workspace.CurrentCamera.CFrame);folder:SetAttribute('Focus',workspace.CurrentCamera.Focus);folder:SetAttribute('CameraType',workspace.CurrentCamera.CameraType.Name);folder.Parent=workspace
local map=workspace.MiningValley
local target=Route.ObjectiveTarget(map,"PickaxeShop",Vector3.new(0,3,110));local path=game:GetService('PathfindingService'):CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false,WaypointSpacing=5})
path:ComputeAsync(Vector3.new(0,3,110),target+Vector3.new(0,3,0));assert(path.Status==Enum.PathStatus.Success)
local points={Vector3.new(0,3,110)};for _,v in path:GetWaypoints() do table.insert(points,v.Position) end;path:Destroy()
local count=Trail.Render(folder,map,points);assert(count>3 and #folder:GetChildren()==count*6,'Missing layered arrows')
for _,part in folder:GetChildren() do
 assert(part:GetAttribute('HoverHeight')>=.7 and part.Size.X>=.36,'Small or buried arrow')
 assert(not part.CanCollide and not part.CanTouch and not part.CanQuery)
end
-- A raised shoulder lies under an arm but outside the centre ray.
local terrain=Instance.new('Folder');terrain.Name='UnevenFixture';terrain.Parent=workspace
for _,spec in {{Vector3.new(12,1,12),Vector3.new(400,20,300)},{Vector3.new(1,1.2,2),Vector3.new(401.5,21.1,299)}} do
 local part=Instance.new('Part');part.Size=spec[1];part.Position=spec[2];part.Anchored=true;part.Parent=terrain
end
local art=Instance.new('Folder');art.Parent=workspace
Trail.Render(art,terrain,{Vector3.new(400,23,303),Vector3.new(400,23,294)})
local lifted=false;for _,part in art:GetChildren() do if part:GetAttribute('HoverHeight')>1.5 then lifted=true end end
assert(lifted,'Raised ground beneath an arm was ignored');art:Destroy();terrain:Destroy()
local first=folder:GetChildren()[1];local before=first.CFrame.Position;local alpha=first.Transparency;task.wait(.45)
assert((first.Position-before).Magnitude<.001 and math.abs(first.Transparency-alpha)>.02,'Sequential fade must animate without bobbing')
local started=folder:GetAttribute('AnimationStarted');local old=folder:GetChildren()[1]
Trail.Render(folder,map,points)
assert(folder:GetAttribute('AnimationStarted')==started,'Walking updates must retain chase clock')
assert(old.Parent==folder,'Old route must crossfade rather than disappear immediately')
task.wait(.35)
assert(not old.Parent and #folder:GetChildren()==count*6,'Retired arrows must clean up without stacking')
local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable;camera.Focus=CFrame.new(-36,0,87);camera.CFrame=CFrame.lookAt(Vector3.new(5,28,128),Vector3.new(-36,0,87))
print('PASS larger six-piece arrows,0.7stud hover, uneven shoulder clearance and noncollision; preview in Workspace.ArrowStyleAcceptance')
