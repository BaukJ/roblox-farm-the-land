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
 local board = freshModule(server, "LeaderboardBoard")
 local frame, scale = market.LeaderboardPlacement({CFrame=CFrame, Vector3=Vector3})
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
 for _, name in {"CampSpawn", "PickaxeShop", "SellShop", "FarmersShop", "FarmerHome", "FarmerExit", "FarmerStairs", "FarmerHub", "PedlarSpot"} do
  matchPart(map, reference, name)
 end
 local liveMarket = map["Octagonal Market"]
 local bakedMarket = reference["Octagonal Market"]
 local function matchOrderedParts(currentParent, referenceParent, name, axis)
  local function ordered(parent)
   local found = {}
   for _, child in parent:GetChildren() do
    if child.Name == name and child:IsA("BasePart") then table.insert(found, child) end
   end
   table.sort(found, function(a,b)
    if a.Position[axis] == b.Position[axis] then return a.Position.X < b.Position.X end
    return a.Position[axis] < b.Position[axis]
   end)
   return found
  end
  local current, expected = ordered(currentParent), ordered(referenceParent)
  assert(#current == #expected, "Unexpected market parts: " .. name)
  for i, part in current do
   table.insert(parts, {part, expected[i].CFrame, expected[i].Size})
  end
 end
 matchOrderedParts(map, reference, "Rest Bench", "X")
 matchOrderedParts(map, reference, "Meadow", "Z")
 matchOrderedParts(map, reference, "Pasture", "X")
 matchOrderedParts(liveMarket, bakedMarket, "Bench foot", "X")
 matchOrderedParts(liveMarket, bakedMarket, "Bench back", "X")
 matchOrderedParts(liveMarket, bakedMarket, "Octagonal paving", "Z")
 local replacementSteps = {}
 for step = 1, 4 do
  local name = "Market step " .. step
  local copies = {}
  for _, part in bakedMarket:GetChildren() do
   if part.Name == name and part:IsA("BasePart") then table.insert(copies, part:Clone()) end
  end
  replacementSteps[name] = copies
 end
 for _, row in {{"Farmers","Doorway"}, {"Buy","Counter"}, {"Sell","Counter"}} do
  local name, anchor = table.unpack(row)
  local current, expected = liveMarket[name], bakedMarket[name]
  local offset = expected[anchor].Position - current[anchor].Position
  if offset.Magnitude > .001 then
   table.insert(models, {current, current:GetPivot() + offset})
  end
 end
 local corners = bakedMarket["Grass corners"]:Clone()
 local sideStalls = {}
 for _, name in {"Upgrades", "Items"} do table.insert(sideStalls, assert(bakedMarket:FindFirstChild(name)):Clone()) end
 local sideTriggers = {}
 for _, name in {"TempleShop", "FarmItemsShop"} do table.insert(sideTriggers, assert(reference:FindFirstChild(name)):Clone()) end
 reference:Destroy()

 local history = game:GetService("ChangeHistoryService")
 history:SetWaypoint("Before syncing Farm the Land market")
 for name, copies in replacementSteps do
  for _, child in liveMarket:GetChildren() do
   if child.Name == name then child:Destroy() end
  end
  for _, part in copies do part.Parent = liveMarket end
 end
 local oldCorners = liveMarket:FindFirstChild("Grass corners")
 if oldCorners then oldCorners:Destroy() end
 corners.Parent = liveMarket
 for _, row in models do row[1]:PivotTo(row[2]) end
 for _, row in parts do
  row[1].Size = row[3]
  row[1].CFrame = row[2]
 end
 for _, name in {"Shop", "Upgrades", "Items"} do
  local old = liveMarket:FindFirstChild(name)
  if old then old:Destroy() end
 end
 for _, stall in sideStalls do stall.Parent = liveMarket end
 for _, trigger in sideTriggers do
  local old = map:FindFirstChild(trigger.Name)
  if old then old:Destroy() end
  trigger.Parent = map
 end
 market.AddShopPads(map, {Instance=Instance, Vector3=Vector3, CFrame=CFrame, Color3=Color3, Enum=Enum})
 local existingBoard = map:FindFirstChild("Village leaderboard")
 if not existingBoard or existingBoard:GetAttribute("BoardFrame") ~= frame then
  board.Upgrade(map, {Frame=frame, Scale=scale, Farm=true})
 end
 -- Ground, boundary wall and farm plots that the current layout needs (also rebuilds plots at the wrong height).
 market.Extend(map, freshModule(shared, "FarmPlots"), {
  Instance=Instance, Vector3=Vector3, CFrame=CFrame, Color3=Color3, Enum=Enum, UDim2=UDim2, Vector2=Vector2,
 })
 history:SetWaypoint("Synced Farm the Land market")
 print("Farm the Land market is up to date.")
end

return StudioObjects
