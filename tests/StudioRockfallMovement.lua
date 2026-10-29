-- CLIENT disposable Play: actual walking/jumping against Road1, with local state restored.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer;local root=p.Character.HumanoidRootPart;local hum=p.Character:FindFirstChildOfClass("Humanoid")
local saved,anchored=root.CFrame,root.Anchored;local gate=workspace.MiningValley.Shortcuts.Road1
local clear=p.Shortcuts:GetAttribute("Road1");local controls=require(p.PlayerScripts.PlayerModule):GetControls()
local connection
local ok,err=xpcall(function()
 p.Shortcuts:SetAttribute("Road1",false);task.wait(.1)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={workspace.MiningValley};params.RespectCanCollide=true
 local floor=workspace:Raycast(gate.CFrame:PointToWorldSpace(Vector3.new(0,12,14)),Vector3.new(0,-70,0),params);assert(floor)
 controls:Disable();root.Anchored=false;root.CFrame=CFrame.new(floor.Position+Vector3.new(0,3,0))*gate.CFrame.Rotation
 local started=os.clock()
 connection=game:GetService("RunService").RenderStepped:Connect(function()
  hum:Move(gate.CFrame.LookVector,false);hum.Jump=math.floor((os.clock()-started)*3)%2==0
 end)
 task.wait(3)
 local at=gate.CFrame:PointToObjectSpace(root.Position)
 assert(at.Z>3.5 and at.Z<11,"Walk/jump bypass or no forward movement: "..tostring(at))
 print("PASS ROCKFALL MOVEMENT: actual walking and repeated jumps stopped before seal",at)
end,debug.traceback)
if connection then connection:Disconnect() end
hum:Move(Vector3.zero);hum.Jump=false;root.Anchored=anchored;root.CFrame=saved;controls:Enable();p.Shortcuts:SetAttribute("Road1",clear)
assert(ok,err)
