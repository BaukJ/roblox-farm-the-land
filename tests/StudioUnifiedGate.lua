-- SERVER disposable Play: isolated rig/wallet; never grant player items.
assert(game:GetService('RunService'):IsStudio() and game:GetService('RunService'):IsRunning())
local map=workspace.MiningValley;local forest=map['Halloween forest'];local Event=require(game.ServerScriptService.EventTravel);local Positions=require(game.ServerScriptService.PlayerPosition)
local villageGate=map['Seasonal event path']['Halloween gate'];local forestGate=forest['Halloween gate']
local fixture=Instance.new('Model');fixture.Name='UnifiedGateAcceptance';fixture.Parent=workspace
local root=Instance.new('Part');root.Name='HumanoidRootPart';root.Size=Vector3.new(2,2,1);root.CanCollide=false;root.Parent=fixture;fixture.PrimaryPart=root;local balance=Instance.new('BodyForce');balance.Force=Vector3.new(0,root:GetMass()*workspace.Gravity,0);balance.Parent=root
local tool=Instance.new('Tool');tool.Name='Existing test torch';tool.RequiresHandle=false;tool:SetAttribute('TorchTool',true);tool:SetAttribute('Wear',123);tool.Parent=fixture
local attrs={ProfileReady=true,Energy=53,Bread=2,Torches=1,TeleportCrystals=2};local h={Health=100,Sit=false,FloorMaterial=Enum.Material.Grass,HipHeight=2}
local char={FindFirstChild=function(_,k)if k=='HumanoidRootPart' then return root end end,FindFirstChildOfClass=function(_,k)if k=='Humanoid' then return h elseif k=='Tool' then return tool end end,PivotTo=function(_,f)fixture:PivotTo(f)end}
local p={Parent=true,Character=char,Streams=0};function p:GetAttribute(k)return attrs[k]end;function p:SetAttribute(k,v)attrs[k]=v end;function p:RequestStreamAroundAsync()assert(root.Anchored and attrs.Teleporting);self.Streams+=1 end
Positions.Load(p,nil)
local ok,err=xpcall(function()
 root.CFrame=villageGate:GetAttribute('GateFrame')*CFrame.new(0,3,-2)
 attrs.ProfileReady=false;Event.Step(p,90);assert(not attrs.Teleporting);attrs.ProfileReady=true
 h.Sit=true;Event.Step(p,91);assert(not attrs.Teleporting);h.Sit=false
 h.FloorMaterial=Enum.Material.Air;Event.Step(p,92);assert(not attrs.Teleporting);h.FloorMaterial=Enum.Material.Grass
 Event.Step(p,100);assert(attrs.Teleporting and attrs.GateCrossing and root.Anchored,'Server starts within-place crossing');task.wait(.4)
 assert((root.Position-forestGate:GetAttribute('ArrivalFrame').Position).Magnitude<1,'Arrive beside forest gate')
 assert(not attrs.Teleporting and not attrs.GateCrossing and not root.Anchored and p.Streams==1)
 assert(p.Character==char and tool.Parent==fixture and tool:GetAttribute('Wear')==123 and attrs.Energy==53 and attrs.Bread==2 and attrs.Torches==1 and attrs.TeleportCrystals==2,'Same character/items/energy/charges')
 root.CFrame=forestGate:GetAttribute('GateFrame')*CFrame.new(0,3,-2);Event.Step(p,101);assert(not attrs.Teleporting,'No gate bounce')
 Event.Step(p,104);task.wait(.4);assert((root.Position-villageGate:GetAttribute('ArrivalFrame').Position).Magnitude<1,'Return beside village gate')
 assert(p.Streams==2 and attrs.TeleportCrystals==2 and tool.Parent==fixture,'No teleport-orb cost or tool replacement')
 print('PASS same-place gates: guarded round trip, no bounce, streaming hold, same rig/tool/wear/items/energy and no orb charge')
end,debug.traceback)
Positions.Cleanup(p);fixture:Destroy();assert(ok,err)
