-- Jingles the Elf's walk-up dialogue. The server greets the player and grants the welcome candy cane.
local player=game:GetService("Players").LocalPlayer
local Run=game:GetService("RunService")
local mining=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(mining:WaitForChild("UI"))
local Config=require(mining:WaitForChild("Config"))
local lines={
	First={"HI! I'm Jingles the Elf.","Here, have a candy-cane!","What can I do for you?"},
	Return={"HI! I'm Jingles the Elf.","Did you know you can plant candy-canes?","What can I do for you?"},
}

local gui=Instance.new("ScreenGui")
gui.Name="JinglesDialogue";gui.DisplayOrder=82;gui.ResetOnSpawn=false;gui.Enabled=false;gui.IgnoreGuiInset=true
gui.Parent=player:WaitForChild("PlayerGui")
local shade=Instance.new("Frame")
shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0)
shade.BackgroundTransparency=.58;shade.BorderSizePixel=0;shade.Active=true;shade.Parent=gui
local card=Instance.new("Frame")
card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5)
card.Size=UDim2.new(1,-24,0,280);card.BackgroundColor3=Color3.fromRGB(30,74,52);card.Parent=shade
Instance.new("UICorner",card).CornerRadius=UDim.new(0,18)
local limit=Instance.new("UISizeConstraint",card);limit.MaxSize=Vector2.new(380,280)
local scale=Instance.new("UIScale",card)
local function fit()
	if shade.AbsoluteSize.Y>0 then scale.Scale=math.min(1,math.max(.1,(shade.AbsoluteSize.Y-20)/280)) end
end
shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
local rim=Instance.new("UIStroke",card);rim.Thickness=2;rim.Color=Color3.fromRGB(235,96,108)
local title=UI.Text(card,"Jingles the Elf",UDim2.new(1,-28,0,30),UDim2.fromOffset(14,12),22)
title.Font=Enum.Font.GothamBold;title.TextColor3=Color3.fromRGB(255,214,220)
local cane=UI.Preview(card,"CandyCane")
cane.Size=UDim2.fromOffset(64,64);cane.Position=UDim2.new(.5,-32,0,44)
local dialogue=UI.Text(card,"",UDim2.new(1,-32,0,108),UDim2.fromOffset(16,110),17)
dialogue.TextYAlignment=Enum.TextYAlignment.Top
local anchor
local function show(value)
	gui.Enabled=value
	player:SetAttribute("LocalSantaActive",value)
	if value then fit() end
end
local buy=UI.Button(card,"Buy",UDim2.new(.5,-20,0,44),UDim2.new(0,14,1,-56),function()
	show(false)
	local interface=player.PlayerGui:FindFirstChild("GameInterface")
	local opener=interface and interface:FindFirstChild("OpenJinglesShop")
	if opener and anchor then opener:Fire(anchor) end
end)
buy.Name="Buy";buy.BackgroundColor3=Color3.fromRGB(176,42,56)
local goodbye=UI.Button(card,"Nothing, goodbye",UDim2.new(.5,-20,0,44),UDim2.new(.5,6,1,-56),function() show(false) end)
goodbye.Name="Goodbye"

mining:WaitForChild("Feedback").OnClientEvent:Connect(function(_,cue,payload)
	if cue~="Jingles" or typeof(payload)~="table" or payload.Phase~="Greeting" then return end
	if typeof(payload.Anchor)~="Instance" then return end
	anchor=payload.Anchor
	dialogue.Text=table.concat(payload.First and lines.First or lines.Return,"\n")
	show(true)
end)
-- Close when the player walks away or respawns.
Run.Heartbeat:Connect(function()
	if not gui.Enabled then return end
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or not anchor or not anchor:IsDescendantOf(workspace) or (root.Position-anchor.Position).Magnitude>Config.JinglesRange+2 then show(false) end
end)
player.CharacterRemoving:Connect(function() if gui.Enabled then show(false) end end)
