-- CLIENT, disposable Studio preview. Opens UI only; never invokes admin grants/reset.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert((p:GetAttribute("SaveStatus") or ""):lower():find("preview"))
local old=p:GetAttribute("LocalDebugEnabled");local welcome=p.PlayerGui.Welcome;local enabled=welcome.Enabled
task.spawn(function()
 local ok,message=xpcall(function()
  welcome.Enabled=false;p:SetAttribute("LocalDebugEnabled",true);task.wait(.1)
  local panel=p.PlayerGui.StudioDebug.Controls
  assert(panel.Visible and panel.Level100.Text=="Level 100" and panel.Money.Text:gsub("<.->",""):find("100 million"))
  assert(panel.Level100.Position.Y==panel.LevelUp.Position.Y and panel.Level100.Position.X.Scale>panel.LevelUp.Position.X.Scale,"Level 100 must sit beside Level up")
  local slots={};local count=0
  for _,button in panel:GetChildren() do if button:IsA("TextButton") and button.Size.Y.Offset==52 then
   local slot=tostring(button.Position.X.Scale)..":"..tostring(button.Position.Y.Offset)
   assert(not slots[slot],"Overlapping admin buttons");slots[slot]=true;count+=1
  end end
  assert(count==10,"Exactly two rows of five")
  print("PASS ADMIN LAYOUT: level100 beside level-up,100-million label, ten distinct button slots; no grants or reset")
  task.wait(8)
 end,debug.traceback)
 p:SetAttribute("LocalDebugEnabled",old);welcome.Enabled=enabled;assert(ok,message)
end)
