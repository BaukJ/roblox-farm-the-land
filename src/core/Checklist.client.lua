local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("Mining")
-- A game may supply its own steps as Config.ChecklistSteps; otherwise Mining Valley's list is used.
local steps = require(shared:WaitForChild("Config")).ChecklistSteps or require(shared.Checklist)
local energySteps = steps.Energy or {}
local UI = require(shared.UI)
local Audio = require(shared.Audio)

local function celebrate()
 local celebration = Instance.new("ScreenGui")
 celebration.Name="TutorialCelebration"; celebration.IgnoreGuiInset=true; celebration.ResetOnSpawn=false; celebration.DisplayOrder=40
 celebration.Parent=player.PlayerGui
 local shade=Instance.new("TextButton");shade.Size=UDim2.fromScale(1,1);shade.Text="";shade.BackgroundColor3=Color3.fromRGB(12,19,35);shade.BackgroundTransparency=.25;shade.Parent=celebration
 local card=Instance.new("Frame");card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.47);card.Size=UDim2.new(1,-40,0,280);card.BackgroundColor3=Color3.fromRGB(35,66,91);card.Parent=shade
 local limit=Instance.new("UISizeConstraint",card);limit.MaxSize=Vector2.new(480,280)
 Instance.new("UICorner",card).CornerRadius=UDim.new(0,22)
 local border=Instance.new("UIStroke",card);border.Color=Color3.fromRGB(255,213,95);border.Thickness=3
 local gradient=Instance.new("UIGradient",card);gradient.Color=ColorSequence.new(Color3.fromRGB(99,76,179),Color3.fromRGB(30,137,145));gradient.Rotation=35
 local function text(value,y,height,size,color)
  local label=Instance.new("TextLabel");label.BackgroundTransparency=1;label.Size=UDim2.new(1,-36,0,height);label.Position=UDim2.fromOffset(18,y);label.Text=value;label.TextColor3=color;label.Font=Enum.Font.GothamBold;label.TextSize=size;label.TextWrapped=true;label.Parent=card;return label
 end
 text("★  WELL DONE!  ★",22,44,28,Color3.fromRGB(255,226,121))
 text("Your adventure starts here",70,30,19,Color3.new(1,1,1))
 text("You earned a Novice Pickaxe! It'll be added to your bag as soon as there's room.",110,86,17,Color3.fromRGB(228,247,255))
 local close=Instance.new("TextButton");close.Size=UDim2.new(1,-60,0,48);close.Position=UDim2.fromOffset(30,212);close.BackgroundColor3=Color3.fromRGB(255,213,95);close.Text="Let's explore!";close.Font=Enum.Font.GothamBold;close.TextSize=20;close.TextColor3=Color3.fromRGB(42,45,74);close.Parent=card;Instance.new("UICorner",close).CornerRadius=UDim.new(0,12)
 local function dismiss() celebration:Destroy() end
 close.Activated:Connect(dismiss)
 for i=1,64 do
  local piece=Instance.new("Frame");piece.BorderSizePixel=0;piece.Size=UDim2.fromOffset(7+i%5,5+i%3);piece.BackgroundColor3=Color3.fromHSV((i*.137)%1,.65,1);piece.Position=UDim2.fromScale((i%2==0) and .2 or .8,.15);piece.Rotation=i*29;piece.Parent=celebration
  local tween=TweenService:Create(piece,TweenInfo.new(1.8+i%7*.16,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromScale(((i*37)%100)/100,1.1),Rotation=piece.Rotation+420,BackgroundTransparency=1})
  tween.Completed:Once(function()piece:Destroy()end);tween:Play()
 end
 -- A rising major arpeggio from a bundled sound, with no asset permissions.
 for i,pitch in {1,1.25,1.5,2} do task.delay((i-1)*.14,function()
  local sound=Audio.Play("ChecklistComplete");if sound then sound.PlaybackSpeed=pitch;sound.Volume=.65 end
 end) end
end

