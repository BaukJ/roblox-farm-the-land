local runService=game:GetService("RunService")
local shared=game.ReplicatedStorage:WaitForChild("Mining")
if require(shared:WaitForChild("Config")).FarmMode then return end
local route=require(shared:WaitForChild("WoodlandRun"))
local art=require(shared:WaitForChild("WoodlandChild"))
local grove=Vector3.new(112,0,218)
local folder=Instance.new("Folder");folder.Name="LocalWoodlandChildren";folder.Parent=workspace
local runners={}
local activeMap
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Include;ray.RespectCanCollide=true
local overlap=OverlapParams.new()
overlap.FilterType=Enum.RaycastFilterType.Include;overlap.RespectCanCollide=true
local function clear()
 for _,runner in runners do runner.Rig.Model:Destroy() end
 table.clear(runners)
 activeMap=nil
end

local elapsed=0
local connection=runService.RenderStepped:Connect(function(dt)
 elapsed+=dt
 if elapsed<1/35 then return end
 dt=elapsed;elapsed=0
 local camera=workspace.CurrentCamera
 local map=workspace:FindFirstChild("MiningValley")
 if not map or map:GetAttribute("EventWorld") or not camera or (camera.CFrame.Position-grove).Magnitude>170 then
  if activeMap then clear() end
  return
 end
 if map~=activeMap then
  clear()
  activeMap=map;ray.FilterDescendantsInstances={map};overlap.FilterDescendantsInstances={map}
  for _,def in route.Children do
   table.insert(runners,{Definition=def,Rig=art.Create(def,nil)})
  end
 end
 local now=workspace:GetServerTimeNow()
 for index,runner in runners do
  local x,z,dx,dz,pace,distance,time=route.Sample(runner.Definition,now)
  local ground=workspace:Raycast(Vector3.new(x,3,z),Vector3.new(0,-5,0),ray)
  local position=ground and ground.Position
  local direction=Vector3.new(dx,0,dz)
  local target=CFrame.lookAlong(Vector3.zero,direction)
  local clearBody=position and ground.Normal.Y>.8 and math.abs(position.Y)<.75
   and #workspace:GetPartBoundsInBox(CFrame.new(position+Vector3.new(0,2.25,0))*target,Vector3.new(1.65,4.05,1.35),overlap)==0
  if clearBody then
   runner.Facing=runner.Facing and runner.Facing:Lerp(target,1-math.exp(-12*dt)) or target
   local _,_,nextX,nextZ=route.Sample(runner.Definition,now+.22)
   local bank=math.clamp((dx*nextZ-dz*nextX)*.40,-.18,.18)*pace
   local look=math.sin(time*.95+index)*.13
   if pace<.2 then
    local otherX,otherZ=route.Sample(runners[3-index].Definition,now)
    local relative=runner.Facing:VectorToObjectSpace(Vector3.new(otherX-x,0,otherZ-z))
    local yaw=math.atan2(-relative.X,-relative.Z)
    look=math.clamp(yaw,-.82,.82)*(1-pace/.2)
   elseif index==1 then
    look+=.61*math.max(0,math.sin(time*1.2))^8
   end
   art.Pose(runner.Rig,CFrame.new(position)*runner.Facing,pace,distance,time,look,bank)
   if runner.Rig.Model.Parent~=folder then runner.Rig.Model.Parent=folder end
  else
   runner.Rig.Model.Parent=nil;runner.Facing=nil
  end
 end
end)
script.Destroying:Connect(function() connection:Disconnect();clear();folder:Destroy() end)
