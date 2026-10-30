-- Isolated synthetic torch stock and cloned rig; never grant a real player items.
local original=game.Players:GetPlayers()[1].Character;local prior=original.Archivable;original.Archivable=true;local rig=original:Clone();original.Archivable=prior
for _,v in rig:GetDescendants() do if v:IsA('LuaSourceContainer') or v:IsA('Tool') then v:Destroy() end end
local attrs=Instance.new('Folder');attrs.Name='ForestTorchFixture';attrs.Parent=workspace;attrs:SetAttribute('ProfileReady',true);attrs:SetAttribute('Torches',1);attrs:SetAttribute('TorchWear','120')
local tool=Instance.new('Tool');tool.RequiresHandle=false;tool:SetAttribute('TorchTool',true);tool.Parent=rig
local p={Character=rig};function p:GetAttribute(k)return attrs:GetAttribute(k)end;function p:SetAttribute(k,v)attrs:SetAttribute(k,v)end;function p:FindFirstChildOfClass()end
local forest=workspace.MiningValley:FindFirstChild('Halloween forest');local offset=forest and forest:GetAttribute('ForestFrame') or CFrame.identity
local service=require(game.ServerScriptService.TorchesService);local model
local ok,err=xpcall(function()
 rig.Parent=workspace;rig:PivotTo(offset*CFrame.lookAt(Vector3.new(0,3,32),Vector3.new(0,3,60)));task.wait(.5)
 assert(service.Place(p)=='Torch placed. Everyone can use its light. It cannot be picked up.')
 model=workspace.SharedTorches:GetChildren()[1];assert(model and attrs:GetAttribute('Torches')==0)
 local remain=model:GetAttribute('ExpiresAt')-workspace:GetServerTimeNow();assert(remain>595 and remain<=600,'Partial torch continues five-times placed life')
 local light=model:FindFirstChild('Torch light',true);assert(light and light.Enabled and light.Range==34 and light.Brightness==2)
 workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable;workspace.CurrentCamera.Focus=CFrame.new(0,3,43);workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(9,10,24),Vector3.new(0,3,43))
 print('PASS forest shared torch placement, partial durability600s, flame and stronger local light; fixture visible for review')
end,debug.traceback)
rig:Destroy();attrs:Destroy();assert(ok,err)
