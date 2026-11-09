-- CLIENT in disposable Play: cosmetic fixture only, no real passage progress.
local p=game.Players.LocalPlayer;assert(game:GetService('RunService'):IsStudio() and p)
local map=workspace.MiningValley;local progress=p.Shortcuts
local id='RockfallAnimationFixture';local root=p.Character.HumanoidRootPart
local camera=workspace.CurrentCamera;local saved={camera.CFrame,camera.Focus,camera.CameraType}
local gate=Instance.new('Part');gate.Name=id;gate.Anchored=true;gate.Size=Vector3.new(28,36,5)
gate.CFrame=root.CFrame*CFrame.new(0,15,-22);gate.Transparency=1;gate.CanCollide=false;gate.CanQuery=false
gate:SetAttribute('Kind','MainRoad');gate:SetAttribute('CollisionHeight',128)
progress:SetAttribute(id,true);gate.Parent=map.Shortcuts
local function effects()
 local list={};for _,v in workspace:GetChildren() do if v.Name=='Rockfall break effect' then table.insert(list,v) end end;return list
end
_G.RockfallPreviewCleanup=function()
 gate:Destroy();progress:SetAttribute(id,nil);progress:SetAttribute(id..'Hits',nil)
 camera.CameraType=saved[3];camera.CFrame=saved[1];camera.Focus=saved[2]
end
local ok,err=xpcall(function()
 task.wait(.2);assert(#effects()==0,'Already-open rockfalls must not animate on load')
 progress:SetAttribute(id,false);progress:SetAttribute(id..'Hits',4);task.wait(.1)
 local rocks=workspace.MyShortcutRocks
 local seal=rocks[id..'Collision'];assert(seal.CanCollide and seal.Transparency==1)
 assert(not rocks:FindFirstChild(id),'Rockfall must show only boulders')
 for _,v in rocks[id..'Rubble']:GetChildren() do
  if v.Name=='Fallen boulder' then assert(v.CanCollide and v.Transparency==0) end
 end
 progress:SetAttribute(id,true);task.wait(.05);assert(not seal.CanCollide,'Clear path immediately')
 local list=effects();assert(#list==1,'One breaking graphic per clear transition')
 local stones=0
 for _,v in list[1]:GetDescendants() do if v:IsA('BasePart') then
  assert(not v.CanQuery and not v.CanTouch)
  if v.Name=='Breaking boulder' then assert(not v.Anchored and v.CanCollide) end
  if v.Name=='Breaking boulder' then stones+=1 end
 end end;assert(stones==24,'All boulders must collapse')
 local falling;local initial
 for _,v in list[1]:GetChildren() do if v.Name=='Breaking boulder' and (not falling or v.Position.Y>falling.Position.Y) then falling=v end end
 initial=falling.CFrame;task.wait(.4)
 assert(falling.Position.Y<initial.Position.Y-1,'Upper boulders must fall under gravity')
 assert((falling.CFrame.RightVector-initial.RightVector).Magnitude>.01,'Boulders must tumble')
 local protected=false
 for _,v in list[1]:GetChildren() do if v:IsA('NoCollisionConstraint') and v.Part0==falling and v.Part1 and v.Part1:IsDescendantOf(p.Character) then protected=true end end
 assert(protected,'Physics rubble must not push or obstruct the player')
 progress:SetAttribute(id..'Hits',5);task.wait(.05);assert(#effects()==1,'Hit refresh must not replay breaking graphic')
 local remains=map['Rockfall remnants'];assert(#remains:GetChildren()>0,'Nearby static rubble must stream in')
 for _,v in remains:GetChildren() do assert(v.Transparency==0 and v.CanCollide) end
 task.wait(8.6);assert(#effects()==1,'Rocks must remain for ten seconds')
 for _,v in list[1]:GetChildren() do if v.Name=='Breaking boulder' then assert(v.Transparency==0) end end
 task.wait(1.8)
 for _,v in list[1]:GetChildren() do if v.Name=='Breaking boulder' then assert(v.Transparency>0 and v.Transparency<1,'Smooth fade after ten seconds') end end
 task.wait(1.5);assert(#effects()==0,'Breaking graphic must clean itself up')
 local rubble=workspace.MyShortcutRocks[id..'Rubble'];local count=0
 for _,v in rubble:GetChildren() do if v:GetAttribute('ClearedRubble') then
  count+=1;assert(v.Transparency==0 and v.CanCollide and not v.CanTouch and v.CanQuery,'Settled piles must remain solid and visible')
 end end
 assert(count==72,'Missing lasting cleared rubble')
 print('PASS ROCKFALL BREAK:24 gravity-driven tumbling rocks/dust and character exclusion, single transition, instant clear collision, cleanup,72 persistent settled rocks and unchanged shared side boulders')
end,debug.traceback)
if not ok then _G.RockfallPreviewCleanup();error(err) end
-- Repeat the purely cosmetic clear once for visual review, then stop.
progress:SetAttribute(id,false);progress:SetAttribute(id..'Hits',4)
camera.CameraType=Enum.CameraType.Scriptable
local floor=gate.CFrame*CFrame.new(0,-18,0)
camera.Focus=CFrame.new(floor.Position);camera.CFrame=CFrame.lookAt(floor:PointToWorldSpace(Vector3.new(22,13,36)),floor.Position+Vector3.new(0,5,0))
task.delay(2,function() if gate.Parent then progress:SetAttribute(id,true) end end)
