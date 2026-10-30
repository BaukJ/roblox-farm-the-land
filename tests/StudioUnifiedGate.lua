-- SERVER Play: clone walks through the real gate with Sprint and Event services active.
assert(game:GetService('RunService'):IsRunning() and game:GetService('RunService'):IsServer())
local map=workspace.MiningValley;local f=map['Halloween forest']:GetAttribute('ForestFrame');local Sprint=require(game.ServerScriptService.SprintService);local Event=require(game.ServerScriptService.EventTravel)
local original=game.Players:GetPlayers()[1].Character;local prior=original.Archivable;original.Archivable=true;local rig=original:Clone();original.Archivable=prior
for _,v in rig:GetDescendants() do if v:IsA('LuaSourceContainer') or v:IsA('Tool') then v:Destroy() end end
rig.Name='ContinuousForestWalkFixture';rig.Parent=workspace;local root=rig.HumanoidRootPart;root:SetNetworkOwner(nil);local h=rig.Humanoid
local tool=Instance.new('Tool');tool.RequiresHandle=false;tool:SetAttribute('Wear',123);tool.Parent=rig
local attrs={ProfileReady=true,Bread=2,Torches=1,TeleportCrystals=2};local p={Character=rig,UserId=0,Parent=true};function p:GetAttribute(k)return attrs[k]end;function p:SetAttribute(k,v)attrs[k]=v end
local ok,err=xpcall(function()
 rig:PivotTo(f*CFrame.new(0,3,-18));task.wait(.6);Sprint.Reset(p,55)
 local points={Vector3.new(0,3,-3),Vector3.new(0,3,3),Vector3.new(0,3,18),Vector3.new(0,3,42),Vector3.new(-23,3,73),Vector3.new(0,3,42),Vector3.new(0,3,3),Vector3.new(0,3,-18)}
 for _,localPoint in points do
  local target=f:PointToWorldSpace(localPoint);h:MoveTo(target);local limit=os.clock()+7;local previous=root.Position
  repeat task.wait(.1);Sprint.Step(p,.1);Event.Step(p,os.clock());assert((root.Position-previous).Magnitude<8,'Unexpected position reset/teleport');assert(not attrs.Teleporting,'Gate must not teleport');previous=root.Position until (root.Position-target).Magnitude<3.5 or os.clock()>limit
  assert((root.Position-target).Magnitude<3.5,'Continuous route blocked at '..tostring(root.Position))
 end
 assert(tool.Parent==rig and tool:GetAttribute('Wear')==123 and attrs.Bread==2 and attrs.Torches==1 and attrs.TeleportCrystals==2)
 print('PASS physical forest walk: village -> shared gate -> forest trail -> village; Sprint recovery active; no teleport/reset or inventory changes')
end,debug.traceback)
Sprint.Cleanup(p);rig:Destroy();assert(ok,err)
