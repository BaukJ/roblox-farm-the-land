local RunService=game:GetService("RunService")
if not RunService:IsStudio() then return end
local player=game.Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining.UI)
local gui=Instance.new("ScreenGui"); gui.Name="StudioDebug"; gui.ResetOnSpawn=false; gui.DisplayOrder=100; gui.Enabled=false; gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame"); panel.Name="Controls"; panel.Size=UDim2.fromOffset(188,306); panel.Position=UDim2.fromOffset(12,58); panel.BackgroundColor3=UI.Colors.Panel; panel.Parent=gui
UI.Text(panel,"STUDIO DEBUG [L]",UDim2.new(1,0,0,28),UDim2.new(),14)
for i,entry in ipairs({{"+10,000 energy","Energy"},{"+$1 million","Money"},{"Best pickaxe","Pickaxe"},{"Ores +1,000 each","Ores"}}) do
 local button=UI.Button(panel,entry[1],UDim2.fromOffset(172,38),UDim2.fromOffset(8,30+(i-1)*46),function() mining.GameRequest:FireServer("Debug",entry[2]) end)
 button.Name=entry[2]
end
local fly=UI.Button(panel,"Fly: OFF",UDim2.fromOffset(172,38),UDim2.fromOffset(8,214),function() mining.GameRequest:FireServer("Debug","Fly") end);fly.Name="Fly"
UI.Text(panel,"Fly: WASD • Space/Ctrl\nHold Shift for boost",UDim2.fromOffset(172,44),UDim2.fromOffset(8,256),12)
local function update() gui.Enabled=player:GetAttribute("LocalDebugEnabled")==true;fly.Text=player:GetAttribute("StudioFlying") and "Fly: ON • click to stop" or "Fly: OFF" end
player:GetAttributeChangedSignal("StudioFlying"):Connect(update)
player:GetAttributeChangedSignal("LocalDebugEnabled"):Connect(update); update()
