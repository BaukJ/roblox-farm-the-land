-- SERVER command bar, during Play. Restores the player's saved gameplay state.
task.spawn(function()
 local p=game.Players:GetPlayers()[1]; local map=workspace.MiningValley; local S=game.ServerScriptService
 local codec=require(S.ProfileCodec); local gates=require(S.ShortcutsService); local controller=require(S.MiningController); local shop=require(S.ShopService); local sprint=require(S.SprintService)
 local saved=codec.Capture(p); local root=p.Character.HumanoidRootPart; local start=root.CFrame
 local function restore() controller.Stop(p); p.Miners:ClearAllChildren(); p.Placements:ClearAllChildren(); codec.Apply(p,saved); root.CFrame=start; root.AssemblyLinearVelocity=Vector3.zero; shop.Give(p); sprint.Reset(p) end
 local ok,err=xpcall(function()
  assert(#map.ShopWorkers:GetChildren()==5)
  for i=1,4 do assert((map.Shortcuts["Pass"..i]:FindFirstChild("PassSign")~=nil)==(i==1)); assert(not map.Shortcuts["Pass"..i]:FindFirstChildWhichIsA("ProximityPrompt",true)) end
  local pass=map.Shortcuts.Pass1
  p.Shortcuts:SetAttribute("Pass1",false); p.Shortcuts:SetAttribute("Pass1Hits",0)
  root.CFrame=CFrame.new(pass.Position.X,3,pass.Position.Z+18)
  p:SetAttribute("EquippedPickaxe","Wooden"); shop.Give(p)
  local valid,message=gates.Check(p,pass); assert(not valid and message:find("Requires Iron")); gates.Hit(p,pass); assert(p.Shortcuts:GetAttribute("Pass1Hits")==0)
  p:SetAttribute("EquippedPickaxe","Iron"); shop.Give(p)
  -- A full bag must not prevent passage mining.
  p.Inventory.Clay.Value=30; p:SetAttribute("ContinuousMining",0); p:SetAttribute("MiningSpeed",0)
  controller.Start(p,pass); task.wait(.2); assert(p.Shortcuts:GetAttribute("Pass1Hits")==0,"Early hit")
  controller.Stop(p); task.wait(.6); assert(p.Shortcuts:GetAttribute("Pass1Hits")==0,"Cancelled hit")
  controller.Start(p,pass); task.wait(.85); assert(p.Shortcuts:GetAttribute("Pass1Hits")==1,"Timed passage hit failed"); controller.Stop(p)
  for i=2,9 do gates.Hit(p,pass); assert(p.Shortcuts:GetAttribute("Pass1Hits")==i and not p.Shortcuts:GetAttribute("Pass1"),"Opened before ten hits") end
  local data=codec.Capture(p); p.Miners:ClearAllChildren(); p.Placements:ClearAllChildren(); p.Shortcuts:SetAttribute("Pass1Hits",0); codec.Apply(p,data); assert(p.Shortcuts:GetAttribute("Pass1Hits")==9,"Partial damage not saved")
  gates.Hit(p,pass); assert(p.Shortcuts:GetAttribute("Pass1")==true and p.Shortcuts:GetAttribute("Pass1Hits")==10)
  gates.Hit(p,pass); assert(p.Shortcuts:GetAttribute("Pass1Hits")==10)
  print("PASS passages: shared mining cycle, cancellation, full bag, tool requirement, exactly ten hits and partial-damage saving")
  local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Include; params.FilterDescendantsInstances={map}; params.RespectCanCollide=true
  local config=require(game.ReplicatedStorage.Mining.Config)
  for _,ore in ipairs(config.OreOrder) do
   local wall=map[ore.."Wall"]
   for _,x in ipairs({-6,0,6}) do
    local from=wall.CFrame:PointToWorldSpace(Vector3.new(x,0,-10)); local to=wall.CFrame:PointToWorldSpace(Vector3.new(x,0,0))
    local hit=workspace:Raycast(from,to-from,params)
    assert(hit and hit.Instance==wall,"Deposit obscured: "..ore.." by "..(hit and hit.Instance.Name or "nothing"))
   end
  end
  assert(#map.MapBoundary:GetChildren()>4)
  local edges={{Vector3.new(130,4,120),Vector3.new(30,0,0)},{Vector3.new(-130,4,120),Vector3.new(-30,0,0)},{Vector3.new(0,4,177),Vector3.new(0,0,30)},{Vector3.new(0,4,-265),Vector3.new(0,0,-30)}}
  params.FilterDescendantsInstances={map.MapBoundary}
  for _,edge in ipairs(edges) do assert(workspace:Raycast(edge[1],edge[2],params),"Unsealed map edge") end
  root.CFrame=CFrame.new(0,4,110); sprint.Reset(p); sprint.Request(p,true); root.AssemblyLinearVelocity=Vector3.new(16,0,0); sprint.Step(p,1)
  assert(p.Character.Humanoid.WalkSpeed==24 and p:GetAttribute("Energy")==97.5,"Reduced sprint speed/drain")
  for _=1,19 do sprint.Step(p,1) end
  assert(p:GetAttribute("Energy")==0 and p.Character.Humanoid.WalkSpeed==16,"Exhaustion")
  sprint.Request(p,false); root.AssemblyLinearVelocity=Vector3.zero; task.wait(1.1); sprint.Step(p,1); assert(p:GetAttribute("Energy")>0,"Energy recovery")
  root.CFrame=CFrame.new(0,-30,110); sprint.Step(p,.1); assert(root.Position.Y>0,"Fall recovery")
  print("PASS world/energy: five shop workers, every deposit exposed, all four edges sealed, 1.5x-speed sprint, drain, exhaustion, recovery and fall rescue")
 end,debug.traceback)
 restore()
 if not ok then warn("FEATURE TEST FAILED: "..err) else print("ALL PASSAGE / ENERGY / WORLD CHECKS PASSED") end
end)
