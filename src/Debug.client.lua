local player=game.Players.LocalPlayer
local Input=game:GetService("UserInputService")
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local gui=Instance.new("ScreenGui");gui.Name="StudioDebug";gui.ResetOnSpawn=false;gui.DisplayOrder=100;gui.Enabled=false;gui.Parent=player:WaitForChild("PlayerGui")
local toggle=UI.Button(gui,"Admin",UDim2.fromOffset(76,32),UDim2.new(1,-88,0,54),function()
 player:SetAttribute("LocalDebugEnabled",not player:GetAttribute("LocalDebugEnabled"))
end);toggle.Name="AdminButton"
local panel=Instance.new("Frame");panel.Name="Controls";panel.AnchorPoint=Vector2.new(.5,.5);panel.Size=UDim2.fromOffset(820,218);panel.Position=UDim2.new(.5,0,.5,-35);panel.BackgroundColor3=UI.Colors.Panel;panel.Parent=gui
UI.Text(panel,"ADMIN",UDim2.new(1,-48,0,34),UDim2.fromOffset(8,0),18)
UI.Button(panel,"X",UDim2.fromOffset(36,30),UDim2.new(1,-42,0,3),function() player:SetAttribute("LocalDebugEnabled",false) end)
for i,entry in ipairs({{"Level up","LevelUp"},{"Level 100","Level100"},{"+10,000 energy","Energy"},{"+◉ 100 million","Money"},{"Best pickaxe","Pickaxe"},{"Ores +1,000 each","Ores"},{"Summon pedlar","SummonPedlar"},{"Summon gold dwarf","SummonDwarf"},{"+1 orb","Orb"}}) do
 local button=UI.Button(panel,entry[1],UDim2.new(1/6,-10,0,52),UDim2.new(((i-1)%6)/6,12,0,40+math.floor((i-1)/6)*60),function()
  if entry[2]=="Level100" or entry[2]=="LevelUp" then
   local hud=player.PlayerGui:FindFirstChild("MiningHUD")
   local skip=hud and hud:FindFirstChild("SkipLevelUpPopups")
   if skip then skip:Fire(entry[2]=="Level100") end
  end
  mining.GameRequest:FireServer("Debug",entry[2])
 end);button.Name=entry[2]
end
local fly=UI.Button(panel,"Fly: OFF",UDim2.new(1/6,-10,0,52),UDim2.new(.5,12,0,100),function() mining.GameRequest:FireServer("Debug","Fly") end);fly.Name="Fly"
UI.Button(panel,"All temple upgrades",UDim2.new(1/6,-10,0,52),UDim2.new(5/6,12,0,100),function() mining.GameRequest:FireServer("Debug","TempleUpgrades") end).Name="TempleUpgrades"
local armedUntil=0;local reset
reset=UI.Button(panel,"Reset progress",UDim2.new(1/6,-10,0,52),UDim2.new(2/3,12,0,100),function()
 if os.clock()<armedUntil then
  armedUntil=0;reset.Text="Reset progress";player:SetAttribute("LocalDebugEnabled",false);mining.GameRequest:FireServer("Debug","ResetConfirm")
 else
  armedUntil=os.clock()+8;reset.Text="Confirm reset • erases progress";mining.GameRequest:FireServer("Debug","ResetProgress")
  local deadline=armedUntil;task.delay(8,function() if armedUntil==deadline then armedUntil=0;reset.Text="Reset progress" end end)
 end
end);reset.Name="ResetProgress";reset.BackgroundColor3=Color3.fromRGB(130,60,56)
UI.Text(panel,"Fly: joystick / WASD • Up / Down\nReset keeps Robux purchases",UDim2.new(1,-24,0,42),UDim2.fromOffset(12,164),12)
local function update()
 gui.Enabled=player:GetAttribute("AdminEnabled")==true
 panel.Visible=player:GetAttribute("LocalDebugEnabled")==true
 fly.Text=player:GetAttribute("StudioFlying") and "Fly: ON • stop" or "Fly: OFF"
 if not panel.Visible then armedUntil=0;reset.Text="Reset progress" end
end
for _,attribute in {"AdminEnabled","LocalDebugEnabled","StudioFlying"} do player:GetAttributeChangedSignal(attribute):Connect(update) end
Input.InputBegan:Connect(function(input,processed)
 if not processed and input.KeyCode==Enum.KeyCode.L and not Input:GetFocusedTextBox() and player:GetAttribute("AdminEnabled") then player:SetAttribute("LocalDebugEnabled",not player:GetAttribute("LocalDebugEnabled")) end
end)
UI.Responsive(gui,function(small,viewport)
 panel.Size=UDim2.fromOffset(820,218)
 local scale=panel:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",panel)
 if viewport.X<100 or viewport.Y<100 then return end
 toggle.Position=UDim2.new(1,-88,0,viewport.X<600 and 122 or 54)
 scale.Scale=math.clamp(math.min(1,(viewport.Y-100)/218,(viewport.X-20)/820),.1,1)
end)
update()
