local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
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
 SuperBoostTool={Stack="SuperBoosts",Title="Eat",Request="UseSuperBoost"},
}
local function actionFor(tool)
 if not tool then return end
 for attribute,action in toolActions do if tool:GetAttribute(attribute)==true then return action end end
end
local FarmPlots=Config.FarmMode and require(remotes.FarmPlots)
local plantAction={Title="Plant",Request="FarmPlant"}
local harvestAction={Title="Harvest",Request="FarmHarvest"}
local waterAction={Title="Water",Request="FarmWater"}
local buyPlotAction={Title="Buy plot",Request="FarmPlot"}
local clearAction={Title="Clear",Request="FarmClear"}
local selectedFarmAction,nextFarmAction=nil,0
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
local function farmAction(character,tool)
 local slot=player:GetAttribute("FarmSlot")
 local map=workspace:FindFirstChild(Config.WorldName)
 local farms=map and map:FindFirstChild("Farms")
 local farm=slot and farms and farms:FindFirstChild(slot)
 local tile=FarmPlots.StandingTile(character,farm)
 if tile and tile:GetAttribute("FarmBuyable") then return buyPlotAction end
 local now=workspace:GetServerTimeNow()
 if tool and tool:GetAttribute("WateringCanTool") and FarmPlots.WaterTarget(tile,farm,now) then return waterAction end
 if FarmPlots.HarvestReady(tile,farm,now) then return harvestAction end
 -- Beside a rock whose squares are all bought: clear it for Gems.
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local rock
 if root and farm then
  local nearest=3.2
  trackRocks(farm)
  for model in rockModels do
   local anchor=model:GetAttribute("FarmRockKey") and model.PrimaryPart
   if anchor then
    local flat=Vector3.new(root.Position.X-anchor.Position.X,0,root.Position.Z-anchor.Position.Z).Magnitude-(model:GetAttribute("FarmRockRadius") or 4)
    if flat<=nearest and math.abs(root.Position.Y-anchor.Position.Y)<=14 then
     local owned=true
     for id in string.gmatch(model:GetAttribute("FarmRockCells") or "","%d+") do
      local square=farm:FindFirstChild("Plot "..id)
      if not square or not square:GetAttribute("FarmOwned") then owned=false break end
     end
     if owned then rock,nearest=model,flat end
    end
   end
  end
 end
 if rock then
  clearAction.Cost=rock:GetAttribute("FarmRockCost")
  return clearAction
 end
 if tile and tile:GetAttribute("FarmOwned") and tool and tool:GetAttribute("FarmPlantable") then return plantAction end
end
local function equippedAction()
 local character=player.Character
 local tool=character and character:FindFirstChildOfClass("Tool")
 local farming=FarmPlots and farmAction(character,tool)
 if farming then return farming end
 local action=actionFor(tool)
 if action and (player:GetAttribute(action.Stack) or 0)>0 then return action end
end
local function availableAction()
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if humanoid and humanoid.Health>0 and player:GetAttribute("ProfileReady") and not player:GetAttribute("Teleporting") and not player:GetAttribute("LocalShopActive") and not player:GetAttribute("LocalMerchantActive") and not player:GetAttribute("LocalDailyActive") and not player:GetAttribute("LocalGiftActive") and not player:GetAttribute("LocalSantaActive") and not player:GetAttribute("LocalSettingsActive") and not player:GetAttribute("LocalLevelActive") and not player:GetAttribute("LocalTutorialActive") and (not Config.FarmMode or not player:GetAttribute("LocalDebugEnabled")) then return equippedAction() end
end
local function useEquippedAction()
 local action=availableAction()
 if not action or Input:GetFocusedTextBox() or os.clock()<nextToolUse then return end
 if FarmPlots and (action==plantAction or action==harvestAction or action==waterAction) then
  selectedFarmAction=selectedFarmAction==action and nil or action
  if selectedFarmAction then nextFarmAction=0 end
  return
 end
 nextToolUse=os.clock()+.35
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
  if availableAction()==actionFor(tool) then useEquippedAction() end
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
local farmButton
local purchaseButton
if Config.FarmMode then
 farmButton=UI.Button(gui,"Farm",UDim2.fromOffset(64,64),UDim2.new(1,-26,1,-224),function() end)
 farmButton.Name="FarmActionButton"
 farmButton.AnchorPoint=Vector2.new(1,.5)
 farmButton.Visible=true
 farmButton.TextSize=12
 local circle=Instance.new("UICorner");circle.CornerRadius=UDim.new(1,0);circle.Parent=farmButton
 farmButton.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
   local action=availableAction()
   if action==plantAction or action==harvestAction or action==waterAction then selectedFarmAction=action;nextFarmAction=0 end
  end
 end)
 purchaseButton=UI.Button(gui,"",UDim2.fromOffset(64,64),UDim2.new(1,-26,1,-54),function()
  local action=availableAction()
  if action==buyPlotAction or action==clearAction then nextToolUse=0;useEquippedAction() end
 end)
 purchaseButton.Name="FarmPurchaseButton";purchaseButton.AnchorPoint=Vector2.new(1,.5);purchaseButton.TextSize=12
 local purchaseCircle=Instance.new("UICorner");purchaseCircle.CornerRadius=UDim.new(1,0);purchaseCircle.Parent=purchaseButton
