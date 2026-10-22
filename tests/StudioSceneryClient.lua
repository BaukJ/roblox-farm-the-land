-- CLIENT command bar: damage stages, first sign only, removal after opening; restores local attributes.
task.spawn(function()
 local p=game.Players.LocalPlayer
 for i=1,4 do
  local id="Pass"..i; local original=p.Shortcuts:GetAttribute(id); local originalHits=p.Shortcuts:GetAttribute(id.."Hits")
  local block=workspace.MyShortcutRocks[id]; local sign=workspace.MiningValley.Shortcuts[id]:FindFirstChild("PassSign")
  local function visibleCracks()
   local n=0
   for _,v in ipairs(workspace.MyShortcutRocks:GetChildren()) do if v.Name:match("^Crack") and v.Transparency==0 then n+=1 end end
   return n
  end
  p.Shortcuts:SetAttribute(id,false); p.Shortcuts:SetAttribute(id.."Hits",0); task.wait(.05); local initial=visibleCracks()
  p.Shortcuts:SetAttribute(id.."Hits",8); task.wait(.05); assert(visibleCracks()>initial,"Cracks do not increase")
  assert(block.CanCollide and block.Transparency==0)
  if i==1 then assert(sign and sign.LocalTransparencyModifier==0) else assert(not sign) end
  p.Shortcuts:SetAttribute(id,true); task.wait(.05); assert(not block.CanCollide and block.Transparency==1)
  if sign then assert(sign.LocalTransparencyModifier==1); for _,v in ipairs(sign:GetChildren()) do if v:IsA("SurfaceGui") then assert(not v.Enabled) end end end
  p.Shortcuts:SetAttribute(id,original); p.Shortcuts:SetAttribute(id.."Hits",originalHits)
 end
 assert(p.PlayerGui.EnergyHUD.EnergyBar)
 print("PASS client: progressive passage cracks, first sign only, opened sign disappears, collision clears, energy bar exists")
end)
