-- Personal boxes are cosmetic; native streaming handles the shared building.
local player=game.Players.LocalPlayer
local Tags=game:GetService("CollectionService")
local function shelf(part)
 if part:IsA("BasePart") then part.LocalTransparencyModifier=player:GetAttribute("DoubleShelvesOwned")==true and 0 or 1 end
end
Tags:GetInstanceAddedSignal("DoubleWarehouseShelf"):Connect(shelf)
local dropOffParts={}
local function updateDropOff(part)
 local visible=player:GetAttribute("OreDropOffOwned")==true
 if part:IsA("BasePart") then part.LocalTransparencyModifier=visible and 0 or 1
 else part.Enabled=visible end
end
local function trackDropOff(part)
 if not (part:IsA("BasePart") and (part.Name=="WarehouseDeliverySign" or part.Name=="Spilled delivery ore")
  or part:IsA("SurfaceGui") and part.Parent.Name=="WarehouseDeliverySign") then return end
 local map=workspace:FindFirstChild("MiningValley")
 if not map or not part:IsDescendantOf(map) then return end
 dropOffParts[part]=true
 updateDropOff(part)
end
workspace.DescendantAdded:Connect(trackDropOff)
workspace.DescendantRemoving:Connect(function(part) dropOffParts[part]=nil end)
player:GetAttributeChangedSignal("OreDropOffOwned"):Connect(function()
 for part in dropOffParts do updateDropOff(part) end
end)
local map=workspace:FindFirstChild("MiningValley")
if map then for _,part in map:GetDescendants() do trackDropOff(part) end end

local model,lastCounter,lastRank,lastFrame,lastDouble
local function update()
 local map=workspace:FindFirstChild("MiningValley");local counter=map and map:FindFirstChild("WarehouseShop")
 local rank=math.clamp(player:GetAttribute("WarehouseCapacity") or 0,0,20)
 local frame=counter and counter:GetAttribute("WarehouseFrame")
 local doubled=player:GetAttribute("DoubleShelvesOwned")==true
 for _,part in Tags:GetTagged("DoubleWarehouseShelf") do shelf(part) end
 if counter==lastCounter and rank==lastRank and frame==lastFrame and doubled==lastDouble then return end
 lastCounter=counter;lastRank=rank;lastFrame=frame;lastDouble=doubled
 if model then model:Destroy();model=nil end
 if not frame or rank==0 then return end
 model=Instance.new("Model");model.Name="MyWarehouseBoxes";model.Parent=workspace;model:SetAttribute("Rank",rank)
 local function piece(parent,name,size,offset,color)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=frame*CFrame.new(offset);p.Color=color;p.Material=Enum.Material.WoodPlanks
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=parent
 end
 for rack=1,doubled and 2 or 1 do
  local z=rack==1 and 7 or 17
  for i=1,rank do
   local box=Instance.new("Model");box.Name="Box_"..rack.."_"..i;box.Parent=model
   local x=-10+((i-1)%5)*5;local y=2.75+math.floor((i-1)/5)*4
   piece(box,"Storage box",Vector3.new(3,3,3),Vector3.new(x,y,z),Color3.fromRGB(149,111,72))
   for _,dy in {-1.2,1.2} do piece(box,"Crate band",Vector3.new(3.1,.25,3.1),Vector3.new(x,y+dy,z),Color3.fromRGB(106,73,48)) end
  end
 end
end
player:GetAttributeChangedSignal("DoubleShelvesOwned"):Connect(update)
player:GetAttributeChangedSignal("WarehouseCapacity"):Connect(update)
local elapsed=0
game:GetService("RunService").Heartbeat:Connect(function(dt) elapsed+=dt;if elapsed<.5 then return end;elapsed=0;update() end)
update()
