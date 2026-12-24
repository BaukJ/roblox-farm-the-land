local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local player = Players.LocalPlayer
local remotes = game.ReplicatedStorage.Mining
local Config = require(remotes.Config)
local Progression = require(remotes.Progression)
local UI=require(remotes.UI)
local Rules=require(remotes.Rules)
local SwingTiming=require(remotes.SwingTiming)
local Snowball=require(remotes.SnowballModel)
local focused=true
local autoTarget,nextAuto=nil,0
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
local target, animation
local passages=player:WaitForChild("Shortcuts")
local function targetName(wall)
 return wall:GetAttribute("SpiderTarget") and "Black spider" or wall:GetAttribute("OreType") or "Cracked passage"
end
local held = false
local nextToolUse=0
local toolActions={
 SnowballTool={Stack="Snowballs",Title="Throw"},
 SpannerTool={Stack="SpannerUses",Title="Repair"},
 TorchTool={Stack="Torches",Title="Place torch",Request="UseTorch"},
 HotChocolateTool={Stack="HotChocolates",Title="Drink",Request="UseHotChocolate"},
 EnergyDrinkTool={Stack="EnergyDrinks",Title="Drink",Request="UseEnergyDrink"},
 TeleportCrystalTool={Stack="TeleportCrystals",Title="Teleport",Request="UseTeleportCrystal"},
 BreadTool={Stack="Bread",Title="Eat",Request="UseBread"},
 CakeTool={Stack="Cake",Title="Eat",Request="UseCake"},
 EnergyFudgeTool={Stack="EnergyFudge",Title="Eat",Request="UseEnergyFudge"},
 SuperBoostTool={Stack="SuperBoosts",Title="Eat",Request="UseSuperBoost"},
}
local macheteAction={Title="Clear",Request="FarmCropClear",Stack="MacheteUses",ClearingKind="Machete"}
local axeAction={Title="Clear",Request="FarmCropClear",Stack="AxeUses",ClearingKind="Axe"}
toolActions.MacheteTool=macheteAction
toolActions.AxeTool=axeAction
local function actionFor(tool)
 if not tool then return end
 for attribute,action in toolActions do if tool:GetAttribute(attribute)==true then return action end end
end
local FarmPlots=Config.FarmMode and require(remotes.FarmPlots)
local FarmCatalog=Config.FarmMode and require(remotes.FarmCatalog)
local FarmTutorial=Config.FarmMode and require(remotes.FarmTutorial)
local plantAction={Title="Plant",Request="FarmPlant"}
local harvestAction={Title="Harvest",Request="FarmHarvest"}
local waterAction={Title="Water",Request="FarmWater"}
local buyPlotAction={Title="Buy plot",Request="FarmPlot"}
local clearAction={Title="Clear",Request="FarmClear"}
local function clearingAction(tool)
 local key=tool and tool:GetAttribute("FarmClearingTool")
 local definition=key and Config.FarmClearingTools[key]
 return definition and (definition.Kind=="Axe" and axeAction or macheteAction)
end
local function canClearCrop(tile,farm,action)
 local anchor=FarmPlots.CropAnchor(tile,farm)
 local category=anchor and anchor:GetAttribute("FarmCropCategory")
 if not category then return false end
 if action==axeAction then return category=="Saplings" end
 return category=="Grains" or category=="Bushes"
end
local selectedFarmAction,nextFarmAction=nil,0
local farmHoldInput,rowPhase
local queuedFarmTargets,farmTargetQueue={},{}
local farmButton,itemButton
local function clearFarmTargets()
 table.clear(queuedFarmTargets);table.clear(farmTargetQueue)
end
local function isFarmAction(action)
	return action==plantAction or action==harvestAction or action==waterAction or action==buyPlotAction or action==clearAction or action==macheteAction or action==axeAction
end
local function repeatableFarmWork(action)
 return action==plantAction or action==harvestAction or action==waterAction
end
local function endFarmAction(input)
 if input and farmHoldInput and input~=farmHoldInput then return end
 if rowPhase then
  rowPhase=nil
  remotes.ShopRequest:FireServer("FarmTutorialHold",false)
 end
 selectedFarmAction=nil
 farmHoldInput=nil
 nextFarmAction=0
 clearFarmTargets()
end
local rockModels,rockFarm={},nil
local function trackRocks(farm)
 if rockFarm==farm then return end
 rockFarm=farm;table.clear(rockModels)
 if not farm then return end
 local function add(model) if model:GetAttribute("FarmRockKey") then rockModels[model]=true end end
 for _,model in farm:GetChildren() do add(model) end
 farm.ChildAdded:Connect(add)
 farm.ChildRemoved:Connect(function(model) rockModels[model]=nil end)
end
local function rockOwned(model,farm)
	for id in string.gmatch(model:GetAttribute("FarmRockCells") or "","%d+") do
		local square=farm:FindFirstChild("Plot "..id)
		if not square or not square:GetAttribute("FarmOwned") then return false end
	end
	return model:GetAttribute("FarmRockKey")~=nil
end
local function clearableRock(character,farm,key)
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not root or not farm then return end
	trackRocks(farm)
	local nearest=3.2
	local found
	for model in rockModels do
		if (key==nil or model:GetAttribute("FarmRockKey")==key) and rockOwned(model,farm) then
			local anchor=model.PrimaryPart
			if anchor then
				local flat=Vector3.new(root.Position.X-anchor.Position.X,0,root.Position.Z-anchor.Position.Z).Magnitude-(model:GetAttribute("FarmRockRadius") or 4)
				if flat<=nearest and math.abs(root.Position.Y-anchor.Position.Y)<=14 then found,nearest=model,flat end
			end
		end
	end
	return found
