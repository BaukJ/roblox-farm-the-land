-- Run in Studio's EDIT-mode command bar after synchronizing src modules.
-- Save to a local .rbxlx, then run ./Build.ps1 -BakeFrom <saved-place.rbxlx>.
assert(not game:GetService("RunService"):IsRunning(),"Bake only in edit mode")
assert(not workspace:FindFirstChild("MiningValley"),"Map already exists; preserve edits or explicitly remove it before regenerating")
-- Reload the place after source synchronization if generators were previously required.
require(game.ServerScriptService.World).Build()
-- Enable Roblox's native streaming; retain the engine's automatic defaults.
-- Never make the entire valley Atomic or Persistent.
workspace.StreamingEnabled=true
local camera=workspace.CurrentCamera
camera.CameraType=Enum.CameraType.Fixed
camera.CFrame=CFrame.lookAt(Vector3.new(210,190,-100),Vector3.new(0,0,115))
camera.Focus=CFrame.new(0,0,115)
game:GetService("Selection"):Set({})
print("EDITABLE WORLD READY",#workspace.MiningValley:GetDescendants(),"instances; streaming",workspace.StreamingEnabled)
