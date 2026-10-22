local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local player=Players.LocalPlayer
local remotes=game.ReplicatedStorage.Mining
local Config=require(remotes.Config)
local Rules=require(remotes.Rules)
local Progression=require(remotes.Progression)
local UI=require(remotes.UI)
local BagModel=require(remotes.BagModel)
local MinerPreview=require(remotes.MinerPreview)
local Marketplace=game:GetService("MarketplaceService")
local passInfo={}
local StarterGui=game:GetService("StarterGui")
local hiddenCore={}
local function menuCore(active)
 for _,kind in ipairs({Enum.CoreGuiType.Chat,Enum.CoreGuiType.PlayerList,Enum.CoreGuiType.Backpack}) do
  if active and hiddenCore[kind]==nil then
   local ok,enabled=pcall(StarterGui.GetCoreGuiEnabled,StarterGui,kind)
   if ok then hiddenCore[kind]=enabled; pcall(StarterGui.SetCoreGuiEnabled,StarterGui,kind,false) end
  elseif not active and hiddenCore[kind]~=nil then
   local enabled=hiddenCore[kind]; if kind==Enum.CoreGuiType.Backpack then enabled=false end
   pcall(StarterGui.SetCoreGuiEnabled,StarterGui,kind,enabled); hiddenCore[kind]=nil
  end
 end
end
local bag=player:WaitForChild("Inventory")
local warehouse=player:WaitForChild("Warehouse")
local miners=player:WaitForChild("Miners")
local placements=player:WaitForChild("Placements")
local picks=player:WaitForChild("Pickaxes")
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
local gui=Instance.new("ScreenGui"); gui.Name="GameInterface"; gui.ResetOnSpawn=false; gui.DisplayOrder=20; gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame"); panel.Name="MainPanel"; panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.43)
panel.Size=UDim2.fromScale(.92,.72); panel.BackgroundColor3=UI.Colors.Panel; panel.Visible=false; panel.Parent=gui
local limits=Instance.new("UISizeConstraint"); limits.MaxSize=Vector2.new(760,560); limits.Parent=panel
local title=UI.Text(panel,"",UDim2.new(1,-24,0,42),UDim2.fromOffset(12,4),20); title.Font=Enum.Font.GothamBold
local body=UI.Scroll(panel,UDim2.new(1,-24,1,-134),UDim2.fromOffset(12,50))
local footer=Instance.new("Frame"); footer.Name="Footer"; footer.Size=UDim2.new(1,-24,0,72); footer.Position=UDim2.new(0,12,1,-80); footer.BackgroundTransparency=1; footer.Parent=panel
local toast=UI.Text(gui,"",UDim2.new(.72,0,0,38),UDim2.new(.14,0,0,5),16)
local inventoryButton=UI.Button(gui,"Bag [B]",UDim2.fromOffset(145,42),UDim2.new(1,-160,1,-65))
local spotHint=UI.Text(gui,"",UDim2.fromOffset(260,50),UDim2.new(1,-275,.7,0),16)
local mode,nearShop,nearSpot,selectedSpot,picker
local selection={}
for _,id in ipairs(Config.InventoryOreOrder) do selection[id]=0 end
local build={Head="H1",Engine="E1",Basket="B1",Frame="F1"}
local componentPopup
local minerPage,editingMiner
local refreshers={}
local render,open
local sellHeld=false
local sellStarted=0
local sellTotal=0
local sellUnits=0
local function refresh() for _,fn in ipairs(refreshers) do fn() end end
local function request(category,id,key) remotes.ShopRequest:FireServer(category,id,key) end
local function labelRow(text,height)
 local row=UI.Row(body,height or 52); UI.Text(row,text,UDim2.new(1,-12,1,0),UDim2.fromOffset(6,0)); return row
