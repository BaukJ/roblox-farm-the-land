-- Client command bar after StudioPolish.lua; verifies flight cleanup and selective sign fading.
local p=game.Players.LocalPlayer;local root=p.Character.HumanoidRootPart;local h=p.Character.Humanoid;local origin=root.CFrame
local remotes=game.ReplicatedStorage.Mining;local map=workspace.MiningValley
local savedRoad=p.Shortcuts:GetAttribute("Road1")
local ok,err=pcall(function()
 task.wait(.3);assert(p:GetAttribute("StudioFlying") and root:FindFirstChild("StudioFlyVelocity") and h.PlatformStand)
 for _,part in p.Character:GetDescendants() do if part:IsA("BasePart") then assert(not part.CanCollide,"Fly collision: "..part.Name) end end
 remotes.GameRequest:FireServer("Debug","Fly");task.wait(.4)
 assert(not p:GetAttribute("StudioFlying") and not root:FindFirstChild("StudioFlyVelocity") and not root:FindFirstChild("StudioFlyAttachment") and not h.PlatformStand and h.AutoRotate,"Fly failed to clean up")
 local board=map:FindFirstChild("VillageWelcome",true);root.CFrame=CFrame.new(board.Position.X,4,board.Position.Z);task.wait(.5)
 assert(board.LocalTransparencyModifier>.99 and board:FindFirstChildOfClass("SurfaceGui").Caption.TextTransparency>.99,"Path sign did not fully fade")
 local shop=map:FindFirstChild("WarehouseShopSign",true);root.CFrame=map.WarehouseShop.CFrame*CFrame.new(0,2,-4);task.wait(.4)
 assert(shop.LocalTransparencyModifier==0 and shop:FindFirstChildOfClass("SurfaceGui").Caption.TextTransparency==0,"Shop sign faded")
 local ore=map:FindFirstChild("ClaySign",true);root.CFrame=CFrame.new(ore.Position.X,ore.Position.Y-6,ore.Position.Z);task.wait(.4)
 assert(ore.LocalTransparencyModifier==0 and ore:FindFirstChildOfClass("SurfaceGui").Caption.TextTransparency==0,"Ore sign faded")
 local pass=map.Shortcuts.Road1.PassSign;p.Shortcuts:SetAttribute("Road1",true);root.CFrame=origin;task.wait(.5)
 assert(pass.LocalTransparencyModifier>.99 and not pass:FindFirstChildOfClass("SurfaceGui").Enabled,"Cleared passage sign reappeared")
 p:SetAttribute("LocalDebugEnabled",true);assert(p.PlayerGui.StudioDebug.Controls.Actions.Fly.Text=="Fly: OFF")
 print("PASS CLIENT Studio fly/no-clip cleanup, path-only fade, persistent shop/ore signs and cleared-passage sign hiding")
end)
p.Shortcuts:SetAttribute("Road1",savedRoad);root.CFrame=origin
assert(ok,err)