end
local currentActionTitle="Mine"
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
	if root and humanoid and humanoid.Health > 0 and map and not equippedAction() and not player:GetAttribute("LocalShopActive") and not player:GetAttribute("LocalMerchantActive") and not player:GetAttribute("LocalDailyActive") and not player:GetAttribute("LocalGiftActive") and not player:GetAttribute("LocalSantaActive") and not player:GetAttribute("LocalSettingsActive") and not player:GetAttribute("LocalLevelActive") and not player:GetAttribute("LocalTutorialActive") then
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
 local actionTitle=toolAction and toolAction.Title or "Mine"
 local farmActionAvailable=FarmPlots and (toolAction==plantAction or toolAction==harvestAction or toolAction==waterAction)
 if farmButton then
  local active=farmActionAvailable and selectedFarmAction==toolAction
  farmButton.Text=toolAction and (toolAction==waterAction and "Water" or toolAction.Title) or "Farm"
  farmButton.BackgroundColor3=active and Color3.fromRGB(63,142,112) or farmActionAvailable and Color3.fromRGB(55,69,78) or Color3.fromRGB(67,73,80)
  farmButton.TextColor3=farmActionAvailable and Color3.new(1,1,1) or Color3.fromRGB(165,170,175)
  farmButton.Active=farmActionAvailable==true
  if farmActionAvailable and selectedFarmAction==toolAction and os.clock()>=nextFarmAction and os.clock()>=nextToolUse then
   nextFarmAction=os.clock()+.45;nextToolUse=os.clock()+.35;remotes.ShopRequest:FireServer(toolAction.Request)
  end
 end
 if purchaseButton then
  purchaseButton.Position=UDim2.new(1,Input.TouchEnabled and -198 or -26,1,-54)
  local buying=toolAction==buyPlotAction or toolAction==clearAction
  purchaseButton.Visible=buying
  if buying then
   if toolAction==clearAction and clearAction.Cost then
    purchaseButton.Text="Clear\n"..UI.GemText(clearAction.Cost,(player:GetAttribute("Gems") or 0)<clearAction.Cost)..""
   else purchaseButton.Text="Buy" end
   purchaseButton.BackgroundColor3=Color3.fromRGB(63,142,112)
  end
 end
 if actionTitle~=currentActionTitle then currentActionTitle=actionTitle;ContextActionService:SetTitle("MineOre",actionTitle) end
 local desktopFarm=farmButton and farmActionAvailable and Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
 UI.TouchAction(ContextActionService,"MineOre",78,134,not desktopFarm and (toolAction~=nil and toolAction~=plantAction and toolAction~=harvestAction and toolAction~=waterAction and toolAction~=buyPlotAction and toolAction~=clearAction or target~=nil),true)
 if farmButton and desktopFarm then farmButton.Text=toolAction.Title.." [E]" end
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
local function action(_, state)
	if state == Enum.UserInputState.Begin then
  if Input:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
  if availableAction() then useEquippedAction();return Enum.ContextActionResult.Sink end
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
Input.WindowFocusReleased:Connect(function() focused=false;stop() end)
Input.WindowFocused:Connect(function() focused=true end)
player.CharacterRemoving:Connect(stop)
