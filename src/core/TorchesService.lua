local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Economy=require(script.Parent.Economy)
local Shop=require(script.Parent.ShopService)
local Model=require(game.ReplicatedStorage.Mining.TorchModel)
local QuestRules=require(game.ReplicatedStorage.Mining.QuestRules)
local Torches={};local folder
-- The pedlar flag is supplied only by the server's validated merchant encounter.
function Torches.Buy(player,pedlar)
 if not player:GetAttribute("ProfileReady") or not pedlar and not Shop.Near(player,"UpgradeShop") then return "Visit the item shop to buy torches." end
 local factor=pedlar and .5 or 1
 local q={Cash=Config.Torch.Price*factor,Ores={Coal=Config.Torch.Coal*factor}}
 local ok,why=Economy.Afford(player,q);if not ok then return why end
 local spent=math.min(q.Ores.Coal,player.Inventory.Coal.Value)
 if Rules.BagUsed(player)-spent+1>Progression.Capacity(player) then return "Free one bag space for a torch." end
 local count,wear=Rules.TorchRead(player)
 Economy.Spend(player,q);Rules.TorchWrite(player,count+1,wear);Torches.Update(player)
 if pedlar then QuestRules.PedlarPurchase(player) end
 return "Torch added to your bag. Hold it to light your way, or use it to place it on the ground."
end
function Torches.Place(player)
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local tool=player.Character and player.Character:FindFirstChildOfClass("Tool")
 if not player:GetAttribute("ProfileReady") or not root or not humanoid or humanoid.Health<=0 or player:GetAttribute("Teleporting") or (player:GetAttribute("Torches") or 0)<1 or not tool or not tool:GetAttribute("TorchTool") then return "Equip a torch from your bag first." end
 local map=workspace:FindFirstChild(Config.WorldName);folder=workspace:FindFirstChild("SharedTorches")
 if not map or not folder then return "Try placing the torch again." end
 local forward=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
 if forward.Magnitude<.1 then return "Stand on the ground to place a torch." end
 local at=root.Position+forward.Unit*3
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
 local hit=workspace:Raycast(at+Vector3.new(0,2,0),Vector3.new(0,-9,0),params)
 if not hit or hit.Normal.Y<.8 or math.abs(hit.Position.Y-(root.Position.Y-3))>4 then return "Find a clear, level patch of ground for the torch." end
 local blocked=workspace:Raycast(root.Position,hit.Position+Vector3.new(0,2,0)-root.Position,params)
 if blocked then return "Place the torch on clear ground in front of you." end
 for _,torch in folder:GetChildren() do if (torch:GetPivot().Position-hit.Position).Magnitude<4 then return "There is already a torch here. Place yours a little further away." end end
 local model=Instance.new("Model");model.Name="Shared torch"
 Model.Add(model,CFrame.new(hit.Position),false)
 -- PrimaryPart gives placement a stable ground pivot independent of model bounds.
 model.PrimaryPart=model:FindFirstChild("Torch stake");model:SetAttribute("GroundPosition",hit.Position)
 local count,wear,remaining=Rules.TorchRead(player)
 if count<1 then model:Destroy();Torches.Update(player);return "That torch has burned out." end
 model:SetAttribute("ExpiresAt",workspace:GetServerTimeNow()+remaining*Config.Torch.PlacedMultiplier)
 model:SetAttribute("FlickerSeconds",Config.Torch.FlickerSeconds)
 if #wear>0 then table.remove(wear,1) end
 Rules.TorchWrite(player,count-1,wear);model.Parent=folder;Torches.Update(player)
 player:SetAttribute("QuestTorch",(player:GetAttribute("QuestTorch") or 0)+1)
 return "Torch placed. Everyone can use its light. It cannot be picked up."
end
-- Rebase exact remaining time on every equip/unequip, rather than charging a tick.
function Torches.Update(player)
 local now=workspace:GetServerTimeNow()
 local count,wear,remaining=Rules.TorchRead(player,now)
 local character=player.Character
 local human=character and character:FindFirstChildOfClass("Humanoid")
 local tool=character and character:FindFirstChildOfClass("Tool")
 local held=count>0 and player:GetAttribute("ProfileReady") and human and human.Health>0 and tool and tool:GetAttribute("TorchTool")
 local deadline=player:GetAttribute("TorchBurnUntil")
 if held and deadline and deadline>now and tool:GetAttribute("BurnUntil")==deadline then return end
 Rules.TorchWrite(player,count,wear)
 if held then player:SetAttribute("TorchBurnUntil",now+remaining) end
 for _,container in {character,player:FindFirstChildOfClass("Backpack")} do if container then
  for _,item in container:GetChildren() do if item:IsA("Tool") and item:GetAttribute("TorchTool") then
   local burning=held and item==tool or false
   item:SetAttribute("BurnUntil",burning and now+remaining or nil)
   local light=item:FindFirstChild("Torch light",true);local fire=item:FindFirstChild("Torch flame",true)
   if light then light.Enabled=burning end;if fire then fire.Enabled=burning end
  end end
 end end
end
function Torches.BindTool(player,tool)
 tool.AncestryChanged:Connect(function() Torches.Update(player) end)
end
function Torches.Tick(now)
 folder=workspace:FindFirstChild("SharedTorches")
 if not folder then return end
 for _,torch in folder:GetChildren() do if now>=(torch:GetAttribute("ExpiresAt") or 0) then torch:Destroy() end end
end
function Torches.Start()
 if folder then return end
 folder=workspace:FindFirstChild("SharedTorches");if folder then return end
 folder=Instance.new("Folder");folder.Name="SharedTorches";folder.Parent=workspace
 task.spawn(function() while folder.Parent do task.wait(.25);Torches.Tick(workspace:GetServerTimeNow());for _,player in game.Players:GetPlayers() do if player:GetAttribute("ProfileReady") then Torches.Update(player) end end end end)
end
return Torches