end
local function canPlantOnTile(tile,farm)
	return tile and tile:GetAttribute("FarmOwned") and not tile:GetAttribute("PlantOccupied")
		and not tile:GetAttribute("CropAnchor") and not FarmPlots.CropAnchor(tile,farm)
		and not tile:GetAttribute("FarmRock")
end
local function farmTutorialState()
	local phase=player:GetAttribute("FarmTutorialGoalPhase")
	return {
		Tutorial=player:GetAttribute("FarmTutorial") or FarmTutorial.Complete,
		TutorialGoal=player:GetAttribute("FarmTutorialGoal"),
		TutorialPlotPhase=phase,TutorialBarleyPhase=phase,
		TutorialPlotGrain=player:GetAttribute("FarmTutorialPlotGrain"),
		TutorialAdvancedFarmingProgress=player:GetAttribute("FarmTutorialAdvancedFarmingProgress"),
	}
end
local function isTutorialTile(state,tile)
	return state.TutorialGoal~="AdvancedFarming" or tile and tile:GetAttribute("PlotId")==FarmPlots.FirstRowTile(FarmTutorial.AdvancedColumn(state))
end
local function canHarvestForTutorial(state,tile,farm)
	local anchor=FarmPlots.CropAnchor(tile,farm)
	return anchor and isTutorialTile(state,anchor) and FarmTutorial.CanHarvest(state,anchor:GetAttribute("FarmCropName"),anchor:GetAttribute("GrainPlanted"))
end
local function canPlantForTutorial(state,tool,tile)
	local crop,kind=FarmCatalog.Plantable(tool and tool:GetAttribute("FarmPlantable"))
	return crop and isTutorialTile(state,tile) and FarmTutorial.CanPlant(state,kind,crop.Id,crop.Category=="Grains" and not crop.Candy)
end
local function farmAction(character,tool)
 local slot=player:GetAttribute("FarmSlot")
 local map=workspace:FindFirstChild(Config.WorldName)
 local farms=map and map:FindFirstChild("Farms")
 local farm=slot and farms and farms:FindFirstChild(slot)
 local tile=FarmPlots.StandingTile(character,farm)
 local tutorial=farmTutorialState()
 if tutorial.TutorialGoal=="AdvancedFarming" then
  local phase=FarmTutorial.GoalPhase(tutorial)
  if rowPhase then return selectedFarmAction end
  local nextColumn=FarmTutorial.AdvancedColumn(tutorial)
  if not nextColumn or not tile then return end
  -- Players may still be standing on the tile they just finished when they retry.
  local id=tile:GetAttribute("PlotId")
  local done=tutorial.TutorialAdvancedFarmingProgress%FarmTutorial.AdvancedRowSize
  local previous=FarmTutorial.RowColumn(phase,done-1)
  local atPrevious=previous and id==FarmPlots.FirstRowTile(previous)
  if not atPrevious and id~=FarmPlots.FirstRowTile(nextColumn) then return end
  if phase=="Plant" and tool and tool:GetAttribute("FarmPlantable")=="Seed:Wheat" then return plantAction end
  if phase=="Harvest" and (atPrevious or FarmPlots.HarvestReady(tile,farm,workspace:GetServerTimeNow())) then return harvestAction end
  return
 end
 if tile and tile:GetAttribute("FarmBuyable") then return buyPlotAction end
 local now=workspace:GetServerTimeNow()
 if FarmPlots.HarvestReady(tile,farm,now) and canHarvestForTutorial(tutorial,tile,farm) then return harvestAction end
 -- Beside a rock whose squares are all bought: clear it for Gems.
	local rock=clearableRock(character,farm)
 if rock then
  clearAction.Cost=rock:GetAttribute("FarmRockCost")
  return clearAction
 end
 if canPlantOnTile(tile,farm) and canPlantForTutorial(tutorial,tool,tile) then return plantAction end
end
local function heldFarmItemAction(character,tool)
 if not FarmPlots or not tool then return end
 local slot=player:GetAttribute("FarmSlot")
 local map=workspace:FindFirstChild(Config.WorldName)
 local farms=map and map:FindFirstChild("Farms")
 local farm=slot and farms and farms:FindFirstChild(slot)
 local tile=FarmPlots.StandingTile(character,farm)
 local tutorial=farmTutorialState()
 if tutorial.Tutorial~=FarmTutorial.Complete or tutorial.TutorialGoal then return end
 local clearing=clearingAction(tool)
 if clearing and canClearCrop(tile,farm,clearing) then return clearing end
 if tool:GetAttribute("WateringCanTool") and FarmPlots.WaterTarget(tile,farm,workspace:GetServerTimeNow()) then return waterAction end
