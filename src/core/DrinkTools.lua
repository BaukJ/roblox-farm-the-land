local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Config=require(game.ReplicatedStorage.Mining.Config)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local Crystal=require(script.Parent.CrystalModel)
local Drinks={}
local queued={}
local attributes={TorchTool="Torches",EnergyDrinkTool="EnergyDrinks",BreadTool="Bread",CakeTool="Cake",TeleportCrystalTool="TeleportCrystals",SpannerTool="SpannerUses",SnowballTool="Snowballs",HotChocolateTool="HotChocolates",SuperBoostTool="SuperBoosts"}
if Config.Features.EnergyFudge then attributes.EnergyFudgeTool="EnergyFudge" end
function Drinks.Equipped(player,kind)
 kind=kind or "EnergyDrinkTool"
 local tool=player.Character and player.Character:FindFirstChildOfClass("Tool")
 return tool and tool:GetAttribute(kind)==true and tool or nil
end
function Drinks.Deliver(player,limits)
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if not player:GetAttribute("ProfileReady") or not humanoid or humanoid.Health<=0 then return 0 end
 local pending=Config.Features.Consumables and (player:GetAttribute("PendingEnergyDrinks") or 0) or 0
 local moved=math.min(pending,limits and (limits.EnergyDrinks or 0) or pending,math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)))
 if moved>0 then
  player:SetAttribute("PendingEnergyDrinks",pending-moved)
  player:SetAttribute("EnergyDrinks",(player:GetAttribute("EnergyDrinks") or 0)+moved)
 end
 local bread=math.min(Config.Features.Consumables and (player:GetAttribute("PendingBread") or 0) or 0,limits and (limits.Bread or 0) or math.huge,math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)))
 if bread>0 then player:SetAttribute("PendingBread",player:GetAttribute("PendingBread")-bread);player:SetAttribute("Bread",(player:GetAttribute("Bread") or 0)+bread) end
 local crystals=math.min(player:GetAttribute("PendingTeleportCrystals") or 0,limits and (limits.TeleportCrystals or 0) or math.huge,math.max(0,Progression.Capacity(player)-Rules.BagUsed(player)))
 if crystals>0 then player:SetAttribute("PendingTeleportCrystals",player:GetAttribute("PendingTeleportCrystals")-crystals);player:SetAttribute("TeleportCrystals",(player:GetAttribute("TeleportCrystals") or 0)+crystals) end
 return moved+bread+crystals
