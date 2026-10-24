-- Owner-local cosmetic additions. Roblox still handles loading the base map.
-- The original rear partition keeps the shared collision boundary unchanged.
local player=game.Players.LocalPlayer
local Tags=game:GetService("CollectionService")
local function shelf(part)
 if part:IsA("BasePart") then part.LocalTransparencyModifier=player:GetAttribute("DoubleShelvesOwned")==true and 0 or 1 end
end
Tags:GetInstanceAddedSignal("DoubleWarehouseShelf"):Connect(shelf)
player:GetAttributeChangedSignal("DoubleShelvesOwned"):Connect(function()
 for _,part in Tags:GetTagged("DoubleWarehouseShelf") do shelf(part) end
end)
for _,part in Tags:GetTagged("DoubleWarehouseShelf") do shelf(part) end
local model,lastCounter,lastRank,lastFrame
local function update()
 local map=workspace:FindFirstChild("MiningValley");local counter=map and map:FindFirstChild("WarehouseShop")
 local rank=math.clamp(player:GetAttribute("WarehouseCapacity") or 0,0,10)
 local frame=counter and counter:GetAttribute("WarehouseFrame")
 if counter==lastCounter and rank==lastRank and frame==lastFrame then return end
 lastCounter=counter;lastRank=rank;lastFrame=frame
 if model then model:Destroy();model=nil end
 if not frame or rank==0 then return end
 model=Instance.new("Model");model.Name="MyWarehouseExtension";model.Parent=workspace
 model:SetAttribute("Rank",rank)
 local length=rank*2
 local timber=Color3.fromRGB(193,159,112);local plaster=Color3.fromRGB(225,211,176);local roofColor=Color3.fromRGB(133,86,61)
 local function part(name,size,offset,color,material)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=frame*CFrame.new(offset);p.Color=color;p.Material=material
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=model;return p
 end
 part("Extended plinth",Vector3.new(38,.6,length),Vector3.new(0,.3,20+length/2),Color3.fromRGB(101,112,113),Enum.Material.Cobblestone)
 part("Extended rear facade",Vector3.new(36,18,1),Vector3.new(0,9.6,20+length),timber,Enum.Material.WoodPlanks)
 for _,side in ipairs({-1,1}) do
  part("Extended side wall",Vector3.new(1,18,length),Vector3.new(side*18,9.6,20+length/2),plaster,Enum.Material.Plaster)
  local roof=part("Extended tiled roof",Vector3.new(21,1,length+3),Vector3.new(side*9.2,22,21.5+length/2),roofColor,Enum.Material.Slate)
  roof.CFrame*=CFrame.Angles(0,0,-side*.32)
 end
 part("Extended ridge",Vector3.new(.9,.8,length+3),Vector3.new(0,25.3,21.5+length/2),roofColor,Enum.Material.Slate)
 for i=1,rank do
  for _,side in ipairs({-1,1}) do part("Expansion oak frame",Vector3.new(.8,18,.7),Vector3.new(side*18,9.6,20+i*2),Color3.fromRGB(106,73,48),Enum.Material.Wood) end
 end
end
local elapsed=0
game:GetService("RunService").Heartbeat:Connect(function(dt) elapsed+=dt;if elapsed<.5 then return end;elapsed=0;update() end)
update()
