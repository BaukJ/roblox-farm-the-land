-- EDIT-only, repeat-safe scenery migration; preserve the user's camera.
assert(not game:GetService("RunService"):IsRunning())
local fresh=game.ServerScriptService.MountainScenery:Clone();fresh.Name="MountainSceneryMigration";fresh.Parent=game.ServerScriptService
local ok,result=pcall(function()return require(fresh).Upgrade(workspace.MiningValley)end)
fresh:Destroy();assert(ok,result);print("ALPINE_MOUNTAINS_UPDATED",result)