end
function Drinks.Sync(player)
 for kind,attribute in attributes do
 local spanner=kind=="SpannerTool"
 local torch=kind=="TorchTool"
 local crystal=kind=="TeleportCrystalTool"
 local bread=kind=="BreadTool"
 local cake=kind=="CakeTool"
 local snowball=kind=="SnowballTool"
 local sweet=kind=="SuperBoostTool"
 local retired=not Config.Features.Consumables and (bread or kind=="EnergyDrinkTool" or kind=="HotChocolateTool") or cake and not Config.Features.Cake
 local count=not retired and (not sweet or Config.Features.Crops) and (player:GetAttribute(attribute) or 0) or 0
 local backpack=player:FindFirstChildOfClass("Backpack")
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local alive=humanoid and humanoid.Health>0
 local existing
 for _,container in {player.Character,backpack} do if container then
  for _,tool in container:GetChildren() do if tool:IsA("Tool") and tool:GetAttribute(kind) then
   if count==0 or not alive or existing then tool:Destroy() else existing=tool end
  end end
 end end
 if backpack and count>0 and alive then
 if not existing then
  existing=Instance.new("Tool");existing.CanBeDropped=false;existing.RequiresHandle=true;existing:SetAttribute(kind,true)
  local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(.65,1.35,.65);handle.Color=Color3.fromRGB(58,165,136)
  handle.Material=Enum.Material.Glass;handle.CanCollide=false;handle.CanTouch=false;handle.CanQuery=false;handle.Massless=true;handle.Parent=existing
  local cap=Instance.new("Part");cap.Name="Bottle cap";cap.Size=Vector3.new(.48,.22,.48);cap.CFrame=handle.CFrame*CFrame.new(0,.78,0)
  cap.Color=Color3.fromRGB(226,197,114);cap.Material=Enum.Material.Metal;cap.CanCollide=false;cap.CanTouch=false;cap.CanQuery=false;cap.Massless=true;cap.Parent=existing
  local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=cap;weld.Parent=cap
  if spanner then
   cap:Destroy();handle.Size=Vector3.new(.22,1.3,.16);handle.Material=Enum.Material.Metal;handle.Color=Color3.fromRGB(170,183,193)
   for _,x in {-.19,.19} do
    local jaw=handle:Clone();jaw.Name="Wrench jaw";jaw.Size=Vector3.new(.18,.5,.2);jaw.CFrame=handle.CFrame*CFrame.new(x,.7,0);jaw.Parent=existing
    local joint=Instance.new("WeldConstraint");joint.Part0=handle;joint.Part1=jaw;joint.Parent=jaw
   end
  elseif torch then handle:Destroy();cap:Destroy();require(game.ReplicatedStorage.Mining.TorchModel).Add(existing,CFrame.new(),true);require(script.Parent.TorchesService).BindTool(player,existing)
  elseif crystal then cap:Destroy();Crystal.Add(existing,handle,false)
  elseif bread then handle.Shape=Enum.PartType.Ball;handle.Size=Vector3.new(1.2,.6,.7);handle.Color=Color3.fromRGB(194,133,61);handle.Material=Enum.Material.SmoothPlastic;cap:Destroy()
  elseif cake then
   cap:Destroy();handle:Destroy();require(game.ReplicatedStorage.Mining.CakeModel).Add(existing,CFrame.new(),.58,false)
  elseif kind=="EnergyFudgeTool" then
   cap:Destroy();handle:Destroy()
   require(game.ReplicatedStorage.Mining.EnergyFudgeModel).Add(existing,CFrame.new(),.68,false)
  elseif snowball then
   cap:Destroy();handle:Destroy();require(game.ReplicatedStorage.Mining.SnowballModel).Add(existing,CFrame.new(),1.05,false)
  elseif sweet then
   cap:Destroy();handle:Destroy()
   local body=require(game.ReplicatedStorage.Mining.CandyCaneModel).Sweet(existing,CFrame.new(),1.3)
   body.Name="Handle"
   for _,part in existing:GetChildren() do
    part.Anchored=false;part.Massless=true
    if part~=body then local joint=Instance.new("WeldConstraint");joint.Part0=body;joint.Part1=part;joint.Parent=part end
   end
  elseif kind=="HotChocolateTool" then
   cap:Destroy();handle:Destroy()
   require(game.ReplicatedStorage.Mining.HotChocolateModel).Add(existing,CFrame.new(),1,false)
   existing.Grip=CFrame.Angles(0,0,math.pi/2)
  else
   handle:SetAttribute("ConsumptionOffset",CFrame.new())
   handle.Shape=Enum.PartType.Cylinder;handle.Size=Vector3.new(1.35,.65,.65);handle.Color=Color3.fromRGB(39,91,192);handle.Material=Enum.Material.Metal
   existing.Grip=CFrame.Angles(0,0,math.pi/2)
   weld:Destroy()
   cap.Shape=Enum.PartType.Cylinder;cap.Size=Vector3.new(.08,.67,.67);cap.CFrame=handle.CFrame*CFrame.new(.68,0,0);cap.Color=Color3.fromRGB(199,210,219)
   cap:SetAttribute("ConsumptionOffset",CFrame.new(.68,0,0))
   weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=cap;weld.Parent=cap
   local function trim(name,size,offset,tint,shape)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=handle.CFrame*offset;p.Color=tint;p.Material=Enum.Material.Metal;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;if shape then p.Shape=shape end;p.Parent=existing
    p:SetAttribute("ConsumptionOffset",offset)
    local joint=Instance.new("WeldConstraint");joint.Part0=handle;joint.Part1=p;joint.Parent=p
   end
   trim("Can base",Vector3.new(.08,.67,.67),CFrame.new(-.68,0,0),cap.Color,Enum.PartType.Cylinder)
   trim("Silver label",Vector3.new(.4,.04,.52),CFrame.new(.28,.33,0)*CFrame.Angles(0,math.pi/8,0),cap.Color)
   trim("Lightning",Vector3.new(.48,.05,.1),CFrame.new(0,.36,0)*CFrame.Angles(0,-.5,0),Color3.fromRGB(239,192,78))
   trim("Pull tab",Vector3.new(.04,.22,.12),CFrame.new(.74,0,.04),cap.Color)
  end
  existing.Parent=backpack
 end
 if cake and existing then existing.Grip=CFrame.Angles(0,0,-math.pi/2) end
 if kind=="EnergyFudgeTool" then
  existing.Name="Energy Fudge ×"..count
  existing.ToolTip="Eat to restore up to "..Config.EnergyFudge.Restore.." energy instantly. Single use."
  continue
 end
 existing.Name=(spanner and "Wrench uses ×" or torch and "Torch ×" or crystal and "Village teleport orb ×" or bread and "Bread ×" or cake and "Cake ×" or snowball and "Snowball ×" or sweet and "Super-boost ×" or kind=="HotChocolateTool" and "Hot chocolate ×" or "Energy drink ×")..count..(kind=="EnergyDrinkTool" and (" • "..Rules.DrinkCharges(player).."/4") or "")..(kind=="HotChocolateTool" and (" • "..Rules.CocoaSips(player).."/2") or "")..(cake and (" • "..Rules.CakeCharges(player).."/3") or "")..(crystal and (" • "..Rules.OrbCharges(player).."/3") or "")
 existing.ToolTip=spanner and "Equip and use near your miner to repair it with carried or stored ores." or torch and "Lights while held. Lasts 5 minutes in hand, up to 25 minutes placed. Cannot be picked up after placing." or crystal and "Returns you to the village. Three trips per orb. Equip, then use Teleport." or bread and "Equip and eat for 1.5× energy recovery for one minute." or cake and "Three uses. Eat for 2× energy recovery for five minutes." or snowball and "Face your target and press E or tap Throw. Costs 1 energy." or sweet and "Eat to move twice as fast for 2 minutes." or kind=="HotChocolateTool" and "Two sips per cup. Each sip restores up to 50 energy." or "Four uses per can. Each use fully restores energy."