end
local function farmActionTarget(action,character,tool,plotId)
 if not FarmPlots then return false end
 if not player:GetAttribute("ProfileReady") or player:GetAttribute("Teleporting") or player:GetAttribute("LocalShopActive")
  or player:GetAttribute("LocalMerchantActive") or player:GetAttribute("LocalDailyActive") or player:GetAttribute("LocalGiftActive")
  or player:GetAttribute("LocalSantaActive") or player:GetAttribute("LocalSettingsActive") or player:GetAttribute("LocalLevelActive")
  or player:GetAttribute("LocalTutorialActive") or player:GetAttribute("LocalDebugEnabled") then return false end
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not humanoid or humanoid.Health<=0 then return false end
 local slot=player:GetAttribute("FarmSlot")
 local map=workspace:FindFirstChild(Config.WorldName)
 local farms=map and map:FindFirstChild("Farms")
 local farm=slot and farms and farms:FindFirstChild(slot)
	if action==clearAction then
		local key=plotId
		if key==nil then return clearableRock(character,farm)~=nil end
		return clearableRock(character,farm,key)~=nil
	end
	local tile
	if plotId~=nil then tile=type(plotId)=="number" and farm and farm:FindFirstChild("Plot "..plotId)
	else tile=FarmPlots.StandingTile(character,farm) end
	if not tile then return false end
 if plotId~=nil and not FarmPlots.ActionTile(character,farm,plotId) then
  local _,standingAnchor=FarmPlots.CropAnchor(FarmPlots.StandingTile(character,farm),farm)
  if action==plantAction or action==buyPlotAction or standingAnchor~=plotId then return false end
 end
	local tutorial=farmTutorialState()
	if action==macheteAction or action==axeAction then
		return tutorial.Tutorial==FarmTutorial.Complete and not FarmTutorial.BlocksFarmWork(tutorial) and canClearCrop(tile,farm,action)
	end
 local now=workspace:GetServerTimeNow()
 if action==harvestAction then return FarmPlots.HarvestReady(tile,farm,now) and canHarvestForTutorial(tutorial,tile,farm) end
 if action==waterAction then
  return tutorial.Tutorial==FarmTutorial.Complete and not FarmTutorial.BlocksFarmWork(tutorial)
   and tool and tool:GetAttribute("WateringCanTool") and FarmPlots.WaterTarget(tile,farm,now)~=nil
 end
 if action==plantAction then
  return canPlantOnTile(tile,farm) and canPlantForTutorial(tutorial,tool,tile)
 end
 if action==buyPlotAction then return tile:GetAttribute("FarmBuyable")==true end
 return false
end
local function currentFarmTargetId(action,character,tool)
 local slot=player:GetAttribute("FarmSlot")
 local map=workspace:FindFirstChild(Config.WorldName)
 local farms=map and map:FindFirstChild("Farms")
 local farm=slot and farms and farms:FindFirstChild(slot)
 local tile=FarmPlots.StandingTile(character,farm)
	if action==clearAction then
		local rock=clearableRock(character,farm)
		if rock then return rock:GetAttribute("FarmRockKey"),rock.PrimaryPart end
	end
	if not tile or not farmActionTarget(action,character,tool) then return end
 local id=tile:GetAttribute("PlotId")
 if action==harvestAction or action==waterAction or action==macheteAction or action==axeAction then
  local anchor,anchorId=FarmPlots.CropAnchor(tile,farm)
  id=anchorId or id
  tile=anchor or tile
 end
 local plantingCrop=action==plantAction and FarmCatalog.Plantable(tool:GetAttribute("FarmPlantable")) or nil
 return id,tile,plantingCrop
end
local plotFlashTime=TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local function pulseFootprint(anchor,id,plantingCrop)
 local category=plantingCrop and plantingCrop.Category or anchor:GetAttribute("FarmCropCategory")
 local size=plantingCrop and plantingCrop.Footprint
 if not plantingCrop then size=anchor:GetAttribute("FarmFootprint") end
 local footprint=FarmPlots.Footprint(id,category,size) or {id}
 local farm=anchor.Parent
 local pulse=Instance.new("Folder")
 pulse.Name="FarmActionPulse"
 for _,plotId in footprint do
  local tile=farm:FindFirstChild("Plot "..plotId)
  if not tile then continue end
  local surface=tile:FindFirstChild("PlotSurface") or tile
  local tint=Instance.new("Part")
  tint.Name=tile.Name
  tint.Anchored=true;tint.CanCollide=false;tint.CanTouch=false;tint.CanQuery=false;tint.CastShadow=false
  tint.Material=Enum.Material.Neon;tint.Color=UI.Colors.Text;tint.Transparency=.68
  tint.Size=Vector3.new(tile.Size.X,.025,tile.Size.Z)
  local top=surface.Position.Y+surface.Size.Y/2+.05
  tint.CFrame=tile.CFrame+Vector3.yAxis*(top-tile.Position.Y)
  tint.Parent=pulse
 end
 pulse.Parent=anchor
 for _,tint in pulse:GetChildren() do TweenService:Create(tint,plotFlashTime,{Transparency=1}):Play() end
 Debris:AddItem(pulse,plotFlashTime.Time)
end
local function showFarmIntent(part,plantingCrop)
 local keyboard=Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
 local item=selectedFarmAction==waterAction or selectedFarmAction==macheteAction or selectedFarmAction==axeAction
 UI.FlashButton(keyboard and (item and itemButton or farmButton) or ContextActionService:GetButton(item and "FarmItemUse" or "MineOre"))
 if not part or not part:IsDescendantOf(workspace) then return end
 -- A brief target cue acknowledges the action. Server FX show the result.
 local plotId=part:GetAttribute("PlotId")
 if plotId then
  pulseFootprint(part,plotId,plantingCrop)
  return
 end
 local pulse=Instance.new("Highlight")
 pulse.Name="FarmActionPulse";pulse.Adornee=part;pulse.DepthMode=Enum.HighlightDepthMode.Occluded
 pulse.FillColor=UI.Colors.Text;pulse.OutlineColor=UI.Colors.Text
 pulse.FillTransparency=.83;pulse.OutlineTransparency=.28
 pulse.Parent=part
 TweenService:Create(pulse,plotFlashTime,{FillTransparency=1,OutlineTransparency=1}):Play()
 Debris:AddItem(pulse,plotFlashTime.Time)
end
local function sendHeldFarmTarget(queued)
 local now=os.clock()
 if queued.Target then
  showFarmIntent(queued.Target,queued.Crop)
  queued.Target=nil
  queued.Crop=nil
 end
 queued.SentAt=now
 nextFarmAction=now+(repeatableFarmWork(selectedFarmAction) and .09 or .21)
 remotes.ShopRequest:FireServer(selectedFarmAction.Request,queued.Id)
