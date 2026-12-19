local Route={ClayName="CopperWall"}
local destinations={
 Wooden="PickaxeShop", Copper="PickaxeShop",
 MineClay=Route.ClayName, MineCopper="CopperOutcrop2_3",
 SellClay="SellShop", SellCopper="SellShop",
 ContinuousMining="TempleShop", Run="TempleShop",
 Bench="VillageBenchSeat", EatBreadOnBench="VillageBenchSeat",
 BuyBread="UpgradeShop",
}
function Route.ObjectiveStage(event)
 return destinations[event]
end

function Route.ShopPad(map,stage)
 local pad=map:FindFirstChild(stage.."Pad")
 if pad and pad:IsA("BasePart") then return pad end
end

function Route.RestBench(map,origin)
 local closest,distance
 for _,seat in map:GetChildren() do
  if seat:IsA("Seat") and seat:GetAttribute("EnergyRestBench") and not seat.Disabled and not seat.Occupant then
   local range=(seat.Position-origin).Magnitude
   if not closest or range<distance then closest,distance=seat,range end
  end
 end
 return closest
end

function Route.ObjectiveTarget(map,stage,origin)
 if map:GetAttribute("FarmMarket") and (stage=="PickaxeShop" or stage=="SellShop" or stage=="TempleShop" or stage=="FarmItemsShop") then
  local pad=Route.ShopPad(map,stage)
  return pad and pad.CFrame.Position
 end
 if stage=="VillageBenchSeat" then
  local nearest,distance
  local scenery=map:FindFirstChild("Scenery")
  if not scenery then return end
  for _,seat in scenery:GetChildren() do
   if seat.Name==stage and seat:IsA("Seat") and seat:GetAttribute("EnergyRestBench") and not seat.Occupant then
    local delta=(seat.Position-origin).Magnitude
    if not distance or delta<distance then nearest,distance=seat,delta end
   end
  end
  if nearest then return nearest.Position+nearest.CFrame.LookVector*5 end
  return
 end
 local part=map:FindFirstChild(stage)
 if not part or not part:IsA("BasePart") then return end
 local approach=part:GetAttribute("OreType") and 8 or 5
 return part.Position+part.CFrame.LookVector*approach-Vector3.new(0,part.Size.Y/2,0)
end

return Route
