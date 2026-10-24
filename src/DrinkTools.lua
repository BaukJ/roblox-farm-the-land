local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Drinks={}
local queued={}
function Drinks.Equipped(player)
 local tool=player.Character and player.Character:FindFirstChildOfClass("Tool")
 return tool and tool:GetAttribute("EnergyDrinkTool")==true and tool or nil
end
function Drinks.Deliver(player)
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if not player:GetAttribute("ProfileReady") or not humanoid or humanoid.Health<=0 then return 0 end
 local pending=player:GetAttribute("PendingEnergyDrinks") or 0
 local moved=math.min(pending,math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)))
 if moved>0 then
  player:SetAttribute("PendingEnergyDrinks",pending-moved)
  player:SetAttribute("EnergyDrinks",(player:GetAttribute("EnergyDrinks") or 0)+moved)
 end
 return moved
end
function Drinks.Sync(player)
 Drinks.Deliver(player)
 local count=player:GetAttribute("EnergyDrinks") or 0
 local backpack=player:FindFirstChildOfClass("Backpack")
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local alive=humanoid and humanoid.Health>0
 local existing
 for _,container in {player.Character,backpack} do if container then
  for _,tool in container:GetChildren() do if tool:IsA("Tool") and tool:GetAttribute("EnergyDrinkTool") then
   if count==0 or not alive or existing then tool:Destroy() else existing=tool end
  end end
 end end
 if not backpack or count==0 or not alive then return end
 if not existing then
  existing=Instance.new("Tool");existing.CanBeDropped=false;existing.RequiresHandle=true;existing:SetAttribute("EnergyDrinkTool",true)
  local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(.65,1.35,.65);handle.Color=Color3.fromRGB(58,165,136)
  handle.Material=Enum.Material.Glass;handle.CanCollide=false;handle.CanTouch=false;handle.CanQuery=false;handle.Massless=true;handle.Parent=existing
  local cap=Instance.new("Part");cap.Name="Bottle cap";cap.Size=Vector3.new(.48,.22,.48);cap.CFrame=handle.CFrame*CFrame.new(0,.78,0)
  cap.Color=Color3.fromRGB(226,197,114);cap.Material=Enum.Material.Metal;cap.CanCollide=false;cap.CanTouch=false;cap.CanQuery=false;cap.Massless=true;cap.Parent=existing
  local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=cap;weld.Parent=cap
  existing.Parent=backpack
 end
 existing.Name="Energy drink ×"..count
 existing.ToolTip="Each drink uses one bag space. Equip, then Drink / E / click: +100 energy up to maximum."
end
function Drinks.Equip(player)
 if not player:GetAttribute("ProfileReady") or (player:GetAttribute("EnergyDrinks") or 0)<1 then return "You have no energy drinks in your bag." end
 Drinks.Sync(player)
 local backpack=player:FindFirstChildOfClass("Backpack")
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if humanoid and humanoid.Health>0 and backpack then
  for _,tool in backpack:GetChildren() do if tool:IsA("Tool") and tool:GetAttribute("EnergyDrinkTool") then humanoid:EquipTool(tool);break end end
 end
end
function Drinks.Bind(player)
 local function update()
  if queued[player] then return end;queued[player]=true
  task.defer(function() queued[player]=nil;if player.Parent then Drinks.Sync(player) end end)
 end
 for _,name in {"EnergyDrinks","PendingEnergyDrinks","BagCapacity","SecondBagLevel","SecondPouchOwned","SecondPouchRank","ProfileReady"} do player:GetAttributeChangedSignal(name):Connect(update) end
 for _,folder in {player.Inventory,player.Pickaxes,player.Miners} do
  folder.ChildAdded:Connect(update);folder.ChildRemoved:Connect(update)
  for _,value in folder:GetChildren() do if value:IsA("IntValue") then value.Changed:Connect(update) end end
 end
 player.ChildAdded:Connect(function(child) if child:IsA("Backpack") then update() end end)
 player.CharacterAdded:Connect(function(character) character:WaitForChild("Humanoid",10);update() end)
 update()
end
function Drinks.Cleanup(player) queued[player]=nil end
return Drinks
