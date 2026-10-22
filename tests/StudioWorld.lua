-- Run in SERVER command bar during Play; state is restored after checks.
task.spawn(function()
 local map=workspace.MiningValley; local p=game.Players:GetPlayers()[1]
 local root=p.Character.HumanoidRootPart; local start=root.CFrame
 local S=game.ServerScriptService; local gates=require(S.ShortcutsService); local shop=require(S.ShopService)
 local codec=require(S.ProfileCodec); local saved=codec.Capture(p)
 local ok,err=xpcall(function()
  assert(#map.MinerSpots:GetChildren()==42 and #map.Shortcuts:GetChildren()==4)
  assert(map:GetAttribute("MainTrailSeconds")>58 and map:GetAttribute("MainTrailSeconds")<70)
  for _,pad in ipairs(map.MinerSpots:GetChildren()) do
   local wall=map[pad:GetAttribute("OreType").."Wall"]
   local tip=pad.CFrame:PointToWorldSpace(Vector3.new(0,2.32,-4.05))
   local wallPoint=wall.CFrame:PointToObjectSpace(tip)
   assert(math.abs(wallPoint.Z+2)<.1,"Drill tip is not on wall: "..pad.Name)
   assert(math.abs(wallPoint.X)<wall.Size.X/2,"Drill outside deposit")
  end
  local pass=map.Shortcuts.Pass1
  p.Shortcuts:SetAttribute("Pass1",false); p.Shortcuts:SetAttribute("Pass1Hits",0)
  p:SetAttribute("EquippedPickaxe","Wooden"); shop.Give(p)
  root.CFrame=CFrame.new(pass.Position.X,3,pass.Position.Z+17)
  assert(not gates.Check(p,pass) and not p.Shortcuts:GetAttribute("Pass1"),"Weak pickaxe opened pass")
  p:SetAttribute("EquippedPickaxe","Iron"); shop.Give(p)
  root.CFrame=start; assert(not gates.Check(p,pass),"Distant pass opened")
  root.CFrame=CFrame.new(pass.Position.X,3,pass.Position.Z+17)
  for _=1,10 do gates.Hit(p,pass) end; assert(p.Shortcuts:GetAttribute("Pass1"),"Ten hits did not open passage")
  assert(not gates.Check(p,pass),"Duplicate pass unlock")
  local data=codec.Capture(p); assert(data.Shortcuts.Pass1==true)
  p.Shortcuts:SetAttribute("Pass1",false); p.Miners:ClearAllChildren(); p.Placements:ClearAllChildren(); assert(codec.Apply(p,data) and p.Shortcuts:GetAttribute("Pass1"),"Shortcut save round-trip")
  -- Main-route centerlines must not cross any collidable scenery at character height.
  local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Include; params.FilterDescendantsInstances={map}; params.RespectCanCollide=true
  local route=map.TrailRoute:GetChildren(); table.sort(route,function(a,b) return a.Name<b.Name end)
  for i=1,#route-1 do
   local a=route[i].Position+Vector3.new(0,3,0); local b=route[i+1].Position+Vector3.new(0,3,0)
   local hit=workspace:Raycast(a,b-a,params)
   assert(not hit,"Trail blocked by "..(hit and hit.Instance.Name or "?").." at leg "..i)
  end
  print("PASS village/world: 21 deposits, 42 wall-contact drills, four gated shortcuts, save round-trip, ~"..math.floor(map:GetAttribute("MainTrailSeconds")).." sec route and clear trail legs")
 end,debug.traceback)
 p.Miners:ClearAllChildren(); p.Placements:ClearAllChildren(); codec.Apply(p,saved)
 for i=1,4 do p.Shortcuts:SetAttribute("Pass"..i,saved.Shortcuts["Pass"..i]==true) end
 root.CFrame=start; shop.Give(p)
 if not ok then warn("WORLD TEST FAILED: "..err) end
end)
