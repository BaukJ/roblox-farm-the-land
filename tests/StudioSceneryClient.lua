-- CLIENT command bar during Play. Verifies per-player shortcut visuals/collision and restores attributes.
task.spawn(function()
 local p=game.Players.LocalPlayer; local opened=p.Shortcuts
 for i=1,4 do
  local id="Pass"..i; local original=opened:GetAttribute(id)
  local block=workspace.MyShortcutRocks[id]; local prompt=workspace.MiningValley.Shortcuts[id]:FindFirstChild("OpenPass",true)
  opened:SetAttribute(id,false); task.wait(.05)
  assert(block.CanCollide and block.Transparency==0 and prompt.Enabled,"Closed pass missing collision")
  opened:SetAttribute(id,true); task.wait(.05)
  assert(not block.CanCollide and block.Transparency==1 and not prompt.Enabled,"Open pass still blocked")
  opened:SetAttribute(id,original)
 end
 print("PASS all four personal shortcuts switch visible collision and prompts correctly")
end)