end
local function emptyFooter() for _,v in ipairs(footer:GetChildren()) do v:Destroy() end end
local function watch(fn) table.insert(refreshers,fn); fn() end
local function quoteText(quote)
 local costs={"$"..quote.Cash}
 for _,ore in ipairs(Config.InventoryOreOrder) do
  local n=quote.Ores[ore] or 0
  if n>0 then table.insert(costs,ore.." "..n.." ("..(bag[ore].Value+warehouse[ore].Value).." available)") end
 end
 return table.concat(costs," • ")
end
local function drawPickaxes()
 for _,id in ipairs(Config.PickaxeOrder) do
  local definition=Config.Pickaxes[id]
  local row=UI.Row(body,106)
  local text=UI.Text(row,"",UDim2.new(1,-160,1,0),UDim2.fromOffset(6,0),14)
  local button=UI.Button(row,"Buy",UDim2.fromOffset(136,52),UDim2.new(1,-144,0,18),function() request("Pickaxes",id) end)
  watch(function()
   local n=0; for _,item in ipairs(picks:GetChildren()) do if item:GetAttribute("Kind")==id then n+=1 end end
   text.Text=definition.Name.." pickaxe • "..n.." in bag\nDurability "..definition.Durability.." • Clay yield x"..Rules.Yield(definition.Strength,"Clay").."\n"..quoteText({Cash=definition.Price,Ores=definition.Costs})
   button.Text=id=="Wooden" and n>0 and "Equip wooden" or "Buy $"..definition.Price
  end)
 end
 UI.Text(footer,"Each pickaxe uses one bag space. Each completed hit costs the ore's strength in durability. Worn-out tools break.",UDim2.fromScale(1,1))
end
local function drawUpgrades()
 for _,id in ipairs(Config.UpgradeOrder) do
  local definition=Config.Upgrades[id]
  local isBag=id=="BagCapacity"
  local row=UI.Row(body,isBag and 104 or 76)
  local text=UI.Text(row,"",UDim2.new(1,isBag and -244 or -160,1,0),UDim2.fromOffset(isBag and 88 or 6,0))
  local preview,shownLevel
  local button=UI.Button(row,"",UDim2.fromOffset(136,56),UDim2.new(1,-144,0,10),function() request("Upgrades",id) end)
  watch(function()
   local level=Progression.Level(player,id)
   text.Text=definition.Name.."  "..level.."/"..definition.MaxLevel.."\n"..definition.Description
   if isBag then
    text.Text="Right hip bag  "..level.."/"..definition.MaxLevel.."\n"..Progression.RightBagCapacity(player).." spaces • next +15"
    local nextLevel=math.min(level+1,definition.MaxLevel)
    if shownLevel~=nextLevel then
     if preview then preview:Destroy() end
     preview=BagModel.Preview(row,nextLevel,UDim2.fromOffset(6,8)); shownLevel=nextLevel
    end
   end
   button.Text=level>=definition.MaxLevel and "Max level" or "$"..Progression.Price(player,id)
  end)
 end
 local row=UI.Row(body,116)
 local text=UI.Text(row,"",UDim2.new(1,-244,1,0),UDim2.fromOffset(88,0),14)
 local button=UI.Button(row,"",UDim2.fromOffset(136,64),UDim2.new(1,-144,0,24),function()
  if RunService:IsStudio() or (Config.SecondBagPassIds[(player:GetAttribute("SecondBagLevel") or -1)+2] or 0)>0 then request("SecondBag") end
 end)
 button.Name="SecondBagPurchase"
 local preview,shownLevel
 watch(function()
  local level=player:GetAttribute("SecondBagLevel") or -1
  local nextLevel=math.min(level+1,Config.Upgrades.BagCapacity.MaxLevel)
  local id=Config.SecondBagPassIds[nextLevel+1] or 0
  text.Text="Left hip bag • ROBUX\n"..(level<0 and "Buy a second bag: +30 spaces" or "Stage "..level.."/10 • "..Progression.SecondBagCapacity(player).." spaces • next +15")
  if shownLevel~=nextLevel then
   if preview then preview:Destroy() end
   preview=BagModel.Preview(row,nextLevel,UDim2.fromOffset(6,15)); shownLevel=nextLevel
  end
  if level>=10 then button.Text="Max level"; button.Active=false
  elseif id==0 then
   button.Text=RunService:IsStudio() and (level<0 and "Preview purchase" or "Preview upgrade") or "Coming soon"
   button.Active=RunService:IsStudio()
   text.Text..=RunService:IsStudio() and "\nStudio preview • no Robux charged" or "\nNot available yet"
  else
   button.Active=true
   local info=passInfo[id]
   button.Text=info and info.PriceInRobux and "R$ "..info.PriceInRobux or "Buy with Robux"
   if info==nil then
    passInfo[id]=false
    task.spawn(function()
     local ok,result=pcall(Marketplace.GetProductInfoAsync,Marketplace,id,Enum.InfoType.GamePass)
     passInfo[id]=ok and result or {}; refresh()
    end)
   end
  end
 end)
 UI.Text(footer,"Right bag: game cash. Left bag: Robux. Both use the same sizes and +15-space upgrades.",UDim2.fromScale(1,1))
