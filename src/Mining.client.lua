local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local player = Players.LocalPlayer
local remotes = game.ReplicatedStorage.Mining
local Config = require(remotes.Config)
local Progression = require(remotes.Progression)
local UI=require(remotes.UI)
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "MiningControls", false
gui.Parent = player:WaitForChild("PlayerGui")
local hint = Instance.new("TextLabel")
hint.Size, hint.Position = UDim2.fromOffset(285,70), UDim2.new(1,-300,0.55,0)
hint.BackgroundColor3, hint.BackgroundTransparency = Color3.fromRGB(25,30,38), 0.15
hint.Font, hint.TextSize = Enum.Font.GothamBold, 17
hint.TextColor3, hint.TextWrapped = Color3.new(1,1,1), true
hint.Visible, hint.Parent = false, gui
UI.Responsive(gui,function(small)
 hint.AnchorPoint=small and Vector2.new(.5,0) or Vector2.new()
 hint.Size=small and UDim2.fromOffset(230,42) or UDim2.fromOffset(285,70)
 hint.Position=small and UDim2.new(.5,0,0,58) or UDim2.new(1,-300,.55,0)
 hint.TextSize=small and 12 or 17
end)
local debugEnabled=false
if RunService:IsStudio() then
 Input.InputBegan:Connect(function(input,processed)
  if not processed and input.KeyCode==Enum.KeyCode.L and not Input:GetFocusedTextBox() then
   debugEnabled=not debugEnabled
   player:SetAttribute("LocalDebugEnabled",debugEnabled)
  end
 end)
end
local target, animation
local passages=player:WaitForChild("Shortcuts")
local function targetName(wall)
 return wall:GetAttribute("OreType") or "Cracked passage"
end
local held = false
local function stopAnimation()
	if animation and animation.Joint and animation.Joint.Parent then animation.Joint.C1 = animation.Rest end
	animation = nil
end
local function stop()
	held = false
	remotes.MiningRequest:FireServer("Stop")
	stopAnimation()
end
local function distance(root, wall)
	local p = wall.CFrame:PointToObjectSpace(root.Position)
	local half = wall.Size/2
	return (p-Vector3.new(math.clamp(p.X,-half.X,half.X),math.clamp(p.Y,-half.Y,half.Y),math.clamp(p.Z,-half.Z,half.Z))).Magnitude
end
remotes.MiningCycle.OnClientEvent:Connect(function(action, deadline, duration)
	stopAnimation()
	if action ~= "Start" then return end
	local character = player.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	animation = {Tool=tool, Deadline=deadline, Duration=duration}
end)
RunService.RenderStepped:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local map = workspace:FindFirstChild("MiningValley")
	local closest, best = nil, Config.MiningRange
	if root and humanoid and humanoid.Health > 0 and map and not player:GetAttribute("LocalShopActive") then
		for _,wall in ipairs(map:GetChildren()) do
			if wall:IsA("BasePart") and wall:GetAttribute("OreType") then
				local d = distance(root,wall)
				if d <= best then closest, best = wall, d end
			end
		end
		local shortcuts=map:FindFirstChild("Shortcuts")
  if shortcuts then for _,wall in ipairs(shortcuts:GetChildren()) do
   if passages:GetAttribute(wall.Name)~=true then
    local d=distance(root,wall)
    if d<=best then closest,best=wall,d end
   end
  end end
	end
	if held and target ~= closest then stop() end
	target = closest
 UI.TouchAction(ContextActionService,"MineOre",78,134,target~=nil)
	hint.Visible = target ~= nil
	if target then
		local mode = Progression.Level(player,"ContinuousMining") > 0 and (Input.TouchEnabled and "Hold Mine to continue" or "Keep holding E to mine") or (Input.TouchEnabled and "Hold Mine for one hit" or "Hold E for one hit • Release, then repeat")
  local detail=debugEnabled and (target:GetAttribute("RequiredStrength") and ((passages:GetAttribute(target.Name.."Hits") or 0).." / "..Config.PassageHits.." hits") or string.format("%.2fs per hit",Progression.Duration(player))) or ""
		hint.Text = targetName(target) .. (detail~="" and " • "..detail or "") .. "\n" .. mode
	end
	if animation then
		        local tool=animation.Tool
        if not tool or tool.Parent~=character then
            tool=character and character:FindFirstChildOfClass("Tool")
            animation.Tool=tool
        end
        if not tool then return end
        if not animation.Joint then
            local handle=tool:FindFirstChild("Handle")
            for _,joint in ipairs(character:GetDescendants()) do
                if joint:IsA("JointInstance") and joint.Part1==handle then
                    animation.Joint,animation.Rest=joint,joint.C1
                    break
                end
            end
        end
        if not animation.Joint then return end
		local progress = math.clamp(1-(animation.Deadline-workspace:GetServerTimeNow())/animation.Duration,0,1)
		-- One complete forward/back arc per server cycle, regardless of speed upgrades.
		animation.Joint.C1 = animation.Rest * CFrame.Angles(math.rad(-60)*math.sin(math.pi*progress),0,0)
		if target then hint.Text = targetName(target) .. " • Mining " .. math.floor(progress*100) .. "%\n"..(Input.TouchEnabled and "Release Mine to stop" or "Release E to stop") end
	end
end)
local function action(_, state)
	if state == Enum.UserInputState.Begin then
		if Input:GetFocusedTextBox() or not target then return Enum.ContextActionResult.Pass end
		if not held then held = true; remotes.MiningRequest:FireServer("Start",target) end
		return Enum.ContextActionResult.Sink
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		if held then stop(); return Enum.ContextActionResult.Sink end
	end
	return Enum.ContextActionResult.Pass
end
ContextActionService:BindAction("MineOre",action,true,Enum.KeyCode.E,Enum.KeyCode.ButtonX)
ContextActionService:SetTitle("MineOre","Mine")
ContextActionService:SetPosition("MineOre",UDim2.fromScale(0.75,0.65))
Input.WindowFocusReleased:Connect(stop)
player.CharacterRemoving:Connect(stop)
