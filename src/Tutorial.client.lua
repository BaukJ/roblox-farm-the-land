local player=game.Players.LocalPlayer
local Trail=require(game.ReplicatedStorage:WaitForChild("Mining"):WaitForChild("TutorialTrail"))
local Pathfinding=game:GetService("PathfindingService")
local folder=Instance.new("Folder");folder.Name="Tutorial floor arrows";folder.Parent=workspace
local revision=0;local computing=false;local lastPosition;local lastStage;local elapsed=0;local streamAt=0
local function clear()
 revision+=1;folder:ClearAllChildren();folder:SetAttribute("ArrowCount",0);folder:SetAttribute("AnimationStarted",nil);lastPosition=nil;lastStage=nil
end
player:GetAttributeChangedSignal("TutorialStep"):Connect(clear)
player:GetAttributeChangedSignal("ProfileReady"):Connect(clear)
player.CharacterAdded:Connect(clear)
game:GetService("RunService").Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.4 then return end;elapsed=0
 local step=player:GetAttribute("TutorialStep") or 0;local stage=Trail.Stage(step)
 local character=player.Character;local root=character and character:FindFirstChild("HumanoidRootPart");local h=character and character:FindFirstChildOfClass("Humanoid")
 local map=workspace:FindFirstChild("MiningValley")
 local blocked=not stage or not map or not root or not h or h.Health<=0 or not player:GetAttribute("ProfileReady") or map:GetAttribute("EventWorld") or player:GetAttribute("LocalHalloweenForest")
 for _,key in {"LocalShopActive","LocalTutorialActive","LocalDailyActive","LocalGiftActive","LocalSettingsActive","LocalLevelActive","LocalMerchantActive"} do blocked=blocked or player:GetAttribute(key) end
 if blocked then if lastStage or #folder:GetChildren()>0 then clear() end;return end
 local target=Trail.Target(map,step)
 if not target then
  clear()
  if os.clock()>=streamAt then streamAt=os.clock()+5;task.spawn(function()pcall(player.RequestStreamAroundAsync,player,step<1 and Vector3.new(-54,2,70) or Vector3.new(-25,1.5,-102),3)end) end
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
