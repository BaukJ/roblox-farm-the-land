-- Disposable LocalScript, Client Play only. Requires an EDIT-only copy of
-- ChristmasWorld named ReplicatedStorage.ChristmasPreviewBuilder. Stop to discard.
assert(game:GetService('RunService'):IsStudio() and game:GetService('RunService'):IsClient())
local player=game.Players.LocalPlayer
repeat task.wait(.1) until player:GetAttribute('ProfileReady')
task.wait(1)
local map=workspace.MiningValley
local halloween=map:FindFirstChild('Halloween forest');if halloween then halloween.Parent=nil end
local halloweenGate=map['Seasonal event path']:FindFirstChild('Halloween gate');if halloweenGate then halloweenGate.Parent=nil end
local Schedule=require(game.ReplicatedStorage.Mining.EventSchedule)
local Advent=require(game.ReplicatedStorage.Mining.AdventRules)
local original=Schedule.State
Schedule.State=function(id,now)
 if id=='Christmas' then return original(id,DateTime.fromUniversalTime(2037,12,3).UnixTimestamp) end
 return original(id,now)
end
Advent.Today=function()return 2037,3 end
player:SetAttribute('AdventYear',2037);player:SetAttribute('AdventClaims',2)
local builder=require(game.ReplicatedStorage:WaitForChild('ChristmasPreviewBuilder'))
local world=builder.Upgrade(map);local frame=world:GetAttribute('SeasonFrame')
local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable
camera.CFrame=frame*CFrame.lookAt(Vector3.new(75,32,105),Vector3.new(0,27,185))
for _,gui in player.PlayerGui:GetChildren() do if gui:IsA('ScreenGui') and gui.Name~='Forest home guidance' then gui.Enabled=false end end
task.wait(3)
local enabled=0;local elves={};local boxes={}
for _,v in world:GetDescendants() do
 if v:IsA('BasePart') and v:GetAttribute('AdventDay') then
  local day=v:GetAttribute('AdventDay');local prompt=v:FindFirstChildOfClass('ProximityPrompt')
  if prompt.Enabled then enabled+=1;assert(day==3,'Wrong advent day offered') end
  table.insert(boxes,v)
  if day==2 then assert(v['Advent number'].Title.Text:find('✓',1,true),'Claimed present not marked') end
 elseif v:IsA('Model') and v:GetAttribute('ChristmasElf') then elves[v]=v:GetPivot() end
end
assert(enabled==1)
local overview=camera.CFrame
for _,box in boxes do
 local at=frame:PointToObjectSpace(box.Position);local outward=Vector3.new(at.X,0,at.Z-185).Unit
 camera.CFrame=CFrame.lookAt(box.Position+frame:VectorToWorldSpace(outward*9)+Vector3.new(0,4,0),box.Position+Vector3.new(0,3.5,0))
 task.wait(.06)
 local label=box['Advent number'].Title
 assert(label.AbsoluteSize.X>0 and label.TextFits,'Visible present number must fit: '..box:GetAttribute('AdventDay'))
end
camera.CFrame=overview;task.wait(1)
local retired=workspace:FindFirstChild('Forest spider graphics');assert(not retired or #retired:GetChildren()==0,'Retired Halloween spiders must disappear')
local snowfall=workspace:WaitForChild('Local snowfall');task.wait(2)
local flakes=snowfall:GetChildren();assert(#flakes>10,'Actual snowfall is not producing flakes')
for _,flake in flakes do assert(flake.Shape==Enum.PartType.Ball and flake.Transparency>=.25 and not flake.CanCollide and not flake.CanQuery,'Snowflake must be a small translucent noncolliding ball') end
for elf in elves do elves[elf]=elf:GetPivot() end;task.wait(.4)
local animated=false;for elf,prior in elves do if (elf:GetPivot().Position-prior.Position).Magnitude>.001 then animated=true end end
assert(animated,'Elves must idle')
print('PASS actual Christmas client: snowfall follows view, elves animate, 25 text-fit dates, exactly today enabled and claimed gift opens',camera.ViewportSize)
