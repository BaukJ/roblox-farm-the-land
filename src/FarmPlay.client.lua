local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Pathfinding=game:GetService("PathfindingService")
local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local Config=require(Shared.Config)
local UI=require(Shared.UI)
local Trail=require(Shared.TutorialTrail)
local Route=require(Shared.TutorialRoute)
local Plots=require(Shared.FarmPlots)
local Catalog=require(Shared.FarmCatalog)
require(Shared.FarmViewLayout).Register(Plots,Catalog)
local Tutorial=require(Shared.FarmTutorial)
local FarmerCatalog=require(Shared.FarmerCatalog)
local TutorialCard=require(Shared.TutorialCard)
local Audio=require(Shared.Audio)
local Progression=require(Shared.Progression)
local Rules=require(Shared.Rules)
local player=Players.LocalPlayer
local function recordBuyShopOpen()
	if player:GetAttribute("LocalMenuMode")=="Pickaxes" then
		Shared.ShopRequest:FireServer("FarmTutorialBuyShopOpened")
	end
end
player:GetAttributeChangedSignal("LocalMenuMode"):Connect(recordBuyShopOpen)
task.spawn(function()
	local checklist=player:WaitForChild("PlayerGui"):WaitForChild("TutorialChecklist")
	local function showChecklist()
		checklist.Enabled=player:GetAttribute("FarmTutorialGoal")~="Upgrades"
	end
	player:GetAttributeChangedSignal("FarmTutorialGoal"):Connect(showChecklist)
	showChecklist()
	local panel=checklist:FindFirstChildWhichIsA("Frame")
	if not panel then return end
	local function resizeStepLabel(child)
		if not child:IsA("TextLabel") or not child.TextScaled then return end
		local limit=child:FindFirstChildOfClass("UITextSizeConstraint")
		if limit then limit.MaxTextSize=Config.FarmTutorialChecklistMaxTextSize or limit.MaxTextSize end
	end
	for _,child in panel:GetChildren() do resizeStepLabel(child) end
	panel.ChildAdded:Connect(resizeStepLabel)
end)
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
local cropNameLabel,fieldLevelLabel
task.spawn(function()
	local playerGui=player:WaitForChild("PlayerGui")
	local energyHud=playerGui:WaitForChild("EnergyHUD",10)
	local energyBar=energyHud and energyHud:WaitForChild("EnergyBar",10)
	local energyText=energyBar and energyBar:WaitForChild("EnergyText",10)
	if not energyText then return end
	energyBar.ClipsDescendants=false
	local label=Instance.new("TextLabel")
	label.Name="FarmCropName"
	label.BackgroundTransparency=1
	label.Position=UDim2.new(0,66,1,1)
	label.Size=UDim2.new(1,-66,0,18)
	label.Font=energyText.Font
	label.Text= ""
	label.TextColor3=energyText.TextColor3
	label.TextSize=energyText.TextSize
	label.TextScaled=energyText.TextScaled
	label.TextWrapped=false
	label.TextXAlignment=Enum.TextXAlignment.Center
	label.TextYAlignment=Enum.TextYAlignment.Center
	label.ZIndex=10
	label.Visible=false
	local sourceLimit=energyText:FindFirstChildOfClass("UITextSizeConstraint")
	if sourceLimit then
		local limit=Instance.new("UITextSizeConstraint")
		limit.MinTextSize=sourceLimit.MinTextSize
		limit.MaxTextSize=sourceLimit.MaxTextSize
		limit.Parent=label
		sourceLimit:GetPropertyChangedSignal("MinTextSize"):Connect(function() limit.MinTextSize=sourceLimit.MinTextSize end)
		sourceLimit:GetPropertyChangedSignal("MaxTextSize"):Connect(function() limit.MaxTextSize=sourceLimit.MaxTextSize end)
	end
	label.Parent=energyBar
	cropNameLabel=label
	local level=Instance.new("TextLabel")
	level.Name="FarmFieldLevel"
	level.BackgroundTransparency=1
	level.Position=UDim2.new(0,0,1,1)
	level.Size=UDim2.new(0,64,0,18)
	level.Font=energyText.Font
	level.Text=""
	level.TextColor3=energyText.TextColor3
	level.TextSize=energyText.TextSize
	level.TextScaled=energyText.TextScaled
	level.TextWrapped=false
	level.TextXAlignment=Enum.TextXAlignment.Left
	level.TextYAlignment=Enum.TextYAlignment.Center
	level.ZIndex=10
	level.Visible=false
	local levelSourceLimit=energyText:FindFirstChildOfClass("UITextSizeConstraint")
	if levelSourceLimit then
		local limit=Instance.new("UITextSizeConstraint")
		limit.MinTextSize=levelSourceLimit.MinTextSize
		limit.MaxTextSize=levelSourceLimit.MaxTextSize
		limit.Parent=level
		levelSourceLimit:GetPropertyChangedSignal("MinTextSize"):Connect(function() limit.MinTextSize=levelSourceLimit.MinTextSize end)
		levelSourceLimit:GetPropertyChangedSignal("MaxTextSize"):Connect(function() limit.MaxTextSize=levelSourceLimit.MaxTextSize end)
	end
	level.Parent=energyBar
	fieldLevelLabel=level
end)
local priceLabels={}
local function showPlotPrices(own)
	local cost=player:GetAttribute("FarmPlotPrice")
	local caption=cost and (Catalog.FormatCoins(cost).." ◉")
	for tile,marker in priceLabels do
		if not caption or tile.Parent~=own or not tile:GetAttribute("FarmBuyable") then
			marker:Destroy()
			priceLabels[tile]=nil
		end
	end
	if not own or not caption then return end
	for _,tile in own:GetChildren() do
		if not tile:GetAttribute("FarmBuyable") then continue end
		local marker=priceLabels[tile]
		if not marker then
			marker=Instance.new("BillboardGui")
			marker.Name="PlotPrice"
			marker.Adornee=tile:FindFirstChild("PlotSurface") or tile
			marker.Size=UDim2.fromOffset(86,30)
			marker.StudsOffsetWorldSpace=Vector3.yAxis*1.22
			marker.MaxDistance=42
			marker.AlwaysOnTop=true
			local label=UI.Text(marker,"",UDim2.fromScale(1,1),nil,14)
			label.Name="Price"
			label.TextColor3=UI.Colors.Gold
			label.TextStrokeTransparency=.18
			marker.Parent=gui
			priceLabels[tile]=marker
		end
		marker.Price.Text=caption
	end
end
-- Each rock shows what it costs in Gems to clear, in the same style as the plot prices.
local rockLabels={}
local function showRockCosts(own)
	for model,marker in rockLabels do
		if not own or model.Parent~=own then
			marker:Destroy()
			rockLabels[model]=nil
		end
	end
	if not own then return end
	for _,model in own:GetChildren() do
		local anchor=model:GetAttribute("FarmRockKey") and model.PrimaryPart
		-- The cost shows once every square under the rock is bought.
		local owned=anchor~=nil
		if anchor then
			for id in string.gmatch(model:GetAttribute("FarmRockCells") or "","%d+") do
				local square=own:FindFirstChild("Plot "..id)
				if not square or not square:GetAttribute("FarmOwned") then owned=false break end
			end
		end
		if rockLabels[model] then rockLabels[model].Enabled=owned end
		if anchor and not rockLabels[model] then
			local marker=Instance.new("BillboardGui")
			marker.Name="RockCost"
			marker.Adornee=anchor
			marker.Size=UDim2.fromOffset(86,30)
			marker.MaxDistance=42
			marker.AlwaysOnTop=true
			marker.Enabled=owned
			local label=UI.Text(marker,UI.GemText(model:GetAttribute("FarmRockCost") or 0),UDim2.fromScale(1,1),nil,14)
			label.Name="Price"
			label.TextStrokeTransparency=.18
			marker.Parent=gui
			rockLabels[model]=marker
		end
	end
end
local rockElapsed=0
Run.Heartbeat:Connect(function(dt)
	rockElapsed+=dt
	if rockElapsed<.5 then return end
	rockElapsed=0
	local slot=player:GetAttribute("FarmSlot")
	showRockCosts(slot and farms:FindFirstChild(slot))
end)
-- The checklist at the top left says what to do; the trail on the ground shows where.
local guided={}
for _,step in {Tutorial.Buy,Tutorial.Plant,Tutorial.Harvest,Tutorial.PlantTwo,Tutorial.HarvestTwo,Tutorial.Replant,Tutorial.Sell} do
	guided[step]=true
end

-- Announce the next checklist action locally as soon as a tutorial step advances.
local previousTutorialStep
local function updateTutorialNotice()
	if player:GetAttribute("ProfileReady")~=true then previousTutorialStep=nil;return end
	local step=player:GetAttribute("FarmTutorial")
	if typeof(step)~="number" then return end
	if previousTutorialStep and step>previousTutorialStep then
		local nextStep=Config.ChecklistSteps[step]
		local message
		if step==Tutorial.Complete then message="Wheat tutorial complete!"
		elseif not Tutorial.CoinReward({Tutorial=step}) and nextStep then message="Next: "..nextStep.Text end
		if message then
			task.spawn(function()
				local interface=player:WaitForChild("PlayerGui"):WaitForChild("GameInterface",10)
				local toast=interface and interface:WaitForChild("FarmGoldToast",10)
				if toast then toast:Fire(message) end
			end)
		end
	end
	previousTutorialStep=step
