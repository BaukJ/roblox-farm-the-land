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

local farmerButton=UI.Button(gui,"Farmer",UDim2.fromOffset(108,44),UDim2.new(1,-144,1,-220))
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
UI.TouchActionAroundJump(Actions,"AssignFarmer",180,98,false)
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
		UI.TouchActionAroundJump(Actions,"AssignFarmer",180,98,not desktopInput and farmerAvailable)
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
local showCelebration,makeRoom,celebrated=false,false,false
local claimAfter=0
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
local completion
completion=TutorialCard.Create(player.PlayerGui,"FarmTutorialComplete",function()
	if (player:GetAttribute("FarmTutorialCoins") or 0)>0 then return end
	if player:GetAttribute("FarmTutorialReward") then
		if bagFull() then
			makeRoom=true
			showCelebration=false
			completion.Gui.Enabled=false
		elseif os.clock()>=claimAfter then
			claimAfter=os.clock()+1
			Shared.ShopRequest:FireServer("FarmTutorialClaim")
		end
	else
		Shared.ShopRequest:FireServer("FarmTutorialDismiss")
	end
end,nil,"Finish")
completion.Title.Text="Wheat tutorial complete!"
completion.Title.Font=Enum.Font.GothamBold
completion.Title.TextColor3=Color3.fromRGB(255,222,151)
completion.Message.Visible=false
local card=completion.Card
local function panel(parent,name,color,x,y,w,h,radius)
	local f=Instance.new("Frame")
	f.Name=name;f.BackgroundColor3=Color3.fromHex(color);f.BorderSizePixel=0
	f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(w,h);f.Parent=parent
	if radius then Instance.new("UICorner",f).CornerRadius=UDim.new(0,radius) end
	return f
end
local art=panel(card,"Harvest illustration","81BFC4",24,54,412,94,10)
art.ClipsDescendants=true
local function shape(name,color,x,y,w,h,r,angle)
	local f=panel(art,name,color,x,y,w,h,r)
	f.Rotation=angle or 0
	return f
end
shape("Sun","FBE09B",325,8,32,32,16)
shape("Distant hills","88A966",-28,46,280,70,35)
shape("Near hills","628B55",170,48,290,65,32)
shape("Field","A57948",-8,70,430,36,8)
for i=1,12 do shape("Field rows","D7A562",i*35-20,79,3,30,2,(i-6)*3) end
for i=1,6 do
	local x=28+i*13
	local y=26+(i%2)*8
	shape("Wheat stem","668448",x,y+11,3,40,2)
	shape("Wheat head","F3C86D",x-3,y,9,19,5)
	for j=1,3 do shape("Grain","FFE09A",x+(j%2==0 and 1 or -5),y+12-j*4,5,8,3,j%2==0 and 25 or -25) end
end
local rows={
	{"Plant again","Save some grain to plant your next crop."},
	{"Water your crops","Use your Watering Can to help crops grow faster."},
}
for i,row in rows do
	local y=156+(i-1)*44
	local title=UI.Text(card,row[1],UDim2.new(1,-48,0,20),UDim2.fromOffset(24,y),16)
	title.TextXAlignment=Enum.TextXAlignment.Left;title.Font=Enum.Font.GothamBold
	local detail=UI.Text(card,row[2],UDim2.new(1,-48,0,22),UDim2.fromOffset(24,y+20),14)
	detail.TextXAlignment=Enum.TextXAlignment.Left;detail.TextColor3=Color3.fromHex("D2DFD8")
end
local note=UI.Text(card,"",UDim2.new(1,-48,0,22),UDim2.fromOffset(24,246),15)
note.TextColor3=Color3.fromHex("F7D58B")
local barleyGoal=UI.Button(card,"",UDim2.fromOffset(200,48),UDim2.fromOffset(24,273),function() chooseGoal("Barley") end)
barleyGoal.Name="TryBarley"
barleyGoal.BackgroundColor3=Color3.fromHex("486D47")
local plotGoal=UI.Button(card,"",UDim2.fromOffset(200,48),UDim2.fromOffset(236,273),function() chooseGoal("Plot") end)
plotGoal.Name="ExpandFarm"
plotGoal.BackgroundColor3=Color3.fromHex("486D47")
local claimButton=card.Continue
completion.BindLayout(function()
	local viewport=completion.Gui.AbsoluteSize
	card.Size=UDim2.fromOffset(460,380);card.Position=UDim2.fromScale(.5,.5)
	completion.Title.Position=UDim2.fromOffset(24,8)
	completion.Title.Size=UDim2.new(1,-48,0,42);completion.Title.TextSize=26
	claimButton.Position=UDim2.fromOffset(24,332);claimButton.Size=UDim2.new(1,-48,0,40)
	claimButton.TextSize=18
	local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card)
	scale.Scale=math.max(.1,math.min(1,(viewport.X-24)/460,(viewport.Y-24)/380))