end
local function drawSell()
 local details={}
 for _,id in ipairs(Config.InventoryOreOrder) do
  local row=UI.Row(body,67)
  local text=UI.Text(row,"",UDim2.new(1,-214,1,0),UDim2.fromOffset(5,0),14)
  details[id]=text
  for i,caption in ipairs({"None","−","+","All"}) do
   local function adjust()
    if mode~="Sell" then return end
    local n=bag[id].Value
    if i==1 then selection[id]=0 elseif i==2 then selection[id]=math.max(0,selection[id]-1)
    elseif i==3 then selection[id]=math.min(n,selection[id]+1) else selection[id]=n end
    refresh()
   end
   local b=UI.Button(row,caption,UDim2.fromOffset(45,44),UDim2.new(1,-204+(i-1)*50,.5,-22))
   if i==1 or i==4 then b.Activated:Connect(adjust) else UI.Repeat(b,adjust) end
  end
 end
 local toggle=UI.Button(footer,"Toggle all",UDim2.new(.5,-6,0,44),UDim2.fromOffset(0,26),function()
  local all=true
  for _,id in ipairs(Config.InventoryOreOrder) do if selection[id]~=bag[id].Value then all=false; break end end
  for _,id in ipairs(Config.InventoryOreOrder) do selection[id]=all and 0 or bag[id].Value end
  refresh()
 end)
 toggle.Name="ToggleAll"
 local function sell()
  if mode~="Sell" or sellUnits<=0 then return end
  local basket={}; for _,id in ipairs(Config.InventoryOreOrder) do basket[id]=selection[id] end
  request("Sell",basket)
 end
 local sellButton=UI.Button(footer,"",UDim2.new(.5,-6,0,44),UDim2.new(.5,6,0,26),sell)
 sellButton.Name="SellButton"
 local hint=UI.Text(footer,"Hold E to sell this selection",UDim2.new(1,0,0,22),UDim2.new(),14)
 watch(function()
  sellTotal=0;sellUnits=0
  for _,id in ipairs(Config.InventoryOreOrder) do
   selection[id]=math.clamp(selection[id],0,bag[id].Value)
   local value=selection[id]*Config.Ores[id].Value; sellTotal+=value;sellUnits+=selection[id]
   details[id].Text=id.." • $"..Config.Ores[id].Value.." each\n"..selection[id].." / "..bag[id].Value.." selected • $"..value
  end
  sellButton.Text="Sell $"..sellTotal
  sellButton.BackgroundColor3=sellUnits>0 and UI.Colors.Accent or UI.Colors.Row
 end)
 local ownMode=mode
 local connection=RunService.RenderStepped:Connect(function()
  if mode~=ownMode or not hint.Parent then return end
  if sellHeld then
   local elapsed=os.clock()-sellStarted
   hint.Text="Selling… "..math.min(100,math.floor(elapsed/.7*100)).."%"
   if elapsed>=.7 then sellHeld=false; sell(); hint.Text="Release E, then hold again to sell" end
  end
 end)
 hint.Destroying:Connect(function() connection:Disconnect() end)
