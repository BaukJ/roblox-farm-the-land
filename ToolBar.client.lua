-- Our shortcut UI equips real Roblox Tools; the server still validates every use.
local player=game.Players.LocalPlayer
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local Run=game:GetService("RunService")
local StarterGui=game:GetService("StarterGui")
local remotes=game.ReplicatedStorage:WaitForChild("Mining")
local Rules=require(remotes.Rules)
local Belt=require(remotes.ToolbeltRules)
local Cart=require(remotes.MinecartRules)
local Config=require(remotes.Config)
local Progression=require(remotes.Progression)
local UI=require(remotes.UI)
local interface=player:WaitForChild("PlayerGui"):WaitForChild("GameInterface")
local toggle=interface:WaitForChild("ToggleBag")
local equipEvent=interface:WaitForChild("EquipBeltItem")
local function notify(message) local event=interface:FindFirstChild("LocalToast");if event then event:Fire(message) end end
player:SetAttribute("LocalCustomToolbelt",true)
local function disableNative()
 local ok=pcall(StarterGui.SetCoreGuiEnabled,StarterGui,Enum.CoreGuiType.Backpack,false)
 if not ok then task.delay(.5,disableNative) end
end
disableNative()
local gui=Instance.new("ScreenGui")
gui.Name="Toolbelt";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=30;gui.Parent=player.PlayerGui
local root=Instance.new("Frame")
root.Name="Bar";root.BackgroundTransparency=1;root.Size=UDim2.new(1,-24,0,76);root.Position=UDim2.new(0,12,1,-82);root.Parent=gui
local bag,bagLabel=UI.ItemTile(root,"BagButton","Bag","Bag",nil,function() toggle:Fire() end)
local fill=Instance.new("Frame")
fill.Name="CapacityFill";fill.BorderSizePixel=0;fill.BackgroundTransparency=.45;fill.AnchorPoint=Vector2.new(0,1);fill.Position=UDim2.fromScale(0,1);fill.Size=UDim2.fromScale(1,0);fill.Parent=bag
local cart,cartLabel=UI.ItemTile(root,"MinecartBox","Minecart\n0/100","Minecart",nil,function() end)
cart.Active=false;cart.AutoButtonColor=false;cart.Visible=false
local cartFill=fill:Clone();cartFill.Parent=cart
local strip=Instance.new("ScrollingFrame")
strip.Name="Items";strip.BackgroundTransparency=1;strip.BorderSizePixel=0;strip.ScrollBarThickness=3;strip.ScrollingDirection=Enum.ScrollingDirection.X;strip.ElasticBehavior=Enum.ElasticBehavior.WhenScrollable;strip.CanvasSize=UDim2.new();strip.Parent=root
local layout=Instance.new("UIListLayout")
layout.FillDirection=Enum.FillDirection.Horizontal;layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Padding=UDim.new(0,6);layout.Parent=strip
local previous,nextButton
previous=UI.Button(root,"‹",UDim2.fromOffset(22,28),nil,function() strip.CanvasPosition=Vector2.new(math.max(0,strip.CanvasPosition.X-240),0) end)
nextButton=UI.Button(root,"›",UDim2.fromOffset(22,28),nil,function() strip.CanvasPosition=Vector2.new(math.min(math.max(0,strip.AbsoluteCanvasSize.X-strip.AbsoluteSize.X),strip.CanvasPosition.X+240),0) end)
previous.Name="ScrollLeft";nextButton.Name="ScrollRight";previous.ZIndex=6;nextButton.ZIndex=6
local slots=Belt.Decode(player:GetAttribute("ToolbeltSlots"))
local buttons={};local dragging;local signature="";local cardWidth,cardHeight=76,72
local Farm=Config.Features.Crops and require(remotes.FarmCatalog)
local function info(key)
 if Farm then
  local crop,kind=Farm.Item(key)
  if crop then
   local bag=player:FindFirstChild("FarmBag")
   local count=bag and bag:FindFirstChild(key)
   return (kind=="Seed" and crop.Name or crop.Produce).." ×"..(count and count.Value or 0),"Farm"..kind,Color3.fromHex(crop.Color),nil,crop.Category=="Grains" and not crop.Candy and crop.Category or crop.Id
  end
 end
 if Belt.IsOre(key) then local id=key:sub(5);local bag=player:FindFirstChild("Inventory");local ore=bag and bag:FindFirstChild(id);return id.." ×"..(ore and ore.Value or 0),"Ore",Config.Ores[id].Color end
 if key=="SpannerUses" then local n=player:GetAttribute(key) or 0;return "Wrench ×"..math.ceil(n/Config.Spanner.Uses),"Spanner",nil,n>0 and ((n-1)%Config.Spanner.Uses+1)/Config.Spanner.Uses or 0 end
 if key=="Torches" then return "Torch ×"..(player:GetAttribute(key) or 0),"Torch",nil,Rules.TorchFraction(player) end
 if key=="Bread" then return "Bread ×"..(player:GetAttribute(key) or 0),"Bread" end
 if key=="Cake" then return "Cake ×"..(player:GetAttribute(key) or 0),"Cake",nil,Rules.CakeCharges(player)/3 end
 if key=="EnergyFudge" then return "Energy Fudge ×"..(player:GetAttribute(key) or 0),"EnergyFudge" end
 if key=="Snowballs" then return "Snowball ×"..(player:GetAttribute(key) or 0),"Snowball" end
 if key=="SuperBoosts" then return "Super-boost ×"..(player:GetAttribute(key) or 0),"SuperBoost" end
 if key=="HotChocolates" then return "Cocoa ×"..(player:GetAttribute(key) or 0),"HotChocolate",nil,Rules.CocoaSips(player)/2 end
 if key=="EnergyDrinks" then return "Drink ×"..(player:GetAttribute(key) or 0),"EnergyDrink",nil,Rules.DrinkCharges(player)/4 end
 local can=Config.Features.Crops and Config.FarmWateringCans[key]
 if can then
  local uses=player:GetAttribute(key) or 0
  local maximum=can.Uses
  local remaining=uses>0 and (uses-1)%maximum+1 or 0
  return can.Name,"WateringCan",nil,remaining/maximum,key
 end
 if key=="TeleportCrystals" then return "Orb ×"..(player:GetAttribute(key) or 0),"TeleportCrystal",nil,Rules.OrbCharges(player)/3 end
 local clearing=Config.Features.Crops and Config.FarmClearingTools[key]
 if clearing then
  local uses=player:GetAttribute(key) or 0
  return clearing.Name.." ×"..math.ceil(uses/clearing.Uses),"FarmClearingTool",Color3.fromRGB(197,207,211),uses>0 and ((uses-1)%clearing.Uses+1)/clearing.Uses or 0,clearing.Kind
 end
 local kind=key:match("^PickaxeStack:(.+)$");local d=kind and Config.Pickaxes[kind]
 local stack=d and Rules.PickaxeStack(player,kind)
 if stack and stack.Count>0 then return d.Name.." ×"..stack.Count,"Pickaxe",d.Color,stack.Remaining/stack.Max,kind end
 return "Empty",nil