end)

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

local function updateCompletion()
	local pending=player:GetAttribute("ProfileReady") and player:GetAttribute("FarmTutorialCompletion")
	if not pending then
		makeRoom,celebrated,showCelebration=false,false,false
	elseif not tutorialBlocked() and (not makeRoom or not bagFull()) then
		showCelebration=true
		makeRoom=false
		if not celebrated and (player:GetAttribute("FarmTutorialCoins") or 0)==0 then
			celebrated=true;fanfare()
		end
	else
		showCelebration=false
	end
	local reward=player:GetAttribute("FarmTutorialReward")
	local ready=(player:GetAttribute("FarmTutorialCoins") or 0)==0
	local plotPrice=player:GetAttribute("FarmPlotPrice")
	local barleyDone=player:GetAttribute("FarmTutorialBarleyDone")
	local plotDone=player:GetAttribute("FarmTutorialPlotDone")
	completion.Title.Text=barleyDone and plotDone and "Tutorial complete!" or "Wheat tutorial complete!"
	local resumedBarley=player:GetAttribute("FarmTutorialBarleyPhase")~="Buy"
	local resumedPlot=player:GetAttribute("FarmTutorialPlotPhase")~="Buy"
	barleyGoal.Visible=ready and not reward and not barleyDone
	plotGoal.Visible=ready and not reward and (plotPrice~=nil or resumedPlot) and not plotDone
	barleyGoal.Position=UDim2.fromOffset(plotGoal.Visible and 24 or 130,273)
	plotGoal.Position=UDim2.fromOffset(barleyGoal.Visible and 236 or 130,273)
	barleyGoal.Text=resumedBarley and "Continue with Barley" or "Grow Barley\n"..Catalog.FormatCoins(barleyPrice()).." coins"
	plotGoal.Text=resumedPlot and "Continue expanding" or (plotPrice and "Expand your farm\n"..Catalog.FormatCoins(plotPrice).." coins" or "")
	note.Text=(barleyGoal.Visible or plotGoal.Visible) and "Choose your next goal" or (reward and bagFull() and "Free one Bag space for your Watering Can." or "")
	claimButton.Text=reward and (bagFull() and "Make room" or "Claim Watering Can") or "Finish"
	claimButton.Active=ready
	completion.Gui.Enabled=showCelebration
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
coinCard.BindLayout(function()
	local short=coinCard.Gui.AbsoluteSize.Y<450
	local diameter=short and 45 or 64
	coinEmblem.Size=UDim2.fromOffset(diameter,diameter)
	coinEmblem.Position=UDim2.new(.5,0,0,short and 52 or 66)
	coinCard.Message.Position=UDim2.fromOffset(24,short and 101 or 137)
	coinCard.Message.Size=UDim2.new(1,-48,0,short and 57 or 65)
end)

coinCard.Gui.DisplayOrder=125
local function updateCoins()
	local amount=player:GetAttribute("ProfileReady") and player:GetAttribute("FarmTutorialCoins") or 0
	coinShown=amount~=nil and amount>0 and not tutorialBlocked()
	local prize=player:GetAttribute("FarmTutorialGoalPrize")
	coinCard.Title.Text=prize and "Congratulations!" or "Coin reward"
	coinCard.Message.Text="+"..tostring(amount or 0).." coins"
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
local cancelGoal=UI.Button(goalPanel,"×",UDim2.fromOffset(40,40),UDim2.new(1,-44,0,4),function()
	Shared.ShopRequest:FireServer("FarmTutorialCancelGoal")
end)
cancelGoal.Name="DismissGoal"
cancelGoal.TextSize=22

local function nextGoal(own,root)
	local shop,goal,buyingBarley
	local chosenGoal=player:GetAttribute("ProfileReady") and player:GetAttribute("FarmTutorialGoal") or nil
	local visible=chosenGoal~=nil and not blocked()
	goalGui.Enabled=visible
	if chosenGoal then
		local phase=player:GetAttribute("FarmTutorialGoalPhase")
		local cash=player.leaderstats.Cash.Value
		if phase=="Harvest" then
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
	return goal,shop
end

local lastGoal,lastPosition
while task.wait(.4) do
	updateCoins()
	updateCompletion()
	local owned=coinShown or showCelebration
	if owned~=modalOwned then
		modalOwned=owned
		player:SetAttribute("LocalTutorialActive",owned)
	end
	local step=player:GetAttribute("FarmTutorial")
	local guiding=step~=nil and guided[step]==true and not blocked()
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
