-- EDIT only: actual art and native first-room floors/body sweeps; no player/profile changes.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local R=require(game.ReplicatedStorage.Mining.ResidentRules)
local artSource=game.ReplicatedStorage.Mining.ResidentModel:Clone();artSource.Name='ResidentModelReview';artSource.Parent=game.ReplicatedStorage.Mining
local Art=require(artSource)
local map=workspace.MiningValley;local room=map.ExplorationRooms['Willow Clay Quarry'];local center=room:GetAttribute('Center')
local old=workspace:FindFirstChild('ResidentAcceptance');if old then workspace.CurrentCamera.CFrame=old:GetAttribute('PriorCamera');workspace.CurrentCamera.Focus=old:GetAttribute('PriorFocus');old:Destroy() end
local folder=Instance.new('Folder');folder.Name='ResidentAcceptance';folder:SetAttribute('PriorCamera',workspace.CurrentCamera.CFrame);folder:SetAttribute('PriorFocus',workspace.CurrentCamera.Focus);folder.Parent=workspace
local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Include;ray.FilterDescendantsInstances={map};ray.RespectCanCollide=true
local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Include;overlap.FilterDescendantsInstances={map};overlap.RespectCanCollide=true
local count=0
for _,def in R.Residents do
 local rig=Art.Create(def,folder);local previous
 for t=0,R.Duration(def),.25 do
  local sample=R.Sample(def,t);local point=center+Vector3.new(sample.X,0,sample.Z)
  local floor=workspace:Raycast(point+Vector3.new(0,3,0),Vector3.new(0,-7,0),ray)
  assert(floor and floor.Normal.Y>.75 and math.abs(floor.Position.Y-center.Y)<1.5,def.Id..' floor '..t)
  assert(R.InRoom(sample.X,sample.Z) and (point-map.ClayOutcrop1_2.Position).Magnitude>27)
  local p=floor.Position
  assert(#workspace:GetPartBoundsInBox(CFrame.new(p+Vector3.new(0,3.3,0)),Vector3.new(2.4,5.8,2),overlap)==0,def.Id..' occupied body volume '..t)
  assert(not workspace:Blockcast(CFrame.new(p+Vector3.new(0,3.3,0)),Vector3.new(2.4,5.8,2),Vector3.new(0,.01,0),ray),def.Id..' headroom '..t)
  if previous and (p-previous).Magnitude>.001 then assert(not workspace:Blockcast(CFrame.new(previous+Vector3.new(0,3.3,0)),Vector3.new(2.4,5.8,2),p-previous,ray),def.Id..' route wall '..t) end
  previous=p;count+=1
 end
 for _,part in rig.Parts do assert(part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery) end
 assert(not rig.Model:FindFirstChildOfClass('Humanoid'),'Resident can trigger gameplay seats')
 -- Leave both at their work faces for native visual review.
 local sample=R.Sample(def,-def.Phase+2.1);local at=center+Vector3.new(sample.X,0,sample.Z)
 local frame=CFrame.lookAt(at,Vector3.new(center.X+sample.LookX,at.Y,center.Z+sample.LookZ))
 Art.Pose(rig,frame,R.Pose('Mine',1.15,0,def.Phase))
 local pickHead=rig.Tool:FindFirstChild(def.Pickaxe=='Wooden' and 'RoughOakHead' or 'CopperShoulder')
 assert(math.abs(pickHead.CFrame.RightVector:Dot(frame.RightVector))<.1,'Pickaxe sharp axis sideways')
end
local target=folder.Tomas.Head.Position
workspace.CurrentCamera.CFrame=CFrame.lookAt(target+Vector3.new(12,5,14),target-Vector3.new(0,1,0))
local gui=Instance.new('ScreenGui');gui.Name='ResidentLabelCheck';gui.Parent=game.CoreGui
for _,def in R.Residents do for _,width in {120,180} do
 local label=Instance.new('TextLabel');label.Size=UDim2.fromOffset(width,22);label.Font=Enum.Font.GothamBold;label.TextTransparency=1;label.BackgroundTransparency=1;label.Parent=gui
 for _,line in {{def.Name,13},{def.Role..' · NPC',10}} do
  label.Text=line[1];label.TextSize=line[2];task.wait(.1);assert(label.TextFits,'Resident label clips at '..width)
 end
 label:Destroy()
end end
gui:Destroy()
artSource:Destroy()
print('PASS native resident room confinement, tutorial clearance, floors, headroom/body sweeps and cosmetic art',count)
print('PASS native resident name/role text fits at120/180px phone/desktop widths')
-- Remove fixture after review and restore PriorCamera/PriorFocus; never publish it.