end
local function toolKey(tool)
 if not tool then return end
 local plantable=Farm and tool:GetAttribute("FarmPlantable")
 if plantable then return plantable end
 if tool:GetAttribute("PickaxeId") then return "PickaxeStack:"..tool:GetAttribute("PickaxeId") end
 if tool:GetAttribute("SpannerTool") then return "SpannerUses" end
 if tool:GetAttribute("TorchTool") then return "Torches" end
 if tool:GetAttribute("BreadTool") then return "Bread" end
 if tool:GetAttribute("CakeTool") then return "Cake" end
 if tool:GetAttribute("EnergyFudgeTool") then return "EnergyFudge" end
 if tool:GetAttribute("SnowballTool") then return "Snowballs" end
 if tool:GetAttribute("SuperBoostTool") then return "SuperBoosts" end
 if tool:GetAttribute("HotChocolateTool") then return "HotChocolates" end
 if tool:GetAttribute("EnergyDrinkTool") then return "EnergyDrinks" end
 local can=tool:GetAttribute("WateringCanTool")
 if can then return can end
 local clearing=tool:GetAttribute("FarmClearingTool")
 if clearing then return clearing end
 if tool:GetAttribute("TeleportCrystalTool") then return "TeleportCrystals" end
end
local function findTool(key)
 if not key or key=="" then return end
 local character=player.Character
 local backpack=player:FindFirstChildOfClass("Backpack")
 for _,container in {character,backpack} do
  if container then
   for _,tool in container:GetChildren() do
    if tool:IsA("Tool") and toolKey(tool)==key then return tool end
   end
  end
 end
