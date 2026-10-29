-- CLIENT in disposable Play. Tests personal visuals/collision; restores local progress and position.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer;local root=p.Character.HumanoidRootPart
local saved,anchored=root.CFrame,root.Anchored
local gate=workspace.MiningValley.Shortcuts:WaitForChild("Road1")
local opened=p.Shortcuts;local clear,hits=opened:GetAttribute(gate.Name),opened:GetAttribute(gate.Name.."Hits")
local ok,err=xpcall(function()
 root.Anchored=true;root.CFrame=gate.CFrame*CFrame.new(0,-15,14)
 opened:SetAttribute(gate.Name,false);opened:SetAttribute(gate.Name.."Hits",0);task.wait(.2)
 local folder=workspace.MyShortcutRocks;local rubble=folder:FindFirstChild(gate.Name.."Rubble");local seal=folder:FindFirstChild(gate.Name.."Collision")
 assert(rubble and seal and seal.CanCollide and seal.Transparency==1 and seal:GetAttribute("AntiClimb"))
 assert(seal.Size.X>=32 and seal.Size.Y>=128 and seal.CustomPhysicalProperties.Friction==0)
 local boulders=0;for _,v in rubble:GetChildren() do if v:IsA("BasePart") then
  assert(v.Anchored and not v.CanCollide and not v.CanTouch and not v.CanQuery)
  if v.Name=="Fallen boulder" then boulders+=1 end
 end end;assert(boulders==24)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={seal};params.RespectCanCollide=true
 local rays=0
 for _,x in {-15,0,15} do for _,height in {1,6,18,38,80,110} do
  local at=gate.CFrame:PointToWorldSpace(Vector3.new(x,height-18,12))
  local hit=workspace:Raycast(at,gate.CFrame.LookVector*24,params)
  assert(hit and hit.Instance==seal,"Rockfall bypass at "..x..","..height);rays+=1
 end end
 opened:SetAttribute(gate.Name.."Hits",3);task.wait(.1)
 local fractures=0;for _,v in rubble:GetChildren() do if v.Name=="Boulder fracture" and v.Transparency==0 then fractures+=1 end end
 assert(fractures>0)
 opened:SetAttribute(gate.Name,true);task.wait(.1);assert(not seal.CanCollide)
 for _,v in rubble:GetChildren() do if v:IsA("BasePart") then assert(v.Transparency==1) end end
 opened:SetAttribute(gate.Name,false);task.wait(.1);assert(seal.CanCollide)
 for _,barrier in workspace.MiningValley.Shortcuts:GetChildren() do
  if barrier:GetAttribute("Kind")=="Shortcut" then assert(not folder:FindFirstChild(barrier.Name.."Rubble"),"Blocked passage was changed") end
 end
 print("PASS ROCKFALL:24 loose boulders,18 full-width/height anti-climb collision rays, damage/clear/restore and unchanged shortcut walls")
end,debug.traceback)
opened:SetAttribute(gate.Name,clear);opened:SetAttribute(gate.Name.."Hits",hits);root.CFrame=saved;root.Anchored=anchored
assert(ok,err)
