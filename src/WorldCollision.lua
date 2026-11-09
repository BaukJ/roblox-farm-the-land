-- Apply the same collision policy to authored and generated scenery.
local Collision={}
local perimeter={
 ["Village terrace wall"]=true,
 ["Village northern terrace"]=true,
 ["Village southern terrace"]=true,
}
local foliage={
 ["Copper-red ironwood foliage"]=true,["Dark ragged canopy"]=true,["Fallen ironwood leaf"]=true,
 ["Fern leaflet"]=true,["Fir bough"]=true,["Fir snow cap"]=true,["Hanging willow leaf strand"]=true,
 ["Quarry fern frond"]=true,["Terrace juniper"]=true,["Tree crown"]=true,["Valley pine canopy"]=true,
 ["Waterside reed"]=true,["Willow lance leaf"]=true,["Willow leafy branch"]=true,
}
local cosmetic={
 ["Wildflowers"]=true,["Meadow wildflower"]=true,["Quarry wildflower petal"]=true,["Wildflower stem"]=true,
 ["Puddle lobe"]=true,["Well water"]=true,["WarehouseDeliverySign"]=true,["Spilled delivery ore"]=true,
 ["Winding road"]=true,["Passage stream gravel"]=true,["Passage stream bank"]=true,
}
local obsolete={
 ["Cliff collision"]=true,["Hollow cliff collision"]=true,["Quarry anti-climb"]=true,
 ["Forest boundary"]=true,["Winter boundary"]=true,["Passage stop"]=true,
 ["Distant bedrock"]=true,
}
function Collision.Apply(map,api)
 local V=api and api.Vector3 or Vector3
 local flowers=map:FindFirstChild("Wildflower garden")
 for _,part in map:GetDescendants() do
  if not part:IsA("BasePart") or not part.Anchored then continue end
  local name=part.Name
  if obsolete[name] or part:GetAttribute("AntiClimb") or name=="Weathered rock" and part.Transparency==1 then
   part:Destroy()
   continue
  end
  if perimeter[name] and part.Size.Y==7 then
   local rise=V.new(0,3.5,0)
   part.Size+=rise
   part.CFrame+=rise/2
  end
  if part:IsA("Seat") or part:IsA("VehicleSeat") then continue end
  local solid=not (foliage[name] or cosmetic[name] or part:GetAttribute("SceneryWater")
   or part:GetAttribute("FadeOnApproach") or name:sub(-5)==" vein"
   or part:HasTag("DoubleWarehouseShelf") or flowers and part:IsDescendantOf(flowers))
  local shown=part:GetAttribute("ShownTransparency")
  if shown~=nil then
   part:SetAttribute("ShownCollision",solid and shown<1)
   part:SetAttribute("ShownQuery",solid and shown<1)
  end
  part.CanCollide=solid and part.Transparency<1
 end
end
return Collision
