-- CLIENT disposable Play; native joints, no server inventory/profile changes.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local Cart=require(game.ReplicatedStorage.Mining.MinecartModel)
local run=game:GetService("RunService")
local player=game.Players.LocalPlayer
local rig=player.Character;local avatar=rig.HumanoidRootPart;local start=avatar.CFrame
local holder=Instance.new("Folder");holder.Name="CartMountGraphicsTest";holder.Parent=workspace
local root=Instance.new("Part");root.Anchored=true;root.CanCollide=false;root.Transparency=1;root.CFrame=CFrame.new(0,5,15);root.Parent=holder
local model=Cart.Create(holder);local offset=CFrame.new(0,-3,-5)
Cart.Update(model,root.CFrame*offset,0,"Bauxite","Mount test")
Cart.Mount(model,root,offset)
local ok,err=xpcall(function()
 for i=1,90 do
  root.CFrame=CFrame.new(i*.04,5,15)*CFrame.Angles(0,i*.015,0)
  local before=root.CFrame
  Cart.Update(model,CFrame.new(1000,1000,1000),i,"Bauxite","Mount test")
  assert((root.Position-before.Position).Magnitude<.001,"Cargo update moved mount root")
  run.Heartbeat:Wait()
  assert((model:GetPivot().Position-(root.CFrame*offset).Position).Magnitude<.015,"Native mount drift")
  for _,p in model:GetDescendants() do if p:IsA("BasePart") then assert(not p.Anchored and p.Massless and not p.CanCollide,"Unsafe mounted part") end end
 end
 Cart.Mount(model,nil)
 local parked=CFrame.new(0,2,20);Cart.Update(model,parked,100,"Copper","Parked test")
 run.Heartbeat:Wait()
 assert((model:GetPivot().Position-parked.Position).Magnitude<.01,"Detached pivot")
 for _,p in model:GetDescendants() do if p:IsA("BasePart") then assert(p.Anchored and not p:FindFirstChild("CartMount"),"Release left a joint") end end
 assert((avatar.Position-start.Position).Magnitude<1,"Graphics moved real avatar")
 print("PASS native cart mount: 90 moving/turning frames, zero drift, cargo updates never move root, massless noncolliding art, detach/park and real-avatar isolation")
end,debug.traceback)
holder:Destroy();assert(ok,err)
