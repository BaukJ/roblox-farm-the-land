local StudioObjects = {}

local function freshModule(parent, name)
 local original = assert(parent:FindFirstChild(name), "Sync " .. name .. " through Rojo first.")
 local copy = original:Clone()
 copy.Parent = parent
 local ok, result = pcall(require, copy)
 copy:Destroy()
 assert(ok, result)
 return result
end

function StudioObjects.RefreshFarmMarket()
 local run = game:GetService("RunService")
 assert(run:IsStudio() and run:IsEdit(), "Run SyncStudioObjects in Studio Edit mode.")
 local map = workspace:FindFirstChild("MiningValley")
 assert(map and map:GetAttribute("FarmMarket"), "Open Farm the Land first.")

 local server = game:GetService("ServerScriptService")
 local shared = game:GetService("ReplicatedStorage").Mining
 local market = freshModule(server, "FarmMarket")
 local reference = Instance.new("Model")
 market.Build(reference, freshModule(shared, "FarmPlots"), freshModule(server, "SharedBinWorld"), {
  Instance=Instance, Vector3=Vector3, CFrame=CFrame, Color3=Color3, Enum=Enum, UDim2=UDim2, Vector2=Vector2,
 })

 local parts, models = {}, {}
 local function matchPart(currentParent, referenceParent, name)
  local current = currentParent:FindFirstChild(name)
  local expected = referenceParent:FindFirstChild(name)
  assert(current and current:IsA("BasePart") and expected and expected:IsA("BasePart"), "Missing market part: " .. name)
  table.insert(parts, {current, expected.CFrame, expected.Size})
 end
 for _, prefix in {"Village square", "Market foundation"} do
  for _, suffix in {"", " north", " west", " east"} do
   matchPart(map, reference, prefix .. suffix)
  end
 end
 for _, name in {"PickaxeShop", "SellShop", "FarmersShop", "FarmerHome", "FarmerExit", "FarmerStairs", "FarmerHub"} do
  matchPart(map, reference, name)
 end
 local liveMarket = map["Octagonal Market"]
 local bakedMarket = reference["Octagonal Market"]
 for _, row in {{"Farmers","Doorway"}, {"Buy","Counter"}, {"Sell","Counter"}} do
  local name, anchor = table.unpack(row)
  local current, expected = liveMarket[name], bakedMarket[name]
  local offset = expected[anchor].Position - current[anchor].Position
  if offset.Magnitude > .001 then
   table.insert(models, {current, current:GetPivot() + offset})
  end
 end
 reference:Destroy()

 local history = game:GetService("ChangeHistoryService")
 history:SetWaypoint("Before syncing Farm the Land market")
 for _, row in models do row[1]:PivotTo(row[2]) end
 for _, row in parts do
  row[1].Size = row[3]
  row[1].CFrame = row[2]
 end
 history:SetWaypoint("Synced Farm the Land market")
 print("Farm the Land market is up to date.")
end

return StudioObjects
