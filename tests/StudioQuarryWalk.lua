-- Disposable cloned humanoid: never move/grant/change the real player profile.
assert(game:GetService('RunService'):IsRunning() and game:GetService('RunService'):IsServer())
local original=game.Players:GetPlayers()[1].Character;local flag=original.Archivable;original.Archivable=true;local rig=original:Clone();original.Archivable=flag
for _,v in rig:GetDescendants() do if v:IsA('LuaSourceContainer') or v:IsA('Tool') then v:Destroy() end end
rig.Name='QuarryWalkFixture';local m=workspace.MiningValley;local q=m.ExplorationRooms['Limestone Arch Garden']['Limestone quarry'];local c=m.ExplorationRooms['Limestone Arch Garden']:GetAttribute('Center');local f=q:GetAttribute('ArchFrame')
local h=rig:FindFirstChildOfClass('Humanoid');local root=rig.HumanoidRootPart;rig.Parent=workspace;root:SetNetworkOwner(nil)
local attrs=Instance.new('Folder');attrs.Name='QuarryEnergyFixture';attrs.Parent=workspace;attrs:SetAttribute('ProfileReady',true)
local p={Character=rig};function p:GetAttribute(k)return attrs:GetAttribute(k)end;function p:SetAttribute(k,v)attrs:SetAttribute(k,v)end
local Sprint=require(game.ServerScriptService.SprintService)
local ok,err=xpcall(function()
 rig:PivotTo(f*CFrame.new(0,3,18));task.wait(.6)
 local function walk(target)
  h.WalkSpeed=16;h:MoveTo(target);local limit=os.clock()+6
  repeat task.wait(.1) until (root.Position-target).Magnitude<3.5 or os.clock()>limit
  assert((root.Position-target).Magnitude<3.5,'Walk blocked near '..tostring(root.Position)..' target '..tostring(target));assert(root.Position.Y>c.Y,'Fell through floor')
 end
 walk(f:PointToWorldSpace(Vector3.new(0,3,-18)))
 walk(c+Vector3.new(18,3,-8));walk(c+Vector3.new(28,3,24));walk(c+Vector3.new(14,3,38));walk(c+Vector3.new(28,3,24));walk(c+Vector3.new(18,3,-8));walk(c+Vector3.new(-4,3,-17));walk(q:GetAttribute('BenchFrame'):PointToWorldSpace(Vector3.new(0,3,-5)))
 local seat=q['Quarry stone bench'];rig:PivotTo(seat.CFrame*CFrame.new(0,3,0));task.wait(1.2);assert(seat.Occupant==h and h.SeatPart==seat,'Stone bench seating')
 Sprint.Reset(p,0);Sprint.Step(p,10);assert(attrs:GetAttribute('Energy')==2 and attrs:GetAttribute('Resting') and attrs:GetAttribute('RestRecoveryMultiplier')==2,'Native stone bench must recover2 at base rate over10seconds')
 print('PASS native cloned-rig arch/working-floor/shortcut approach walk, stone seat occupancy and2x recovery')
end,debug.traceback)
Sprint.Cleanup(p);rig:Destroy();attrs:Destroy();assert(ok,err)
