-- Run in Studio's EDIT-mode command bar after synchronizing src modules.
-- Save to a local .rbxlx, then run ./Build.ps1 -BakeFrom <saved-place.rbxlx>.
assert(not game:GetService("RunService"):IsRunning(),"Bake only in edit mode")
assert(not workspace:FindFirstChild("MiningValley"),"Map already exists; preserve edits or explicitly remove it before regenerating")
-- A fresh package prevents cached generator dependencies from baking stale code.
local package=Instance.new("Folder");package.Name="WorldBakePackage";package.Parent=game.ServerScriptService
for _,name in {"World","MineLayout","RoutePlan","VillageDetails","Temple","Config"} do
 local original=name=="Config" and game.ReplicatedStorage.Mining.Config or game.ServerScriptService[name]
 local copy=original:Clone()
 copy.Source=copy.Source:gsub("game%.ReplicatedStorage%.Mining%.Config","script.Parent.Config")
 copy.Parent=package
end
local ok,message=pcall(function() require(package.World).Build() end)
package:Destroy()
assert(ok,message)
-- Legacy keeps the organizational model/folders available; individual parts
-- stream normally. Never make the entire valley Atomic or Persistent.
workspace.StreamingEnabled=true
workspace.ModelStreamingBehavior=Enum.ModelStreamingBehavior.Legacy
workspace.StreamingMinRadius=64
workspace.StreamingTargetRadius=512
workspace.StreamOutBehavior=Enum.StreamOutBehavior.Opportunistic
workspace.StreamingIntegrityMode=Enum.StreamingIntegrityMode.PauseOutsideLoadedArea
local camera=workspace.CurrentCamera
camera.CameraType=Enum.CameraType.Fixed
camera.CFrame=CFrame.lookAt(Vector3.new(210,190,-100),Vector3.new(0,0,115))
camera.Focus=CFrame.new(0,0,115)
game:GetService("Selection"):Set({})
print("EDITABLE WORLD READY",#workspace.MiningValley:GetDescendants(),"instances; streaming",workspace.StreamingEnabled)