end
player:GetAttributeChangedSignal("ProfileReady"):Connect(updateTutorialNotice)
player:GetAttributeChangedSignal("FarmTutorial"):Connect(updateTutorialNotice)
updateTutorialNotice()

local function farm()
	local slot=player:GetAttribute("FarmSlot")
	return slot and farms:FindFirstChild(slot)
end

player:GetAttributeChangedSignal("FarmPlotPrice"):Connect(function() showPlotPrices(farm()) end)
player:GetAttributeChangedSignal("FarmSlot"):Connect(function() showPlotPrices(farm()) end)
showPlotPrices(farm())

local farmerTipGui=Instance.new("ScreenGui")
farmerTipGui.Name="FirstFarmerTip"
farmerTipGui.DisplayOrder=106
farmerTipGui.IgnoreGuiInset=true
farmerTipGui.ResetOnSpawn=false
farmerTipGui.Enabled=false
farmerTipGui.Parent=player:WaitForChild("PlayerGui")
local farmerTip=Instance.new("Frame")
farmerTip.Name="Card"
farmerTip.AnchorPoint=Vector2.new(.5,0)
farmerTip.BackgroundColor3=Color3.fromRGB(29,47,43)
farmerTip.BorderSizePixel=0
farmerTip.Visible=false
farmerTip.Parent=farmerTipGui
Instance.new("UICorner",farmerTip).CornerRadius=UDim.new(0,16)
local farmerTipStroke=Instance.new("UIStroke",farmerTip)
farmerTipStroke.Color=Color3.fromRGB(218,183,103)
farmerTipStroke.Thickness=2
local farmerTipAccent=Instance.new("Frame")
farmerTipAccent.Name="Accent"
farmerTipAccent.Size=UDim2.new(1,-32,0,4)
farmerTipAccent.Position=UDim2.fromOffset(16,0)
farmerTipAccent.BackgroundColor3=Color3.fromRGB(139,194,132)
farmerTipAccent.BorderSizePixel=0
farmerTipAccent.Parent=farmerTip
Instance.new("UICorner",farmerTipAccent).CornerRadius=UDim.new(1,0)
local farmerTipIcon=Instance.new("Frame")
farmerTipIcon.Name="Icon"
farmerTipIcon.Size=UDim2.fromOffset(36,36)
farmerTipIcon.Position=UDim2.fromOffset(18,12)
farmerTipIcon.BackgroundColor3=Color3.fromRGB(55,82,66)
farmerTipIcon.BorderSizePixel=0
farmerTipIcon.Parent=farmerTip
Instance.new("UICorner",farmerTipIcon).CornerRadius=UDim.new(1,0)
local farmerTipSpark=UI.Text(farmerTipIcon,"1",UDim2.fromScale(1,1),UDim2.fromOffset(0,0),18)
farmerTipSpark.Font=Enum.Font.GothamBold
farmerTipSpark.TextColor3=Color3.fromRGB(241,207,129)
local farmerTipTitle=UI.Text(farmerTip,"Your first farmer is ready!",UDim2.new(1,-126,0,32),UDim2.fromOffset(62,14),22)
farmerTipTitle.Name="Title"
farmerTipTitle.Font=Enum.Font.GothamBold
farmerTipTitle.TextColor3=Color3.fromRGB(241,207,129)
farmerTipTitle.TextXAlignment=Enum.TextXAlignment.Left
local farmerTipClose=UI.Button(farmerTip,"×",UDim2.fromOffset(44,44),UDim2.new(1,-52,0,8),function() end)
farmerTipClose.Name="Close"
farmerTipClose.TextSize=25
local farmerTipBody=UI.Text(farmerTip,"Stand by growing crops to assign farmers. They collect ripe harvests. Regular grains are replanted; candy-cane seeds are not.",UDim2.new(1,-36,1,-112),UDim2.fromOffset(18,57),17)
farmerTipBody.Name="Instructions"
farmerTipBody.TextWrapped=true
farmerTipBody.TextYAlignment=Enum.TextYAlignment.Top
farmerTipBody.TextXAlignment=Enum.TextXAlignment.Left
farmerTipBody.TextColor3=Color3.fromRGB(230,239,229)
local farmerTipDismiss=UI.Button(farmerTip,"Got it",UDim2.fromOffset(116,44),UDim2.new(1,-134,1,-56),function() end)
farmerTipDismiss.Name="Dismiss"
farmerTipDismiss.TextSize=16
farmerTipDismiss.BackgroundColor3=Color3.fromRGB(72,112,79)
local farmerTipRevision=0
local function closeFarmerTip()
	farmerTipRevision+=1
	farmerTip.Visible=false
	farmerTipGui.Enabled=false
end
farmerTipClose.Activated:Connect(closeFarmerTip)
farmerTipDismiss.Activated:Connect(closeFarmerTip)
local function showFarmerTip()
	farmerTipRevision+=1
	local revision=farmerTipRevision
	farmerTip.Visible=true
	farmerTipGui.Enabled=true
	task.delay(24,function()
		if farmerTipRevision==revision then closeFarmerTip() end
	end)
end
Shared.Feedback.OnClientEvent:Connect(function(_,cue)
	if cue=="FarmFirstFarmerHired" then showFarmerTip() end
end)
UI.Responsive(farmerTipGui,function(_,viewport)
	if viewport.X<100 or viewport.Y<100 then return end
	local narrow=viewport.X<600
	local short=viewport.Y<440
	local width=math.min(narrow and 540 or 620,viewport.X-24)
	local height=short and 212 or narrow and 228 or 232
	farmerTip.Size=UDim2.fromOffset(width,height)
	local top=UI.HUDLayout(viewport).ToastY
	farmerTip.Position=UDim2.new(.5,0,0,math.min(top,math.max(8,viewport.Y-height-12)))
	farmerTipTitle.TextSize=narrow and 19 or 22
	farmerTipBody.TextSize=narrow and 15 or 17
	farmerTipBody.Size=UDim2.new(1,-36,1,-112)
	farmerTipDismiss.TextSize=narrow and 14 or 16
end)

local function blocked(allowShop)
	return (not allowShop and player:GetAttribute("LocalShopActive")) or player:GetAttribute("LocalDailyActive")
		or player:GetAttribute("LocalGiftActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalDebugEnabled")
		or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalSantaActive") or player:GetAttribute("LocalTutorialActive")
end

local function standingTile(own)
	if blocked() or not player:GetAttribute("ProfileReady") or player:GetAttribute("Teleporting") then return end
	return Plots.StandingTile(player.Character,own)
end

-- Farm terraces use the same automatic jump on keyboard, controller and touch.
local nextTerraceJump=0
Run.PreSimulation:Connect(function()
	if os.clock()<nextTerraceJump then return end
	local character=player.Character
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.FloorMaterial==Enum.Material.Air or not humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping) then return end
	local direction=humanoid.MoveDirection
	if direction.Magnitude<.1 then return end
	local own=farm()
	local tile=standingTile(own)
	if not tile then return end
	local localDirection=tile.CFrame:VectorToObjectSpace(direction.Unit)
	local root=character.HumanoidRootPart
	local point=tile.CFrame:PointToObjectSpace(root.Position)
	local distance,rise=Plots.JumpAhead(tile:GetAttribute("PlotId"),point.X,point.Z,localDirection.X,localDirection.Z)
	if not distance then return end

	local gravity=workspace.Gravity
	local jumpVelocity=humanoid.UseJumpPower and humanoid.JumpPower or math.sqrt(2*gravity*humanoid.JumpHeight)
	local remaining=jumpVelocity^2-2*gravity*rise
	if remaining<=0 then return end
	local timeToRise=(jumpVelocity-math.sqrt(remaining))/gravity
	local speed=math.max(0,root.AssemblyLinearVelocity:Dot(direction.Unit))
	if distance>math.clamp(speed*timeToRise+.95,1.15,Plots.Size-.2) then return end
	nextTerraceJump=os.clock()+.45
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
end)

local function farmerTile(tile)
	if (player:GetAttribute("FarmersHired") or 0)==0 then return end
	local own=farm()
	if not own or not tile then return end
	local id=tile:GetAttribute("CropAnchor") or tile:GetAttribute("PlotId")
	local anchor=id and own:FindFirstChild("Plot "..id)
	if anchor and anchor:GetAttribute("FarmerCrop") then return anchor end
end

