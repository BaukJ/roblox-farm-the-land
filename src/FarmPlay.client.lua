local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local Run=game:GetService("RunService")
local Pathfinding=game:GetService("PathfindingService")
local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(Shared.UI)
local Trail=require(Shared.TutorialTrail)
local Plots=require(Shared.FarmPlots)
local Catalog=require(Shared.FarmCatalog)
local player=Players.LocalPlayer
local world=workspace:WaitForChild("MiningValley")
local farms=world:WaitForChild("Farms")
local folder=Instance.new("Folder",workspace)
folder.Name="FarmGuide"
local gui=Instance.new("ScreenGui")
gui.Name="FarmGuide"
gui.DisplayOrder=41
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local text=UI.Text(gui,"",UDim2.fromOffset(350,48),UDim2.fromOffset(12,104),14)
text.BackgroundTransparency=.2
text.BackgroundColor3=UI.Colors.Panel
Instance.new("UICorner",text).CornerRadius=UDim.new(0,8)
local marker=Instance.new("BillboardGui",gui)
marker.Size=UDim2.fromOffset(105,36)
marker.StudsOffsetWorldSpace=Vector3.yAxis*1.35
marker.AlwaysOnTop=true
marker.MaxDistance=33
local price=UI.Text(marker,"",UDim2.fromScale(1,1),nil,14)
price.TextColor3=UI.Colors.Gold
price.TextStrokeTransparency=.25
local copy={
	"Buy a bag of wheat seeds for ◉ 10 at the Shop.",
	"Select your wheat seeds, stand on tilled dirt and press Plant.",
	"When the gold bar fills, stand over your wheat and press Harvest.",
	"Sell your wheat at the Sell stall.",
}

local function farm()
	local slot=player:GetAttribute("FarmSlot")
	return slot and farms:FindFirstChild(slot)
end

local function blocked()
	return player:GetAttribute("LocalShopActive") or player:GetAttribute("LocalDailyActive")
		or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalDebugEnabled")
		or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalSantaActive") or player:GetAttribute("LocalTutorialActive")
end

local function farmerTile()
	if blocked() or not player:GetAttribute("ProfileReady") or player:GetAttribute("Teleporting") or (player:GetAttribute("FarmersHired") or 0)==0 then return end
	local tile=Plots.StandingTile(player.Character,farm())
	if tile and tile:GetAttribute("GrainPlanted") then return tile end
end

local function toggleFarmer()
	if Input:GetFocusedTextBox() or not farmerTile() then return false end
	Shared.ShopRequest:FireServer("FarmFarmerAssign")
	return true
end

local farmerButton=UI.Button(gui,"",UDim2.fromOffset(146,44),UDim2.new(1,-144,1,-220),toggleFarmer)
farmerButton.Name="AssignFarmer"
farmerButton.AnchorPoint=Vector2.new(1,.5)
farmerButton.Visible=false
Actions:BindAction("AssignFarmer",function(_,state)
	if state==Enum.UserInputState.Begin and toggleFarmer() then return Enum.ContextActionResult.Sink end
	return Enum.ContextActionResult.Pass
end,false,Enum.KeyCode.F,Enum.KeyCode.ButtonY)
local buttonElapsed=0
Run.Heartbeat:Connect(function(dt)
	buttonElapsed+=dt
	if buttonElapsed<.08 then return end
	buttonElapsed=0
	local tile=farmerTile()
	farmerButton.Visible=tile~=nil
	if tile then
		local label=tile:GetAttribute("FarmerAssigned") and "Unassign farmers" or "Assign farmer"
		local input=Input.PreferredInput
		farmerButton.Text=label..(input==Enum.PreferredInput.KeyboardAndMouse and " [F]" or input==Enum.PreferredInput.Gamepad and " [Y]" or "")
	end
end)

local function interact(point)
	if blocked() or os.clock()<(player:GetAttribute("LocalBeltSuppressClickUntil") or 0) then return end
	local own=farm()
	local camera=workspace.CurrentCamera
	if not own or not camera then return end
	local ray=camera:ScreenPointToRay(point.X,point.Y)
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances=player.Character and {player.Character} or {}
	local hit=workspace:Raycast(ray.Origin,ray.Direction*650,params)
	local target=hit and hit.Instance
	if not target then return end
	local drop=target:GetAttribute("Drop")
	local plot=target:GetAttribute("PlotId")
	if drop and target:IsDescendantOf(own) then
		Shared.ShopRequest:FireServer("FarmDrop",drop)
	elseif plot and target:IsDescendantOf(own) and Plots.UnlockOrder[(player:GetAttribute("FarmPlotsOwned") or Plots.Start)+1]==plot then
		Shared.ShopRequest:FireServer("FarmPlot",plot)
	end
end

Input.InputEnded:Connect(function(input,processed)
	if not processed and input.UserInputType==Enum.UserInputType.MouseButton1 then interact(input.Position) end
end)
local touches={}
local active=0
Input.TouchStarted:Connect(function(input,processed)
	active+=1
	if active>1 then table.clear(touches)
	elseif not processed then touches[input]=input.Position end
end)
Input.TouchMoved:Connect(function(input)
	local start=touches[input]
	if start and (input.Position-start).Magnitude>=10 then touches[input]=nil end
end)
Input.TouchEnded:Connect(function(input,processed)
	active=math.max(0,active-1)
	local start=touches[input]
	touches[input]=nil
	if start and not processed and (input.Position-start).Magnitude<10 then interact(input.Position) end
end)
UI.Responsive(gui,function(_,viewport)
	text.Size=UDim2.fromOffset(math.min(350,viewport.X-30),51)
	text.Position=UDim2.new(.5,0,0,viewport.X<600 and 117 or 57)
	text.AnchorPoint=Vector2.new(.5,0)
end)
local lastGoal,lastPosition
while task.wait(.4) do
	local step=player:GetAttribute("FarmTutorial")
	local activeTip=step and copy[step]
	local own=farm()
	local owned=player:GetAttribute("FarmPlotsOwned") or Plots.Start
	local nextPlot=Plots.UnlockOrder[owned+1]
	marker.Adornee=own and nextPlot and own:FindFirstChild("Plot "..nextPlot)
	marker.Enabled=marker.Adornee~=nil
	price.Text="Buy plot\n◉ "..Catalog.FormatCoins(Plots.Cost(owned))
	text.Text=activeTip or ""
	text.Visible=activeTip~=nil and not blocked()
	local goal=activeTip and not blocked() and (step==1 and world:FindFirstChild("PickaxeShop")
		or step==4 and world:FindFirstChild("SellShop") or (own and own:FindFirstChild("Plot 1")))
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not goal or not root then
		if lastGoal then Trail.Render(folder,world,{});lastGoal=nil end
	elseif goal~=lastGoal or not lastPosition or (root.Position-lastPosition).Magnitude>=6 then
		lastGoal,lastPosition=goal,root.Position
		local path=Pathfinding:CreatePath({AgentCanJump=false,AgentRadius=1.5})
		local ok=pcall(path.ComputeAsync,path,root.Position,goal.Position)
		local points={root.Position}
		if ok and path.Status==Enum.PathStatus.Success then
			for _,point in path:GetWaypoints() do table.insert(points,point.Position) end
		else table.insert(points,goal.Position) end
		path:Destroy()
		if #points>1 then Trail.Render(folder,world,points) end
	end
end
