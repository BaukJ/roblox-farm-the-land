-- Disposable rig only. Main path or forest trail selected from authored map role.
assert(game:GetService('RunService'):IsRunning() and game:GetService('RunService'):IsServer())
local original=game.Players:GetPlayers()[1].Character;local old=original.Archivable;original.Archivable=true;local rig=original:Clone();original.Archivable=old
for _,v in rig:GetDescendants() do if v:IsA('LuaSourceContainer') or v:IsA('Tool') then v:Destroy() end end
rig.Name='EventWalkFixture';rig.Parent=workspace;local root=rig.HumanoidRootPart;root:SetNetworkOwner(nil);local h=rig.Humanoid;h.WalkSpeed=16
local forest=workspace.MiningValley:GetAttribute('EventWorld');local points=forest and {Vector3.new(0,3,19),Vector3.new(0,3,42),Vector3.new(-23,3,73),Vector3.new(-16,3,108),Vector3.new(15,3,132)} or {Vector3.new(-42,3,95),Vector3.new(-92,3,95),Vector3.new(-142,3,95)}
local ok,err=xpcall(function()
 rig:PivotTo(CFrame.new(points[1]));task.wait(.6)
 for n=2,#points do h:MoveTo(points[n]);local limit=os.clock()+7;repeat task.wait(.1) until (root.Position-points[n]).Magnitude<3.5 or os.clock()>limit;assert((root.Position-points[n]).Magnitude<3.5,'Walk blocked '..tostring(root.Position)) end
 print('PASS cloned rig event path walk',forest and 'forest' or 'village')
end,debug.traceback);rig:Destroy();assert(ok,err)
