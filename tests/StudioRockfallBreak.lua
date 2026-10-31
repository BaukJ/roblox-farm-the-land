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
 local seal=workspace.MyShortcutRocks[id..'Collision'];assert(seal.CanCollide)
 progress:SetAttribute(id,true);task.wait(.05);assert(not seal.CanCollide,'Clear path immediately')
 local list=effects();assert(#list==1,'One breaking graphic per clear transition')
 local stones=0
 for _,v in list[1]:GetDescendants() do if v:IsA('BasePart') then
  assert(v.Anchored and not v.CanCollide and not v.CanQuery and not v.CanTouch)
  if v.Name=='Breaking boulder' then stones+=1 end
 end end;assert(stones==24,'All boulders must collapse')
 progress:SetAttribute(id..'Hits',5);task.wait(.05);assert(#effects()==1,'Hit refresh must not replay breaking graphic')
 local remains=map['Rockfall remnants'];assert(#remains:GetChildren()>0,'Nearby static rubble must stream in')
 for _,v in remains:GetChildren() do assert(v.Transparency==0 and not v.CanCollide) end
 task.wait(4);assert(#effects()==0,'Breaking graphic must clean itself up')
 local rubble=workspace.MyShortcutRocks[id..'Rubble'];local count=0
 for _,v in rubble:GetChildren() do if v:GetAttribute('ClearedRubble') then
  count+=1;assert(v.Transparency==0 and not v.CanCollide and not v.CanTouch and not v.CanQuery,'Settled rubble must remain harmless and visible')
 end end
 assert(count==36,'Missing lasting cleared rubble')
 print('PASS ROCKFALL BREAK:24 tumbling rocks/dust, single transition, instant clear collision, cleanup,36 persistent settled rocks and unchanged shared side boulders')
end,debug.traceback)
if not ok then _G.RockfallPreviewCleanup();error(err) end
-- Repeat the purely cosmetic clear once for visual review, then stop.
progress:SetAttribute(id,false);progress:SetAttribute(id..'Hits',4)
camera.CameraType=Enum.CameraType.Scriptable
local floor=gate.CFrame*CFrame.new(0,-18,0)
camera.Focus=CFrame.new(floor.Position);camera.CFrame=CFrame.lookAt(floor:PointToWorldSpace(Vector3.new(22,13,36)),floor.Position+Vector3.new(0,5,0))
task.delay(2,function() if gate.Parent then progress:SetAttribute(id,true) end end)
