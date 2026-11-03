local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("Mining")
local steps = require(shared.Checklist)
local UI = require(shared.UI)
local Audio = require(shared.Audio)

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
 if index ~= seen then
  previousStep = completed and player:GetAttribute("ChecklistCompletedStep") or index - 1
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
 if index >= 16 and (index < 22 or current.Visible) then
  local mined = index == 16 and progress or index == 17 and 25 or index == 18 and 25 + progress or 50
  local sold = index == 16 and 0 or index == 17 and progress or index == 18 and 25 or index == 21 and 25 + progress or 50
  previous.Text = string.format("%s  Mine 50 Copper (%d/50)", mined == 50 and "✓" or "□", mined)
  current.Text = string.format("%s  Sell 50 Copper (%d/50)", sold == 50 and "✓" or "□", sold)
  previous.Visible = true
  current.Position = UDim2.fromOffset(11, 27)
  previous.TextTransparency = (index == 16 or index == 18) and 0 or .5
  current.TextTransparency = (index == 17 or index == 21) and 0 or .5
 end
 local energyIndex = player:GetAttribute("EnergyChecklistStep") or 0
 local recovery = steps.Energy[energyIndex]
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
 Audio.Play("ChecklistComplete")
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

for _, attribute in {"ProfileReady", "ChecklistStep", "ChecklistCount", "Bread", "EnergyChecklistStep", "Level"} do
 player:GetAttributeChangedSignal(attribute):Connect(update)
end
player:GetAttributeChangedSignal("Energy"):Connect(function()
 if player:GetAttribute("EnergyChecklistStep") == 3 then update() end
end)
update()