end
local function drawWarehouse()
 for _,id in ipairs(Config.InventoryOreOrder) do
  local row=UI.Row(body,88)
  local left=UI.Text(row,"",UDim2.new(.25,0,1,0),UDim2.new(),14)
  local right=UI.Text(row,"",UDim2.new(.25,0,1,0),UDim2.fromScale(.75,0),14)
  local caption=UI.Text(row,"",UDim2.new(.5,0,0,24),UDim2.new(.25,0,0,60),13)
  local function range()
   local w=warehouse[id].Value
   return w-math.min(w,math.max(0,Progression.Capacity(player)-Rules.BagUsed(player))),w+math.min(bag[id].Value,math.max(0,Progression.WarehouseCapacity(player)-Rules.Count(warehouse))),w
  end
  local update=UI.Slider(row,range,function(target)
   local delta=target-warehouse[id].Value
   left.Text=id.."\nBag: "..(bag[id].Value-delta)
   right.Text="Warehouse\n"..target
   caption.Text=delta==0 and "← withdraw • deposit →" or (delta>0 and "Deposit "..delta or "Withdraw "..-delta)
  end,function(target)
   remotes.GameRequest:FireServer("Transfer",id,target-warehouse[id].Value)
  end)
  watch(update)
 end
 local text=UI.Text(footer,"",UDim2.fromScale(1,1))
 watch(function() text.Text="Bag "..Rules.BagUsed(player).."/"..Progression.Capacity(player).."    |    Warehouse "..Rules.Count(warehouse).."/"..Progression.WarehouseCapacity(player).."\nDrag a slider to transfer. Transfers stop at available space." end)
end
local function drawInventory()
 local grid=Instance.new("Frame"); grid.Size=UDim2.new(1,-12,0,0); grid.AutomaticSize=Enum.AutomaticSize.Y; grid.BackgroundTransparency=1; grid.Parent=body
 local layout=Instance.new("UIGridLayout"); layout.CellSize=UDim2.fromOffset(120,112); layout.CellPadding=UDim2.fromOffset(9,9); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=grid
 local count=0
 for _,id in ipairs(Config.InventoryOreOrder) do
  local n=bag[id].Value
  if n>0 then
   count+=1
   local card=UI.Button(grid,id.."\n\n"..n,UDim2.fromOffset(120,112))
   card.Name=id.."Stack"; card.LayoutOrder=count; card.BackgroundColor3=Config.Ores[id].Color; card.TextStrokeTransparency=.5
  end
 end
 for _,stack in ipairs(miners:GetChildren()) do
  local definition=Rules.Build(stack:GetAttribute("Build"))
  if definition then
   count+=1
   local card=UI.Button(grid,"Miner\n"..Config.Heads[definition.Head].Name.."\n"..Config.Engines[definition.Engine].Name.."\n"..Config.Baskets[definition.Basket].Name.."\n"..Config.Frames[definition.Frame].Name.."\nDrill "..math.floor((stack:GetAttribute("HeadDurability") or Config.Heads[definition.Head].Durability)/Config.Heads[definition.Head].Durability*100).."%",UDim2.fromOffset(120,112))
   card.TextSize=12; card.Name=stack.Name; card.LayoutOrder=1000+count
  end
 end
 for _,item in ipairs(picks:GetChildren()) do
  local definition=Config.Pickaxes[item:GetAttribute("Kind")]
  if definition then
   count+=1
   local card=UI.Button(grid,definition.Name.." pickaxe\n"..item:GetAttribute("Durability").." / "..definition.Durability.."\nClick to equip",UDim2.fromOffset(120,112),nil,function() request("EquipPickaxe",item.Name) end)
   card.Name=item.Name; card.TextSize=13; card.LayoutOrder=100+definition.Strength
  end
 end
 if count==0 then grid:Destroy(); labelRow("Your bag is empty. Mine ore or build a miner.",90) end
 UI.Button(footer,"Close bag [B]",UDim2.fromScale(1,1),nil,function() open(nearShop) end)