end
local function followRow(character)
 local map=workspace:FindFirstChild(Config.WorldName)
 local farms=map and map:FindFirstChild("Farms")
 local slot=player:GetAttribute("FarmSlot")
 local farm=slot and farms and farms:FindFirstChild(slot)
 local tile=FarmPlots.StandingTile(character,farm)
 if not tile then return end
 local id=tile:GetAttribute("PlotId")
 local column=FarmTutorial.HeldColumn(farmTutorialState(),rowPhase)
 if not column or id~=FarmPlots.FirstRowTile(column) then return end
 remotes.ShopRequest:FireServer("FarmTutorialRowTile",id)
 nextFarmAction=os.clock()+.09
end

local function beginFarmAction(action,input)
 if rowPhase or player:GetAttribute("LocalCancelFarmRow") then return true end
 if not isFarmAction(action) then return false end
 selectedFarmAction=action
 farmHoldInput=input
 nextFarmAction=0
 clearFarmTargets()
 local character=player.Character
 if player:GetAttribute("FarmTutorialGoal")=="AdvancedFarming" and (action==plantAction or action==harvestAction) then
  rowPhase=action==plantAction and "Plant" or "Harvest"
  remotes.ShopRequest:FireServer("FarmTutorialHold",rowPhase)
  followRow(character)
  return true
 end
 local tool=character and character:FindFirstChildOfClass("Tool")
 local targetId,part,crop=currentFarmTargetId(action,character,tool)
 if targetId~=nil then
  local queued={Id=targetId,Target=part,Crop=crop}
  queuedFarmTargets[targetId]=queued
  sendHeldFarmTarget(queued)
 end
 return true
end
local function equippedAction()
 local character=player.Character
 local tool=character and character:FindFirstChildOfClass("Tool")
 local farming=FarmPlots and farmAction(character,tool)
 if farming then return farming end
 if FarmPlots then return nil end
 local action=actionFor(tool)
 if action and (player:GetAttribute(action.Stack) or 0)>0 then return action end
end
local function equippedItemAction()
 local character=player.Character
 local tool=character and character:FindFirstChildOfClass("Tool")
 local farming=heldFarmItemAction(character,tool)
 if farming then return farming end
 local action=actionFor(tool)
 if action and not isFarmAction(action) and (player:GetAttribute(action.Stack) or 0)>0 then return action end
end
local function availableAction(item)
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if humanoid and humanoid.Health>0 and player:GetAttribute("ProfileReady") and not player:GetAttribute("Teleporting") and not player:GetAttribute("LocalShopActive") and not player:GetAttribute("LocalMerchantActive") and not player:GetAttribute("LocalDailyActive") and not player:GetAttribute("LocalGiftActive") and not player:GetAttribute("LocalSantaActive") and not player:GetAttribute("LocalSettingsActive") and not player:GetAttribute("LocalLevelActive") and not player:GetAttribute("LocalTutorialActive") and (not Config.FarmMode or not player:GetAttribute("LocalDebugEnabled")) then
  if item then return equippedItemAction() end
  return equippedAction()
 end
end
local function useEquippedAction(item)
 local action=availableAction(item)
 if not action or Input:GetFocusedTextBox() or os.clock()<nextToolUse then return end
 if FarmPlots and isFarmAction(action) then
  local character=player.Character
  local tool=character and character:FindFirstChildOfClass("Tool")
  local targetId,part,crop=currentFarmTargetId(action,character,tool)
  if targetId~=nil then
   showFarmIntent(part,crop)
   remotes.ShopRequest:FireServer(action.Request,targetId)
  end
  return
 end
 nextToolUse=os.clock()+.35
 if action==toolActions.EnergyFudgeTool then
  UI.FlashButton(Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse and (itemButton or farmButton) or ContextActionService:GetButton(Config.FarmMode and "FarmItemUse" or "MineOre"))
 end
 if action==toolActions.SnowballTool then
  remotes.MiningRequest:FireServer("ThrowSnowball")
  return
 end
 if action==toolActions.SpannerTool then
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local map=workspace:FindFirstChild("MiningValley");local pads=map and map:FindFirstChild("MinerSpots")
  local nearest,range=nil,Config.SpotRange
  if root and pads then for _,record in player.Placements:GetChildren() do
   local pad=pads:FindFirstChild(record.Name);local d
   if pad then
    local point=pad.CFrame:PointToObjectSpace(root.Position);local half=pad.Size/2
    d=(point-Vector3.new(math.clamp(point.X,-half.X,half.X),math.clamp(point.Y,-half.Y,half.Y),math.clamp(point.Z,-half.Z,half.Z))).Magnitude
   end
   if d and d<=range then nearest=record.Name;range=d end
  end end
  if nearest then remotes.GameRequest:FireServer("RepairMiner",nearest) else
   local interface=player.PlayerGui:FindFirstChild("GameInterface");local toast=interface and interface:FindFirstChild("LocalToast");if toast then toast:Fire("Move closer to your miner to repair it.") end
  end
  return
 end
 remotes.ShopRequest:FireServer(action.Request)
end
local activations={}
-- The orb only teleports from its own button (or E), never from a stray click.
local buttonOnly={TeleportCrystalTool=true}
local function trackTool(tool)
 if not tool:IsA("Tool") or not actionFor(tool) or activations[tool] then return end
 for attribute in buttonOnly do if tool:GetAttribute(attribute)==true then return end end
 activations[tool]=tool.Activated:Connect(function()
  if availableAction(true)==actionFor(tool) then useEquippedAction(true) end
 end)
 tool.Destroying:Connect(function() activations[tool]:Disconnect();activations[tool]=nil end)
end
local function trackCharacter(character)
 character.ChildAdded:Connect(trackTool)
 for _,tool in character:GetChildren() do trackTool(tool) end
end
player.CharacterAdded:Connect(trackCharacter)
if player.Character then trackCharacter(player.Character) end
local function stopAnimation()
	if animation and animation.Joint and animation.Joint.Parent then animation.Joint.C1 = animation.Rest end
	animation = nil