end
local function usable()
 if not player:GetAttribute("ProfileReady") then return false end
 if player:GetAttribute("LocalShopActive") and not player:GetAttribute("LocalBagOpen") then return false end
 for _,name in {"LocalMerchantActive","LocalDailyActive","LocalGiftActive","LocalSantaActive","LocalLevelActive","LocalTutorialActive","LocalSettingsActive","Teleporting","LocalDebugEnabled"} do if player:GetAttribute(name) then return false end end
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 return h and h.Health>0
end
local function equip(key)
 if not usable() or key=="" or os.clock()<(player:GetAttribute("LocalBeltSuppressClickUntil") or 0) then return end
 if Belt.IsOre(key) then return end
 if not Belt.Has(player,key) then
  if key=="TeleportCrystals" then
   if Rules.BagUsed(player)>=Progression.Capacity(player) then notify("Your bag is full. Make room for a village teleport orb.")
   else local offers=interface:FindFirstChild("OpenPurchaseOffers");if offers then offers:Fire("Orbs") end end
  else notify("None left in your bag.") end
  return
 end
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local character=player.Character
 local tool=character and character:FindFirstChildOfClass("Tool")
 if h and toolKey(tool)==key then
  h:UnequipTools()
 elseif h then
  local available=findTool(key)
  if available then
   h:EquipTool(available)
  else
   -- Some farm tools are first created by the server when selected.
   equipEvent:Fire(key)
  end
 else
  equipEvent:Fire(key)
 end
 if player:GetAttribute("LocalBagOpen") then toggle:Fire() end
end
local function updateStackCount(button,count)
 local track=button:FindFirstChild("DurabilityBar") or button:FindFirstChild("StackBar")
 if not track then
  track=Instance.new("Frame")
  track.Name="StackBar"
  track.BackgroundColor3=UI.Colors.Panel
  track.BorderSizePixel=0
  track.ZIndex=5
  track.Parent=button
 end
 local text=track:FindFirstChild("StackCount")
 if not text then
  text=UI.Text(track,"",UDim2.fromScale(1,1),nil,12)
  text.Name="StackCount"
  text.ZIndex=7
  text.TextColor3=Color3.new(1,1,1)
  text.TextStrokeColor3=Color3.new(0,0,0)
  text.TextStrokeTransparency=0
  text.Font=Enum.Font.GothamBold
  track.Size=UDim2.new(1,-6,0,16)
  track.AnchorPoint=Vector2.new(0,1)
  track.Position=UDim2.new(0,3,1,-3)
  button.Caption.Size=UDim2.new(1,-6,.58,-18)
 end
 text.Text=count
end

local function showShortcutNumbers()
 return Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
