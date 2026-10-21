local tool = script.Parent
local TweenService = game:GetService("TweenService")
local prompts = game:GetService("ProximityPromptService")
local rest = tool.Grip
local swinging = false
local function swing()
	if swinging or tool.Parent ~= game.Players.LocalPlayer.Character then return end
	swinging = true
	local tween = TweenService:Create(tool, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), {Grip = rest * CFrame.Angles(math.rad(-60), 0, 0)})
	tween:Play()
	tween.Completed:Wait()
	tool.Grip = rest
	swinging = false
end
prompts.PromptButtonHoldBegan:Connect(function(prompt)
	if prompt.ActionText == "Mine" then task.spawn(swing) end
end)
tool.Activated:Connect(swing)