end
local function stop()
 autoTarget=nil;nextAuto=os.clock()+.25
	held = false
	remotes.MiningRequest:FireServer("Stop")
	stopAnimation()
end
local function distance(root, wall)
 if wall:GetAttribute("SnowMound") then return (root.Position-Snowball.Surface(wall,root.Position)).Magnitude end
	local p = wall.CFrame:PointToObjectSpace(root.Position)
	local half = wall.Size/2
	return (p-Vector3.new(math.clamp(p.X,-half.X,half.X),math.clamp(p.Y,-half.Y,half.Y),math.clamp(p.Z,-half.Z,half.Z))).Magnitude
end
remotes.MiningCycle.OnClientEvent:Connect(function(action, deadline, duration, automatic)
 if action=="Hit" then
  -- Auto swings keep their phase across hit receipts and successive server cycles.
  if animation and not animation.Timing.Automatic then stopAnimation() end
  return
 end
 if action=="Stop" then stopAnimation();autoTarget=nil;nextAuto=os.clock()+.3;return end
 if action~="Start" then return end
 local tool=player.Character and player.Character:FindFirstChildOfClass("Tool")
 local timing=SwingTiming.Start(animation and animation.Tool==tool and animation.Timing,deadline,duration,automatic,os.clock())
 if not timing then return end
 if not animation or animation.Tool~=tool or not timing.Automatic then stopAnimation();animation={Tool=tool} end
 animation.Timing=timing
end)
local function autoEligible(wall,level,pick)
 if not pick or level<pick.RequiredLevel or wall:GetAttribute("OreRemaining")==0 then return false end
 local itemId=player:GetAttribute("EquippedPickaxeItem")
 local items=player:FindFirstChild("Pickaxes");local item=items and itemId and items:FindFirstChild(itemId)
 local ore=Config.Ores[wall:GetAttribute("SnowMound") and "Copper" or wall:GetAttribute("OreType")]
 local spider=wall:GetAttribute("SpiderTarget") and (wall:GetAttribute("Legs") or 0)>0
 local wallStrength=wall:GetAttribute("RequiredStrength")
 local required=Rules.PassagePickaxe(wallStrength)
 local strength=spider and 1 or required and required.Strength or ore and ore.Strength
 return item and (item:GetAttribute("Durability") or 0)>0 and strength and pick.Strength>=strength and (player:GetAttribute("Energy") or 0)>=(pick.EnergyCost or pick.Strength)
  and (not wallStrength or required and level>=required.RequiredLevel)
  and (not ore or level>=ore.RequiredLevel and Rules.BagUsed(player)<Progression.Capacity(player))
end
local purchasePriceLabel
local function beginItemAction(input)
 local available=availableAction(true)
 if not available then return false end
 if isFarmAction(available) then return beginFarmAction(available,input) end
 useEquippedAction(true)
 return true
end
if Config.FarmMode then
 farmButton=UI.Button(gui,"",UDim2.fromOffset(44,44),UDim2.new(1,-26,1,-220),nil,true)
 farmButton.Name="FarmActionButton"
 farmButton.AnchorPoint=Vector2.new(1,.5)
 farmButton.Visible=true
 farmButton.TextSize=15
 farmButton.AutoButtonColor=false
 farmButton.Selectable=false
 farmButton:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
 itemButton=UI.Button(gui,"",UDim2.fromOffset(108,44),UDim2.new(1,-26,1,-274),nil,true)
 itemButton.Name="FarmItemButton"
 itemButton.AnchorPoint=Vector2.new(1,.5)
 itemButton.AutoButtonColor=false
 itemButton.Selectable=false
 itemButton.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then beginItemAction(input) end
 end)
 farmButton.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
   local available=availableAction()
   if available==toolActions.EnergyFudgeTool then useEquippedAction()
   else beginFarmAction(available,input) end
  end
 end)
 Input.InputEnded:Connect(function(input)
  local matchingInput=farmHoldInput and input==farmHoldInput
  if farmHoldInput and input.UserInputType==Enum.UserInputType.Touch and farmHoldInput.UserInputType==Enum.UserInputType.Touch and not matchingInput then
   local touchId,heldTouchId
   pcall(function() touchId=input.TouchId;heldTouchId=farmHoldInput.TouchId end)
   if touchId~=nil and heldTouchId~=nil and touchId==heldTouchId then matchingInput=true end
   if not matchingInput and not rowPhase then
     local originButton=selectedFarmAction==waterAction or selectedFarmAction==macheteAction or selectedFarmAction==axeAction
     originButton=originButton and itemButton or farmButton
     originButton=originButton and originButton.Visible and originButton
    if originButton then
     local pos=input.Position;local origin=originButton.AbsolutePosition;local size=originButton.AbsoluteSize
     matchingInput=pos.X>=origin.X-12 and pos.X<=origin.X+size.X+12 and pos.Y>=origin.Y-12 and pos.Y<=origin.Y+size.Y+12
    end
   end
  elseif farmHoldInput and input.UserInputType==Enum.UserInputType.MouseButton1 and farmHoldInput.UserInputType==Enum.UserInputType.MouseButton1 then
   matchingInput=true
  end
  if matchingInput then
   endFarmAction()
  end
 end)
 local purchasePriceGui=Instance.new("ScreenGui")
 purchasePriceGui.Name="FarmPurchasePrice"
 purchasePriceGui.DisplayOrder=42
 purchasePriceGui.IgnoreGuiInset=true
 purchasePriceGui.ResetOnSpawn=false
 purchasePriceGui.Parent=player:WaitForChild("PlayerGui")
 purchasePriceLabel=UI.Text(purchasePriceGui,"",UDim2.fromOffset(160,30),UDim2.new(),15)
 purchasePriceLabel.Name="FarmPurchasePrice"
 purchasePriceLabel.AnchorPoint=Vector2.new(.5,.5)
 purchasePriceLabel.BackgroundTransparency=1
 purchasePriceLabel.Font=Enum.Font.GothamBold
 purchasePriceLabel.TextXAlignment=Enum.TextXAlignment.Center
 purchasePriceLabel.TextYAlignment=Enum.TextYAlignment.Center
 purchasePriceLabel.TextWrapped=false
 purchasePriceLabel.TextStrokeTransparency=1
 purchasePriceLabel.Visible=false