local farmerButton=UI.Button(gui,"Farmer",UDim2.fromOffset(108,44),UDim2.new(1,-26,1,-166))
farmerButton.Name="AssignFarmer"
farmerButton.AnchorPoint=Vector2.new(1,.5)
farmerButton.Visible=false
farmerButton.AutoButtonColor=false
farmerButton.Selectable=false
local farmerHeld,farmerHoldInput=false,nil
local farmerDesired=false
local farmerVisited={}
local farmerLastLocalPoint
local function localFarmPoint(own,position)
	local frame=own and own:GetAttribute("FarmFrame")
	if typeof(frame)~="CFrame" then return end
	local point=frame:PointToObjectSpace(position)
	return Vector2.new(point.X,point.Z)
end
local function plotAtFarmPoint(point)
	local x=math.floor(point.X/Plots.Size+.5)
	local row=math.floor((point.Y-Plots.EntryZ)/Plots.Size)+1
	return Plots.Index[row..":"..x]
end
local function requestFarmerState(own,plotId)
	local tile=plotId and own:FindFirstChild("Plot "..plotId)
	local anchor=farmerTile(tile)
	local id=anchor and anchor:GetAttribute("PlotId")
	if id and not farmerVisited[id] then
		farmerVisited[id]=true
		Shared.ShopRequest:FireServer("FarmFarmerAssign",plotId,farmerDesired)
	end
end
local function beginFarmerHold(input)
	if farmerHeld or Input:GetFocusedTextBox() or blocked() or not player:GetAttribute("ProfileReady") then return false end
	local own=farm()
	local initialTile=standingTile(own)
	local initial=farmerTile(initialTile)
	if not initial then return false end
	farmerHeld=true
	farmerHoldInput=input
	farmerDesired=initial:GetAttribute("FarmerAssigned")~=true
	table.clear(farmerVisited)
	farmerLastLocalPoint=nil
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	farmerLastLocalPoint=root and localFarmPoint(own,root.Position)
	requestFarmerState(own,initialTile:GetAttribute("PlotId"))
	return true
end
local function endFarmerHold(input)
	if not farmerHeld then return end
	local matchingInput=not input or input==farmerHoldInput
	if input and farmerHoldInput and input.UserInputType==Enum.UserInputType.Touch and farmerHoldInput.UserInputType==Enum.UserInputType.Touch and not matchingInput then
		local touchId,heldTouchId
		pcall(function() touchId=input.TouchId;heldTouchId=farmerHoldInput.TouchId end)
		matchingInput=touchId~=nil and heldTouchId~=nil and touchId==heldTouchId
		if not matchingInput and farmerButton.Visible then
			local pos=input.Position;local origin=farmerButton.AbsolutePosition;local size=farmerButton.AbsoluteSize
			matchingInput=pos.X>=origin.X-12 and pos.X<=origin.X+size.X+12 and pos.Y>=origin.Y-12 and pos.Y<=origin.Y+size.Y+12
		end
	elseif input and farmerHoldInput and input.UserInputType==Enum.UserInputType.MouseButton1 and farmerHoldInput.UserInputType==Enum.UserInputType.MouseButton1 then
		matchingInput=true
	elseif input and farmerHoldInput and input.UserInputType==Enum.UserInputType.Keyboard and farmerHoldInput.UserInputType==Enum.UserInputType.Keyboard then
		matchingInput=input.KeyCode==farmerHoldInput.KeyCode
	end
	if not matchingInput then return end
	farmerHeld=false
	farmerHoldInput=nil
	farmerLastLocalPoint=nil
	table.clear(farmerVisited)
end
farmerButton.InputBegan:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then beginFarmerHold(input) end
end)
Input.InputEnded:Connect(endFarmerHold)
Actions:BindAction("AssignFarmer",function(_,state,input)
	if state==Enum.UserInputState.Begin and beginFarmerHold(input) then return Enum.ContextActionResult.Sink end
	if state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then endFarmerHold(input) end
	return Enum.ContextActionResult.Pass
end,true,Enum.KeyCode.F,Enum.KeyCode.ButtonY)
Actions:SetTitle("AssignFarmer","Farmer")
local function positionFarmerTouch(visible)
	UI.TouchActionAroundJump(Actions,"AssignFarmer",220,88,visible)
	local touch=player.PlayerGui:FindFirstChild("TouchGui")
	local jump=touch and touch:FindFirstChild("JumpButton",true)
	if not jump or not jump.Visible then UI.TouchAction(Actions,"AssignFarmer",245,115,visible,false) end
end
positionFarmerTouch(false)
local outline=Instance.new("Folder",workspace)
outline.Name="PlantingOutline"
local outlineEdges={}
local function outlineEdge(index,frame,size)
	local edge=outlineEdges[index]
	if not edge then
		edge=Instance.new("Part")
		edge.Name="Planting edge"
		edge.Color=Color3.fromRGB(88,255,124)
		edge.Material=Enum.Material.Neon
		edge.Anchored=true
		edge.CanCollide=false
		edge.CanTouch=false
		edge.CanQuery=false
		edge.CastShadow=false
		edge.Parent=outline
		outlineEdges[index]=edge
	end
	edge.Size=size
	edge.CFrame=frame
	edge.Transparency=0
end

local function updatePlantingOutline(own,standing)
	local tool=standing and player.Character:FindFirstChildOfClass("Tool")
	local crop=Catalog.Plantable(tool and tool:GetAttribute("FarmPlantable"))
	local id=standing and standing:GetAttribute("PlotId")
	local watering=tool and tool:GetAttribute("WateringCanTool")
	local category=crop and crop.Category
	if watering then id,category=Plots.WaterTarget(standing,own,workspace:GetServerTimeNow()) end
	local footprintSize=crop and crop.Footprint
	if watering and id then
		local anchorTile=own:FindFirstChild("Plot "..id)
		footprintSize=anchorTile and anchorTile:GetAttribute("FarmFootprint")
	end
	local footprint=category and id and Plots.Footprint(id,category,footprintSize)
	local surfaces={}
	if footprint then
		for _,plotId in footprint do
			local tile=own:FindFirstChild("Plot "..plotId)
			if not tile or not tile:GetAttribute("FarmOwned") or tile:GetAttribute("FarmRock") or not watering and tile:GetAttribute("PlantOccupied") then
				footprint=nil
				break
			end
			surfaces[plotId]=tile
		end
	end
	local visible=0
	if footprint then
		local width=.09
		local half=Plots.Size/2-.04
		for _,plotId in footprint do
			local plot=Plots.Tiles[plotId]
			local tile=surfaces[plotId]
			local surface=tile:FindFirstChild("PlotSurface") or tile
			local top=tile.CFrame+Vector3.yAxis*(surface.Position.Y+surface.Size.Y/2+.065-tile.Position.Y)
			for _,sign in {-1,1} do
				if not surfaces[Plots.Index[plot.Row..":"..(plot.X+sign)]] then
					visible+=1
					outlineEdge(visible,top*CFrame.new(sign*half,0,0),Vector3.new(width,.055,2*half))
					local nextPlot=Plots.Index[(plot.Row+1)..":"..plot.X]
					local nextSurface=surfaces[nextPlot]
					if nextSurface and Plots.Tiles[nextPlot].Height~=plot.Height then
						visible+=1
						local rise=Plots.Tiles[nextPlot].Height-plot.Height
						outlineEdge(visible,top*CFrame.new(sign*half,rise/2,half),Vector3.new(width,math.abs(rise),width))
					end
				end
				if not surfaces[Plots.Index[(plot.Row+sign)..":"..plot.X]] then
					visible+=1
					outlineEdge(visible,top*CFrame.new(0,0,sign*half),Vector3.new(2*half,.055,width))
				end
			end
		end
	end
	for index=visible+1,#outlineEdges do outlineEdges[index].Transparency=1 end
end

