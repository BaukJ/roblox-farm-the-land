-- Bench shopping uses the actual occupied village seat, never the Resting flag.
local Access={}
local shops={PickaxeShop=true,UpgradeShop=true,SellShop=true,WarehouseShop=true,TempleShop=true}
function Access.Allows(player,map,name)
 if not shops[name] or not map or not player:GetAttribute("ProfileReady") then return false end
 local character=player.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local seat=humanoid and humanoid.SeatPart
 return humanoid~=nil and humanoid.Health>0 and seat~=nil and seat:IsA("Seat")
  and seat:GetAttribute("EnergyRestBench")==true and seat:GetAttribute("BenchShopAccess")~=false and seat:IsDescendantOf(map) and seat.Occupant==humanoid
end
return Access
