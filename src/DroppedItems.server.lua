-- Tag dropped models DroppedItem, or place them directly in workspace.DroppedItems.
local Tags=game:GetService("CollectionService")
local active={}
local folder=workspace:FindFirstChild("DroppedItems")
if not folder then folder=Instance.new("Folder");folder.Name="DroppedItems";folder.Parent=workspace end
local function onFloor(item)
 if not item:IsDescendantOf(workspace) then return false end
 local ancestor=item.Parent
 while ancestor and ancestor~=workspace do
  if ancestor:IsA("Model") and ancestor:FindFirstChildOfClass("Humanoid") then return false end
  ancestor=ancestor.Parent
 end
 return item.Parent==workspace or item:IsDescendantOf(folder) or Tags:HasTag(item,"DroppedItem")
end
local function track(item)
 if active[item]~=nil or not onFloor(item) then return end
 active[item]=0;item:SetAttribute("DroppedAt",workspace:GetServerTimeNow())
end
for _,item in Tags:GetTagged("DroppedItem") do track(item) end
Tags:GetInstanceAddedSignal("DroppedItem"):Connect(track)
for _,item in folder:GetChildren() do track(item) end
folder.ChildAdded:Connect(track)
local function native(item) if item:IsA("Tool") and item.Parent==workspace then track(item) end end
for _,item in workspace:GetChildren() do native(item) end
workspace.ChildAdded:Connect(native)
game:GetService("RunService").Heartbeat:Connect(function(dt)
 for item,age in pairs(active) do
  if not item.Parent or not onFloor(item) then active[item]=nil
  else
   age+=dt
   if age>=300 then active[item]=nil;item:Destroy() else active[item]=age end
  end
 end
end)