end
 end
end
function Drinks.Equip(player,kind)
 kind=kind or "EnergyDrinkTool"
 local attribute=attributes[kind]
 if not attribute or not Config.Features.Consumables and (kind=="BreadTool" or kind=="EnergyDrinkTool" or kind=="HotChocolateTool") or kind=="CakeTool" and not Config.Features.Cake then return end
 if not player:GetAttribute("ProfileReady") or (player:GetAttribute(attribute) or 0)<1 then return "There are none left in your bag." end
 Drinks.Sync(player)
 local backpack=player:FindFirstChildOfClass("Backpack")
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if humanoid and humanoid.Health>0 and backpack then
  for _,tool in backpack:GetChildren() do if tool:IsA("Tool") and tool:GetAttribute(kind) then humanoid:EquipTool(tool);break end end
 end
end
function Drinks.Bind(player)
 local function update()
  if queued[player] then return end;queued[player]=true
  task.defer(function() queued[player]=nil;if player.Parent then Drinks.Sync(player) end end)
 end
 for _,name in {"SpannerUses","Torches","TeleportCrystals","TeleportOrbOneCharge","TeleportOrbTwoCharges","PendingTeleportCrystals","Bread","Cake","CakeOneUse","CakeTwoUses","Snowballs","HotChocolates","SuperBoosts","CocoaOneSip","EnergyDrinks","DrinkOneUse","DrinkTwoUses","DrinkThreeUses","PendingEnergyDrinks","PendingBread","BagCapacity","SecondBagLevel","SecondPouchOwned","SecondPouchRank","ProfileReady"} do player:GetAttributeChangedSignal(name):Connect(update) end
 if Config.Features.EnergyFudge then player:GetAttributeChangedSignal("EnergyFudge"):Connect(update) end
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