end
local function sizeBar()
 local editing=player:GetAttribute("LocalBagOpen")==true
 local count=0
 for i,button in buttons do
  local visible=editing or Belt.Has(player,slots[i])
  button.Visible=visible
  if visible then count+=1 end
 end
 local mobile=Input.TouchEnabled
 cardWidth=mobile and 70 or 82;cardHeight=mobile and 68 or 76
 root.Size=UDim2.new(1,-72,0,cardHeight+4);root.Position=UDim2.new(0,12,1,-cardHeight-10)
 bag.Size=UDim2.fromOffset(cardWidth+8,cardHeight)
 cart.Size=bag.Size;cart.Position=UDim2.fromOffset(0,-cardHeight-6)
 local start=cardWidth+18
 local available=math.max(40,root.AbsoluteSize.X-start)
 local content=count>0 and count*(cardWidth+6)-6 or 0
 local width=math.min(available,content)
 strip.Size=UDim2.fromOffset(width,cardHeight+4)
 strip.Position=UDim2.fromOffset(start+(available-width)/2,0)
 strip.CanvasSize=UDim2.fromOffset(content,cardHeight)
 local overflow=content>width+1
 previous.Visible=overflow;nextButton.Visible=overflow
 previous.Position=UDim2.fromOffset(strip.Position.X.Offset,cardHeight/2-14)
 nextButton.Position=UDim2.fromOffset(strip.Position.X.Offset+width-22,cardHeight/2-14)
 for _,button in buttons do button.Size=UDim2.fromOffset(cardWidth,cardHeight) end
 -- Reserve the bottom strip for shortcuts rather than covering the native joystick/jump.
 local touch=player.PlayerGui:FindFirstChild("TouchGui")
 local controls=touch and touch:FindFirstChild("TouchControlFrame")
 if controls and mobile then controls.Size=UDim2.new(1,0,1,-86-(cart.Visible and cardHeight+6 or 0)) end
end
local function redraw()
 if dragging then return end
 slots=Belt.Decode(player:GetAttribute("ToolbeltSlots"))
 for _,button in buttons do button:Destroy() end;buttons={}
 for i=1,10 do
  local key=slots[i];local caption,kind,color,fraction,variant=info(key)
  local button,label,view
  if kind then button,label,view=UI.ItemTile(strip,"Slot"..i,caption,kind,color,function() equip(key) end,variant)
  else
   button=UI.Button(strip,"",UDim2.new(),nil,function() end)
   label=UI.Text(button,"Drop item here",UDim2.new(1,-4,1,-20),UDim2.fromOffset(2,20),11)
  end
  button:SetAttribute("BeltSlot",i);button:SetAttribute("BeltKey",key);button.LayoutOrder=i
  label.TextSize=11
  if kind then label.Size=UDim2.new(1,-6,.58,0);label.Position=UDim2.new(0,3,.42,0) else label.Visible=player:GetAttribute("LocalBagOpen")==true end
  if kind and not Belt.Has(player,key) then button.BackgroundColor3=Color3.fromRGB(56,61,68);view.ImageTransparency=.65;label.TextColor3=Color3.fromRGB(159,164,171) end
  local hotkey=UI.Text(button,i==10 and "0" or tostring(i),UDim2.fromOffset(18,18),UDim2.fromOffset(3,1),12)
  hotkey.Visible=showShortcutNumbers()
  hotkey.Name="Hotkey";hotkey.ZIndex=4;hotkey.BackgroundColor3=UI.Colors.Panel;hotkey.BackgroundTransparency=.25
  local marker=Instance.new("Frame")
  marker.Name="EquippedMarker";marker.BackgroundTransparency=1;marker.BorderSizePixel=0
  marker.Position=UDim2.fromOffset(2,2);marker.Size=UDim2.new(1,-4,1,-4)
  marker.ZIndex=button.ZIndex+2;marker.Visible=false;marker.Active=false;marker.Parent=button
  local markerCorner=Instance.new("UICorner")
  markerCorner.CornerRadius=UDim.new(0,5);markerCorner.Parent=marker
  local markerStroke=Instance.new("UIStroke")
  markerStroke.Name="GoldStroke";markerStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  markerStroke.Color=UI.Colors.Gold;markerStroke.Thickness=1.5;markerStroke.Parent=marker
  if fraction then UI.Durability(button,fraction) end
  buttons[i]=button
 end
 sizeBar()
