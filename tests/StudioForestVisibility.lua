-- CLIENT disposable Play: cosmetic light fixtures only; no inventory or currency grants.
local p=game.Players.LocalPlayer;local root=p.Character.HumanoidRootPart;local forest=workspace.MiningValley['Halloween forest'];local frame=forest:GetAttribute('ForestFrame');local L=game.Lighting
_G.ForestSightPreview={Root=root.CFrame,Anchored=root.Anchored,Camera=workspace.CurrentCamera.CFrame,Type=workspace.CurrentCamera.CameraType}
for _,name in {'Welcome','Daily'} do local s=p.PlayerScripts:FindFirstChild(name);if s then s.Enabled=false end end
for _,name in {'Welcome','DailyRewards'} do local g=p.PlayerGui:FindFirstChild(name);if g then g.Enabled=false end end
p:SetAttribute('LocalTutorialActive',false);p:SetAttribute('LocalDailyActive',false)
root.Anchored=true;root.CFrame=frame*CFrame.new(0,3,42)
task.wait(2)
assert(p:GetAttribute('LocalHalloweenForest') and not L:FindFirstChildOfClass('Atmosphere'),'Forest uses distance fog')
local base=L.FogEnd;assert(base>55 and base<65,'Short unlit view')
local fixture=Instance.new('Model');fixture.Name='Disposable visibility torch';fixture:SetAttribute('ExpiresAt',workspace:GetServerTimeNow()+60);fixture.Parent=workspace
local holder=Instance.new('Part');holder.Anchored=true;holder.CanCollide=false;holder.CanQuery=false;holder.Transparency=1;holder.Position=root.Position+Vector3.new(0,1,0);holder.Parent=fixture
local light=Instance.new('PointLight');light.Name='Torch light';light.Brightness=2;light.Range=34;light.Parent=holder
task.wait(2);assert(L.FogEnd>base+35,'Nearby burning torch extends visibility')
holder.Position=root.Position+frame.RightVector*10
local wall=Instance.new('Part');wall.Anchored=true;wall.Size=Vector3.new(4,10,4);wall.Position=root.Position+frame.RightVector*5;wall.Parent=workspace
task.wait(2);assert(L.FogEnd<65,'Walls block torch visibility benefit');wall:Destroy()
holder.Position=root.Position+Vector3.new(0,1,0)
fixture:SetAttribute('ExpiresAt',workspace:GetServerTimeNow()-1);task.wait(2);assert(L.FogEnd<65,'Expired torch cannot extend visibility');fixture:Destroy()
root.CFrame=frame*CFrame.new(8,3,9);task.wait(2);assert(L.FogEnd>75,'Permanent entrance lantern extends visibility')
for _,v in workspace.MiningValley:GetDescendants() do if v:IsA('BillboardGui') and v.Name=='EventTitle' then assert(v.AlwaysOnTop and v.MaxDistance>=400 and v.Title.Text=='MINING VILLAGE','Return guidance visible') end end
root.CFrame=frame*CFrame.new(0,3,-5);task.wait(1);assert(not p:GetAttribute('LocalHalloweenForest') and L:FindFirstChildOfClass('Atmosphere'),'Village atmosphere restored')
for _,v in workspace.MiningValley:GetDescendants() do if v:IsA('BillboardGui') and v.Name=='EventTitle' then assert(not v.AlwaysOnTop and v.Title.Text=='HALLOWEEN EVENT','Village title respects obstacles') end end
root.CFrame=frame*CFrame.new(0,3,70);workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable;workspace.CurrentCamera.CFrame=frame*CFrame.lookAt(Vector3.new(0,6,64),Vector3.new(0,5,150))
print('PASS forest visibility: dark/torch/expired/lantern, visible home title, village restoration; no inventory grants')
