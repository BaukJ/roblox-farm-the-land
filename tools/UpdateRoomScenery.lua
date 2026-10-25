-- Studio EDIT migration after synchronizing MineLayout/RoomScenery; repeat-safe.
assert(not game:GetService("RunService"):IsRunning())
local fresh=game.ServerScriptService.RoomScenery:Clone();fresh.Name="RoomSceneryMigration";fresh.Parent=game.ServerScriptService
local ok,result=pcall(function() return require(fresh).Upgrade(workspace.MiningValley) end)
fresh:Destroy();assert(ok,result);print("ROOM_SCENERY_UPDATED",result)
