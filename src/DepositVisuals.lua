-- Stable authored vein order without changing world/save identities.
local Visuals={}
function Visuals.Veins(wall)
 local result={}
 local ore=wall:GetAttribute("OreType")
 if not wall.Parent or not ore then return result end
 for _,part in wall.Parent:GetChildren() do
  if part:IsA("BasePart") and part.Name==ore.." vein" then
   local p=wall.CFrame:PointToObjectSpace(part.Position)
   if math.abs(p.X)<10 and math.abs(p.Y)<7 and math.abs(p.Z)<4 then table.insert(result,part) end
  end
 end
 table.sort(result,function(a,b)
  local x=wall.CFrame:PointToObjectSpace(a.Position);local y=wall.CFrame:PointToObjectSpace(b.Position)
  if math.abs(x.Y-y.Y)>.1 then return x.Y<y.Y end
  return x.X<y.X
 end)
 return result
end
return Visuals
