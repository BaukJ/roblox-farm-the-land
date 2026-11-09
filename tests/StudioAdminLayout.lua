-- CLIENT, disposable Studio preview. Opens UI only; never invokes admin grants/reset.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert((p:GetAttribute("SaveStatus") or ""):lower():find("preview"))
local old=p:GetAttribute("LocalDebugEnabled");local welcome=p.PlayerGui.Welcome;local enabled=welcome.Enabled
task.spawn(function()
 local ok,message=xpcall(function()
  welcome.Enabled=false;p:SetAttribute("LocalDebugEnabled",true);task.wait(.1)
  local panel=p.PlayerGui.StudioDebug.Controls
  local actions=panel.Actions
  assert(panel.Visible and actions.Level100.Text=="Level 100" and actions.Money.Text:gsub("<.->",""):find("100 million"))
  assert(actions.God.Text=="God" and actions.God.LayoutOrder==1 and actions.God.BackgroundColor3==Color3.fromRGB(238,187,66))
  assert(actions.ItemUpgrades.Text=="Max item upgrades" and actions.WarehouseUpgrades.Text=="Max warehouse upgrades")
  assert(actions.Level100.LayoutOrder==actions.LevelUp.LayoutOrder+1)
  local slots={};local count=0
  for _,button in actions:GetChildren() do if button:IsA("TextButton") then
   assert(button.AbsoluteSize.Y==52 and button.TextFits,"Admin action text or touch target: "..button.Name)
   local slot=tostring(button.AbsolutePosition)
   assert(not slots[slot],"Overlapping admin buttons");slots[slot]=true;count+=1
  end end
  assert(count==18)
  print("PASS ADMIN LAYOUT: gold God first, shop upgrades, 18 distinct button slots and text fit")
  task.wait(8)
 end,debug.traceback)
 p:SetAttribute("LocalDebugEnabled",old);welcome.Enabled=enabled;assert(ok,message)
end)