end
Input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
 for _,button in buttons do button.Hotkey.Visible=showShortcutNumbers() end
end)

local function at(position,object)
 local a,s=object.AbsolutePosition,object.AbsoluteSize
 return position.X>=a.X and position.Y>=a.Y and position.X<=a.X+s.X and position.Y<=a.Y+s.Y
end
local function finish(cancel)
 local drag=dragging;if not drag then return end;dragging=nil
 strip.ScrollingEnabled=true
 if drag.Scroll then drag.Scroll.ScrollingEnabled=drag.WasScrolling end
 if drag.Ghost then drag.Ghost:Destroy() end
 if not cancel and drag.Active and player:GetAttribute("LocalBagOpen") then
  local current=Belt.Decode(player:GetAttribute("ToolbeltSlots"))
  local origin=table.find(current,drag.Key)
  if at(drag.Position,strip) then
   local index=math.clamp(math.floor((drag.Position.X-strip.AbsolutePosition.X+strip.CanvasPosition.X)/(cardWidth+6))+1,1,10)
   if origin then current[origin],current[index]=current[index],drag.Key else current[index]=drag.Key end
   remotes.GameRequest:FireServer("Toolbelt",current)
  elseif origin then current[origin]="";remotes.GameRequest:FireServer("Toolbelt",current) end
 end
 if drag.Active then player:SetAttribute("LocalBeltSuppressClickUntil",os.clock()+.35) end
 signature="";redraw()
end
local function beginDrag(input)
 if not gui.Enabled or not player:GetAttribute("LocalBagOpen") then return end
 if interface:FindFirstChild("PickaxeStats") or interface:FindFirstChild("CropDetails") then return end
 if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
 local point=Vector2.new(input.Position.X,input.Position.Y)
 for _,hit in player.PlayerGui:GetGuiObjectsAtPosition(point.X,point.Y) do
  local object=hit
  while object and object~=player.PlayerGui do
   local key=object:GetAttribute("BeltKey")
   if key and key~="" then
    local details=object:FindFirstChild("PickaxeInfo") or object:FindFirstChild("CropInfo")
    if details and at(point,details) then return end
    dragging={Key=key,Input=input,Start=point,Position=point,Time=os.clock(),Source=object}
    local parent=object.Parent
    while parent and parent~=player.PlayerGui do
     if parent:IsA("ScrollingFrame") then dragging.Scroll=parent;dragging.WasScrolling=parent.ScrollingEnabled;break end
     parent=parent.Parent
    end
    return
   end
   object=object.Parent
  end
 end
end
Input.InputBegan:Connect(beginDrag)
Input.InputChanged:Connect(function(input)
 local drag=dragging
 if not drag or not (input==drag.Input or input.UserInputType==Enum.UserInputType.MouseMovement) then return end
 drag.Position=Vector2.new(input.Position.X,input.Position.Y)
 local distance=(drag.Position-drag.Start).Magnitude
 if not drag.Active and distance>8 then
  if drag.Input.UserInputType==Enum.UserInputType.Touch and os.clock()-drag.Time<.22 then finish(true);return end
  drag.Active=true;player:SetAttribute("LocalBeltSuppressClickUntil",os.clock()+60)
  if drag.Scroll then drag.Scroll.ScrollingEnabled=false end;strip.ScrollingEnabled=false
  local caption,kind,color,fraction,variant=info(drag.Key)
  drag.Ghost=UI.ItemTile(gui,"DraggedItem",caption,kind,color,nil,variant)
  if fraction then UI.Durability(drag.Ghost,fraction) end
  drag.Ghost.Size=UDim2.fromOffset(82,76);drag.Ghost.AnchorPoint=Vector2.new(.5,.5)
 end
 if drag.Active then drag.Ghost.Position=UDim2.fromOffset(drag.Position.X,drag.Position.Y) end
end)
Input.InputEnded:Connect(function(input)
 if dragging and (input==dragging.Input or input.UserInputType==Enum.UserInputType.MouseButton1) then finish(false) end
end)
Input.WindowFocusReleased:Connect(function() finish(true) end)
player.CharacterRemoving:Connect(function() finish(true) end)
local keycodes={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,Enum.KeyCode.Five,Enum.KeyCode.Six,Enum.KeyCode.Seven,Enum.KeyCode.Eight,Enum.KeyCode.Nine,Enum.KeyCode.Zero}
for i,keycode in keycodes do
 Actions:BindActionAtPriority("BeltSlot"..i,function(_,state)
  if state~=Enum.UserInputState.Begin or Input:GetFocusedTextBox() or not usable() then return Enum.ContextActionResult.Pass end
  equip(Belt.Decode(player:GetAttribute("ToolbeltSlots"))[i]);return Enum.ContextActionResult.Sink
 end,false,3100,keycode)