local buttonElapsed=0
Run.RenderStepped:Connect(function(dt)
	buttonElapsed+=dt
	if not farmerHeld and buttonElapsed<.08 then return end
	buttonElapsed=0
	local own=farm()
	local standing=standingTile(own)
	local anchorId=standing and (standing:GetAttribute("CropAnchor") or standing:GetAttribute("PlotId"))
	local anchor=anchorId and own and own:FindFirstChild("Plot "..anchorId)
	local cropName=anchor and anchor:GetAttribute("FarmCropName")
	local plotId=standing and standing:GetAttribute("PlotId")
	local plotData=plotId and Plots.Tiles[plotId]
	if fieldLevelLabel then
		fieldLevelLabel.Text=plotData and ("Level "..plotData.Level) or ""
		fieldLevelLabel.Visible=plotData~=nil
	end
	if cropNameLabel then
		local text=type(cropName)=="string" and cropName or ""
		if cropNameLabel.Text~=text then cropNameLabel.Text=text end
		cropNameLabel.Visible=text~=""
	end
	updatePlantingOutline(own,standing)
	local tile=farmerTile(standing)
	local farmerAvailable=tile~=nil or farmerHeld
	local desktopInput=Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
	farmerButton.Visible=desktopInput and farmerAvailable
	farmerButton.Size=UDim2.fromOffset(108,44)
	farmerButton:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,7)
	farmerButton.BackgroundColor3=tile and tile:GetAttribute("FarmerAssigned") and Color3.fromRGB(45,106,151) or UI.Colors.Row
	local touchButton=Actions:GetButton("AssignFarmer")
	if touchButton then
		positionFarmerTouch(not desktopInput and farmerAvailable)
		local tint=tile and tile:GetAttribute("FarmerAssigned") and Color3.fromRGB(75,174,232) or farmerAvailable and Color3.new(1,1,1) or Color3.fromRGB(150,155,162)
		touchButton.ImageColor3=tint
		local icon=touchButton:FindFirstChild("ActionIcon")
		if icon and icon:IsA("ImageLabel") then icon.ImageColor3=tint end
		local title=touchButton:FindFirstChild("ActionTitle")
		if title and title:IsA("TextLabel") then title.TextColor3=tint end
	end
	if farmerHeld then
		local character=player.Character
		local root=character and character:FindFirstChild("HumanoidRootPart")
		local point=root and localFarmPoint(own,root.Position)
		if point then
			local previous=farmerLastLocalPoint
			if previous then
				local delta=point-previous
				local steps=math.max(1,math.ceil(delta.Magnitude/(Plots.Size/4)))
				if steps<=512 then
					for step=1,steps do
						requestFarmerState(own,plotAtFarmPoint(previous+delta*(step/steps)))
					end
				else
					requestFarmerState(own,plotAtFarmPoint(point))
				end
			else
				requestFarmerState(own,plotAtFarmPoint(point))
			end
			farmerLastLocalPoint=point
			if standing then requestFarmerState(own,standing:GetAttribute("PlotId")) end
		end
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
	if drop and target:IsDescendantOf(own) then
		Shared.ShopRequest:FireServer("FarmDrop",drop)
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
local showCelebration,celebrated=false,false
local modalOwned=false
local function chooseGoal(goal)
	Shared.ShopRequest:FireServer("FarmTutorialSelectGoal",goal)
end
local function barleyPrice()
	return Catalog.BuyPrice(Catalog.Crops.Barley,player:GetAttribute(Catalog.BuyStallAttribute))
end
local function bagFull()
	return Rules.BagUsed(player)>=Progression.Capacity(player)
end
local function tutorialBlocked()
	return player:GetAttribute("LocalDailyActive") or player:GetAttribute("LocalGiftActive")
		or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalDebugEnabled")
		or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalSantaActive")
end
local menuOpen=false
local requirementsLesson
local function farmhandPrice()
	return FarmerCatalog.HireCost(FarmerCatalog.ById.Hand,0,player:GetAttribute("FarmerDiscount_Hand"))
end

local function requirementValues()
	local stats=player:FindFirstChild("leaderstats")
	local cash=stats and stats:FindFirstChild("Cash")
	local coins=cash and cash.Value or 0
	return {
		Coins=coins,
		Rebirths=player:GetAttribute("Rebirths") or 0,
		FarmerReady=((player:GetAttribute("FarmersHired") or 0)>0 or coins>=farmhandPrice()) and 1 or 0,
		ClearTiles=player:GetAttribute("FarmTutorialClearFirstRow") or 0,
		BagSpace=math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)),
	}
end
local updateCompletion
local function mustChooseBasic()
	return player:GetAttribute("FarmTutorialWelcomeDone") and not player:GetAttribute("FarmTutorialBasicsDone")
		and not player:GetAttribute("FarmTutorialGoal")
end

local function panel(parent,name,color,x,y,w,h,radius)
	local f=Instance.new("Frame")
	f.Name=name;f.BackgroundColor3=Color3.fromHex(color);f.BorderSizePixel=0
	f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(w,h);f.Parent=parent
	if radius then Instance.new("UICorner",f).CornerRadius=UDim.new(0,radius) end
	return f
end

local completion
completion=TutorialCard.Create(player.PlayerGui,"FarmTutorialComplete",function()
	if (player:GetAttribute("FarmTutorialCoins") or 0)>0 or player:GetAttribute("FarmTutorialGoalPrize") then return end
	if requirementsLesson then
		requirementsLesson=nil
		updateCompletion()
	elseif not mustChooseBasic() then
		menuOpen=false
		updateCompletion()
	end
end,nil,"Close")
completion.Title.Text="Tutorials"
completion.Message.Visible=false
local card=completion.Card
local note=UI.Text(card,"",UDim2.new(1,-48,0,22),UDim2.new(0,24,1,-74),14)
note.TextColor3=Color3.fromHex("F7D58B")
local skip=UI.Button(card,"Skip basic tutorials",UDim2.new(1,-48,0,42),UDim2.new(0,24,1,-52),function()
	Shared.ShopRequest:FireServer("FarmTutorialSkipBasics")
end)
skip.Name="SkipBasics"
local lessonRows={}
local list=Instance.new("ScrollingFrame")
list.Name="LessonList";list.Position=UDim2.fromOffset(24,55);list.Size=UDim2.new(1,-48,1,-132)
list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=5
list.ScrollingDirection=Enum.ScrollingDirection.Y;list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.CanvasSize=UDim2.new();list.Parent=card
local stack=Instance.new("UIListLayout",list);stack.Padding=UDim.new(0,6);stack.SortOrder=Enum.SortOrder.LayoutOrder
local function lessonHeading(name,title,order)
	local heading=UI.Text(list,title,UDim2.new(1,-10,0,22),nil,15)
	heading.Name=name;heading.LayoutOrder=order;heading.TextXAlignment=Enum.TextXAlignment.Left
	heading.TextColor3=Color3.fromHex("F7D58B")
end
local function lessonPrizeCard(parent,lesson,width,height,position)
	local prize=Instance.new("Frame")
	prize.Name="LessonReward"
	prize.Size=UDim2.fromOffset(width,height)
	prize.Position=position
	prize.BackgroundColor3=Color3.fromHex("69532E")
	prize.BorderSizePixel=0
	prize.Active=false
	prize.Parent=parent
	Instance.new("UICorner",prize).CornerRadius=UDim.new(0,8)
	local rim=Instance.new("UIStroke",prize)
	rim.Color=Color3.fromHex("D6AA60");rim.Transparency=.35
	local kind=Tutorial.ItemPrizes[lesson.Id] or "Coin"
	local icon=UI.Preview(prize,kind,Color3.fromHex("E8BA68"))
	icon.Size=UDim2.fromOffset(36,36)
	icon.Position=UDim2.new(0,4,.5,-18)
	icon.Active=false
	local label=UI.Text(prize,lesson.Prize,UDim2.new(1,-46,1,-4),UDim2.fromOffset(44,2),12)
	label.Font=Enum.Font.GothamBold
	label.TextColor3=Color3.fromHex("FFE2A0")
	label.TextWrapped=true
	return prize
end
lessonHeading("BasicHeading","Basic Tutorials",1)
local optionalShown=false
for index,lesson in Tutorial.Lessons do
	if lesson.Optional and not optionalShown then
		optionalShown=true
		lessonHeading("ExtraHeading","Extra Tutorials",index*2-1)
	end
	local row=UI.Button(list,"",UDim2.new(1,-10,0,74),nil,function()
		if lesson.Id=="Energy" and bagFull() then
			note.Text="Free one Bag space before starting."
			return
		end
		if not Tutorial.MeetsRequirements(lesson.Id,requirementValues()) then
			requirementsLesson=lesson
			updateCompletion()
			return
		end
		chooseGoal(lesson.Id)
	end)
	row.Name=lesson.Id;row.LayoutOrder=index*2
	local heading=UI.Text(row,lesson.Title,UDim2.new(1,-166,0,20),UDim2.fromOffset(12,4),16)
	heading.Font=Enum.Font.GothamBold;heading.TextXAlignment=Enum.TextXAlignment.Left
	local detail=UI.Text(row,lesson.Description,UDim2.new(1,-166,0,30),UDim2.fromOffset(12,24),13)
	detail.TextWrapped=true
	detail.TextXAlignment=Enum.TextXAlignment.Left
	local status=UI.Text(row,"",UDim2.new(1,-166,0,15),UDim2.fromOffset(12,56),12)
	status.TextXAlignment=Enum.TextXAlignment.Left
	lessonPrizeCard(row,lesson,138,46,UDim2.new(1,-144,.5,-23))
	lessonRows[lesson.Id]={Row=row,Status=status,Lesson=lesson}
end
local ownsRunOverlay=UI.Text(lessonRows.Upgrades.Row,"You already have the running upgrade",UDim2.fromScale(1,1),nil,15)
ownsRunOverlay.Name="AlreadyOwnRun"
ownsRunOverlay.Font=Enum.Font.GothamBold
ownsRunOverlay.BackgroundColor3=Color3.fromHex("313D40")
ownsRunOverlay.BackgroundTransparency=.06
ownsRunOverlay.ZIndex=3
Instance.new("UICorner",ownsRunOverlay).CornerRadius=UDim.new(0,8)
local claimButton=card.Continue
local function cancelTutorial()
	player:SetAttribute("LocalCancelFarmRow",true)
	Shared.ShopRequest:FireServer("FarmTutorialCancelGoal")
