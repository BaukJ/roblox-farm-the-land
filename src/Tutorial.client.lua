local player=game.Players.LocalPlayer
if require(game.ReplicatedStorage:WaitForChild("Mining"):WaitForChild("Config")).FarmMode then return end
local Trail=require(game.ReplicatedStorage:WaitForChild("Mining"):WaitForChild("TutorialTrail"))
local Route=require(game.ReplicatedStorage.Mining.TutorialRoute)
local Checklist=require(game.ReplicatedStorage.Mining.Checklist)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local UI=require(game.ReplicatedStorage.Mining.UI)
local buttonNames={Wooden="Pickaxe_Wooden",Copper="Pickaxe_Copper",ContinuousMining="Upgrade_ContinuousMining",Run="Upgrade_Run",BuyBread="BuyBread"}
local buttons={}
local playerGui=player:WaitForChild("PlayerGui")
local function trackButton(button)
 if not button:IsA("GuiButton") then return end
 buttons[button]=true
 button.Destroying:Once(function() buttons[button]=nil end)
end
playerGui.DescendantAdded:Connect(trackButton)
for _,button in playerGui:GetDescendants() do trackButton(button) end
-- Request the destination when its model is outside the client's streamed area.
local streamCenters={
 PickaxeShop=Vector3.new(-54,2,70), SellShop=Vector3.new(57,2,87),
 UpgradeShop=Vector3.new(-54,2,120), TempleShop=Vector3.new(8,7,171),
 VillageBenchSeat=Vector3.new(0,2,111), [Route.ClayName]=Vector3.new(-25,1.5,-102),
 CopperOutcrop2_3=Vector3.new(-375.3,-10.5,-124.8),
}
local Pathfinding=game:GetService("PathfindingService")
local folder=Instance.new("Folder");folder.Name="Tutorial floor arrows";folder.Parent=workspace
local revision=0;local computing=false;local lastPosition;local lastStage;local elapsed=0;local streamAt=0
local function clear()
 revision+=1;folder:ClearAllChildren();folder:SetAttribute("ArrowCount",0);folder:SetAttribute("Destination",nil);folder:SetAttribute("AnimationStarted",nil);lastPosition=nil;lastStage=nil
end
player:GetAttributeChangedSignal("ChecklistStep"):Connect(function() streamAt=0;clear() end)
player:GetAttributeChangedSignal("ProfileReady"):Connect(clear)
player.CharacterAdded:Connect(clear)
game:GetService("RunService").Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.4 then return end;elapsed=0
 local index=player:GetAttribute("ChecklistStep") or 0
 local objective=Checklist[index]
 local recovery=Checklist.Energy[player:GetAttribute("EnergyChecklistStep") or 0]
 if recovery and recovery.Event and (index==0 or index>=13) and Progression.PlayerLevel(player)>=3 then
  objective=recovery
 end
 local stage=objective and Route.ObjectiveStage(objective.Event)
 if objective and objective.Pair then
  local sell=Rules.BagUsed(player)>=Progression.Capacity(player)
   or (player:GetAttribute("ChecklistSold") or 0)<objective.Count and (player:GetAttribute("ChecklistCount") or 0)>=objective.Count
  stage=Route.ObjectiveStage((sell and "Sell" or "Mine")..objective.Pair)
 end
 if objective and objective.NeedsBread then
  if (player:GetAttribute("Bread") or 0)==0 then stage="UpgradeShop"
  elseif objective.Event=="EatBreadOnBench" and player:GetAttribute("Resting") then stage=nil end
 end
 local wanted=objective and buttonNames[objective.Event]
 if objective and objective.NeedsBread and (player:GetAttribute("Bread") or 0)==0 then wanted="BuyBread" end
 local selling=stage=="SellShop"
 local guidance=player:GetAttribute("ProfileReady")==true and not player:GetAttribute("LocalTutorialActive") and not player:GetAttribute("LocalHalloweenForest")
 for button in buttons do
  local selected=button.Name==wanted or selling and (button.Name=="SellFromBag" or button.Name=="SellButton" and button:GetAttribute("TutorialBagSale")==true)
  UI.TutorialGlow(button,guidance and selected==true)
 end
 if lastStage and lastStage~=stage then clear() end
 local character=player.Character;local root=character and character:FindFirstChild("HumanoidRootPart");local h=character and character:FindFirstChildOfClass("Humanoid")
 local map=workspace:FindFirstChild("MiningValley")
 local blocked=not stage or not map or not root or not h or h.Health<=0 or not player:GetAttribute("ProfileReady") or map:GetAttribute("EventWorld") or player:GetAttribute("LocalHalloweenForest")
 for _,key in {"LocalShopActive","LocalTutorialActive","LocalDailyActive","LocalGiftActive","LocalSettingsActive","LocalLevelActive","LocalMerchantActive"} do blocked=blocked or player:GetAttribute(key) end
 if blocked then if computing or lastStage or #folder:GetChildren()>0 then clear() end;return end
 local target=Route.ObjectiveTarget(map,stage,root.Position)
 if not target then
  clear()
  if os.clock()>=streamAt then streamAt=os.clock()+5;task.spawn(function()pcall(player.RequestStreamAroundAsync,player,streamCenters[stage],3)end) end
  return
 end
 if computing or lastStage==stage and lastPosition and (root.Position-lastPosition).Magnitude<4 then return end
 computing=true;revision+=1;local current=revision;local origin=root.Position
 task.spawn(function()
  local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false,WaypointSpacing=5})
  local ok=pcall(path.ComputeAsync,path,origin,target+Vector3.new(0,3,0))
  computing=false
  if current~=revision or not folder.Parent then path:Destroy();return end
  if ok and path.Status==Enum.PathStatus.Success then
   local points={origin};for _,point in path:GetWaypoints() do table.insert(points,point.Position) end
   Trail.Render(folder,map,points);lastPosition=origin;lastStage=stage;folder:SetAttribute("Destination",stage)
  else clear() end
  path:Destroy()
 end)
end)
