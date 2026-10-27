local player=game.Players.LocalPlayer
local Input=game:GetService("UserInputService")
local remotes=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(remotes.UI)
local gui=Instance.new("ScreenGui")
gui.Name="MiningSettings";gui.ResetOnSpawn=false;gui.DisplayOrder=75;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.Name="SettingsPanel";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.fromOffset(400,256);panel.BackgroundColor3=UI.Colors.Panel;panel.BorderSizePixel=0;panel.Visible=false;panel.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,14);corner.Parent=panel
local function close() panel.Visible=false;player:SetAttribute("LocalSettingsActive",false) end
UI.Text(panel,"SETTINGS",UDim2.new(1,-70,0,46),UDim2.fromOffset(18,8),21)
UI.Button(panel,"X",UDim2.fromOffset(36,32),UDim2.new(1,-48,0,14),close)
local cog=UI.Button(gui,"⚙",UDim2.fromOffset(42,36),UDim2.new(1,-54,0,54),function()
 panel.Visible=not panel.Visible;player:SetAttribute("LocalSettingsActive",panel.Visible)
end)
cog.Name="SettingsCog";cog.TextSize=28
local rows={}
for index,id in {"AutoMine","AutoRun"} do
 local row=Instance.new("Frame");row.Name=id.."Row";row.Size=UDim2.new(1,-32,0,76);row.BackgroundColor3=UI.Colors.Row;row.BorderSizePixel=0;row.Parent=panel
 corner:Clone().Parent=row
 UI.Text(row,id=="AutoMine" and "Auto-mine" or "Auto-run",UDim2.new(1,-112,0,30),UDim2.fromOffset(12,4),18)
 local description=UI.Text(row,id=="AutoMine" and "Mine nearby rock with your equipped pickaxe." or "Run whenever you move. Uses energy.",UDim2.new(1,-112,0,38),UDim2.fromOffset(12,32),13)
 description.TextWrapped=true
 local button=UI.Button(row,"OFF",UDim2.fromOffset(78,40),UDim2.new(1,-90,0,18),function()
  remotes.GameRequest:FireServer("Setting",id,player:GetAttribute(id.."Enabled")~=true)
 end);button.Name=id.."Toggle"
 rows[id]={Row=row,Button=button}
end
local function blocked()
 for _,name in {"LocalShopActive","LocalMerchantActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalTutorialActive","LocalDebugEnabled"} do if player:GetAttribute(name) then return true end end
 return not player:GetAttribute("ProfileReady") or player:GetAttribute("Teleporting")
end
local function update()
 local count=0
 for _,id in {"AutoMine","AutoRun"} do
  local entry=rows[id];entry.Row.Visible=(player:GetAttribute(id) or 0)>0
  if entry.Row.Visible then entry.Row.Position=UDim2.fromOffset(16,64+count*86);count+=1 end
  local enabled=player:GetAttribute(id.."Enabled")==true
  entry.Button.Text=enabled and "ON" or "OFF"
  entry.Button.BackgroundColor3=enabled and UI.Colors.Accent or Color3.fromRGB(77,87,99)
 end
 panel.Size=UDim2.fromOffset(400,78+count*86)
 cog.Visible=count>0 and not blocked()
 if count==0 or blocked() then close() end
end
for _,name in {"AutoMine","AutoRun","AutoMineEnabled","AutoRunEnabled","ProfileReady","Teleporting","LocalShopActive","LocalMerchantActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalTutorialActive","LocalDebugEnabled"} do player:GetAttributeChangedSignal(name):Connect(update) end
player.CharacterRemoving:Connect(close)
Input.InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.Escape then close() end end)
UI.Responsive(gui,function(_,viewport)
 if viewport.X<100 or viewport.Y<100 then return end
 cog.Position=UDim2.new(1,player:GetAttribute("AdminEnabled") and -138 or -54,0,viewport.X<600 and 122 or 54)
 local scale=panel:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",panel)
 scale.Scale=math.min(1,(viewport.X-24)/400,(viewport.Y-110)/256)
end)
update()
