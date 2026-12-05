local player=game.Players.LocalPlayer
local Input=game:GetService("UserInputService")
local remotes=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(remotes.UI)
local Config=require(remotes.Config)
local gui=Instance.new("ScreenGui")
gui.Name="MiningSettings";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=75;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.Name="SettingsPanel";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.fromOffset(400,256);panel.BackgroundColor3=UI.Colors.Panel;panel.BorderSizePixel=0;panel.Visible=false;panel.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,14);corner.Parent=panel
local function close() panel.Visible=false;player:SetAttribute("LocalSettingsActive",false) end
player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(close)
UI.DismissOutside(panel,close)
UI.Text(panel,"SETTINGS",UDim2.new(1,-70,0,46),UDim2.fromOffset(18,8),21)
UI.Button(panel,"X",UDim2.fromOffset(36,32),UDim2.new(1,-48,0,14),close)
local admin=UI.Button(panel,"Admin",UDim2.new(1,-32,0,44),UDim2.fromOffset(16,170),function()
 if player:GetAttribute("AdminEnabled")~=true then return end
 player:SetAttribute("LocalDebugEnabled",true)
 close()
end)
admin.Name="AdminButton"
local blocked
local cog=UI.Button(gui,"⚙",UDim2.fromOffset(36,36),UDim2.new(1,-48,1,-46),function()
 if blocked and blocked() then return end
 panel.Visible=not panel.Visible;player:SetAttribute("LocalSettingsActive",panel.Visible)
end)
cog.Name="SettingsCog";cog.TextSize=28
-- Local listening preference; no gameplay/save state is changed.
if player:GetAttribute("LocalMusicSlider")==nil then player:SetAttribute("LocalMusicSlider",50) end
local music=Instance.new("Frame");music.Name="BackgroundMusicRow";music.Size=UDim2.new(1,-32,0,96);music.Position=UDim2.fromOffset(16,64);music.BackgroundColor3=UI.Colors.Row;music.BorderSizePixel=0;music.Parent=panel
corner:Clone().Parent=music
UI.Text(music,"Background music",UDim2.new(1,-100,0,30),UDim2.fromOffset(12,4),18)
local volume=UI.Text(music,"",UDim2.fromOffset(70,30),UDim2.new(1,-82,0,4),15)
UI.Slider(music,function() return 0,100,player:GetAttribute("LocalMusicSlider") or 50 end,function(value)
 player:SetAttribute("LocalMusicSlider",value)
 volume.Text=value==0 and "Off" or tostring(value).."%"
end,function() end)
local track=music:FindFirstChildOfClass("TextButton");track.Name="MusicSlider";track.Position=UDim2.new(0,24,0,48);track.Size=UDim2.new(1,-48,0,16)
UI.Text(music,"Off",UDim2.fromOffset(80,20),UDim2.fromOffset(16,72),12)
local off=UI.Text(music,"Louder",UDim2.fromOffset(80,20),UDim2.new(1,-96,0,72),12);off.TextXAlignment=Enum.TextXAlignment.Right
local runLimitRow
local refreshRunSlider
if Config.Features.RunSpeedLimit then
 runLimitRow=Instance.new("Frame");runLimitRow.Name="RunSpeedLimitRow";runLimitRow.Size=UDim2.new(1,-32,0,72);runLimitRow.Position=UDim2.fromOffset(16,164);runLimitRow.BackgroundColor3=UI.Colors.Row;runLimitRow.BorderSizePixel=0;runLimitRow.Parent=panel
 corner:Clone().Parent=runLimitRow
 UI.Text(runLimitRow,"Run speed limit",UDim2.new(1,-100,0,28),UDim2.fromOffset(12,2),17)
 local limitText=UI.Text(runLimitRow,"100%",UDim2.fromOffset(64,28),UDim2.new(1,-76,0,2),15);limitText.Name="RunSpeedValue"
 refreshRunSlider=UI.Slider(runLimitRow,function() return 25,100,player:GetAttribute("RunSpeedLimit") or 100 end,function(value)
  value=math.clamp(math.floor(value/5+.5)*5,25,100);limitText.Text=value.."%"
  remotes.GameRequest:FireServer("Setting","RunSpeedLimit",value)
 end,function() end)
 local slider=runLimitRow:FindFirstChildOfClass("TextButton");slider.Name="RunSpeedSlider";slider.Position=UDim2.new(0,24,0,42);slider.Size=UDim2.new(1,-48,0,14)
end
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
blocked=function()
 for _,name in {"LocalShopActive","LocalMerchantActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalDebugEnabled"} do if player:GetAttribute(name) then return true end end
 if player:GetAttribute("LocalTutorialActive") and player:GetAttribute("AdminEnabled")~=true then return true end
 return not player:GetAttribute("ProfileReady") or player:GetAttribute("Teleporting")
end
local resizePanel
local function update()
 local count=0
 for _,id in {"AutoMine","AutoRun"} do
  local entry=rows[id];entry.Row.Visible=(player:GetAttribute(id) or 0)>0
  if entry.Row.Visible then entry.Row.Position=UDim2.fromOffset(16,(runLimitRow and 250 or 170)+count*86);count+=1 end
  local enabled=player:GetAttribute(id.."Enabled")==true
  entry.Button.Text=enabled and "ON" or "OFF"
  entry.Button.BackgroundColor3=enabled and UI.Colors.Accent or Color3.fromRGB(77,87,99)
 end
 admin.Visible=player:GetAttribute("AdminEnabled")==true
 if runLimitRow then
  runLimitRow.Visible=true
  local value=player:GetAttribute("RunSpeedLimit") or 100
  runLimitRow:FindFirstChild("RunSpeedValue").Text=value.."%"
  refreshRunSlider()
 end
 -- Admins can reach Complete tutorial while the welcome card is open.
 gui.DisplayOrder=admin.Visible and 115 or 75
 admin.Position=UDim2.fromOffset(16,(runLimitRow and 250 or 170)+count*86)
 panel.Size=UDim2.fromOffset(400,(runLimitRow and 258 or 184)+count*86+(admin.Visible and 54 or 0))
 if resizePanel then resizePanel() end
 cog.Visible=true
 if blocked() then close() end
end
for _,name in {"AdminEnabled","AutoMine","AutoRun","AutoMineEnabled","AutoRunEnabled","RunSpeedLimit","ProfileReady","Teleporting","LocalShopActive","LocalMerchantActive","LocalDailyActive","LocalGiftActive","LocalLevelActive","LocalTutorialActive","LocalDebugEnabled"} do player:GetAttributeChangedSignal(name):Connect(update) end
player.CharacterRemoving:Connect(close)
Input.InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.Escape then close() end end)
resizePanel=function()
 local viewport=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
 if viewport.X<100 or viewport.Y<100 then return end
 cog.Position=UDim2.new(1,-48,1,-46)
 local scale=panel:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",panel)
 scale.Scale=math.min(1,(viewport.X-24)/400,(viewport.Y-48)/panel.Size.Y.Offset)
end
UI.Responsive(gui,resizePanel)
update()
