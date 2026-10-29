-- SERVER in disposable Play. A cloned rig tests physics without moving a player.
assert(game:GetService('RunService'):IsStudio() and game:GetService('RunService'):IsRunning())
local player=game.Players:GetPlayers()[1];local character=player.Character or player.CharacterAdded:Wait()
local old=character.Archivable;character.Archivable=true;local rig=character:Clone();character.Archivable=old
rig.Name='CopperCaveWalkFixture'
for _,v in rig:GetDescendants() do if v:IsA('LuaSourceContainer') or v:IsA('Tool') then v:Destroy() end end
local cave=workspace.MiningValley.ExplorationRooms['Copper Cart Hollow']['Hollow expansion']:GetAttribute('CaveFrame')
local ok,err=xpcall(function()
 rig.Parent=workspace;rig:PivotTo(cave*CFrame.new(0,3,-9))
 local root=rig.HumanoidRootPart;root:SetNetworkOwner(nil)
 local human=rig:FindFirstChildOfClass('Humanoid');human.WalkSpeed=16
 task.wait(.3);human:MoveTo(cave:PointToWorldSpace(Vector3.new(0,3,34)))
 local deadline=os.clock()+5
 repeat task.wait(.1) until cave:PointToObjectSpace(root.Position).Z>31 or os.clock()>deadline
 local at=cave:PointToObjectSpace(root.Position)
 assert(at.Z>31 and at.Y>1 and at.Y<6,'Rig could not enter and walk to back of cave: '..tostring(at))
 human:MoveTo(cave:PointToWorldSpace(Vector3.new(7,3,-9)))
 deadline=os.clock()+5
 repeat task.wait(.1) until cave:PointToObjectSpace(root.Position).Z< -6 or os.clock()>deadline
 at=cave:PointToObjectSpace(root.Position);assert(at.Z< -6 and at.Y>1,'Rig could not walk back out: '..tostring(at))
 print('PASS COPPER CAVE PHYSICS: rig walked in along rails and back out; no player progress changed')
end,debug.traceback)
rig:Destroy();assert(ok,err)