end
local function componentColor(kind,id)
 if kind=="Head" then return Config.Ores[Config.OreOrder[math.min(#Config.OreOrder,Config.Heads[id].Strength-1)]].Color end
 return kind=="Engine" and Color3.fromRGB(76,127,157) or Color3.fromRGB(160,115,65)
end
local function drawMinerShop()
 if not minerPage then
  local new=UI.Button(UI.Row(body,60),"NEW MINER",UDim2.fromScale(1,1),nil,function() minerPage="Build";editingMiner=nil;build={Head="H1",Engine="E1",Basket="B1",Frame="F1"};render() end)
  new.Name="NewMiner"
  labelRow("EDIT A MINER IN YOUR BAG",34)
  local count=0
  for _,item in ipairs(miners:GetChildren()) do
   local spec=Rules.Build(item:GetAttribute("Build"))
   if spec then
    count+=1
    local health=item:GetAttribute("HeadDurability") or Config.Heads[spec.Head].Durability
    local button=UI.Button(UI.Row(body,86),Config.Heads[spec.Head].Name.." • "..Config.Engines[spec.Engine].Name.."\n"..Config.Baskets[spec.Basket].Name.." • "..Config.Frames[spec.Frame].Name.."\nDrill "..math.floor(health/Config.Heads[spec.Head].Durability*100).."% • #"..item.Name:sub(1,6),UDim2.fromScale(1,1),nil,function() editingMiner=item.Name;minerPage="Build";build={Head=spec.Head,Engine=spec.Engine,Basket=spec.Basket,Frame=spec.Frame};render() end)
    button.Name="EditMiner_"..item.Name
   end
  end
  if count==0 then labelRow("No miners in your bag. Build one, or retrieve an installed miner to edit it.",66) end
  UI.Text(footer,"Editing replaces selected parts at their full cash and ore price. Existing parts receive no credit.",UDim2.fromScale(1,1))
  return
 end
 local maps={Head=Config.Heads,Engine=Config.Engines,Basket=Config.Baskets,Frame=Config.Frames}
 local orders={Head=Config.HeadOrder,Engine=Config.EngineOrder,Basket=Config.BasketOrder,Frame=Config.FrameOrder}
 UI.Button(UI.Row(body,38),editingMiner and "← Miner menu • EDIT MINER" or "← Miner menu • NEW MINER",UDim2.fromScale(1,1),nil,function() minerPage=nil;editingMiner=nil;picker=nil;render() end)
 local stage=UI.Row(body,math.max(130,body.AbsoluteSize.Y-46)); stage.Name="MinerBuildStage"
 local resize=body:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() stage.Size=UDim2.new(1,-12,0,math.max(130,body.AbsoluteSize.Y-46)) end)
 stage.Destroying:Connect(function() resize:Disconnect() end)
 MinerPreview.Create(stage,build,function(category) if maps[category] then picker=category;render() end end)
 local info=UI.Text(footer,"",UDim2.new(1,-165,1,0),UDim2.new(),13)
 local function key() return build.Head.."|"..build.Engine.."|"..build.Basket.."|"..build.Frame end
 local buy=UI.Button(footer,"Build miner",UDim2.fromOffset(155,62),UDim2.new(1,-155,0,5),function() if editingMiner then request("EditMiner",editingMiner,key()) else request("Miners",key()) end end)
 watch(function()
  local item=editingMiner and miners:FindFirstChild(editingMiner)
  local quote,changed
  if editingMiner then if item then quote,changed=Rules.EditQuote(item:GetAttribute("Build"),key()) end else quote=Rules.Quote(key());changed=true end
  if not quote then info.Text="Miner no longer in your bag.";buy.Active=false;return end
  info.Text=quoteText(quote).."\nUses bag ores first, then warehouse ores."
  buy.Active=changed==true
  buy.Text=editingMiner and not changed and "No changes" or (editingMiner and "Apply changes" or "Build miner").."\n$"..quote.Cash
 end)
 if picker then
  local category=picker
  componentPopup=Instance.new("Frame"); componentPopup.Name="MinerComponentPopup"; componentPopup.Size=UDim2.new(1,-20,1,-62); componentPopup.Position=UDim2.fromOffset(10,52)
  componentPopup.BackgroundColor3=UI.Colors.Panel; componentPopup.ZIndex=40; componentPopup.Parent=panel
  UI.Text(componentPopup,"CHOOSE "..string.upper(category),UDim2.new(1,-120,0,38),UDim2.fromOffset(8,0),18)
  UI.Button(componentPopup,"Close",UDim2.fromOffset(95,34),UDim2.new(1,-103,0,3),function() picker=nil;render() end)
  local options=UI.Scroll(componentPopup,UDim2.new(1,-12,1,-48),UDim2.fromOffset(6,42))
  for _,id in ipairs(orders[category]) do
   local definition=maps[category][id]
   local row=UI.Row(options,100)
   local detail=category=="Head" and ("Mines through "..Config.OreOrder[math.min(#Config.OreOrder,definition.Strength-1)]) or category=="Engine" and string.format("%.2fs per cycle",definition.Interval) or category=="Basket" and (definition.Capacity.." ore capacity") or definition.Description
   UI.Text(row,definition.Name.."\n"..detail.."\n"..quoteText({Cash=definition.Price,Ores=definition.Costs}),UDim2.new(1,-128,1,0),UDim2.fromOffset(6,0),13)
   local choose=UI.Button(row,build[category]==id and "Selected" or "Choose",UDim2.fromOffset(110,54),UDim2.new(1,-118,0,23),function() build[category]=id;picker=nil;render() end)
   choose.Name="Choose"..id
  end
  for _,v in ipairs(componentPopup:GetDescendants()) do if v:IsA("GuiObject") then v.ZIndex=41 end end
 end
end
local function drawSpot()
 local spotId=selectedSpot
 local record=placements:FindFirstChild(spotId)
 if record then
  local repair=UI.Button(UI.Row(body,88),"",UDim2.fromScale(1,1),nil,function() remotes.GameRequest:FireServer("RepairMiner",spotId) end)
  repair.Name="RepairMiner"
  watch(function()
   local spec=Rules.Build(record:GetAttribute("Build"));if not spec then return end
   local available={};for ore in pairs(Config.Heads[spec.Head].Costs) do available[ore]=bag[ore].Value+warehouse[ore].Value end
   local q=Rules.Repair(spec.Head,record:GetAttribute("HeadDurability") or Config.Heads[spec.Head].Durability,available)
   local costs={};for _,ore in ipairs(Config.InventoryOreOrder) do if (q.Costs[ore] or 0)>0 then table.insert(costs,q.Costs[ore].." "..ore) end end
   repair.Text="DRILL "..math.floor(q.Remaining/q.Max*100).."% • "..q.Remaining.."/"..q.Max.."\n"..(q.Gain>0 and "Repair +"..q.Gain.." for "..table.concat(costs," + ") or q.Remaining==q.Max and "Fully repaired" or "Bring drill-head ore materials to repair")
  end)
 end
 local current=UI.Button(UI.Row(body,90),"",UDim2.fromScale(1,1),nil,function() remotes.GameRequest:FireServer("Place",spotId,"") end)
 current.Name="InstalledMiner"
 watch(function()
  local record=placements:FindFirstChild(spotId)
  local definition=record and Rules.Build(record:GetAttribute("Build"))
  current.Text=definition and ("INSTALLED: "..Config.Heads[definition.Head].Name.."\n"..Config.Engines[definition.Engine].Name.." • "..Config.Baskets[definition.Basket].Name.."\nBasket "..(record:GetAttribute("Stored") or 0).."/"..Config.Baskets[definition.Basket].Capacity.." • "..Config.Frames[definition.Frame].Name.." • Click to return to bag") or "EMPTY SPOT\nChoose a miner below to install it."
 end)
 labelRow("MINERS IN YOUR BAG • Click one to place or swap",38)
 local available=0
 for _,stack in ipairs(miners:GetChildren()) do
  local definition=Rules.Build(stack:GetAttribute("Build"))
  if definition then
   available+=1
   local key=stack.Name
   UI.Button(UI.Row(body,82),Config.Heads[definition.Head].Name.." • "..Config.Engines[definition.Engine].Name.."\n"..Config.Baskets[definition.Basket].Name.." • "..Config.Frames[definition.Frame].Name.." • individual miner",UDim2.fromScale(1,1),nil,function() remotes.GameRequest:FireServer("Place",spotId,key) end)
  end
 end
 if available==0 then labelRow("No miners in your bag. Build one at the miners shop.",65) end
 UI.Button(footer,"Close [F] • Walk up to installed miners to collect",UDim2.fromScale(1,1),nil,function() open(nil) end)
end
render=function()
 refreshers={}; if componentPopup then componentPopup:Destroy();componentPopup=nil end; UI.Clear(body); emptyFooter(); sellHeld=false
 inventoryButton.Visible=mode==nil
 menuCore(mode~=nil)
 if not mode then panel.Visible=false; return end
 panel.Visible=true
 local titles={Pickaxes="PICKAXE SHOP",Upgrades="UPGRADES",Sell="SELL ORE",Warehouse="WAREHOUSE",Miners="MINERS WORKSHOP",Inventory="BAG",Spot="MINER SPOT"}
 title.Text=(titles[mode] or mode).."  |  $"..cash.Value
 if mode=="Pickaxes" then drawPickaxes() elseif mode=="Upgrades" then drawUpgrades() elseif mode=="Sell" then drawSell()
 elseif mode=="Warehouse" then drawWarehouse() elseif mode=="Miners" then drawMinerShop() elseif mode=="Inventory" then drawInventory() elseif mode=="Spot" then drawSpot() end
end
open=function(nextMode)
 if nextMode==mode then return end
 mode=nextMode; picker=nil;minerPage=nil;editingMiner=nil
 player:SetAttribute("LocalShopActive",mode~=nil)
 if mode=="Sell" then for _,id in ipairs(Config.InventoryOreOrder) do selection[id]=bag[id].Value end end
 render()
end
local function toggleInventory() if mode=="Inventory" then open(nearShop) else open("Inventory") end end
inventoryButton.Activated:Connect(toggleInventory)
Actions:BindActionAtPriority("OpenInventory",function(_,state)
 if state==Enum.UserInputState.Begin and not Input:GetFocusedTextBox() then toggleInventory(); return Enum.ContextActionResult.Sink end
 return Enum.ContextActionResult.Pass
end,false,3000,Enum.KeyCode.B)
Actions:BindActionAtPriority("HoldToSell",function(_,state)
 if mode~="Sell" or Input:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
 if state==Enum.UserInputState.Begin then sellHeld=true; sellStarted=os.clock()
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then sellHeld=false end
 return Enum.ContextActionResult.Sink
end,false,3000,Enum.KeyCode.E,Enum.KeyCode.ButtonX)
Actions:BindAction("ManageMiner",function(_,state)
 if state==Enum.UserInputState.Begin and nearSpot and not Input:GetFocusedTextBox() then
  selectedSpot=nearSpot.Name; if mode=="Spot" then open(nil) else open("Spot") end; return Enum.ContextActionResult.Sink
 end
 return Enum.ContextActionResult.Pass
end,true,Enum.KeyCode.F,Enum.KeyCode.ButtonY)
Actions:SetTitle("ManageMiner","Miners")
Actions:SetPosition("ManageMiner",UDim2.fromScale(.55,.65))
Input.WindowFocusReleased:Connect(function() sellHeld=false end)
local function distance(root,part)
 local p,h=part.CFrame:PointToObjectSpace(root.Position),part.Size/2
 return (p-Vector3.new(math.clamp(p.X,-h.X,h.X),math.clamp(p.Y,-h.Y,h.Y),math.clamp(p.Z,-h.Z,h.Z))).Magnitude
end
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
 elapsed+=dt; if elapsed<.1 then return end; elapsed=0
 local character=player.Character; local root=character and character:FindFirstChild("HumanoidRootPart")
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local map=workspace:FindFirstChild("MiningValley")
 local nextShop,nextSpot
 if root and humanoid and humanoid.Health>0 and map and player:GetAttribute("ProfileReady") then
  for _,entry in ipairs({{"PickaxeShop","Pickaxes"},{"UpgradeShop","Upgrades"},{"SellShop","Sell"},{"WarehouseShop","Warehouse"},{"MinersShop","Miners"}}) do
   local part=map:FindFirstChild(entry[1]); if part and distance(root,part)<=Config.ShopRange then nextShop=entry[2]; break end
  end
  local best=Config.SpotRange
  for _,spot in ipairs(map.MinerSpots:GetChildren()) do local d=distance(root,spot); if d<=best then best=d; nextSpot=spot end end
 end
 if nextShop~=nearShop then
  nearShop=nextShop
  if nextShop then open(nextShop) elseif mode~="Inventory" and mode~="Spot" then open(nil) end
 end
 nearSpot=nextSpot
 if mode=="Spot" and (not nearSpot or nearSpot.Name~=selectedSpot) then open(nil) end
 local touch=Actions:GetButton("ManageMiner"); if touch then touch.Visible=nearSpot~=nil and nearShop==nil end
 spotHint.Text=nearSpot and nearShop==nil and mode==nil and ("[F] Manage "..(nearSpot:GetAttribute("RepairOnly") and "repair bay" or nearSpot:GetAttribute("OreType").." miner")) or ""
 if not root or not humanoid or humanoid.Health<=0 then open(nil) end
 refresh()
end)
local queued=false
local function changed(structural)
 if structural and (mode=="Inventory" or mode=="Spot" or mode=="Miners" and not minerPage) then
  if queued then return end; queued=true
  task.defer(function() queued=false; render() end)
 else refresh() end
end
for _,folder in ipairs({bag,warehouse,miners}) do
 for _,v in ipairs(folder:GetChildren()) do if v:IsA("IntValue") then v.Changed:Connect(function() changed(true) end) else v.AttributeChanged:Connect(function() changed(true) end) end end
 folder.ChildAdded:Connect(function(v) if v:IsA("IntValue") then v.Changed:Connect(function() changed(true) end) else v.AttributeChanged:Connect(function() changed(true) end) end; changed(true) end)
 folder.ChildRemoved:Connect(function() changed(true) end)
end
placements.ChildAdded:Connect(function() changed(true) end); placements.ChildRemoved:Connect(function() changed(true) end)
picks.ChildAdded:Connect(function() changed(true) end); picks.ChildRemoved:Connect(function() changed(true) end)
for _,item in ipairs(picks:GetChildren()) do item.AttributeChanged:Connect(function() changed(true) end) end
picks.ChildAdded:Connect(function(item) item.AttributeChanged:Connect(function() changed(true) end) end)
player.AttributeChanged:Connect(refresh)
cash.Changed:Connect(function() if mode then title.Text=title.Text:gsub("%$%d+$","$"..cash.Value) end; refresh() end)
local toastRevision=0
local toastTween
remotes.Feedback.OnClientEvent:Connect(function(message)
 if message=="Miner updated. New components charged at full price." and mode=="Miners" then minerPage=nil;editingMiner=nil;picker=nil;render() end
 if toastTween then toastTween:Cancel() end
 toastRevision+=1; local revision=toastRevision; toast.Text=message; toast.TextTransparency=0
 local mining=message:match("^%+%d+ ")~=nil
 task.delay(mining and .4 or 2.5,function()
  if toastRevision~=revision then return end
  toastTween=game:GetService("TweenService"):Create(toast,TweenInfo.new(.25),{TextTransparency=1}); toastTween:Play()
 end)
end)
