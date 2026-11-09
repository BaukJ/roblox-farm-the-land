assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local player=game.Players.LocalPlayer
local character=player.Character;local previous=character.Archivable;character.Archivable=true
local template=character:Clone();character.Archivable=previous
for _,obj in template:GetDescendants() do if obj:IsA("LuaSourceContainer") or obj:IsA("Tool") then obj:Destroy() end end
local tests={};local folder=Instance.new("Folder");folder.Name="DisposableJumpTests";folder.Parent=workspace
local function add(name,frame,floor,depth)
 local rig=template:Clone();rig.Name=name;rig.Parent=folder
 local h=rig:FindFirstChildOfClass("Humanoid");local root=rig.HumanoidRootPart
 h.WalkSpeed=16;h.UseJumpPower=true;h.JumpPower=50;h.Health=h.MaxHealth
 local start=frame:PointToWorldSpace(Vector3.new(0,0,depth+10));start=Vector3.new(start.X,floor+4,start.Z)
 rig:PivotTo(CFrame.lookAt(start,start+frame.LookVector))
 table.insert(tests,{Name=name,Rig=rig,H=h,Root=root,Frame=frame,Start=start,Min=math.huge,MaxY=start.Y})
end
for _,gate in workspace.MiningValley.Shortcuts:GetChildren() do
 local mainRoad=gate:GetAttribute("Kind")=="MainRoad"
 local block=workspace.MyShortcutRocks:FindFirstChild(mainRoad and gate.Name.."Collision" or gate.Name)
 if block and block.CanCollide then
  assert((block.Transparency==1)==mainRoad,"Only main-road rockfalls use hidden blockers")
  add(gate.Name,block.CFrame,gate.Position.Y-18,block.Size.Z/2)
 end
end
local seen={}
for _,wall in workspace.MiningValley:GetDescendants() do
 if wall:IsA("BasePart") and (wall.Name=="Quarry rock face" or wall.Name=="Cavern rock face" or wall.Name=="Valley cliff" or wall.Name=="Tunnel wall") and not seen[wall.Name] then
  local corridor=wall.Name=="Valley cliff" or wall.Name=="Tunnel wall"
  if corridor then
   -- Corridor pieces are thin on X; test across the wall, not along its length.
   local lane=workspace.MiningValley.LaneRoutes:FindFirstChild(wall:GetAttribute("CorridorId") or "")
   if lane then
    local a,b=lane:GetAttribute("From"),lane:GetAttribute("To")
    local delta=b-a;local t=math.clamp((wall.Position-a):Dot(delta)/delta:Dot(delta),0,1)
    local outward=wall.Position-a:Lerp(b,t);outward=Vector3.new(outward.X,0,outward.Z).Unit
    local frame=CFrame.lookAt(wall.Position,wall.Position+outward)
    local start=wall.Position-outward*(wall.Size.X/2+10)
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={workspace.MiningValley};params.RespectCanCollide=true
    local hit=workspace:Raycast(start,Vector3.new(0,-80,0),params)
    if hit then seen[wall.Name]=true;add(wall.Name,frame,hit.Position.Y,wall.Size.X/2) end
   end
  else
   seen[wall.Name]=true
   add(wall.Name,wall.CFrame*CFrame.Angles(0,math.pi,0),wall.Position.Y-wall.Size.Y/2+2,wall.Size.Z/2)
  end
 end
end
template:Destroy()
local begin=os.clock();local jumps=0
while os.clock()-begin<6 do
 for _,t in tests do
  t.H:Move(t.Frame.LookVector,false)
  if math.floor((os.clock()-begin)*3)%2==0 then t.H.Jump=true end
  local pos=t.Frame:PointToObjectSpace(t.Root.Position)
  t.Min=math.min(t.Min,pos.Z);t.MaxY=math.max(t.MaxY,t.Root.Position.Y)
 end
 game:GetService("RunService").Heartbeat:Wait()
end
local errors={}
for _,t in tests do
 local rise=t.MaxY-t.Start.Y
 if t.Min<0 then table.insert(errors,t.Name.." crossed boundary") end
 if rise>2 then jumps+=1 end
 print("JUMP RESULT",t.Name,"nearest",math.floor(t.Min*10)/10,"rise",math.floor(rise*10)/10)
end
folder:Destroy()
assert(#tests>=14,"Missing streamed gates")
assert(jumps>=#tests-2,"Rigs did not exercise jumping")
assert(#errors==0,table.concat(errors,", "))
print("PASS PHYSICAL JUMP TEST",#tests,"barriers",jumps,"jumping rigs")
