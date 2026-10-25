-- EDIT mode migration for existing baked places; safe to repeat after source synchronization.
assert(not game:GetService("RunService"):IsRunning())
local map=game:GetService("Workspace").MiningValley
local frame=map.WarehouseShop:GetAttribute("WarehouseFrame")
for _,name in {"WarehouseFrontShelf","WarehouseBackShelf"} do
 local shelf=map:FindFirstChild(name);assert(shelf)
 local template,hasTop
 for _,p in shelf:GetChildren() do
  if p.Name=="Warehouse storage shelf" and math.abs(frame:PointToObjectSpace(p.CFrame.Position).Y-13)<.1 then hasTop=true end
  if p.Name=="Supply crate" or p.Name=="Crate band" then p:Destroy()
  elseif p.Name=="Shelf upright" and p.Size.Y<16 then p.Size=Vector3.new(.6,16,.6);p.CFrame=frame*CFrame.new(frame:PointToObjectSpace(p.CFrame.Position)+Vector3.new(0,2,0))
  elseif p.Name=="Warehouse storage shelf" and math.abs(frame:PointToObjectSpace(p.CFrame.Position).Y-9)<.1 then template=p end
 end
 assert(template)
 if not hasTop then local top=template:Clone();top.CFrame=template.CFrame+frame.UpVector*4;top.Parent=shelf end
end
