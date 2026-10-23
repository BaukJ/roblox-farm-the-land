local player=game.Players.LocalPlayer
local compact=require(game.ReplicatedStorage.Mining.NumberFormat).Compact
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gui=Instance.new("ScreenGui");gui.Name="MiningHUD";gui.DisplayOrder=40;gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.Parent=player:WaitForChild("PlayerGui")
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

-- Local celebration, driven by replicated permanent XP. Profile loading never triggers it.
local Tween=game:GetService("TweenService")
local seenLevel=Progression.PlayerLevel(player)
local queue={};local celebrating=false
local function celebrate()
 if celebrating or #queue==0 then return end
 celebrating=true
 local entry=table.remove(queue,1)
 local layer=Instance.new("Frame");layer.Name="LevelUpCelebration";layer.Size=UDim2.fromScale(1,1);layer.BackgroundTransparency=1;layer.ZIndex=30;layer.Parent=gui
 local panel=Instance.new("Frame");panel.AnchorPoint=Vector2.new(.5,0);panel.Position=UDim2.new(.5,0,0,64);panel.Size=UDim2.new(.8,0,0,220);panel.BackgroundColor3=Color3.fromRGB(29,42,57);panel.ZIndex=31;panel.Parent=layer
 Instance.new("UICorner",panel).CornerRadius=UDim.new(0,16)
 local stroke=Instance.new("UIStroke",panel);stroke.Color=Color3.fromRGB(255,211,103);stroke.Thickness=3
 local title=Instance.new("TextLabel");title.BackgroundTransparency=1;title.Size=UDim2.new(1,-20,0,58);title.Position=UDim2.fromOffset(10,5);title.Font=Enum.Font.GothamBold;title.TextColor3=Color3.fromRGB(255,220,120);title.TextSize=28;title.Text="LEVEL "..entry.."!";title.ZIndex=32;title.Parent=panel
 local unlocks=Progression.Unlocks(entry)
 local scroll=Instance.new("ScrollingFrame");scroll.Size=UDim2.new(1,-30,1,-78);scroll.Position=UDim2.fromOffset(15,63);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=4;scroll.CanvasSize=UDim2.new();scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.ZIndex=32;scroll.Parent=panel
 local body=Instance.new("TextLabel");body.BackgroundTransparency=1;body.Size=UDim2.new(1,-8,0,0);body.AutomaticSize=Enum.AutomaticSize.Y;body.TextYAlignment=Enum.TextYAlignment.Top;body.Font=Enum.Font.Gotham;body.TextColor3=Color3.new(1,1,1);body.TextSize=16;body.TextWrapped=true;body.ZIndex=32;body.Text=#unlocks>0 and "New purchases unlocked:\n"..table.concat(unlocks,"\n") or "Your mining experience is growing. Keep exploring!";body.Parent=scroll
 local sound=Instance.new("Sound");sound.SoundId="rbxasset://sounds/electronicpingshort.wav";sound.Volume=.55;sound.Parent=gui;sound:Play();game:GetService("Debris"):AddItem(sound,3)
 for i=1,64 do
  local bit=Instance.new("Frame");bit.Size=UDim2.fromOffset(7,12);bit.Position=UDim2.fromScale(math.random(),-.05);bit.Rotation=math.random(360);bit.BackgroundColor3=Color3.fromHSV(math.random(),.65,1);bit.BorderSizePixel=0;bit.ZIndex=35;bit.Parent=layer
  Tween:Create(bit,TweenInfo.new(2+math.random()*2,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromScale(math.random(),1.1),Rotation=math.random(-720,720),BackgroundTransparency=1}):Play()
 end
 task.delay(6,function()
  for _,object in layer:GetDescendants() do
   if object:IsA("GuiObject") then Tween:Create(object,TweenInfo.new(.5),{BackgroundTransparency=1}):Play() end
   if object:IsA("TextLabel") then Tween:Create(object,TweenInfo.new(.5),{TextTransparency=1}):Play() end
  end
  Tween:Create(stroke,TweenInfo.new(.5),{Transparency=1}):Play()
  task.wait(.5);layer:Destroy();celebrating=false;celebrate()
 end)
end
player:GetAttributeChangedSignal("XP"):Connect(function()
 local level=Progression.PlayerLevel(player)
 if player:GetAttribute("ProfileReady") then for n=seenLevel+1,level do table.insert(queue,n) end end
 seenLevel=level;celebrate()
end)
player:GetAttributeChangedSignal("ProfileReady"):Connect(function() seenLevel=Progression.PlayerLevel(player) end)
