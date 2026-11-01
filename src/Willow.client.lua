-- Local wind for streamed willow foliage; original frames prevent cumulative drift.
local RunService=game:GetService("RunService")
local trees={}
local pending={}
local function rebuild(model)
 local old=trees[model]
 if old then
  for p,frame in old.Rest do if p.Parent then p.CFrame=frame end end
 end
 local rods,leaves,rest={},{},{}
 for _,p in model:GetChildren() do
  if p:IsA("BasePart") and p.Name=="Hanging willow leaf strand" then
   local a=p.Position-p.CFrame.LookVector*p.Size.Z/2
   local b=p.Position+p.CFrame.LookVector*p.Size.Z/2
   if a.Y<b.Y then a,b=b,a end
   table.insert(rods,{Part=p,A=a,B=b});rest[p]=p.CFrame
  elseif p:IsA("BasePart") and p.Name=="Willow lance leaf" then
   table.insert(leaves,p);rest[p]=p.CFrame
  end
 end
 table.sort(rods,function(a,b)return a.A.Y>b.A.Y end)
 local groups={}
 for _,rod in rods do
  local group
  for _,parent in rods do
   if parent.Group and (parent.B-rod.A).Magnitude<.03 then group=parent.Group;break end
  end
  if not group then
   local phase=rod.A.X*.41+rod.A.Z*.29
   group={Pivot=CFrame.new(rod.A),Phase=phase,Parts={}}
   table.insert(groups,group)
  end
  rod.Group=group;group.Parts[rod.Part]=rest[rod.Part]
 end
 for _,leaf in leaves do
  local nearest,distance=nil,math.huge
  for _,rod in rods do
   local d=(leaf.Position-rod.B).Magnitude
   if d<distance then nearest=rod;distance=d end
  end
  if nearest then nearest.Group.Parts[leaf]=rest[leaf] end
 end
 trees[model]=#groups>0 and {Groups=groups,Rest=rest,Center=groups[1].Pivot.Position} or nil
end
local function added(p)
 if p.Name=="Hanging willow leaf strand" or p.Name=="Willow lance leaf" then
  if p.Parent then pending[p.Parent]=true end
 end
end
workspace.DescendantAdded:Connect(added)
workspace.DescendantRemoving:Connect(function(p)
 if p.Parent and trees[p.Parent] then pending[p.Parent]=true end
end)
for _,p in workspace:GetDescendants() do added(p) end
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
 elapsed+=dt
 for model in pending do pending[model]=nil;rebuild(model) end
 local camera=workspace.CurrentCamera
 for model,tree in trees do
  if not model:IsDescendantOf(workspace) then trees[model]=nil;continue end
  if not camera or (camera.CFrame.Position-tree.Center).Magnitude>180 then continue end
  for _,group in tree.Groups do
   local phase=group.Phase
   local x=math.rad(2)*math.sin(elapsed*.85+phase)
   local z=math.rad(1.3)*math.sin(elapsed*.63+phase*.7)
   local transform=group.Pivot*CFrame.Angles(x,0,z)*group.Pivot:Inverse()
   for p,frame in group.Parts do if p.Parent==model then p.CFrame=transform*frame end end
  end
 end
end)
