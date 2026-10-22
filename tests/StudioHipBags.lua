-- Server command bar in Studio Play; temporary preview stages are restored afterward.
task.spawn(function()
 local p=game.Players:GetPlayers()[1];local S=game.ServerScriptService;local C=require(game.ReplicatedStorage.Mining.Config)
 local P=require(game.ReplicatedStorage.Mining.Progression);local bags=require(S.HipBags);local paid=require(S.SecondBagService)
 local root=p.Character.HumanoidRootPart;local start=root.CFrame;local right=p:GetAttribute('BagCapacity');local left=p:GetAttribute('SecondBagLevel')
 local ok,err=xpcall(function()
  assert(game:GetService('RunService'):IsStudio())
  for _,id in ipairs(C.SecondBagPassIds) do assert(id==0,'Preview test requires unconfigured passes') end
  p:SetAttribute('BagCapacity',0);p:SetAttribute('SecondBagLevel',-1);bags.Update(p)
  assert(P.Capacity(p)==30 and p.Character.HipBags.RightBag and not p.Character.HipBags:FindFirstChild('LeftBag'))
  root.CFrame=CFrame.new(0,4,110);paid.Request(p);assert(p:GetAttribute('SecondBagLevel')==-1,'Remote purchase away from workshop')
  root.CFrame=workspace.MiningValley.UpgradeShop.CFrame*CFrame.new(0,3,0)
  for level=0,10 do
   paid.Request(p);p:SetAttribute('BagCapacity',level);bags.Update(p)
   assert(p:GetAttribute('SecondBagLevel')==level and P.Capacity(p)==2*(30+level*15),'Matching bag capacity steps')
   local rightBag,leftBag=p.Character.HipBags.RightBag,p.Character.HipBags.LeftBag
   assert(rightBag.Pouch.Size==leftBag.Pouch.Size,'Bag sizing differs')
   local torso=p.Character:FindFirstChild('LowerTorso') or p.Character.Torso
   assert(torso.CFrame:PointToObjectSpace(rightBag.Pouch.Position).X>0 and torso.CFrame:PointToObjectSpace(leftBag.Pouch.Position).X<0,'Wrong hip placement')
   for _,bag in ipairs({rightBag,leftBag}) do for _,part in ipairs(bag:GetChildren()) do if part:IsA('BasePart') then assert(not part.Anchored and not part.CanCollide and part.Massless and part:FindFirstChildOfClass('WeldConstraint'),'Unsafe attachment') end end end
  end
  paid.Request(p);assert(p:GetAttribute('SecondBagLevel')==10,'Exceeded bag upgrade cap')
  print('PASS hip bags: right/left placement, same art and eleven size/capacity stages, welded non-colliding attachments, workshop range and upgrade cap')
 end,debug.traceback)
 p:SetAttribute('BagCapacity',right);p:SetAttribute('SecondBagLevel',left);bags.Update(p);root.CFrame=start;root.AssemblyLinearVelocity=Vector3.zero
 if not ok then warn(err) end
end)
