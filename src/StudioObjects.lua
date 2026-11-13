local StudioObjects = {}

local function freshModule(server, name)
 local original = assert(server:FindFirstChild(name), "Sync " .. name .. " through Rojo first.")
 local copy = original:Clone()
 copy.Parent = server
 local ok, result = pcall(require, copy)
 copy:Destroy()
 assert(ok, result)
 return result
end

function StudioObjects.Refresh()
 local run = game:GetService("RunService")
 assert(run:IsStudio() and not run:IsRunning(), "Run SyncStudioObjects in Studio Edit mode.")
 local map = assert(workspace:FindFirstChild("MiningValley"), "Open the Mining Valley place first.")
 assert(map:FindFirstChild("LaneRoutes"), "Open the main valley place first.")

 local server = game:GetService("ServerScriptService")
 local firstRoom = freshModule(server, "FirstRoom")
 local floors = freshModule(server, "PassageFloors")
 local scenery = freshModule(server, "RoomScenery")
 local collision = freshModule(server, "WorldCollision")
 local temple = freshModule(server, "Temple")
 assert(floors.TrimRoomMouths, "Sync the current PassageFloors module through Rojo first.")
 assert(collision.TrimWarehouseShoulder, "Sync the current WorldCollision module through Rojo first.")

 local history = game:GetService("ChangeHistoryService")
 history:SetWaypoint("Before syncing valley objects")
 firstRoom.Upgrade(map)
 if floors.Upgrade(map) then scenery.ConnectPassage(map) end
 floors.TrimRoomMouths(map)
 collision.TrimWarehouseShoulder(map)
 collision.DisableMountainCollision(map)
 temple.RefreshBrand(map)
 local winter=freshModule(server,"ChristmasWorld").Upgrade(map)
 freshModule(server,"SantaWorld").Install(winter,game.ServerStorage:FindFirstChild("Santa and sleigh"))
 history:SetWaypoint("Sync valley objects")
 print("Mining Valley objects are up to date. Save the draft to keep the changes.")
end

return StudioObjects
