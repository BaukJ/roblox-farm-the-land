local player=game.Players.LocalPlayer
local compact=require(game.ReplicatedStorage.Mining.NumberFormat).Compact
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gui=Instance.new("ScreenGui");gui.Name="MiningHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.Parent=player:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel");label.Name="Cash";label.AnchorPoint=Vector2.new(1,0);label.Position=UDim2.new(1,-12,0,3);label.Size=UDim2.new(.24,0,0,25)
label.BackgroundColor3=Color3.fromRGB(23,30,39);label.BackgroundTransparency=.12;label.TextColor3=Color3.fromRGB(255,216,117);label.Font=Enum.Font.GothamBold;label.TextSize=14;label.Parent=gui
local function refresh() label.Text="$"..compact(cash.Value);label.Visible=not player:GetAttribute("LocalShopActive") end
cash.Changed:Connect(refresh);player:GetAttributeChangedSignal("LocalShopActive"):Connect(refresh);refresh()