end
UI.Responsive(gui,sizeBar)
local elapsed=0
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.08 then return end;elapsed=0
 gui.Enabled=usable()==true
 local open=player:GetAttribute("LocalBagOpen")==true
 if dragging and (not gui.Enabled or not open) then finish(true) end
 local used,maximum=Rules.BagUsed(player),Progression.Capacity(player)
 bagLabel.Text=(open and "Close Bag" or "Bag").."\n"..used.."/"..maximum
 local fraction=used/math.max(1,maximum)
 fill.Size=UDim2.fromScale(1,math.clamp(fraction,0,1))
 fill.BackgroundColor3=fraction>=1 and Color3.fromRGB(218,70,68) or fraction>.8 and Color3.fromRGB(231,156,48) or Color3.fromRGB(74,180,108)
 local cartCount=player:GetAttribute("MinecartCount") or 0
 local cartCapacity=Cart.Capacity
 cart.Visible=player:GetAttribute("MinecartOwned")==true and player:GetAttribute("MinecartInRange")==true
 cartLabel.Text="Minecart\n"..cartCount.."/"..cartCapacity
 cartFill.Size=UDim2.fromScale(1,math.clamp(cartCount/cartCapacity,0,1))
 cartFill.BackgroundColor3=cartCount>=cartCapacity and Color3.fromRGB(218,70,68) or cartCount>cartCapacity*.8 and Color3.fromRGB(231,156,48) or Color3.fromRGB(74,180,108)
 local nextSignature=(player:GetAttribute("ToolbeltSlots") or "")..tostring(open)

 if nextSignature~=signature and not dragging then signature=nextSignature;redraw() end
 local selected=toolKey(player.Character and player.Character:FindFirstChildOfClass("Tool"))
 for i,button in buttons do
  local available=slots[i]~="" and Belt.Has(player,slots[i])
  local equipped=available and slots[i]==selected
  button.EquippedMarker.Visible=equipped
  local label=button:FindFirstChild("Caption");local view=button:FindFirstChildOfClass("ViewportFrame")
  if label and view then
   local caption,_,_,fraction=info(slots[i])
   local title,count=caption:match("^(.-) (×%d+)$")
   label.Text=title or caption
   if count then
    updateStackCount(button,count)
   end
   if fraction then UI.Durability(button,fraction) end
   local empty=not available
   view.ImageTransparency=empty and .65 or 0;label.TextColor3=empty and Color3.fromRGB(159,164,171) or UI.Colors.Text
   button.BackgroundColor3=equipped and UI.Colors.Row:Lerp(UI.Colors.Gold,.13) or empty and Color3.fromRGB(56,61,68) or UI.Colors.Row
  end
 end
 if dragging and dragging.Active then
  local x=dragging.Position.X;local left=strip.AbsolutePosition.X
  local direction=x<left+28 and -1 or x>left+strip.AbsoluteSize.X-28 and 1 or 0
  strip.CanvasPosition=Vector2.new(math.clamp(strip.CanvasPosition.X+direction*24,0,math.max(0,strip.AbsoluteCanvasSize.X-strip.AbsoluteSize.X)),0)
 end
 sizeBar()
end)
redraw()