player:GetAttributeChangedSignal("GameplayResetVersion"):Connect(function()
 local celebration=player.PlayerGui:FindFirstChild("TutorialCelebration")
 if celebration then celebration:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "TutorialChecklist"
gui.ResetOnSpawn = false
gui.DisplayOrder = 4
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.zero
panel.BackgroundTransparency = .12
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
local gradient = Instance.new("UIGradient", panel)
gradient.Color = ColorSequence.new(Color3.fromRGB(53, 68, 77), UI.Colors.Panel)
gradient.Rotation = 75
panel.BackgroundColor3 = Color3.new(1, 1, 1)
local outline = Instance.new("UIStroke", panel)
outline.Color = UI.Colors.Gold
outline.Transparency = .75

local function row(y)
 local label = Instance.new("TextLabel")
 label.BackgroundTransparency = 1
 label.Position = UDim2.fromOffset(11, y)
 label.Size = UDim2.new(1, -22, 0, 21)
 label.Font = Enum.Font.GothamBold
 label.TextScaled = true
 local textSize = Instance.new("UITextSizeConstraint", label)
 textSize.MinTextSize = 10
 textSize.MaxTextSize = 13
 label.TextXAlignment = Enum.TextXAlignment.Left
 label.TextColor3 = UI.Colors.Text
 label.Parent = panel
 return label
end
local previous = row(5)
previous.TextTransparency = .5
local current = row(27)
local energyRow = row(51)
energyRow.TextColor3 = Color3.fromRGB(144, 226, 189)
energyRow.Visible = false
local receipt = row(51)
receipt.TextColor3 = UI.Colors.Gold
receipt.Visible = false

local function layout()
 local width = gui.AbsoluteSize.X
 panel.Position = UDim2.fromOffset(12, width < 600 and 138 or 62)
 local baseHeight = current.Visible and 53 or 8
 energyRow.Position = UDim2.fromOffset(11, baseHeight - 2)
 receipt.Position = UDim2.fromOffset(11, baseHeight - 2 + (energyRow.Visible and 24 or 0))
 panel.Size = UDim2.fromOffset(math.clamp(width - 24, 220, 275), baseHeight + (energyRow.Visible and 24 or 0) + (receipt.Visible and 24 or 0))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()

local seen
local previousStep
local flash
local seenEnergy
local energyFinished = false
local update
update = function()
 local index = player:GetAttribute("ChecklistStep") or 0
 local ready = player:GetAttribute("ProfileReady")
 local step = index and steps[index]
 local energyIndex = player:GetAttribute("EnergyChecklistStep") or 0
 if energyIndex == 5 then
  if flash then flash:Cancel() end
  flash = nil
  seen = nil
  seenEnergy = nil
  energyFinished = false
  receipt.Visible = false
  energyRow.Visible = false
  panel.Visible = false
  outline.Transparency = .75
  local celebration = player.PlayerGui:FindFirstChild("TutorialCelebration")
  if celebration then celebration:Destroy() end
  return
 end
 if not ready then
  seen = nil
  seenEnergy = nil
  energyFinished = false
  energyRow.Visible = false
  receipt.Visible = false
  layout()
  panel.Visible = false
  return
 end
 if seen and index < seen then
  if flash then flash:Cancel() end
  flash = nil
  receipt.Visible = false
  outline.Transparency = .75
  layout()
 end
 local completed = seen and index > seen
 if completed and index==22 then celebrate() end
 if index ~= seen then
  previousStep = completed and player:GetAttribute("ChecklistCompletedStep") or (index==15 and 9 or index - 1)
 end
 local last = steps[previousStep]
 current.Visible = step ~= nil or completed == true or (index == seen and receipt.Visible)
 panel.Visible = current.Visible
 previous.Text = last and "✓  "..last.Text or ""
 previous.Visible = current.Visible and last ~= nil
 current.Position = UDim2.fromOffset(11, last and 27 or 16)
 local progress = player:GetAttribute("ChecklistCount") or 0
 local count = step and step.Count
 local offset = step and step.Offset or 0
 local suffix = count and string.format(" (%d/%d)", progress + offset, step.Total or count + offset) or ""
 local needsBread = step and step.NeedsBread and (player:GetAttribute("Bread") or 0) == 0
 current.Text = step and "□  "..(needsBread and "Buy replacement bread" or step.Text)..suffix or "★  Tutorial complete!"
 previous.TextTransparency = .5
 current.TextTransparency = 0
 if step and step.Pair then
  local mined = progress
  local sold = player:GetAttribute("ChecklistSold") or 0
  previous.Text = string.format("%s  Mine %d %s (%d/%d)", mined >= count and "✓" or "□", count, step.Pair, mined, count)
  current.Text = string.format("%s  Sell %d %s (%d/%d)", sold >= count and "✓" or "□", count, step.Pair, sold, count)
  previous.Visible = true
  current.Position = UDim2.fromOffset(11, 27)
  previous.TextTransparency = mined >= count and .5 or 0
  current.TextTransparency = sold >= count and .5 or 0
 end
 local recovery = energySteps[energyIndex]
 if energyIndex == 4 and seenEnergy == 3 then
  energyFinished = true
  Audio.Play("ChecklistComplete")
  task.delay(2.5, function() energyFinished = false; update() end)
 elseif energyIndex < 4 then
  energyFinished = false
 end
 seenEnergy = energyIndex
 energyRow.Visible = recovery ~= nil or energyFinished
 if energyRow.Visible then
  local text = recovery and recovery.Text or "Energy restored!"
  if energyIndex == 1 and (player:GetAttribute("Level") or 1) < 3 then
   text = "Buy bread (unlocks at level 3)"
  elseif recovery and recovery.NeedsBread and (player:GetAttribute("Bread") or 0) == 0 then
   text = "Buy replacement bread"
  elseif energyIndex == 3 then
   text ..= string.format(" (%d/100)", math.min(100, math.floor(player:GetAttribute("Energy") or 0)))
  end
  energyRow.Text = (energyFinished and "✓  " or "□  ")..text
 end
 panel.Visible = current.Visible or energyRow.Visible
 layout()
 seen = index
 if not completed or not last then return end

 if flash then flash:Cancel() end
 outline.Transparency = 0
 flash = TweenService:Create(outline, TweenInfo.new(.9), {Transparency=.75})
 flash:Play()
 if index < 16 then
  previous.TextTransparency = 0
  TweenService:Create(previous, TweenInfo.new(.9), {TextTransparency=.5}):Play()
 end
 local xp = player:GetAttribute("ChecklistRewardXP") or 0
 local rewards = {}
 if xp > 0 then table.insert(rewards, "+"..xp.." XP") end
 if last.Coins then table.insert(rewards, "+"..last.Coins.." coins") end
 receipt.Text = #rewards > 0 and "✦  "..table.concat(rewards, "   •   ") or "✦  Step complete!"
 receipt.Visible = true
 layout()
 if index~=22 then Audio.Play("ChecklistComplete") end
 for i = 1, 7 do
  local spark = Instance.new("Frame")
  spark.AnchorPoint = Vector2.new(.5, .5)
  spark.Size = UDim2.fromOffset(5, 5)
  spark.Position = UDim2.new(i / 8, 0, 0, 5)
  spark.Rotation = 45
  spark.BackgroundColor3 = i % 2 == 0 and UI.Colors.Gold or Color3.fromRGB(144, 226, 189)
  spark.BorderSizePixel = 0
  spark.Parent = panel
  local burst = TweenService:Create(spark, TweenInfo.new(.65, Enum.EasingStyle.Quad), {
   Position=UDim2.new(i / 8, (i - 4) * 4, 0, -14 - i % 3 * 5),
   Rotation=135, BackgroundTransparency=1, Size=UDim2.fromOffset(2, 2),
  })
  burst.Completed:Once(function() spark:Destroy() end)
  burst:Play()
 end
 local celebration = flash
 task.delay(2.5, function()
  if flash ~= celebration then return end
  receipt.Visible = false
  update()
 end)
end

 for _, attribute in {"ProfileReady", "ChecklistStep", "ChecklistCount", "ChecklistSold", "Bread", "EnergyChecklistStep", "Level"} do
 player:GetAttributeChangedSignal(attribute):Connect(update)
end
player:GetAttributeChangedSignal("Energy"):Connect(function()
 if player:GetAttribute("EnergyChecklistStep") == 3 then update() end
end)
update()