end
local currentActionTitle=Config.FarmMode and "Farm" or "Mine"
local currentTouchActionTitle=Config.FarmMode and "Farm" or "Mine"
local snowAim=RaycastParams.new()
snowAim.FilterType=Enum.RaycastFilterType.Include
RunService.RenderStepped:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local map = workspace:FindFirstChild("MiningValley")
	local automatic=focused and player:GetAttribute("ProfileReady")==true and Progression.Level(player,"AutoMine")>0 and player:GetAttribute("AutoMineEnabled")==true and not Input:GetFocusedTextBox() and not player:GetAttribute("Teleporting")
 local level=automatic and Progression.PlayerLevel(player)
 local tool=character and character:FindFirstChildOfClass("Tool")
 local pick=tool and Config.Pickaxes[tool:GetAttribute("PickaxeId")]
 local pickLocked=automatic and pick and level<pick.RequiredLevel
 local closest, best = nil, Config.MiningRange
 local locked, lockedDistance = nil, Config.MiningRange
	if root and humanoid and humanoid.Health > 0 and map and not equippedAction() and not equippedItemAction() and not player:GetAttribute("LocalShopActive") and not player:GetAttribute("LocalMerchantActive") and not player:GetAttribute("LocalDailyActive") and not player:GetAttribute("LocalGiftActive") and not player:GetAttribute("LocalSantaActive") and not player:GetAttribute("LocalSettingsActive") and not player:GetAttribute("LocalLevelActive") and not player:GetAttribute("LocalTutorialActive") then
		local targets=map:GetChildren();local forest=map:FindFirstChild("Halloween forest");if forest then for _,wall in forest:GetChildren() do table.insert(targets,wall) end end
  local winter=map:FindFirstChild("Christmas valley")
  local mounds=winter and winter:FindFirstChild("Snow mounds")
  local aimedSnow
  if mounds and map:GetAttribute("ChristmasOpen")==true then
   local nearby=false
   for _,mound in mounds:GetChildren() do
    if distance(root,mound)<=Config.MiningRange then table.insert(targets,mound);nearby=true end
   end
   local camera=workspace.CurrentCamera
   if nearby and camera then
    snowAim.FilterDescendantsInstances={mounds}
    local hit=workspace:Raycast(camera.CFrame.Position,camera.CFrame.LookVector*((camera.CFrame.Position-root.Position).Magnitude+Config.MiningRange),snowAim)
    local mound=hit and hit.Instance
    if mound and distance(root,mound)<=Config.MiningRange and (not automatic or autoEligible(mound,level,pick)) then aimedSnow=mound end
   end
  end
		for _,wall in ipairs(targets) do
			if wall:IsA("BasePart") and (wall:GetAttribute("SnowMound") or wall:GetAttribute("OreType") or wall:GetAttribute("SpiderTarget") and (wall:GetAttribute("Legs") or 0)>0) then
				local d = distance(root,wall)
				if d <= best and (not automatic or autoEligible(wall,level,pick)) then closest, best = wall, d end
    if automatic and d<=lockedDistance then
     local ore=Config.Ores[wall:GetAttribute("SnowMound") and "Copper" or wall:GetAttribute("OreType")]
     if pickLocked or ore and level<ore.RequiredLevel then locked,lockedDistance=wall,d end
    end
			end
		end
		local shortcuts=map:FindFirstChild("Shortcuts")
  if shortcuts then for _,wall in ipairs(shortcuts:GetChildren()) do
   if passages:GetAttribute(wall.Name)~=true then
    local d=distance(root,wall)
    if d<=best and (not automatic or autoEligible(wall,level,pick)) then closest,best=wall,d end
    if automatic and d<=lockedDistance then
     local required=Rules.PassagePickaxe(wall:GetAttribute("RequiredStrength"))
     if pickLocked or required and level<required.RequiredLevel then locked,lockedDistance=wall,d end
    end
   end
  end end
		closest=aimedSnow or closest
	end
 local manualTarget=closest or locked
	if held and target ~= manualTarget then stop() end
	target = manualTarget
 if autoTarget and (not automatic or autoTarget~=closest) then stop() end
 if automatic and closest and not held and not autoTarget and os.clock()>=nextAuto then
  autoTarget=closest;nextAuto=os.clock()+.6;remotes.MiningRequest:FireServer("AutoStart",closest)
 elseif autoTarget and not animation and os.clock()>=nextAuto then autoTarget=nil end
 local toolAction=availableAction()
 local actionTitle=toolAction and toolAction.Title or (Config.FarmMode and "" or "Mine")
 local farmActionAvailable=FarmPlots and (toolAction==plantAction or toolAction==harvestAction or toolAction==waterAction)
 local selectedActionAvailable=rowPhase~=nil or selectedFarmAction and farmActionTarget(selectedFarmAction,character,tool)==true
 local selectedItem=selectedFarmAction==waterAction or selectedFarmAction==macheteAction or selectedFarmAction==axeAction
 local itemAction=Config.FarmMode and availableAction(true)
 if itemButton then
  itemButton.Visible=Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse and itemAction~=nil
  itemButton.Text=itemAction and itemAction.Title.." [R]" or ""
  itemButton.BackgroundColor3=selectedItem and selectedActionAvailable and UI.Colors.Accent or UI.Colors.Row
 end
 if farmButton then
  local desktop=Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
  farmButton.Visible=desktop
  local shownAction=selectedFarmAction and not selectedItem and selectedActionAvailable and selectedFarmAction
   or (not selectedFarmAction or selectedItem) and toolAction
  local actionReady=shownAction~=nil
  farmButton.Text=shownAction and shownAction.Title.." [E]" or ""
  farmButton.Size=shownAction and UDim2.fromOffset(108,44) or UDim2.fromOffset(44,44)
  farmButton:FindFirstChildOfClass("UICorner").CornerRadius=shownAction and UDim.new(0,7) or UDim.new(1,0)
  farmButton.BackgroundTransparency=shownAction and 0 or .28
  farmButton.BackgroundColor3=selectedFarmAction and not selectedItem and (selectedActionAvailable and UI.Colors.Accent or Color3.fromRGB(67,73,80)) or actionReady and UI.Colors.Row or Color3.fromRGB(67,73,80)
  farmButton.TextColor3=actionReady and UI.Colors.Text or Color3.fromRGB(165,170,175)
  farmButton.Active=desktop and actionReady==true
  if rowPhase then
   if not toolAction or player:GetAttribute("FarmTutorialGoal")~="AdvancedFarming" or player:GetAttribute("FarmTutorialGoalPhase")~=rowPhase then
    endFarmAction()
   elseif os.clock()>=nextFarmAction then
    followRow(character)
   end
  elseif selectedFarmAction then
   local now=os.clock()
   for plotId in queuedFarmTargets do
    if not farmActionTarget(selectedFarmAction,character,tool,plotId) then queuedFarmTargets[plotId]=nil
    end
   end
   if selectedActionAvailable and #farmTargetQueue<24 then
    local plotId,part,crop=currentFarmTargetId(selectedFarmAction,character,tool)
    if plotId then
     local queued=queuedFarmTargets[plotId]
     if not queued then
      -- The input remote can reach the server before movement into this plot.
      local retryCrossing=selectedFarmAction==plantAction or selectedFarmAction==harvestAction
      queued={Id=plotId,Target=part,Crop=crop,RetryCrossing=retryCrossing}
      queuedFarmTargets[plotId]=queued
      table.insert(farmTargetQueue,queued)
     elseif queued.SentAt and not queued.RetryCrossing and now-queued.SentAt>=.75
      and selectedFarmAction~=buyPlotAction and selectedFarmAction~=clearAction then
      queued.SentAt=nil
      table.insert(farmTargetQueue,queued)
     end
    end
   end
   for _,queued in queuedFarmTargets do
    if queued.RetryCrossing and queued.SentAt and now-queued.SentAt>=.22 and #farmTargetQueue<24 then
     queued.RetryCrossing=nil
     queued.SentAt=nil
     table.insert(farmTargetQueue,queued)
    end
   end
   while now>=nextFarmAction and #farmTargetQueue>0 do
    local queued=table.remove(farmTargetQueue,1)
    local plotId=queued.Id
    if queuedFarmTargets[plotId]==queued then
     sendHeldFarmTarget(queued)
    end
   end
  end
 end
 if purchasePriceLabel then
  local desktop=Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
  local plotPrice=player:GetAttribute("FarmPlotPrice")
  local clearPrice
  if toolAction==clearAction then clearPrice=clearAction.Cost end
  local showPlotPrice=toolAction==buyPlotAction and typeof(plotPrice)=="number"
  local showClearPrice=toolAction==clearAction and typeof(clearPrice)=="number"
  purchasePriceLabel.Visible=showPlotPrice or showClearPrice
  if purchasePriceLabel.Visible then
   if showClearPrice then
    purchasePriceLabel.Text=UI.GemText(tostring(clearPrice),false)
    purchasePriceLabel.TextColor3=UI.Colors.Gems
   else
    purchasePriceLabel.Text="◉ "..FarmCatalog.FormatCoins(plotPrice)
    purchasePriceLabel.TextColor3=Color3.fromRGB(244,198,93)
   end
   purchasePriceLabel:SetAttribute("CoinShortage",false)
   local priceAnchor
   if desktop then priceAnchor=farmButton
   else priceAnchor=ContextActionService:GetButton("MineOre") end
   if priceAnchor and priceAnchor.AbsoluteSize.Y>0 then
    local centre=priceAnchor.AbsolutePosition+priceAnchor.AbsoluteSize/2
    local belowButton=priceAnchor.AbsoluteSize.Y/2+purchasePriceLabel.Size.Y.Offset/2+6
    purchasePriceLabel.Position=UDim2.fromOffset(centre.X,centre.Y+belowButton)
    purchasePriceLabel.ZIndex=1
   else
    purchasePriceLabel.Visible=false
   end
  end
 end
 local touchActionTitle
 if selectedFarmAction and not selectedItem then touchActionTitle=selectedActionAvailable and selectedFarmAction.Title or ""
 else touchActionTitle=farmActionAvailable and toolAction.Title or actionTitle end
 if Config.FarmMode and selectedItem then touchActionTitle=toolAction and toolAction.Title or "" end
 local actionChanged=actionTitle~=currentActionTitle
 if actionChanged then currentActionTitle=actionTitle end
 if Config.FarmMode and currentTouchActionTitle~=touchActionTitle then
  currentTouchActionTitle=touchActionTitle
  ContextActionService:SetTitle("MineOre",touchActionTitle)
 elseif not Config.FarmMode and actionChanged then
  currentTouchActionTitle=actionTitle
  ContextActionService:SetTitle("MineOre",actionTitle)
 end
 local desktopInput=Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
 if Config.FarmMode then
  local itemTouch=ContextActionService:GetButton("FarmItemUse")
  if itemTouch then
   UI.TouchActionAroundJump(ContextActionService,"FarmItemUse",175,98,not desktopInput and itemAction~=nil)
   ContextActionService:SetTitle("FarmItemUse",itemAction and itemAction.Title or "")
  end
  local farmTouch=ContextActionService:GetButton("MineOre")
  if farmTouch then
   UI.TouchActionAroundJump(ContextActionService,"MineOre",135,98,not desktopInput)
  local actionAvailable=selectedFarmAction and selectedActionAvailable or not selectedFarmAction and toolAction~=nil
  local touchTint=actionAvailable and Color3.new(1,1,1) or Color3.fromRGB(150,155,162)
  farmTouch.ImageColor3=touchTint
  local icon=farmTouch:FindFirstChild("ActionIcon")
  if icon and icon:IsA("ImageLabel") then icon.ImageColor3=touchTint end
  local label=farmTouch:FindFirstChild("ActionTitle")
  if label and label:IsA("TextLabel") then label.TextColor3=touchTint end
  end
 else
  UI.TouchAction(ContextActionService,"MineOre",78,134,not desktopInput and (toolAction~=nil or target~=nil),true)
 end
 UI.TutorialGlow(ContextActionService:GetButton("MineOre"),player:GetAttribute("ProfileReady")==true and player:GetAttribute("ChecklistStep")==2 and not toolAction and target~=nil and target:GetAttribute("OreType")=="Clay")
 hint.Visible = player:GetAttribute("LocalDebugEnabled")==true and target ~= nil and target:GetAttribute("RequiredStrength")~=nil
 local showKeyboardHint = not hint.Visible and target~=nil and tool~=nil and tool:GetAttribute("PickaxeId")~=nil
  and Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse and focused and not Input:GetFocusedTextBox()
  and player:GetAttribute("ProfileReady")==true and not player:GetAttribute("Teleporting") and (not automatic or not closest)
 if player:GetAttribute("LocalKeyboardMineHint")~=showKeyboardHint then
  player:SetAttribute("LocalKeyboardMineHint",showKeyboardHint)
 end
	if hint.Visible then
		local mode = Progression.Level(player,"ContinuousMining") > 0 and (Input.TouchEnabled and "Hold Mine to continue" or "Keep holding E to mine") or (Input.TouchEnabled and "Hold Mine for one hit" or "Hold E for one hit • Release, then repeat")
  local hits=passages:GetAttribute(target.Name.."Hits") or 0
		hint.Text = targetName(target) .. " • " .. hits .. " / " .. Config.PassageHits .. " hits\n" .. mode
	end
