-- CLIENT disposable Play; server-approved visuals, no server inventory/profile changes.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local Cart=require(game.ReplicatedStorage.Mining.MinecartModel)
local run=game:GetService("RunService")
local player=game.Players.LocalPlayer
local rig=player.Character;local avatar=rig.HumanoidRootPart;local start=avatar.CFrame
local holder=Instance.new("Folder");holder.Name="CartMountGraphicsTest";holder.Parent=workspace
local model=Cart.Create(holder)
local ok,err=xpcall(function()
 for i=1,90 do
  local approved=CFrame.new(i*.04,2,15)*CFrame.Angles(0,i*.015,0)
  Cart.Update(model,approved,i,"Bauxite","Mount test")
  local ore=model.Cargo.Ore1
  local cargoOffset=approved:ToObjectSpace(ore.CFrame)
  run.Heartbeat:Wait()
  assert((model:GetPivot().Position-approved.Position).Magnitude<.015,"Cart drifted from approved pose")
  local parked=approved*CFrame.new(0,0,1)
  Cart.Update(model,parked,i,"Bauxite","Parked test")
  assert((ore.Position-(parked*cargoOffset).Position).Magnitude<.015,"Cargo failed to follow a position-only update")
 end
 for _,p in model:GetDescendants() do if p:IsA("BasePart") then assert(p.Anchored and not p.CanCollide and not p:FindFirstChild("CartMount"),"Unsafe cart visual") end end
 assert((avatar.Position-start.Position).Magnitude<1,"Graphics moved real avatar")
 print("PASS cart visuals: 90 approved poses, cargo follows the cart, anchored noncolliding art and avatar isolation")
end,debug.traceback)
holder:Destroy();assert(ok,err)
