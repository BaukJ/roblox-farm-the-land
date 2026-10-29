-- EDIT command bar. Verify the baked lighting policy without changing the world.
assert(not game:GetService("RunService"):IsRunning())
local map=workspace.MiningValley;local roofs={};local outside=0;local dim=0
for _,p in map:GetDescendants() do if p:IsA("BasePart") and (p.Name=="Tunnel ceiling" or p.Name=="Cavern ceiling") then table.insert(roofs,p) end end
for _,p in map:GetDescendants() do
 if p:IsA("BasePart") and (p.Name=="Lantern glass" or p.Name=="Trail lantern") then
  for _,roof in roofs do local at=roof.CFrame:PointToObjectSpace(p.Position)
   assert(not (at.Y<0 and at.Y> -150 and math.abs(at.X)<=roof.Size.X/2 and math.abs(at.Z)<=roof.Size.Z/2),"Covered fixed lamp: "..p:GetFullName())
  end
  if p.Name=="Lantern glass" then outside+=1 end
 end
 if p:IsA("PointLight") and p.Name=="Landmark glow" then assert(p.Brightness<=.401 and p.Range<=12);dim+=1 end
end
assert(outside>0 and dim==3)
print("PASS BAKED TORCH LIGHTING: no covered fixed lamps; "..outside.." outdoor lamps retained;3 dim crystal/glowcap/forge landmarks")