end)
-- Animate independently from target selection; automatic swings do not depend on input being held.
RunService.PreRender:Connect(function()
 local character=player.Character
 if animation then
		        local tool=animation.Tool
        if tool and tool.Parent~=character then stopAnimation();return end
        if not tool then tool=character and character:FindFirstChildOfClass("Tool");animation.Tool=tool end
        if not tool or not tool:GetAttribute("PickaxeId") then stopAnimation();return end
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
		local progress=SwingTiming.Progress(animation.Timing,os.clock(),workspace:GetServerTimeNow())
		-- One complete forward/back arc per server cycle, regardless of speed upgrades.
		animation.Joint.C1 = animation.Rest * CFrame.Angles(math.rad(-60)*math.sin(math.pi*progress),0,0)
		-- The swing itself communicates mining; no progress popup.
	end
end)
local function action(_, state,input)
	if state == Enum.UserInputState.Begin then
  if Input:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
		local available=availableAction()
		if beginFarmAction(available,input) then return Enum.ContextActionResult.Sink end
		if available then useEquippedAction();return Enum.ContextActionResult.Sink end
		if Input:GetFocusedTextBox() or not target then return Enum.ContextActionResult.Pass end
		if not held then held = true; remotes.MiningRequest:FireServer("Start",target) end
		return Enum.ContextActionResult.Sink
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		if selectedFarmAction then
			if not rowPhase or not farmHoldInput or input==farmHoldInput or state==Enum.UserInputState.Cancel then endFarmAction() end
			return Enum.ContextActionResult.Sink
		end
		if held then stop(); return Enum.ContextActionResult.Sink end
	end
	return Enum.ContextActionResult.Pass
