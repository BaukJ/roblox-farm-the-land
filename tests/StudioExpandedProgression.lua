-- Server command bar during Play. Restores the player's original profile and location.
task.spawn(function()
 local p=game.Players:GetPlayers()[1]; local S=game.ServerScriptService; local C=require(game.ReplicatedStorage.Mining.Config)
 local codec=require(S.ProfileCodec); local gates=require(S.ShortcutsService);local shop=require(S.ShopService);local sprint=require(S.SprintService)
 local items=require(S.BagItems)
 local function equip(kind) local item=items.Best(p,kind) or items.Pickaxe(p,kind);shop.Equip(p,item.Name) end
 local saved=codec.Capture(p);local root=p.Character.HumanoidRootPart;local start=root.CFrame
 local ok,err=xpcall(function()
  for _,gate in ipairs(workspace.MiningValley.Shortcuts:GetChildren()) do
   p.Shortcuts:SetAttribute(gate.Name,false);p.Shortcuts:SetAttribute(gate.Name..'Hits',0)
   root.CFrame=gate.CFrame*CFrame.new(0,-14,8)
   equip('Wooden')
   local allowed,message=gates.Check(p,gate);assert(not allowed and message:find('Requires'),'Weak tool bypasses '..gate.Name)
   equip(C.PickaxeOrder[gate:GetAttribute('RequiredStrength')-1]);sprint.Reset(p)
   for i=1,C.PassageHits-1 do gates.Hit(p,gate) end
   assert(not p.Shortcuts:GetAttribute(gate.Name) and p.Shortcuts:GetAttribute(gate.Name..'Hits')==C.PassageHits-1,'Early opening '..gate.Name)
  end
  local partial=codec.Capture(p)
  for _,gate in ipairs(workspace.MiningValley.Shortcuts:GetChildren()) do p.Shortcuts:SetAttribute(gate.Name..'Hits',0) end
  p.Pickaxes:ClearAllChildren();p.Miners:ClearAllChildren();p.Placements:ClearAllChildren();assert(codec.Apply(p,partial))
  for _,gate in ipairs(workspace.MiningValley.Shortcuts:GetChildren()) do
   assert(p.Shortcuts:GetAttribute(gate.Name..'Hits')==C.PassageHits-1,'Damage save '..gate.Name)
   root.CFrame=gate.CFrame*CFrame.new(0,-14,8)
   equip(C.PickaxeOrder[gate:GetAttribute('RequiredStrength')-1]);sprint.Reset(p)
   gates.Hit(p,gate);assert(p.Shortcuts:GetAttribute(gate.Name),'Final hit '..gate.Name)
  end
  local data=codec.Capture(p); p.Pickaxes:ClearAllChildren();p.Miners:ClearAllChildren();p.Placements:ClearAllChildren();assert(codec.Apply(p,data))
  for _,gate in ipairs(workspace.MiningValley.Shortcuts:GetChildren()) do assert(p.Shortcuts:GetAttribute(gate.Name),'Opened save '..gate.Name) end
  sprint.Reset(p); root.CFrame=CFrame.new(0,-129,110);sprint.Step(p,.1);assert(root.Position.Y< -100,'Underground depth incorrectly rescued')
  root.CFrame=CFrame.new(0,-250,110);sprint.Step(p,.1);assert(root.Position.Y>0,'Void rescue failed')
  print('PASS EXPANDED PROGRESSION: all 14 gates reject weak tools, open at five hits, save partial/open progress; underground movement and void rescue work')
 end,debug.traceback)
 p.Pickaxes:ClearAllChildren();p.Miners:ClearAllChildren();p.Placements:ClearAllChildren();codec.Apply(p,saved);root.CFrame=start;root.AssemblyLinearVelocity=Vector3.zero;shop.Give(p);sprint.Reset(p)
 if not ok then warn(err) end
end)
