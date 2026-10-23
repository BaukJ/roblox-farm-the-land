local player=game.Players.LocalPlayer
local compact=require(game.ReplicatedStorage.Mining.NumberFormat).Compact
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gui=Instance.new("ScreenGui");gui.Name="MiningHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.Parent=player:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel");label.Name="Cash";label.AnchorPoint=Vector2.new(1,0);label.Position=UDim2.new(1,-12,0,3);label.Size=UDim2.new(.24,0,0,25)
label.BackgroundColor3=Color3.fromRGB(23,30,39);label.BackgroundTransparency=.12;label.TextColor3=Color3.fromRGB(255,216,117);label.Font=Enum.Font.GothamBold;label.TextSize=14;label.Parent=gui
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Config=require(game.ReplicatedStorage.Mining.Config)
local xpBar=Instance.new("Frame");xpBar.Name="XPBar";xpBar.AnchorPoint=Vector2.new(.5,0);xpBar.Position=UDim2.new(.52,0,0,31);xpBar.Size=UDim2.new(.38,0,0,14);xpBar.BackgroundColor3=Color3.fromRGB(31,39,53);xpBar.BorderSizePixel=0;xpBar.Parent=gui
local fill=Instance.new("Frame");fill.Name="Fill";fill.BackgroundColor3=Color3.fromRGB(94,147,203);fill.BorderSizePixel=0;fill.Parent=xpBar
local levelText=Instance.new("TextLabel");levelText.Size=UDim2.fromScale(1,1);levelText.BackgroundTransparency=1;levelText.TextColor3=Color3.new(1,1,1);levelText.Font=Enum.Font.GothamBold;levelText.TextSize=10;levelText.Parent=xpBar
local function refresh()
 local level=Progression.PlayerLevel(player);local xp=player:GetAttribute("XP") or 0
 local current=Progression.XPForLevel(level);local nextXP=Progression.XPForLevel(math.min(Config.MaxPlayerLevel,level+1))
 fill.Size=UDim2.fromScale(level==Config.MaxPlayerLevel and 1 or math.clamp((xp-current)/math.max(1,nextXP-current),0,1),1)
 levelText.Text="LEVEL "..level..(level==Config.MaxPlayerLevel and " • MAX" or " • "..compact(xp-current).." / "..compact(nextXP-current).." XP")
 xpBar.Visible=not player:GetAttribute("LocalShopActive")
 label.Text="$"..compact(cash.Value);label.Visible=not player:GetAttribute("LocalShopActive") end
player:GetAttributeChangedSignal("XP"):Connect(refresh);cash.Changed:Connect(refresh);player:GetAttributeChangedSignal("LocalShopActive"):Connect(refresh);refresh()