end
ContextActionService:BindAction("MineOre",action,true,Enum.KeyCode.E,Enum.KeyCode.ButtonX)
if Config.FarmMode then
 ContextActionService:BindAction("FarmItemUse",function(_,state)
  if state==Enum.UserInputState.Begin then
   if Input:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
   if beginItemAction(nil) then return Enum.ContextActionResult.Sink end
  elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then
   if selectedFarmAction==waterAction or selectedFarmAction==macheteAction or selectedFarmAction==axeAction then
    endFarmAction();return Enum.ContextActionResult.Sink
   end
  end
  return Enum.ContextActionResult.Pass
 end,true,Enum.KeyCode.R,Enum.KeyCode.ButtonL1)
 ContextActionService:SetTitle("FarmItemUse","")
end
ContextActionService:SetTitle("MineOre",Config.FarmMode and "" or "Mine")
if Config.FarmMode then UI.TouchActionAroundJump(ContextActionService,"MineOre",135,98,false)
else ContextActionService:SetPosition("MineOre",UDim2.fromScale(0.75,0.65)) end
player:GetAttributeChangedSignal("LocalCancelFarmRow"):Connect(function()
 if rowPhase then endFarmAction() end
end)
Input.WindowFocusReleased:Connect(function() focused=false;stop();endFarmAction() end)
Input.WindowFocused:Connect(function() focused=true end)
player.CharacterRemoving:Connect(function() stop();endFarmAction() end)