end
local cancelLesson=UI.Button(card,"Cancel tutorial",UDim2.new(.5,-28,0,42),UDim2.new(0,24,1,-52),cancelTutorial)
cancelLesson.Name="CancelTutorial"
cancelLesson.BackgroundColor3=Color3.fromHex("81483F")
cancelLesson.Visible=false
local checklist=panel(card,"Requirements","213638",24,61,492,114,8)
checklist.Visible=false
local checkRows={}
local function showRequirements(lesson,values)
	checklist.Visible=lesson~=nil
	if not lesson then return end
	checklist.Size=UDim2.fromOffset(492,18+32*#lesson.Requirements)
	for index,requirement in lesson.Requirements do
		local row=checkRows[index]
		if not row then
			row=UI.Text(checklist,"",UDim2.new(1,-32,0,32),UDim2.fromOffset(16,9+(index-1)*32),18)
			row.TextXAlignment=Enum.TextXAlignment.Left
			checkRows[index]=row
		end
		local value=values[requirement.Key]
		local met=value>=requirement.Minimum
		row.Text=(met and "✓  " or "□  ")..requirement.Label
			..(requirement.ShowCount and ("  "..value.."/"..requirement.Minimum) or "")
		row.TextColor3=met and Color3.fromHex("ADE8A8") or UI.Colors.Text
	end
	for index=#lesson.Requirements+1,#checkRows do checkRows[index].Visible=false end
	for index=1,#lesson.Requirements do checkRows[index].Visible=true end
end
local summary=UI.Text(card,"",UDim2.new(1,-206,0,76),UDim2.fromOffset(24,51),18)
summary.TextXAlignment=Enum.TextXAlignment.Left
summary.Name="CurrentLessonDescription";summary.Visible=false
local summaryPrizes={}
for _,lesson in Tutorial.Lessons do
	local prize=lessonPrizeCard(card,lesson,150,56,UDim2.new(1,-174,0,57))
	prize.Visible=false
	summaryPrizes[lesson.Id]=prize
end
local cardScale=Instance.new("UIScale",card)
local layoutScale=1
local expansion=Instance.new("NumberValue")
expansion.Value=0
local renderExpansion
local function layoutCompletion()
	local viewport=completion.Gui.AbsoluteSize
	local height=checklist.Visible and (125+checklist.Size.Y.Offset) or summary.Visible and 198 or math.clamp(viewport.Y-18,370,478)
	card.Size=UDim2.fromOffset(540,height)
	completion.Title.Position=UDim2.fromOffset(24,8)
	completion.Title.Size=UDim2.new(1,-48,0,42);completion.Title.TextSize=25
	claimButton.Position=cancelLesson.Visible and UDim2.new(.5,4,1,-52) or UDim2.new(0,24,1,-52)
	claimButton.Size=cancelLesson.Visible and UDim2.new(.5,-28,0,42) or UDim2.new(1,-48,0,42)
	claimButton.TextSize=17
	layoutScale=math.max(.1,math.min(1,(viewport.X-24)/540,(viewport.Y-16)/height))
	if renderExpansion then renderExpansion() end
end
completion.BindLayout(layoutCompletion)

local shortcutGui=Instance.new("ScreenGui")
shortcutGui.Name="FarmTutorialShortcut";shortcutGui.IgnoreGuiInset=true;shortcutGui.ResetOnSpawn=false
shortcutGui.DisplayOrder=104;shortcutGui.Parent=player.PlayerGui
local shortcut=UI.Button(shortcutGui,"",UDim2.fromOffset(72,52),nil,function()
	menuOpen=true
	updateCompletion()
end)
shortcut.Name="OpenTutorial";shortcut.AnchorPoint=Vector2.new(1,0)
shortcut.Visible=false
shortcut.BackgroundColor3=Color3.new(1,1,1)
local shortcutTone=Instance.new("UIGradient",shortcut)
shortcutTone.Color=ColorSequence.new(Color3.fromHex("386A56"),Color3.fromHex("193B34"));shortcutTone.Rotation=90
local shortcutRim=Instance.new("UIStroke",shortcut)
shortcutRim.Color=Color3.fromHex("E1BF79");shortcutRim.Thickness=1.5
local book=panel(shortcut,"Guidebook","F3D794",24,7,24,22,3)
panel(book,"Spine","A9783E",3,0,2,22)
panel(book,"TitleLine","81704B",8,6,11,2,1)
panel(book,"TextLine","81704B",8,11,9,2,1)
panel(book,"Bookmark","BE654A",16,0,4,8,1)
local shortcutCaption=UI.Text(shortcut,"Tutorial",UDim2.new(1,0,0,18),UDim2.new(0,0,1,-21),13)
shortcutCaption.Font=Enum.Font.GothamBold;shortcutCaption.TextColor3=Color3.fromHex("FFF0CE")
local boostTimer
local function layoutTutorialShortcut()
	local candyPosition=UI.HUDLayout(shortcutGui.AbsoluteSize).WarehousePosition
	shortcut.Position=candyPosition+UDim2.fromOffset(0,38)
	if boostTimer and boostTimer.Visible then
		shortcut.Position=boostTimer.Position+UDim2.fromOffset(0,boostTimer.Size.Y.Offset+7)
	end
	if renderExpansion then renderExpansion() end
end
UI.Responsive(shortcutGui,layoutTutorialShortcut)
task.spawn(function()
	boostTimer=player.PlayerGui:WaitForChild("MiningHUD"):WaitForChild("SuperBoostTimer")
	for _,property in {"Visible","Position","Size"} do
		boostTimer:GetPropertyChangedSignal(property):Connect(layoutTutorialShortcut)
	end
	layoutTutorialShortcut()
end)

renderExpansion=function()
	local shown=expansion.Value
	local backdrop=card.Parent
	local collapsed=shortcut.AbsolutePosition+shortcut.AbsoluteSize/2-backdrop.AbsolutePosition
	local center=backdrop.AbsoluteSize/2
	local position=collapsed:Lerp(center,shown)
	card.Position=UDim2.fromOffset(position.X,position.Y)
	cardScale.Scale=.13+(layoutScale-.13)*shown
	backdrop.BackgroundTransparency=1-.60*shown
end
expansion.Changed:Connect(renderExpansion)
local menuTween
local function animateMenu(open,blocked)
	if menuTween then menuTween:Cancel();menuTween=nil end
	if blocked then
		completion.Gui.Enabled=false
		expansion.Value=0
		return
	end
	completion.Gui.Enabled=true
	renderExpansion()
	local tween=Tween:Create(expansion,TweenInfo.new(open and .30 or .25,Enum.EasingStyle.Quart,
		open and Enum.EasingDirection.Out or Enum.EasingDirection.In),{Value=open and 1 or 0})
	menuTween=tween
	tween.Completed:Once(function(state)
		if menuTween~=tween or state~=Enum.PlaybackState.Completed then return end
		menuTween=nil
		if not open then completion.Gui.Enabled=false end
	end)
	tween:Play()
end

local function fanfare()
	for i=1,64 do
		local piece=Instance.new("Frame")
		piece.BorderSizePixel=0
		piece.Size=UDim2.fromOffset(7+i%5,5+i%3)
		piece.BackgroundColor3=Color3.fromHSV((i*.137)%1,.65,1)
		piece.Position=UDim2.fromScale(i%2==0 and .2 or .8,.15)
		piece.Rotation=i*29
		piece.ZIndex=10
		piece.Parent=completion.Gui
		local tween=Tween:Create(piece,TweenInfo.new(1.8+i%7*.16,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{
			Position=UDim2.fromScale(((i*37)%100)/100,1.1),
			Rotation=piece.Rotation+420,BackgroundTransparency=1,
		})
		tween.Completed:Once(function() piece:Destroy();tween:Destroy() end)
		tween:Play()
	end
	for index,pitch in {1,1.25,1.5,2} do
		task.delay((index-1)*.14,function()
			if not showCelebration then return end
			local sound=Audio.Play("ChecklistComplete")
			if sound then sound.PlaybackSpeed=pitch;sound.Volume=.65 end
		end)
	end
end

-- Keep a way out even during purchases, while walking the row, and on the retry card.
local rowGui=Instance.new("ScreenGui")
rowGui.Name="AdvancedFarmingControls"
rowGui.DisplayOrder=115
rowGui.ResetOnSpawn=false
rowGui.Enabled=false
rowGui.Parent=player.PlayerGui
local exitRow=UI.Button(rowGui,"Cancel tutorial",UDim2.fromOffset(142,38),UDim2.fromOffset(148,104),cancelTutorial)
exitRow.Name="CancelTutorial"
exitRow.BackgroundColor3=cancelLesson.BackgroundColor3
local retryCard
local rowControls
local function resumeRow()
	if not retryCard.Gui.Enabled then return end
	retryCard.Gui.Enabled=false
	rowControls:Enable()
	player:SetAttribute("LocalTutorialActive",completion.Gui.Enabled)
end
retryCard=TutorialCard.Create(player.PlayerGui,"FarmRowRetry",resumeRow,nil,"Try again")
retryCard.Gui.DisplayOrder=126
retryCard.Title.Text="Keep holding the action button"
local leaveRow=UI.Button(retryCard.Card,"Cancel tutorial",UDim2.new(.5,-28,0,44),nil,cancelTutorial)
leaveRow.Name="CancelTutorial"
leaveRow.BackgroundColor3=cancelLesson.BackgroundColor3
retryCard.BindLayout(function()
	local retry=retryCard.Card.Continue
	local viewport=retryCard.Gui.AbsoluteSize
	local height=retryCard.Card.Size.Y.Offset
	retryCard.Card.Position=UDim2.fromScale(.5,.5)
	retryCard.Card:FindFirstChildOfClass("UIScale").Scale=math.min(1,(viewport.X-24)/420,(viewport.Y-20)/height)
	retry.Position=UDim2.fromOffset(24,height-56)
	retry.Size=UDim2.new(.5,-28,0,44)
	leaveRow.Size=retry.Size
	leaveRow.Position=UDim2.new(.5,4,0,height-56)
end)
local function updateRowControls()
	local advanced=player:GetAttribute("FarmTutorialGoal")=="AdvancedFarming"
	if not advanced then
		resumeRow()
		player:SetAttribute("LocalCancelFarmRow",nil)
	end
	rowGui.Enabled=advanced and not retryCard.Gui.Enabled and not completion.Gui.Enabled
end
player:GetAttributeChangedSignal("FarmTutorialGoal"):Connect(updateRowControls)
completion.Gui:GetPropertyChangedSignal("Enabled"):Connect(updateRowControls)
retryCard.Gui:GetPropertyChangedSignal("Enabled"):Connect(updateRowControls)
updateRowControls()
Shared.ShopRequest.OnClientEvent:Connect(function(event)
	if event~="FarmTutorialRowReleased" or player:GetAttribute("FarmTutorialGoal")~="AdvancedFarming"
		or player:GetAttribute("LocalCancelFarmRow") then return end
	local planting=player:GetAttribute("FarmTutorialGoalPhase")=="Plant"
	local action=planting and "Plant" or "Harvest"
	local input=Input.PreferredInput
	local key=input==Enum.PreferredInput.Touch and action or input==Enum.PreferredInput.Gamepad and "X" or action.." or E"
	retryCard.Message.Text=("Continue from the highlighted tile. Keep holding %s until you finish the row."):format(key)
	rowControls=rowControls or require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls()
	rowControls:Disable()
	player:SetAttribute("LocalTutorialActive",true)
	retryCard.Gui.Enabled=true
end)

local previousPending,previousPrize,previousGoal=false,nil,nil
updateCompletion=function()
	local ready=player:GetAttribute("ProfileReady")==true
	local pending=player:GetAttribute("FarmTutorialCompletion")==true
	local prize=player:GetAttribute("FarmTutorialGoalPrize")
	local goal=player:GetAttribute("FarmTutorialGoal")
	if not ready then
		menuOpen=false
	elseif goal and goal~=previousGoal then
		menuOpen=false
	elseif pending and not previousPending or prize and prize~=previousPrize then
		menuOpen=true
	end
	if not ready or goal or prize then requirementsLesson=nil end
	previousPending,previousPrize,previousGoal=pending,prize,goal
	local blocked=tutorialBlocked() or player:GetAttribute("LocalWelcomeModal")
	local show=ready and menuOpen and not blocked and not retryCard.Gui.Enabled
	if show~=showCelebration then
		showCelebration=show
		animateMenu(show,blocked)
	end
	local welcomeDone=player:GetAttribute("FarmTutorialWelcomeDone")
	local basicsDone=player:GetAttribute("FarmTutorialBasicsDone")
	local coinsPending=(player:GetAttribute("FarmTutorialCoins") or 0)>0
	local activeLesson=not prize and (goal or not welcomeDone and "Welcome")
	local current=activeLesson and lessonRows[activeLesson].Lesson or nil
	local values=requirementValues()
	local layoutChanged=summary.Visible~=(current~=nil) or checklist.Visible~=(requirementsLesson~=nil)
	local canCancel=current and current.Exitable==true
	if cancelLesson.Visible~=(canCancel==true) then layoutChanged=true end
	cancelLesson.Visible=canCancel==true
	summary.Visible=current~=nil
	for id,prizeCard in summaryPrizes do prizeCard.Visible=current~=nil and activeLesson==id end
	list.Visible=not summary.Visible and not requirementsLesson
	showRequirements(requirementsLesson,values)
	if layoutChanged then layoutCompletion() end
	if current then
		summary.Text=current.Description
	end
	local ownsRun=Progression.Level(player,"Run")>0
	local allDone=true
	for _,lesson in Tutorial.Lessons do
		local id=lesson.Id
		local state=lessonRows[id]
		local complete=player:GetAttribute("FarmTutorial"..id.."Done")
		local active=goal==id or id=="Welcome" and not welcomeDone and not goal
		local owned=id=="Upgrades" and ownsRun and not active and not complete and prize~="Upgrades"
		local price=id=="Plot" and player:GetAttribute("FarmPlotPrice") or id=="Barley" and barleyPrice()
		local phase=player:GetAttribute("FarmTutorial"..id.."Phase")
		local eligible=lesson.Optional and basicsDone
			or not lesson.Optional and id~="Welcome" and welcomeDone and (id~="Plot" or price~=nil or phase~="Buy")
		local available=eligible and not owned and not complete and not active and not goal and not coinsPending and not prize
		local unmet=available and not Tutorial.MeetsRequirements(id,values)
		if not complete then allDone=false end
		if id=="Upgrades" then ownsRunOverlay.Visible=owned end
		state.Row.Interactable=available==true
		state.Row.Selectable=available==true
		state.Row.AutoButtonColor=available==true
		state.Row.BackgroundColor3=complete and Color3.fromHex("76592E") or unmet and Color3.fromHex("82513B") or (available or active) and Color3.fromHex("416C4A") or Color3.fromHex("465053")
		local action=complete and "Completed" or active and "In progress" or not available and "Locked" or unmet and "View requirements" or (price and phase=="Buy" and (Catalog.FormatCoins(price).." coins to start") or "Available")
		state.Status.Text=action
	end
	local mustChoose=mustChooseBasic()
	skip.Visible=not current and not requirementsLesson and mustChoose and not coinsPending and not prize
	claimButton.Visible=not skip.Visible
	claimButton.Interactable=not coinsPending and not prize and not mustChoose
	if current or not bagFull() or not menuOpen then note.Text="" end
	shortcut.Visible=ready and not allDone and not showCelebration and not blocked and not player:GetAttribute("LocalShopActive")
	completion.Title.Text=requirementsLesson and "Requirements" or current and current.Title or prize and "Tutorial complete!" or "Tutorials"
	if not showCelebration then celebrated=false
	elseif prize and not celebrated then celebrated=true;fanfare() end
end

local coinShown=false
local coinRequestAt=0
local coinOrigin
local coinCard=TutorialCard.Create(player.PlayerGui,"FarmTutorialCoinCard",function()
	if os.clock()<coinRequestAt then return end
	coinRequestAt=os.clock()+1
	local card=player.PlayerGui.FarmTutorialCoinCard:FindFirstChild("Backdrop")
	card=card and card:FindFirstChild("WelcomeCard")
	if card then coinOrigin=card.AbsolutePosition+card.AbsoluteSize/2 end
	Shared.ShopRequest:FireServer("FarmTutorialCollectCoins")
end,nil,"Collect")
coinCard.Title.Text="Coin reward"
local coinCollect=coinCard.Card:FindFirstChild("Continue")
local wheatEmblem=UI.Preview(coinCard.Card,"FarmGrainHead",nil,"Wheat")
wheatEmblem.AnchorPoint=Vector2.new(.5,0)
wheatEmblem.Visible=false
local coinEmblem=Instance.new("Frame")
coinEmblem.Name="Coin";coinEmblem.AnchorPoint=Vector2.new(.5,0);coinEmblem.BackgroundColor3=Color3.fromRGB(237,170,48)
coinEmblem.BorderSizePixel=0;coinEmblem.Parent=coinCard.Card
Instance.new("UICorner",coinEmblem).CornerRadius=UDim.new(1,0)
local rim=Instance.new("UIStroke",coinEmblem);rim.Color=Color3.fromRGB(255,226,138);rim.Thickness=3
local shine=Instance.new("UIGradient",coinEmblem)
shine.Color=ColorSequence.new(Color3.fromRGB(255,225,119),Color3.fromRGB(210,133,30));shine.Rotation=65
local stamp=Instance.new("TextLabel")
stamp.Size=UDim2.fromScale(1,1);stamp.BackgroundTransparency=1;stamp.Text="★";stamp.Font=Enum.Font.GothamBold
stamp.TextColor3=Color3.fromRGB(160,91,20);stamp.TextScaled=true;stamp.Parent=coinEmblem
local prizeEmblems={}
for _,item in Tutorial.ItemPrizes do
	if not prizeEmblems[item] then
		local emblem=UI.Preview(coinCard.Card,item)
		emblem.AnchorPoint=Vector2.new(.5,0)
		emblem.Visible=false
		prizeEmblems[item]=emblem
	end
end
coinCard.BindLayout(function()
	local short=coinCard.Gui.AbsoluteSize.Y<450
	local diameter=short and 45 or 64
	coinEmblem.Size=UDim2.fromOffset(diameter,diameter)
	coinEmblem.Position=UDim2.new(.5,0,0,short and 52 or 66)
	wheatEmblem.Size=coinEmblem.Size
	wheatEmblem.Position=coinEmblem.Position
	for _,emblem in prizeEmblems do
		emblem.Size=coinEmblem.Size
		emblem.Position=coinEmblem.Position
	end
	coinCard.Message.Position=UDim2.fromOffset(24,short and 101 or 137)
	coinCard.Message.Size=UDim2.new(1,-48,0,short and 57 or 65)
end)

coinCard.Gui.DisplayOrder=125
local function updateCoins()
	local amount=player:GetAttribute("ProfileReady") and player:GetAttribute("FarmTutorialCoins") or 0
	local prize=player:GetAttribute("FarmTutorialGoalPrize")
	local item=Tutorial.ItemPrizes[prize]
	coinShown=player:GetAttribute("ProfileReady")==true and ((amount or 0)>0 or item~=nil) and not tutorialBlocked()
	local firstHarvest=not prize and (amount or 0)>0 and player:GetAttribute("FarmTutorial")==Tutorial.CollectFirst
	coinCard.Title.Text=firstHarvest and "Well done!" or prize and "Congratulations!" or "Coin reward"
	local lesson=prize and lessonRows[prize]
	if firstHarvest then
		local count=Catalog.Yield(Catalog.Crops.Wheat,player:GetAttribute(Catalog.BonusAttributes.Yield.."Wheat"))
		coinCard.Message.Text="You’ve just harvested "..count.." wheat grains from your wheat plant. You can replant grains you harvest."
	else
		coinCard.Message.Text=item and lesson.Lesson.Prize or "+"..tostring(amount or 0).." coins"
	end
	coinCollect.Text=firstHarvest and ("Collect "..amount.." coins") or "Collect"
	wheatEmblem.Visible=firstHarvest
	coinEmblem.Visible=item==nil and not firstHarvest
	for kind,emblem in prizeEmblems do emblem.Visible=kind==item end
	coinCard.Gui.Enabled=coinShown
end

local function flyTutorialCoins()
	local layer=Instance.new("ScreenGui")
	layer.Name="TutorialFlyingCoins";layer.IgnoreGuiInset=true;layer.ResetOnSpawn=false;layer.DisplayOrder=200
	layer.Parent=player.PlayerGui
	local viewport=layer.AbsoluteSize
	local origin=coinOrigin or viewport*Vector2.new(.5,.5)
	coinOrigin=nil
	local coins={}
	for i=1,12 do
		local coin=Instance.new("TextLabel")
		coin.Name="FlyingCoin";coin.AnchorPoint=Vector2.new(.5,.5);coin.Size=UDim2.fromOffset(28,28)
		coin.BackgroundTransparency=1;coin.Font=Enum.Font.GothamBold;coin.Text="◉";coin.TextSize=27
		coin.TextColor3=Color3.fromRGB(255,207,74);coin.TextStrokeTransparency=.35;coin.Visible=false;coin.Parent=layer
		coins[i]=coin
	end
	local started=os.clock()
	local connection
	connection=Run.RenderStepped:Connect(function()
		local elapsed=os.clock()-started
		local hud=player.PlayerGui:FindFirstChild("MiningHUD")
		local cash=hud and hud:FindFirstChild("Cash")
		local target=cash and (cash.AbsolutePosition+cash.AbsoluteSize/2) or viewport*Vector2.new(.93,.05)
		for i,coin in coins do
			local t=math.clamp((elapsed-(i-1)*.035)/.7,0,1)
			local control=origin+Vector2.new(math.sin(i*2.4)*95,-75-math.cos(i)*30)
			local pos=(1-t)^2*origin+2*(1-t)*t*control+t*t*target
			coin.Visible=elapsed>=(i-1)*.035 and t<1
			coin.Position=UDim2.fromOffset(pos.X,pos.Y);coin.Rotation=t*300
		end
		if elapsed>1.2 then connection:Disconnect();layer:Destroy() end
	end)
end
local coinSequence=player:GetAttribute("FarmTutorialCoinSequence") or 0
player:GetAttributeChangedSignal("FarmTutorialCoinSequence"):Connect(function()
	local current=player:GetAttribute("FarmTutorialCoinSequence") or 0
	if current>coinSequence then flyTutorialCoins() end
	coinSequence=current
end)

local function tutorialPlot(own,step,position,anyGrain)
	local harvesting=step==Tutorial.Harvest or step==Tutorial.HarvestTwo
	local now=workspace:GetServerTimeNow()
	local best,bestReady,bestDistance
	for _,tile in own:GetChildren() do
		if not tile:IsA("BasePart") or not tile:GetAttribute("FarmOwned") or tile:GetAttribute("FarmRock") then continue end
		local readyAt=tile:GetAttribute("HarvestReadyAt")
		if harvesting then
			if not readyAt then continue end
			if anyGrain then
				if not tile:GetAttribute("GrainPlanted") then continue end
			elseif tile:GetAttribute("FarmCropName")~="Wheat" then
				continue
			end
		elseif tile:GetAttribute("PlantOccupied") then
			continue
		end
		local ready=not harvesting or readyAt<=now
		local distance=(position-tile.Position).Magnitude
		if not best or (ready and not bestReady) or (ready==bestReady and distance<bestDistance) then
			best,bestReady,bestDistance=tile,ready,distance
		end
	end
	return best
end

local function rightmostExpansionPlot(own)
	local best,bestPlot
	for _,tile in own:GetChildren() do
		if not tile:IsA("BasePart") or not tile:GetAttribute("FarmBuyable") or tile:GetAttribute("FarmRock") then continue end
		local plot=Plots.Tiles[tile:GetAttribute("PlotId")]
		-- Facing into the farm from its entrance, right is negative grid X.
		if plot and (not bestPlot or plot.X<bestPlot.X or (plot.X==bestPlot.X and plot.Row<bestPlot.Row)) then
			best,bestPlot=tile,plot
		end
	end
	return best
end

local goalGui=Instance.new("ScreenGui")
goalGui.Name="FarmNextGoal"
goalGui.ResetOnSpawn=false
goalGui.DisplayOrder=41
goalGui.Enabled=false
goalGui.Parent=player.PlayerGui
local goalPanel=panel(goalGui,"Goal","18282C",12,52,278,48,9)
goalPanel.BackgroundTransparency=.12
local goalText=UI.Text(goalPanel,"",UDim2.new(1,-57,1,0),UDim2.fromOffset(12,0),15)
goalText.TextXAlignment=Enum.TextXAlignment.Left
goalText.RichText=true
local function breadEquipped()
	local tool=player.Character and player.Character:FindFirstChildOfClass("Tool")
	return tool and tool:GetAttribute("BreadTool")==true
end
local eatBread=UI.Button(goalPanel,"Eat Bread",UDim2.fromOffset(104,40),UDim2.new(1,-108,.5,-20),function()
	Shared.ShopRequest:FireServer(breadEquipped() and "UseBread" or "EquipBread")
end)
eatBread.Name="EatBread"

local highlightedControl
local worldHighlight=Instance.new("SelectionBox")
worldHighlight.Name="TutorialTarget"
worldHighlight.Color3=UI.TutorialBlue
worldHighlight.LineThickness=.075
worldHighlight.Parent=workspace

local function coachOptionalLesson(lesson,phase,visible,goal,shop)
	local control
	local optional=lesson=="Energy" or lesson=="Upgrades" or lesson=="AdvancedFarming" or lesson=="Farmers"
	if optional and not modalOwned then
		local shopGui=player.PlayerGui:FindFirstChild("GameInterface")
		local mode=player:GetAttribute("LocalMenuMode")
		if phase=="Hire" and lesson=="Farmers" and mode=="Farmers" and shopGui then
			control=shopGui:FindFirstChild("Hire_Hand",true)
		elseif phase=="Assign" and lesson=="Farmers" and visible then
			local button=Input.PreferredInput==Enum.PreferredInput.Touch and Actions:GetButton("AssignFarmer") or farmerButton
			if button and button.Visible then control=button end
		elseif phase=="Buy" and lesson=="Energy" and mode=="Items" and shopGui then
			control=shopGui:FindFirstChild("BuyBread",true) or shopGui:FindFirstChild("ItemCategory_Food",true)
				or shopGui:FindFirstChild("BackToItemCategories",true)
		elseif phase=="Buy" and lesson=="Upgrades" and mode=="Temple" and shopGui then
			control=shopGui:FindFirstChild("Upgrade_Run",true) or shopGui:FindFirstChild("UpgradeCategory_Upgrades",true)
				or shopGui:FindFirstChild("BackToUpgradeCategories",true)
		elseif visible and eatBread.Visible then
			control=eatBread
		elseif visible and lesson=="Upgrades" and phase=="Run" then
			local run=Actions:GetButton("Sprint")
			if run and run.Visible then control=run end
		end
	end
	if highlightedControl~=control then
		if highlightedControl and highlightedControl.Parent then UI.TutorialGlow(highlightedControl,false) end
		highlightedControl=control
		UI.TutorialGlow(control,true)
	end
	worldHighlight.Adornee=optional and visible and (goal or shop and Route.ShopPad(world,shop)) or nil
end

local function nextGoal(own,root)
	local shop,goal,buyingBarley
	local chosenGoal=player:GetAttribute("ProfileReady") and player:GetAttribute("FarmTutorialGoal") or nil
	local visible=chosenGoal~=nil and not blocked()
	goalGui.Enabled=visible
	local phase=player:GetAttribute("FarmTutorialGoalPhase")
	eatBread.Visible=visible and chosenGoal=="Energy" and phase=="Eat" and player:GetAttribute("Resting")==true
	if eatBread.Visible then eatBread.Text=breadEquipped() and "Eat Bread" or "Equip Bread" end
	goalText.Size=UDim2.new(1,eatBread.Visible and -128 or -24,1,0)
	if chosenGoal then
		local cash=player.leaderstats.Cash.Value
		if chosenGoal=="Energy" then
			if phase=="Buy" then
				goalText.Text="Running and farm work use energy. Buy Bread under Food at Items."
				if visible then shop="FarmItemsShop" end
			elseif phase=="Rest" or not player:GetAttribute("Resting") then
				goalText.Text="Sit on a bench to recover faster."
				if visible and root then goal=Route.RestBench(world,root.Position) end
			else
				goalText.Text="Bread boosts recovery."
			end
		elseif chosenGoal=="Farmers" then
			if phase=="Hire" then
				goalText.Text="Hire a Farmhand at Farmers · "..Catalog.FormatCoins(farmhandPrice()).." coins."
				if visible then shop="FarmersShop" end
			elseif phase=="Assign" then
				local distance=math.huge
				if visible and own and root then
					for _,tile in own:GetChildren() do
						if tile:IsA("BasePart") and tile:GetAttribute("FarmerCrop") then
							local range=(tile.Position-root.Position).Magnitude
							if range<distance then goal,distance=tile,range end
						end
					end
				end
				local input=Input.PreferredInput
				local control=input==Enum.PreferredInput.Touch and "Tap Farmer" or input==Enum.PreferredInput.Gamepad and "Press Y" or "Press F or click Farmer"
				goalText.Text=goal and ("Stand on a crop. "..control.." to assign it.")
					or "Plant a crop so your farmer has something to harvest."
			elseif player:GetAttribute("FarmersOnStrike") then
				goalText.Text="Earn enough coins to pay your farmers' wages."
			else
				goalText.Text="Wait for your farmer to harvest and take the crop to Sell."
			end
		elseif chosenGoal=="AdvancedFarming" then
			local progress=player:GetAttribute("FarmTutorialAdvancedFarmingProgress") or 0
			local size=Tutorial.AdvancedRowSize
			if phase=="Buy" then
				goalText.Text=("Buy %d Wheat seeds · %d/%d"):format(size,progress,size)
				if visible then shop="PickaxeShop" end
			else
				local count=progress%size
				local column=Tutorial.RowColumn(phase,count)
				local id=Plots.FirstRowTile(column)
				if visible and own and id then goal=own:FindFirstChild("Plot "..id) end
				local planting=phase=="Plant"
				local title=planting and "Plant" or "Harvest"
				local input=Input.PreferredInput
				local control=input==Enum.PreferredInput.Touch and title or input==Enum.PreferredInput.Gamepad and "X" or title.." or E"
				goalText.Text=("Hold %s. Walk %s along row 1. %d/%d"):format(control,planting and "left to right" or "right to left",count,size)
				if planting then
					local character=player.Character
					local tool=character and character:FindFirstChildOfClass("Tool")
					if not tool or tool:GetAttribute("FarmPlantable")~="Seed:Wheat" then
						goalText.Text="Equip Wheat seeds from your Bag."
					end
				elseif goal and not Plots.HarvestReady(goal,own,workspace:GetServerTimeNow()) then
					goalText.Text="Wait for the Wheat to ripen."
				end
			end
		elseif chosenGoal=="Upgrades" then
			if phase=="Buy" then
				goalText.Text="At the Upgrades stall, choose Upgrades, then buy Run."
				if visible then shop=Config.UpgradeStall.Shop end
			else
				local input=Input.PreferredInput
				local control=input==Enum.PreferredInput.Touch and "Hold Run" or input==Enum.PreferredInput.Gamepad and "Hold L3" or "Hold Shift"
				goalText.Text='<font color="#58E3EF">'..control..'</font> to reach the Buy stall.'
				if visible then shop=Tutorial.RunDestination end
			end
		elseif phase=="Harvest" then
			goalText.Text=chosenGoal=="Plot" and "Harvest a grain to replant it" or "Harvest a grain to make room for Barley"
			if visible and own and root then goal=tutorialPlot(own,Tutorial.Harvest,root.Position,true) end
		elseif phase=="Plant" then
			local grains=player:GetAttribute("FarmTutorialGrains") or 0
			local crop=Catalog.Crops[player:GetAttribute("FarmTutorialPlotGrain")]
			goalText.Text=chosenGoal=="Plot" and ("Replant "..(crop and crop.Produce or "grain").." · "..grains.."/4 growing") or "Equip and plant Barley"
			if visible and own and root then goal=tutorialPlot(own,Tutorial.Plant,root.Position) end
		elseif chosenGoal=="Plot" then
			local price=player:GetAttribute("FarmPlotPrice")
			if not price then
				goalText.Text="All plots owned"
			elseif cash<price then
				goalText.Text="Earn "..Catalog.FormatCoins(price-cash).." more coins to buy a plot"
			else
				goalText.Text="Buy a plot · "..Catalog.FormatCoins(price).." coins"
				if visible and own and root then goal=rightmostExpansionPlot(own) end
			end
		else
			local price=barleyPrice()
			if cash<price then
				goalText.Text="Earn "..Catalog.FormatCoins(price-cash).." more coins for Barley"
			elseif bagFull() then
				goalText.Text="Make room in your Bag for Barley"
			else
				goalText.Text="Buy Barley seed · "..Catalog.FormatCoins(price).." coins"
				buyingBarley=true
				if visible then shop="PickaxeShop" end
			end
		end
	end
	if player:GetAttribute("LocalFarmBarleyGuide")~=(buyingBarley==true) then
		player:SetAttribute("LocalFarmBarleyGuide",buyingBarley==true)
	end
	coachOptionalLesson(chosenGoal,phase,visible,goal,shop)
	return goal,shop
end

local lastGoal,lastPosition
while task.wait(.4) do
	updateCoins()
	updateCompletion()
	local owned=coinShown or completion.Gui.Enabled or retryCard.Gui.Enabled
	if owned~=modalOwned then
		modalOwned=owned
		player:SetAttribute("LocalTutorialActive",owned)
	end
	local step=player:GetAttribute("FarmTutorial")
	local guiding=step~=nil and guided[step]==true and not player:GetAttribute("FarmTutorialGoal") and not blocked()
	local own=farm()
	showPlotPrices(own)
	local shop=step==Tutorial.Buy and "PickaxeShop" or step==Tutorial.Sell and "SellShop"
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local goal
	if guiding then
		if shop then
			goal=Route.ShopPad(world,shop)
		elseif own and root then
			goal=tutorialPlot(own,step,root.Position)
		end
	end
	local newGoal,newShop=nextGoal(own,root)
	if newShop then goal,shop=Route.ShopPad(world,newShop),newShop
	elseif newGoal then goal=newGoal end
	if not goal or not root then
		if lastGoal then Trail.Render(folder,world,{});lastGoal=nil end
	elseif goal~=lastGoal or not lastPosition or (root.Position-lastPosition).Magnitude>=6 then
		lastGoal,lastPosition=goal,root.Position
		local path=Pathfinding:CreatePath({AgentCanJump=false,AgentRadius=1.5})
		local ok=pcall(path.ComputeAsync,path,root.Position,goal.Position)
		local points={root.Position}
		if ok and path.Status==Enum.PathStatus.Success then
			for _,point in path:GetWaypoints() do table.insert(points,point.Position) end
		elseif not shop then
			table.insert(points,goal.Position)
		else
			lastGoal=nil
		end
		path:Destroy()
		Trail.Render(folder,world,points)
	end
end
