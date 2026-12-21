local Input=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local TweenService=game:GetService("TweenService")
local UI={}
local hudOptions=require(game:GetService("ReplicatedStorage"):WaitForChild("Mining"):WaitForChild("HudOptions"))
UI.ShopPanelTransparency=.1
UI.TutorialBlue=Color3.fromRGB(39,211,235)
-- Separate decoration leaves purchase/completion styling and input untouched.
function UI.TutorialGlow(button,enabled)
 if not button then return end
 local glow=button:FindFirstChild("TutorialGlow")
 if not glow and enabled then
  glow=Instance.new("Frame");glow.Name="TutorialGlow";glow.BackgroundTransparency=1
  glow.Size=UDim2.new(1,4,1,4);glow.Position=UDim2.fromOffset(-2,-2)
  glow.Active=false;glow.ZIndex=button.ZIndex+3;glow.Parent=button
  for _,layer in {{10,.94},{6,.82},{2,.05}} do
   local rim=Instance.new("Frame");rim.BackgroundTransparency=1;rim.Size=UDim2.fromScale(1,1);rim.ZIndex=glow.ZIndex;rim.Parent=glow
   local corner=button:FindFirstChildOfClass("UICorner")
   local round=Instance.new("UICorner");round.CornerRadius=corner and corner.CornerRadius or UDim.new(0,7);round.Parent=rim
   local stroke=Instance.new("UIStroke");stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
   stroke.Color=UI.TutorialBlue;stroke.Thickness=layer[1];stroke.Transparency=layer[2];stroke.Parent=rim
  end
 end
 if glow then glow.Visible=enabled==true end
end
UI.Colors={Panel=Color3.fromRGB(23,30,39),Row=Color3.fromRGB(39,50,63),Text=Color3.fromRGB(237,242,247),Gold=Color3.fromRGB(244,198,93),Accent=Color3.fromRGB(63,142,112)}
-- Shared HUD positions for built-in controls and game-specific actions.
function UI.HUDLayout(viewport)
 local narrow=viewport.X<600
 -- Keep the quest button clear of the Roblox controls at the left edge.
 local questWidth=narrow and 46 or 60
 -- TopbarInset is the free portion of Roblox's top bar. Its left edge
 -- changes with device safe areas and Roblox's own controls.
 local safeLeft=math.max(0,GuiService.TopbarInset.Min.X)
 local questRight=math.max(narrow and 222 or math.max(240,viewport.X*.33-8),safeLeft+12+questWidth)
 local energyLeft=questRight+8
 local energyWidth=math.max(40,math.min(viewport.X*.38,viewport.X*.73+48-60-energyLeft-8))
 local layout={
  EnergyPosition=UDim2.fromOffset(energyLeft,3),
  EnergySize=narrow and UDim2.new(1,-energyLeft-12,0,25) or UDim2.fromOffset(energyWidth,25),
  CashPosition=UDim2.new(1,-12,0,narrow and 86 or 3),
  CashSize=narrow and UDim2.new(.52,-66,0,25) or UDim2.new(.27,-66,0,25),
  WarehousePosition=UDim2.new(1,-12,0,narrow and 114 or 31),
  XPPosition=narrow and UDim2.fromOffset(12,114) or UDim2.new(.33,0,0,31),
  XPSize=narrow and UDim2.new(.48,-24,0,18) or UDim2.new(.38,0,0,14),
  QuestPosition=UDim2.fromOffset(questRight,3),
  QuestSize=UDim2.fromOffset(narrow and 46 or 60,narrow and 46 or 46),
  ActionSize=UDim2.fromOffset(60,46),
  ActionPosition=UDim2.new(narrow and .48 or .73,48,0,narrow and 86 or 3),
  BreadPosition=narrow and UDim2.fromOffset(-142,-8) or UDim2.fromOffset(-130,48),
  BreadTimePosition=narrow and UDim2.fromOffset(43,10) or UDim2.fromOffset(-35,10),
  ToastY=narrow and 142 or 50,
 }
 if Input.PreferredInput==Enum.PreferredInput.Touch then
  local width=narrow and 46 or 60
  local right=math.max(0,GuiService.TopbarInset.Min.X)+16+width
  local left=right+8
  local availableRight=narrow and viewport.X-12 or viewport.X*.73+48-60-8
  layout.QuestPosition=UDim2.fromOffset(right,3)
  layout.EnergyPosition=UDim2.fromOffset(left,3)
  layout.EnergySize=UDim2.fromOffset(math.max(0,math.min(viewport.X*.38,availableRight-left)),25)
 end
 if hudOptions.Layout then hudOptions.Layout(layout,viewport) end
 return layout
end
function UI.Compact(gui) return Input.TouchEnabled or gui.AbsoluteSize.X<700 or gui.AbsoluteSize.Y<450 end
function UI.Responsive(gui,callback)
 local function update() callback(UI.Compact(gui),gui.AbsoluteSize) end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
 Input:GetPropertyChangedSignal("TouchEnabled"):Connect(update)
 Input:GetPropertyChangedSignal("PreferredInput"):Connect(update)
 GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(update)
 update()
end
-- ContextActionService's button frame is anchored at the bottom-right safe area.
function UI.TouchAction(actions,name,x,y,visible,avoidJump)
 if game.Players.LocalPlayer:GetAttribute("LocalCustomToolbelt") then y+=86 end
 local button=actions:GetButton(name)
 if button then
  button.Size=UDim2.fromOffset(56,56);button.AnchorPoint=Vector2.new(.5,.5)
  button.Position=UDim2.new(1,-x,1,-y);button.Visible=visible
  if avoidJump and visible then
   local touch=game.Players.LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
   local jump=touch and touch:FindFirstChild("JumpButton",true)
   if jump and jump.Visible then
    local parent=button.Parent;local center=parent.AbsolutePosition+parent.AbsoluteSize-Vector2.new(x,y)
    local a,b=jump.AbsolutePosition,jump.AbsolutePosition+jump.AbsoluteSize
    if center.X+40>a.X and center.X-40<b.X and center.Y+40>a.Y and center.Y-40<b.Y then
     button.Position=UDim2.fromOffset(center.X-parent.AbsolutePosition.X,a.Y-parent.AbsolutePosition.Y-40)
    end
   end
  end
 end
end
-- Place a touch action on a quarter-circle around Roblox's Jump button.
function UI.TouchActionAroundJump(actions,name,angleDegrees,radius,visible)
 local button=actions:GetButton(name)
 if not button then return end
 button.Size=UDim2.fromOffset(56,56);button.AnchorPoint=Vector2.new(.5,.5);button.Visible=visible
 local touch=game.Players.LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
 local jump=touch and touch:FindFirstChild("JumpButton",true)
 if not jump or not jump.Visible then
  if angleDegrees>=157.5 then UI.TouchAction(actions,name,188,160,visible,false)
  elseif angleDegrees>=112.5 then UI.TouchAction(actions,name,159,229,visible,false)
  else UI.TouchAction(actions,name,90,258,visible,false) end
  return
 end
 local parent=button.Parent
 local center=jump.AbsolutePosition+jump.AbsoluteSize/2
 local angle=math.rad(angleDegrees)
 local offset=Vector2.new(math.cos(angle),-math.sin(angle))*radius
 local position=center+offset-parent.AbsolutePosition
 button.Position=UDim2.fromOffset(position.X,position.Y)
end
-- Rich text colours only currency; shortages retain their red emphasis.
function UI.Requirement(text,missing)
 return missing and '<font color="#F46F69">'..text..'</font>' or text
end
UI.Colors.Gems=Color3.fromRGB(114,244,157)
local gemMarker="■"
function UI.GemText(amount,shortage,iconAfter)
 local icon='<font transparency="1">'..gemMarker..'</font>'
 local value='<font color="'..(shortage and "#F46F69" or "#72F49D")..'">'..amount..'</font>'
 local padding=utf8.char(0xA0,0xA0)
 icon=padding..icon..padding
 return iconAfter and value..icon or icon..value
end
-- Native GUI facets keep the currency icon available without a hosted image.
local gemFacets={
 {"184836",{{3,11},{9,5},{23,5},{29,11},{16,28}}},
 {"248A54",{{3,11},{12,11},{16,28}}},
 {"35C87B",{{12,11},{20,11},{16,28}}},
 {"248A54",{{20,11},{29,11},{16,28}}},
 {"72EDAB",{{9,5},{23,5},{20,11},{12,11}}},
 {"BCFFD7",{{3,11},{9,5},{12,11}}},
 {"F0FFF5",{{11,4},{12,7},{15,8},{12,9},{11,12},{10,9},{7,8},{10,7}}},
}
local function brilliant(parent)
 local icon=Instance.new("Frame");icon.Name="BrilliantGem";icon.BackgroundTransparency=1;icon.AnchorPoint=Vector2.new(.5,.5);icon.Parent=parent
 for _,facet in gemFacets do
  local color,points=Color3.fromHex(facet[1]),facet[2]
  for y=4,27 do
   local edges={}
   for i,a in points do
    local b=points[i%#points+1]
    if (a[2]>y+.5)~=(b[2]>y+.5) then
     table.insert(edges,a[1]+(b[1]-a[1])*(y+.5-a[2])/(b[2]-a[2]))
    end
   end
   if #edges==2 then
    local left,right=math.min(edges[1],edges[2]),math.max(edges[1],edges[2])
    local strip=Instance.new("Frame");strip.BorderSizePixel=0;strip.BackgroundColor3=color
    strip.Position=UDim2.fromScale(left/32,y/32);strip.Size=UDim2.fromScale((right-left)/32,1/32);strip.Parent=icon
   end
  end
 end
 return icon
end
function UI.WalletText(coins,gems)
 return "◉ "..coins.."  •  "..UI.GemText(gems)
end
-- Number suffixes NumberFormat.Compact can add after a coin amount, longest first.
local coinSuffixes={"qi","sx","sp","oc","no","dc","k","m","b","t","q"}
function UI.GoldText(text,shortage)
 local tint=shortage and "#F46F69" or "#F4C65D"
 local function currency(part)
  return (part:gsub("◉%s*([%d][%d,%.]*)(%a*)",function(value,letters)
   local suffix=""
   for _,candidate in coinSuffixes do
    if letters:sub(1,#candidate)==candidate then suffix=candidate;break end
   end
   return '<font color="'..tint..'">◉ '..value..suffix..'</font>'..letters:sub(#suffix+1)
  end))
 end
 -- Explicit requirement spans already own their colour.
 local pieces={};local cursor=1
 while true do
  local first,last=text:find('<font[^>]*>.-</font>',cursor)
  if not first then table.insert(pieces,currency(text:sub(cursor)));break end
  table.insert(pieces,currency(text:sub(cursor,first-1)))
  table.insert(pieces,text:sub(first,last));cursor=last+1
 end
 return table.concat(pieces)
end
function UI.BindGold(label)
 local raw,last=label.Text,nil
 local icons={}
 local watchesLayout=false
 local layoutQueued=false
 local function layoutGems()
  layoutQueued=false
  if #icons==0 or not label.Parent then return end
  local size=label.TextSize
  local scale=1
  local ancestor=label
  while ancestor and ancestor:IsA("GuiObject") do
   local modifier=ancestor:FindFirstChildOfClass("UIScale")
   if modifier then scale*=modifier.Scale end
   ancestor=ancestor.Parent
  end
  if scale<=0 then return end
  local bounds=label.AbsoluteSize/scale
  local padding=label:FindFirstChildOfClass("UIPadding")
  local left,top=0,0
  if padding then
   left=padding.PaddingLeft.Scale*bounds.X+padding.PaddingLeft.Offset
   top=padding.PaddingTop.Scale*bounds.Y+padding.PaddingTop.Offset
   local right=padding.PaddingRight.Scale*bounds.X+padding.PaddingRight.Offset
   local bottom=padding.PaddingBottom.Scale*bounds.Y+padding.PaddingBottom.Offset
   bounds-=Vector2.new(left+right,top+bottom)
  end
  local textService=game:GetService("TextService")
  local function width(value)
   return textService:GetTextSize(value,size,label.Font,Vector2.new(100000,100000)).X
  end
  if label.TextScaled then
   local constraint=label:FindFirstChildOfClass("UITextSizeConstraint")
   local minimum=constraint and constraint.MinTextSize or 1
   size=constraint and constraint.MaxTextSize or 100
   local content=label.ContentText
   while size>minimum and (width(content)>bounds.X or size>bounds.Y) do size-=1 end
  end
  local lines={}
  for paragraph in (label.ContentText.."\n"):gmatch("(.-)\n") do
   local line=""
   for word,space in paragraph:gmatch("(%S+)(%s*)") do
    if label.TextWrapped and line~="" and width(line..word)>bounds.X then
     table.insert(lines,line:match("^(.-)%s*$"));line=""
    end
    line..=word..space
   end
   table.insert(lines,line:match("^(.-)%s*$"))
  end
  local lineHeight=math.max(size,label.TextBounds.Y/(scale*math.max(1,#lines)))
  local height=lineHeight*#lines
  local y=label.TextYAlignment==Enum.TextYAlignment.Top and 0
   or label.TextYAlignment==Enum.TextYAlignment.Bottom and bounds.Y-height or (bounds.Y-height)/2
  local index=0
  for _,line in lines do
   local free=bounds.X-width(line)
   local x=label.TextXAlignment==Enum.TextXAlignment.Left and 0
    or label.TextXAlignment==Enum.TextXAlignment.Right and free or free/2
   local cursor=1
   while true do
    local first,finish=line:find(gemMarker,cursor,true)
    if not first then break end
    index+=1
    local icon=icons[index]
    local iconSize=math.round(size*1.15)
    if icon then
     icon.Position=UDim2.fromOffset(left+x+width(line:sub(1,first-1))+width(gemMarker)/2,top+y+lineHeight/2)
     icon.Size=UDim2.fromOffset(iconSize,iconSize)
     icon.Visible=y>=-1 and y+lineHeight<=bounds.Y+1
     icon.ZIndex=label.ZIndex
     for _,strip in icon:GetChildren() do
      strip.ZIndex=label.ZIndex
      strip.BackgroundTransparency=label.TextTransparency
     end
    end
    cursor=finish+1
   end
   y+=lineHeight
  end
 end
 local function queueLayout()
  if #icons>0 and not layoutQueued then layoutQueued=true;task.defer(layoutGems) end
 end
 local function update()
  if label.Text~=last then raw=label.Text end
  local formatted=UI.GoldText(raw,label:GetAttribute("CoinShortage")==true)
  if formatted~=raw or raw:find("<font",1,true) then label.RichText=true end
  last=formatted
  if label.Text~=formatted then label.Text=formatted end
  local _,count=formatted:gsub(gemMarker,"")
  while #icons>count do table.remove(icons):Destroy() end
  while #icons<count do table.insert(icons,brilliant(label)) end
  if count>0 and not watchesLayout then
   watchesLayout=true
   for _,property in {"AbsoluteSize","TextBounds","TextSize","TextXAlignment","TextYAlignment","Font","TextScaled","TextWrapped","TextTransparency","ZIndex"} do
    label:GetPropertyChangedSignal(property):Connect(queueLayout)
   end
  end
  queueLayout()
 end
 label:GetPropertyChangedSignal("Text"):Connect(update)
 label:GetAttributeChangedSignal("CoinShortage"):Connect(update)
 update()
end
function UI.LevelGate(row,required,level)
 local locked=(required or 1)>(level or math.huge)
 local cover=row:FindFirstChild("LevelGate")
 if not cover and locked then
  cover=Instance.new("TextButton");cover.Name="LevelGate";cover.Size=UDim2.fromScale(1,1);cover.BackgroundColor3=Color3.fromRGB(15,21,29);cover.BackgroundTransparency=.55
  cover.AutoButtonColor=false;cover.Active=true;cover.Font=Enum.Font.GothamBold;cover.TextSize=18;cover.TextColor3=UI.Colors.Text;cover.TextStrokeTransparency=.55;cover.TextWrapped=true
  cover.ZIndex=row.ZIndex+5;cover.Parent=row
  Instance.new("UICorner",cover).CornerRadius=UDim.new(0,7)
 end
 if cover then cover.Visible=locked;cover.Text="Level "..(required or 1).." needed" end
end
function UI.Text(parent,text,size,position,fontSize)
 local v=Instance.new("TextLabel"); v.Size=size; v.Position=position or UDim2.new(); v.Text=text; v.Font=Enum.Font.Gotham
 v.TextSize=fontSize or 15; v.TextColor3=UI.Colors.Text; v.TextWrapped=true; v.BackgroundTransparency=1; v.Parent=parent
 UI.BindGold(v);return v
end
local buttonFlashTime=TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local buttonFlashes=setmetatable({},{__mode="k"})
function UI.FlashButton(button)
 if not button then return end
 local feedback=buttonFlashes[button]
 if not feedback then
  local flash=Instance.new("Frame");flash.Name="ButtonFlash";flash.Size=UDim2.fromScale(1,1)
  flash.BackgroundColor3=UI.Colors.Text
  flash.Active=false;flash.Interactable=false;flash.Selectable=false
  local corner=Instance.new("UICorner",flash)
  flash.Parent=button
  feedback={Frame=flash,Corner=corner,Tween=TweenService:Create(flash,buttonFlashTime,{BackgroundTransparency=1})}
  buttonFlashes[button]=feedback
  button.Destroying:Once(function() buttonFlashes[button]=nil end)
 end
 local corner=button:FindFirstChildOfClass("UICorner")
 feedback.Corner.CornerRadius=corner and corner.CornerRadius or UDim.new(1,0)
 feedback.Tween:Cancel()
 feedback.Frame.ZIndex=button.ZIndex+1
 feedback.Frame.BackgroundTransparency=.78
 feedback.Tween:Play()
end
function UI.Button(parent,text,size,position,callback,manualFeedback)
 local b=Instance.new("TextButton"); b.Size=size; b.Position=position or UDim2.new(); b.Text=text; b.Font=Enum.Font.GothamBold
 b.TextSize=15; b.TextWrapped=true; b.TextColor3=UI.Colors.Text; b.BackgroundColor3=UI.Colors.Row; b.Parent=parent
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=b
 UI.BindGold(b)
 b.Activated:Connect(function(...)
  if not manualFeedback then UI.FlashButton(b) end
  if callback then callback(...) end
 end)
 return b
end
function UI.Row(parent,height)
 local row=Instance.new("Frame"); row.Size=UDim2.new(1,-12,0,height); row.BackgroundColor3=UI.Colors.Row; row.Parent=parent
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=row
 return row
end
function UI.ClickRow(parent,height,callback)
 local row=UI.Button(parent,"",UDim2.new(1,-12,0,height),nil,callback)
 row.AutoButtonColor=false;return row
end
function UI.Affordability(row,cost,affordable,required,level)
 UI.LevelGate(row,required,level)
 cost:SetAttribute("CoinShortage",false)
 row.BackgroundColor3=affordable and UI.Colors.Row or Color3.fromRGB(49,51,56)
 cost.TextColor3=UI.Colors.Text
end
function UI.Completed(row,cost,completed)
 local rim=row:FindFirstChild("CompletedRim")
 if not rim and completed then
  rim=Instance.new("UIStroke");rim.Name="CompletedRim";rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  rim.Color=UI.Colors.Gold;rim.Thickness=2;rim.Parent=row
 end
 if rim then rim.Enabled=completed end
 row.Interactable=not completed;row.Active=not completed;row.Selectable=not completed;row.AutoButtonColor=not completed
 if completed then
  UI.LevelGate(row,1,1)
  row.BackgroundColor3=UI.Colors.Row
  cost:SetAttribute("CoinShortage",false);cost.TextColor3=UI.Colors.Text
 end
end
function UI.Scroll(parent,size,position)
 local scroll=Instance.new("ScrollingFrame"); scroll.Size=size; scroll.Position=position; scroll.BackgroundTransparency=1
 scroll.BorderSizePixel=0; scroll.ScrollBarThickness=6; scroll.CanvasSize=UDim2.new(); scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
 scroll.Parent=parent
 local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,8); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=scroll
 return scroll
end
function UI.ShopGrid(body,height)
 local grid=Instance.new("Frame");grid.Name="ShopGrid";grid.Size=UDim2.new(1,-12,0,0);grid.AutomaticSize=Enum.AutomaticSize.Y;grid.BackgroundTransparency=1;grid.Parent=body
 local layout=Instance.new("UIGridLayout");layout.CellPadding=UDim2.fromOffset(10,10);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=grid
 local function resize()
  local columns=math.max(2,math.floor((body.AbsoluteSize.X-32)/170))
  layout.CellSize=UDim2.new(1/columns,-10,0,height)
 end
 local connection=body:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 grid.Destroying:Once(function() connection:Disconnect() end)
 resize()
 return grid
end
function UI.Clear(scroll)
 for _,child in ipairs(scroll:GetChildren()) do if not child:IsA("UIListLayout") then child:Destroy() end end
end
function UI.Repeat(button,callback)
 local generation=0
 local suppressUntil=0
 local function cancel() generation+=1 end
 local began=button.InputBegan:Connect(function(input)
  if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
  generation+=1; local own=generation; suppressUntil=os.clock()+1; callback()
  task.spawn(function()
   task.wait(.35)
   while own==generation and button.Parent and button.Visible do
    suppressUntil=os.clock()+1; callback(); task.wait(.075)
   end
  end)
 end)
 local ended=Input.InputEnded:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then cancel() end
 end)
 local focus=Input.WindowFocusReleased:Connect(cancel)
 local activated=button.Activated:Connect(function() if os.clock()>suppressUntil then callback() end end)
 button.Destroying:Connect(function() cancel(); began:Disconnect(); ended:Disconnect(); focus:Disconnect(); activated:Disconnect() end)
end
function UI.Slider(parent,getRange,preview,commit)
 local track=Instance.new("TextButton"); track.Text=""; track.Size=UDim2.new(.48,0,0,16); track.Position=UDim2.new(.26,0,0,36)
 track.BackgroundColor3=Color3.fromRGB(72,88,104); track.AutoButtonColor=false; track.Parent=parent
 local fill=Instance.new("Frame"); fill.Size=UDim2.new(); fill.BackgroundColor3=UI.Colors.Accent; fill.BorderSizePixel=0; fill.Parent=track
 local knob=Instance.new("Frame"); knob.AnchorPoint=Vector2.new(.5,.5); knob.Size=UDim2.fromOffset(16,30); knob.Position=UDim2.fromScale(0,.5)
 knob.BackgroundColor3=Color3.fromRGB(213,228,240); knob.Parent=track
 local dragging=false
 local chosen=0
 local pointer
 local function update(value)
  local low,high,current=getRange()
  chosen=math.clamp(value or current,low,high)
  local fraction=high>low and (chosen-low)/(high-low) or 0
  knob.Position=UDim2.fromScale(fraction,.5); fill.Size=UDim2.fromScale(fraction,1)
  preview(chosen)
 end
 local function move(input)
  local low,high=getRange()
  local fraction=math.clamp((input.Position.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)
  update(math.floor(low+(high-low)*fraction+.5))
 end
 local down=track.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; pointer=input; move(input) end
 end)
 local moved=Input.InputChanged:Connect(function(input)
  if dragging and (input==pointer or input.UserInputType==Enum.UserInputType.MouseMovement) then move(input) end
 end)
 local up=Input.InputEnded:Connect(function(input)
  if dragging and (input==pointer or input.UserInputType==Enum.UserInputType.MouseButton1) then dragging=false; commit(chosen); update() end
 end)
 local focus=Input.WindowFocusReleased:Connect(function() dragging=false; update() end)
 track.Destroying:Connect(function() down:Disconnect(); moved:Disconnect(); up:Disconnect(); focus:Disconnect() end)
 update()
 return function() if not dragging then update() end end
end
function UI.Preview(parent,kind,color,variant)
 local viewport=Instance.new("ViewportFrame");viewport.Size=UDim2.fromOffset(82,74);viewport.Position=UDim2.fromOffset(6,6)
 viewport.BackgroundTransparency=1;viewport.Ambient=Color3.fromRGB(185,196,207);viewport.LightColor=Color3.fromRGB(255,242,213);viewport.LightDirection=Vector3.new(-1,-2,-3);viewport.Parent=parent
 local camera=Instance.new("Camera");camera.CFrame=CFrame.lookAt(Vector3.new(5,4,6),Vector3.new(0,1.2,0));camera.Parent=viewport;viewport.CurrentCamera=camera
 local silver=Color3.fromRGB(199,210,219);local dark=Color3.fromRGB(47,62,73);local gold=Color3.fromRGB(239,192,78);local wood=Color3.fromRGB(141,91,48)
 color=color or gold
 local function piece(size,position,tint,shape,material)
  local p=Instance.new("Part");p.Size=size;p.Position=position;p.Color=tint;p.Material=material or Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanQuery=false
  if shape then p.Shape=shape end;p.Parent=viewport;return p
 end
 local function rod(a,b,width,tint)
  local p=piece(Vector3.new((b-a).Magnitude,width,width),(a+b)/2,tint,Enum.PartType.Cylinder)
  p.CFrame=CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.pi/2,0);return p
 end
 local function disc(radius,height,y,tint)
  local p=piece(Vector3.new(height,radius*2,radius*2),Vector3.new(0,y,0),tint,Enum.PartType.Cylinder,Enum.Material.Metal);p.CFrame*=CFrame.Angles(0,0,math.pi/2);return p
 end
 local function pickaxe(tint)
  rod(Vector3.new(0,-.1,0),Vector3.new(0,2.8,0),.26,wood)
  rod(Vector3.new(0,0,0),Vector3.new(0,.8,0),.35,dark)
  piece(Vector3.new(1.8,.4,.48),Vector3.new(0,2.6,0),tint,nil,Enum.Material.Metal)
  for _,x in {-1,1} do local tip=piece(Vector3.new(.9,.24,.36),Vector3.new(x*1.12,2.4,0),tint,nil,Enum.Material.Metal);tip.CFrame*=CFrame.Angles(0,0,-x*.45) end
  piece(Vector3.new(.5,.62,.6),Vector3.new(0,2.6,0),dark,nil,Enum.Material.Metal)
 end
 local function fitPreview(model,direction)
  local bounds=model:GetBoundingBox()
  local focus=bounds.Position
  local rotation=CFrame.lookAt(focus+direction,focus).Rotation
  camera.FieldOfView=38
  local tangent=math.tan(math.rad(camera.FieldOfView/2))
  local distance=0
  for _,part in model:GetChildren() do
   local extent=part.Size/2
   for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
    local corner=part.CFrame:PointToWorldSpace(extent*Vector3.new(x,y,z))
    local offset=rotation:PointToObjectSpace(corner-focus)
    distance=math.max(distance,offset.Z+math.max(math.abs(offset.X),math.abs(offset.Y))/tangent)
   end end end
  end
  camera.CFrame=CFrame.lookAt(focus+direction*distance*1.12,focus)
 end
 local woodyCrop
 if kind=="FarmSeed" or kind=="FarmProduce" then
  local crop=variant and require(script.Parent.FarmCatalog).Crops[variant]
  if crop and crop.Candy then kind="CandyCrop"
  elseif crop and crop.Category~="Grains" then woodyCrop=crop end
 end
 if kind=="CandyCrop" then
  local crop=require(script.Parent.FarmCatalog).Crops[variant]
  local model=Instance.new("Model",viewport)
  -- A game can give a seasonal crop its own model module, named after the crop.
  local own=variant and script.Parent:FindFirstChild(variant)
  if own and own:IsA("ModuleScript") then require(own).Plant(model,crop,CFrame.new()) else require(script.Parent.CandyCaneModel).Plant(model,crop,CFrame.new()) end
  fitPreview(model,Vector3.new(.32,.3,1).Unit)
 elseif kind=="CandyCane" then
  local model=Instance.new("Model",viewport)
  require(script.Parent.CandyCaneModel).Icon(model)
  fitPreview(model,Vector3.new(.15,.08,1).Unit)
 elseif kind=="SuperBoost" then
  local model=Instance.new("Model",viewport)
  require(script.Parent.CandyCaneModel).Sweet(model,CFrame.Angles(0,0,.35),2.4)
  fitPreview(model,Vector3.new(.2,.35,1).Unit)
 elseif kind=="WateringCan" then
  local can=require(script.Parent.Config).FarmWateringCans[variant or "WateringCanUses"]
  require(script.Parent.WateringCanModel).Build(viewport,can.PreviewScale,true,can)
  camera.CFrame=CFrame.lookAt(Vector3.new(2.1,1.75,4.5),Vector3.new(.12,.06,0))
  camera.FieldOfView=32
 elseif kind=="FarmClearingTool" then
  local model=Instance.new("Model",viewport)
  require(script.Parent.FarmClearingToolModel).Build(model,variant or "Machete")
  fitPreview(model,Vector3.new(.3,.18,1).Unit)
 elseif kind=="FarmGrainHead" then
  local crop=require(script.Parent.FarmCatalog).Crops[variant]
  local model=Instance.new("Model",viewport)
  require(script.Parent.GrainModel).Add(model,crop,CFrame.new(),1)
  fitPreview(model,Vector3.new(.12,.04,1).Unit)
 elseif woodyCrop or kind=="FarmBush" or kind=="FarmTree" then
  local crop=woodyCrop or require(script.Parent.FarmCatalog).Crops[kind=="FarmBush" and "Blueberry" or "Apple"]
  local art=require(script.Parent.WoodyCropModel)
  local model=Instance.new("Model",viewport)
  if kind=="FarmProduce" then art.Produce(model,crop) else art.Plant(model,crop,CFrame.new(),true) end
  local direction=Vector3.new(.24,kind=="FarmProduce" and .31 or .16,1).Unit
  fitPreview(model,direction)
 elseif kind=="FarmSeedSack" then
  camera.CFrame=CFrame.lookAt(Vector3.new(3.2,3.3,6.8),Vector3.new(0,1.15,.25))
  camera.FieldOfView=26
  local burlap=Color3.fromHex("B9905F")
  piece(Vector3.new(1.72,1.8,1.26),Vector3.new(-.12,.94,0),burlap,Enum.PartType.Ball,Enum.Material.Fabric)
  piece(Vector3.new(.81,.65,.7),Vector3.new(-.12,1.88,0),Color3.fromHex("CBA577"),Enum.PartType.Ball,Enum.Material.Fabric)
  piece(Vector3.new(.68,.15,.61),Vector3.new(-.12,1.69,0),wood,Enum.PartType.Ball)
  for _,x in {-.49,-.17,.15} do
   local stitch=piece(Vector3.new(.085,.18,.08),Vector3.new(x,.42,.55),Color3.fromHex("8F6039"),Enum.PartType.Ball)
   stitch.CFrame*=CFrame.Angles(0,0,.75)
  end
  for i,position in {Vector3.new(.62,.15,.72),Vector3.new(.99,.14,.61),Vector3.new(.91,.11,1),Vector3.new(.48,.11,1.05)} do
   local seed=piece(Vector3.new(.33,.16,.22),position,i%2==0 and gold or Color3.fromHex("DCAC56"),Enum.PartType.Ball)
   seed.CFrame*=CFrame.Angles(0,i*.7,0)
  end
 elseif kind=="FarmFarmer" then
  camera.FieldOfView=26
  local shirt=Color3.fromHex("70935F")
  local denim=Color3.fromHex("4C667C")
  local skin=Color3.fromHex("CEA279")
  local straw=Color3.fromHex("D8AD62")
  piece(Vector3.new(1.22,.95,.62),Vector3.new(0,.66,0),shirt)
  piece(Vector3.new(.63,.68,.12),Vector3.new(0,.64,.34),denim)
  piece(Vector3.new(.77,.76,.73),Vector3.new(0,1.47,0),skin,Enum.PartType.Ball)
  piece(Vector3.new(1.55,.16,1.38),Vector3.new(0,1.85,0),straw,Enum.PartType.Ball)
  piece(Vector3.new(.94,.55,.87),Vector3.new(0,2.03,0),straw,Enum.PartType.Ball)
 elseif kind=="FarmSeed" or kind=="FarmProduce" then
  if kind=="FarmSeed" then
   for i,x in {-.6,.2,.7} do
    local seed=piece(Vector3.new(.52,.93,.48),Vector3.new(x,.7+i*.2,0),color,Enum.PartType.Ball)
    seed.CFrame*=CFrame.Angles(0,0,i%2==0 and -.5 or .45)
   end
  else
   for _,x in {-.5,0,.5} do
    rod(Vector3.new(0,.1,0),Vector3.new(x,1.8,0),.13,wood)
    for tier=1,3 do piece(Vector3.new(.29,.28,.4),Vector3.new(x,1.16+tier*.23,0),color,Enum.PartType.Ball) end
   end
  end
 elseif kind=="Pickaxe" then
  local models=require(script.Parent.PickaxeModel)
  local model=models.Create(variant or "Wooden");model.Parent=viewport
  local style=models.Style(variant)
  if style.Form=="Runeblade" then
   local badge=UI.Text(viewport,"2× XP",UDim2.fromOffset(35,13),UDim2.fromOffset(0,0),10)
   badge.Name="MiningXPBadge";badge.Font=Enum.Font.GothamBold;badge.TextColor3=style.Trim
   badge.BackgroundColor3=UI.Colors.Panel;badge.BackgroundTransparency=0;badge.ZIndex=2
  end
  camera.CFrame=CFrame.lookAt(Vector3.new(5,4,7),Vector3.new(0,.55,0));camera.FieldOfView=32
  local bounds,size=model:GetBoundingBox();local focus=Vector3.new(0,.55,0)
  local direction=Vector3.new(5,3.45,7).Unit;local rotation=CFrame.lookAt(focus+direction,focus).Rotation
  local function fit()
   local pixels=viewport.AbsoluteSize;if pixels.X<1 or pixels.Y<1 then return end
   local vertical=math.tan(math.rad(camera.FieldOfView/2));local horizontal=vertical*pixels.X/pixels.Y
   local distance=0
   for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
    local corner=bounds:PointToWorldSpace(size*Vector3.new(x,y,z)/2)
    local p=rotation:VectorToObjectSpace(corner-focus)
    distance=math.max(distance,p.Z+math.abs(p.X)/horizontal,p.Z+math.abs(p.Y)/vertical)
   end end end
   camera.CFrame=CFrame.lookAt(focus+direction*distance*1.08,focus)
  end
  viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
  camera:GetPropertyChangedSignal("FieldOfView"):Connect(fit);fit()
 elseif kind=="SpiderLeg" then
  local black=Color3.fromRGB(23,23,30)
  local a=piece(Vector3.new(.34,2.5,.34),Vector3.new(-.55,1.75,0),black);a.CFrame*=CFrame.Angles(0,0,-.65)
  local b=piece(Vector3.new(.22,2.2,.22),Vector3.new(.65,1.55,0),black);b.CFrame*=CFrame.Angles(0,0,.65)
  piece(Vector3.new(.55,.55,.55),Vector3.new(0,2.65,0),black,Enum.PartType.Ball)
 elseif kind=="Ore" then
  local ore=piece(Vector3.new(2.4,2,2.1),Vector3.new(0,1,0),color);ore.CFrame*=CFrame.Angles(.3,.5,.2)
  piece(Vector3.new(.8,.7,.8),Vector3.new(.7,2,.4),color:Lerp(Color3.new(1,1,1),.3))
 elseif kind=="Coin" then
  local coin=piece(Vector3.new(.28,2.5,2.5),Vector3.new(0,1.4,0),gold,Enum.PartType.Cylinder,Enum.Material.Metal)
  coin.CFrame*=CFrame.Angles(0,math.pi/2,0)
  local stamp=piece(Vector3.new(.34,1.4,1.4),Vector3.new(0,1.4,0),Color3.fromRGB(255,222,127),Enum.PartType.Cylinder,Enum.Material.Metal)
  stamp.CFrame=coin.CFrame
 elseif kind=="GoldChest" then
  piece(Vector3.new(3.2,1.5,2.2),Vector3.new(0,.8,0),wood,nil,Enum.Material.WoodPlanks)
  local lid=piece(Vector3.new(3.3,.45,2.3),Vector3.new(0,2,-.7),wood,nil,Enum.Material.WoodPlanks);lid.CFrame*=CFrame.Angles(-.65,0,0)
  for _,x in {-1.15,1.15} do
   piece(Vector3.new(.22,1.6,2.3),Vector3.new(x,.8,0),gold,nil,Enum.Material.Metal)
   local band=piece(Vector3.new(.24,.5,2.35),Vector3.new(x,2,-.7),gold,nil,Enum.Material.Metal);band.CFrame*=CFrame.Angles(-.65,0,0)
  end
  piece(Vector3.new(.5,.6,.15),Vector3.new(0,1,1.18),gold,nil,Enum.Material.Metal)
  for i=1,12 do
   local coin=piece(Vector3.new(.13,.62,.62),Vector3.new((i%4-1.5)*.65,1.6+math.floor(i/4)*.12,(i%3-1)*.55),gold,Enum.PartType.Cylinder,Enum.Material.Metal);coin.CFrame*=CFrame.Angles(0,0,math.pi/2)
  end
  camera.CFrame=CFrame.lookAt(Vector3.new(5,4,7),Vector3.new(0,1.2,0));camera.FieldOfView=32
 elseif kind=="TeleportCrystal" or kind=="TeleportCrystalPack" then
  local pack=kind=="TeleportCrystalPack"
  local centres=pack and {Vector3.new(-1.2,.8,0),Vector3.new(1.2,.8,0),Vector3.new(0,2.9,-.25)} or {Vector3.new(0,1.4,0)}
  viewport:SetAttribute("OrbCount",#centres)
  for index,centre in centres do
   local model=Instance.new("Model");model.Name="Orb"..index;model.Parent=viewport
   local function orbPart(name,size,offset,tint,material)
    local p=piece(size,centre+offset,tint,Enum.PartType.Ball,material);p.Name=name;p.Parent=model;return p
   end
   local shell=orbPart("Violet crystal shell",Vector3.one*2.3,Vector3.zero,Color3.fromRGB(137,114,243),Enum.Material.Glass);shell.Transparency=.26;shell.Reflectance=.18
   local heart=orbPart("Azure heart",Vector3.one*2.05,Vector3.zero,Color3.fromRGB(42,133,200),Enum.Material.SmoothPlastic);heart.Reflectance=.16
   orbPart("Turquoise glow",Vector3.new(1.25,1.35,.35),Vector3.new(.12,-.1,.91),Color3.fromRGB(87,224,231),Enum.Material.SmoothPlastic)
   local shine=orbPart("Broad reflection",Vector3.new(.45,.72,.12),Vector3.new(-.46,.49,.99),Color3.fromRGB(231,252,255),Enum.Material.SmoothPlastic);shine.CFrame*=CFrame.Angles(0,0,-.4)
   orbPart("Small reflection",Vector3.new(.18,.23,.1),Vector3.new(-.12,.85,.81),Color3.fromRGB(255,255,255),Enum.Material.SmoothPlastic)
   local tilt=CFrame.Angles(.4,0,-.45)
   for i=0,15 do
    local a,b=i*math.pi/8,(i+1)*math.pi/8
    local p=rod(centre+tilt:VectorToWorldSpace(Vector3.new(math.cos(a)*1.22,0,math.sin(a)*1.22)),centre+tilt:VectorToWorldSpace(Vector3.new(math.cos(b)*1.22,0,math.sin(b)*1.22)),.065,gold)
    p.Name="Golden orbit";p.Material=Enum.Material.Metal;p.Parent=model
   end
  end
  local focus=pack and Vector3.new(0,1.85,0) or Vector3.new(0,1.4,0)
  local half=pack and Vector3.new(2.55,2.3,1.4) or Vector3.new(1.4,1.4,1.4)
  local function fit()
   local pixels=viewport.AbsoluteSize;if pixels.X<1 or pixels.Y<1 then return end
   local vertical=math.tan(math.rad(camera.FieldOfView/2));local horizontal=vertical*pixels.X/pixels.Y
   local distance=math.max(half.X/horizontal,half.Y/vertical)+half.Z
   camera.CFrame=CFrame.lookAt(focus+Vector3.new(0,0,distance*1.04),focus)
  end
  viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
  camera:GetPropertyChangedSignal("FieldOfView"):Connect(fit);fit()
 elseif kind=="Torch" then
  require(game.ReplicatedStorage.Mining.TorchModel).Add(viewport,CFrame.new(0,-.3,0),false)
  camera.CFrame=CFrame.lookAt(Vector3.new(3,3,7),Vector3.new(0,1.5,0));camera.FieldOfView=32
 elseif kind=="HotChocolate" then
  require(game.ReplicatedStorage.Mining.HotChocolateModel).Add(viewport,CFrame.new(0,1.4,0),2.5,true)
  camera.CFrame=CFrame.lookAt(Vector3.new(3,3.5,6),Vector3.new(.25,1.4,0));camera.FieldOfView=30
 elseif kind=="Snowball" then
  require(game.ReplicatedStorage.Mining.SnowballModel).Add(viewport,CFrame.new(0,1.4,0),2.6,true)
  camera.CFrame=CFrame.lookAt(Vector3.new(3,2.6,6),Vector3.new(0,1.4,0))
 elseif kind=="Bread" then
  piece(Vector3.new(3,1.6,1.8),Vector3.new(0,1,0),Color3.fromRGB(194,133,61),Enum.PartType.Ball)
  for x=-.8,.8,.8 do local cut=piece(Vector3.new(.15,.1,1),Vector3.new(x,1.78,0),Color3.fromRGB(244,210,146));cut.CFrame*=CFrame.Angles(0,.35,0) end
	elseif kind=="EnergyFudge" then
		local model=Instance.new("Model",viewport)
		require(script.Parent.EnergyFudgeModel).Add(model,CFrame.new(),1,true)
		fitPreview(model,Vector3.new(.38,.76,1).Unit)
	elseif kind=="Cake" then
		require(game.ReplicatedStorage.Mining.CakeModel).Add(viewport,CFrame.new(0,.3,0),1.25,true)
		camera.CFrame=CFrame.lookAt(Vector3.new(4,3.2,6),Vector3.new(0,1.2,0));camera.FieldOfView=34
 elseif kind=="Spanner" then
  rod(Vector3.new(0,.1,0),Vector3.new(0,2.45,0),.4,silver)
  for _,x in {-1,1} do
   local jaw=piece(Vector3.new(.38,1,.5),Vector3.new(x*.45,2.6,0),silver,nil,Enum.Material.Metal);jaw.CFrame*=CFrame.Angles(0,0,-x*.3)
  end
  piece(Vector3.new(.6,.9,.52),Vector3.new(0,2.3,0),silver,nil,Enum.Material.Metal)
  piece(Vector3.new(.48,1.3,.5),Vector3.new(0,.85,0),dark,nil,Enum.Material.Metal)
  for y=.4,1.3,.3 do piece(Vector3.new(.54,.08,.54),Vector3.new(0,y,0),gold,nil,Enum.Material.Metal) end
  camera.CFrame=CFrame.lookAt(Vector3.new(2,3,7),Vector3.new(0,1.6,0));camera.FieldOfView=32
 elseif kind=="EnergyDrink" then
  disc(.63,2.9,1.45,Color3.fromRGB(39,91,192));disc(.65,.12,.08,silver);disc(.65,.12,2.87,silver);disc(.57,.055,2.96,dark)
  piece(Vector3.new(.17,.055,.36),Vector3.new(0,3.01,.12),silver,nil,Enum.Material.Metal)
  local band=piece(Vector3.new(1.02,.65,.04),Vector3.new(0,1.95,.62),silver,nil,Enum.Material.Metal);band.CFrame*=CFrame.Angles(0,0,.35)
  for _,v in {{-.12,1.7,-.5},{.09,1.28,-.5}} do local bolt=piece(Vector3.new(.25,.68,.07),Vector3.new(v[1],v[2],.67),gold);bolt.CFrame*=CFrame.Angles(0,0,v[3]) end
  camera.CFrame=CFrame.lookAt(Vector3.new(4,3.5,7),Vector3.new(0,1.5,0))
 elseif kind=="Run" or kind=="AutoRun" then
  local skin=Color3.fromRGB(248,205,147);local shirt=Color3.fromRGB(78,191,156)
  piece(Vector3.new(.65,.65,.65),Vector3.new(.48,3.03,0),skin,Enum.PartType.Ball)
  rod(Vector3.new(-.1,1.5,0),Vector3.new(.38,2.52,0),.7,shirt)
  rod(Vector3.new(.23,2.35,0),Vector3.new(-.54,2.05,0),.23,skin);rod(Vector3.new(-.54,2.05,0),Vector3.new(-.78,2.55,0),.23,skin)
  rod(Vector3.new(.38,2.3,-.18),Vector3.new(1.02,1.96,-.18),.23,skin);rod(Vector3.new(1.02,1.96,-.18),Vector3.new(1.35,2.3,-.18),.23,skin)
  rod(Vector3.new(-.1,1.5,0),Vector3.new(.79,.94,0),.35,dark);rod(Vector3.new(.79,.94,0),Vector3.new(.25,.2,0),.31,dark)
  rod(Vector3.new(-.18,1.5,-.12),Vector3.new(-.92,.86,-.12),.35,dark);rod(Vector3.new(-.92,.86,-.12),Vector3.new(-1.55,1.28,-.12),.31,dark)
  piece(Vector3.new(.75,.25,.47),Vector3.new(.49,.14,.03),silver);piece(Vector3.new(.65,.25,.47),Vector3.new(-1.63,1.32,-.09),silver)
  for i=1,3 do piece(Vector3.new(.6+i*.18,.1,.1),Vector3.new(-1.5,1.55+i*.35,.12),gold) end
  camera.CFrame=CFrame.lookAt(Vector3.new(.1,2,8.5),Vector3.new(0,1.7,0))
 elseif kind=="Endurance" then
  for _,x in {-1,1} do piece(Vector3.new(1.5,1.5,.8),Vector3.new(x*.55,1.9,0),Color3.fromRGB(85,188,131),Enum.PartType.Ball) end
  local tip=piece(Vector3.new(1.55,1.55,.7),Vector3.new(0,1.3,0),Color3.fromRGB(85,188,131));tip.CFrame*=CFrame.Angles(0,0,math.pi/4)
  piece(Vector3.new(1.3,.22,.12),Vector3.new(0,1.85,.65),gold)
 elseif kind=="GemPile" or kind=="GemBag" or kind=="GemChest" or kind=="GemWarehouse" then
  local gem=Color3.fromRGB(63,226,110)
  local base=kind=="GemPile" and .25 or kind=="GemBag" and 1.42 or 1.18
  if kind=="GemWarehouse" then
   -- A plank warehouse with a pitched roof and its doors open on a hoard of gems.
   piece(Vector3.new(3.6,1.9,2.4),Vector3.new(0,.95,-.2),wood,nil,Enum.Material.WoodPlanks)
   for _,side in {-1,1} do
    local roof=piece(Vector3.new(2.15,.2,2.9),Vector3.new(side*.88,2.18,-.2),dark,nil,Enum.Material.WoodPlanks)
    roof.CFrame*=CFrame.Angles(0,0,-side*.42)
   end
   piece(Vector3.new(1.5,1.45,.1),Vector3.new(0,.74,1.02),gem:Lerp(Color3.new(1,1,1),.2),nil,Enum.Material.Neon)
   for _,x in {-.9,.9} do piece(Vector3.new(.8,1.5,.1),Vector3.new(x,.76,1.06),dark,nil,Enum.Material.WoodPlanks) end
   for i=1,14 do
    local shard=piece(Vector3.new(.4,.62,.38),Vector3.new(-1.35+i*.19,.28+(i%3)*.16,1.55+(i%2)*.32),gem,nil,Enum.Material.Glass)
    shard.CFrame*=CFrame.Angles(.3,i*1.7,.45)
   end
   camera.CFrame=CFrame.lookAt(Vector3.new(3.8,3.2,8),Vector3.new(0,1.1,0))
  elseif kind=="GemBag" then
   piece(Vector3.new(2.45,1.55,1.9),Vector3.new(0,.78,0),wood,Enum.PartType.Ball)
   disc(.79,.2,1.33,Color3.fromRGB(170,127,68))
  elseif kind=="GemChest" then
   piece(Vector3.new(3,1.2,1.85),Vector3.new(0,.6,0),wood,nil,Enum.Material.WoodPlanks)
   local lid=piece(Vector3.new(3,.28,1.4),Vector3.new(0,1.57,-.94),wood,nil,Enum.Material.WoodPlanks)
   lid.CFrame*=CFrame.Angles(math.rad(52),0,0)
   for _,x in {-1.05,1.05} do piece(Vector3.new(.22,1.2,.08),Vector3.new(x,.6,.95),silver) end
  end
  for i=1,(kind=="GemWarehouse" and 0 or kind=="GemChest" and 9 or 5) do
   local angle=i*2.4
   local shard=piece(Vector3.new(.46,.74,.43),Vector3.new(math.cos(angle)*.94,base+(i%3)*.18,math.sin(angle)*.58),gem,nil,Enum.Material.Glass)
   shard.CFrame*=CFrame.Angles(.3,angle,.45)
  end
  if kind~="GemWarehouse" then camera.CFrame=CFrame.lookAt(Vector3.new(3,3,7),Vector3.new(0,base*.7,0)) end
   elseif kind=="Recovery" then
  piece(Vector3.new(2.3,.68,.68),Vector3.new(0,1.6,0),Color3.fromRGB(100,204,152));piece(Vector3.new(.68,2.3,.68),Vector3.new(0,1.6,0),Color3.fromRGB(100,204,152))
  for _,s in {-1,1} do rod(Vector3.new(s*1.4,.6,0),Vector3.new(s*1.4,2.45,0),.16,gold);local a=piece(Vector3.new(.45,.45,.2),Vector3.new(s*1.4,s==1 and 2.5 or .55,.05),gold);a.CFrame*=CFrame.Angles(0,0,math.pi/4) end
 elseif kind=="MiningSpeed" then
  pickaxe(gold)
  for i=1,3 do local streak=piece(Vector3.new(1.3-i*.18,.12,.12),Vector3.new(-1.15,1.05+i*.5,.5),silver);streak.CFrame*=CFrame.Angles(0,0,-.3) end
 elseif kind=="ContinuousMining" or kind=="AutoMine" then
  pickaxe(silver)
  for i=0,9 do local a=i*math.pi/5;local p=piece(Vector3.new(.7,.17,.16),Vector3.new(math.cos(a)*1.7,1.45+math.sin(a)*1.7,-.35),gold);p.CFrame*=CFrame.Angles(0,0,a+math.pi/2) end
  for _,x in {-1,1} do local p=piece(Vector3.new(.45,.45,.2),Vector3.new(x*1.7,1.45,-.28),gold);p.CFrame*=CFrame.Angles(0,0,math.pi/4) end
 elseif kind=="OreDropOff" then
  local plaster=Color3.fromRGB(193,159,112)
  piece(Vector3.new(4,.25,2.8),Vector3.new(0,.12,.5),Color3.fromRGB(112,104,88))
  piece(Vector3.new(2,2.65,.12),Vector3.new(-.35,1.58,-.75),dark)
  for _,x in {-1.65,1.65} do piece(Vector3.new(.65,3,.45),Vector3.new(x,1.75,-.6),plaster) end
  piece(Vector3.new(4,.65,.45),Vector3.new(0,3,-.6),plaster)
  piece(Vector3.new(1.45,2.4,.2),Vector3.new(1.08,1.45,-.27),wood,nil,Enum.Material.WoodPlanks)
  piece(Vector3.new(3.9,.15,.21),Vector3.new(0,2.65,-.22),dark)
  local ores=require(script.Parent.Config).Ores
  for i,ore in {"Clay","Copper","Coal","Limestone","Bauxite","Copper","Clay"} do
   local rock=piece(Vector3.new(.57,.48,.61),Vector3.new(-1.43+(i-1)*.45,.44,.63+(i%3)*.39),ores[ore].Color,nil,Enum.Material.Slate)
   rock.CFrame*=CFrame.Angles(i*.4,i*.7,.2)
  end
  camera.CFrame=CFrame.lookAt(Vector3.new(3,3.8,8),Vector3.new(0,1.55,.1));camera.FieldOfView=44
 elseif kind=="WarehouseCapacity" or kind=="DoubleShelves" then
  local count=kind=="DoubleShelves" and 2 or 1
  for rack=1,count do local z=(rack-1)*1.6
   for _,x in {-1.4,1.4} do piece(Vector3.new(.22,3,.25),Vector3.new(x,1.5,z),wood) end
   for level=0,2 do
    piece(Vector3.new(3,.18,1.15),Vector3.new(0,.15+level*1.1,z),wood)
    for _,x in {-.7,.6} do piece(Vector3.new(.85,.68,.8),Vector3.new(x,.58+level*1.1,z),level==1 and silver or Color3.fromRGB(173,119,65)) end
   end
  end
 elseif kind=="Head" then
  for i=1,3 do local d=1.8-(i-1)*.5;local p=piece(Vector3.new(.7,d,d),Vector3.new(0,1.5,-.5+i*.65),color,Enum.PartType.Cylinder,Enum.Material.Metal);p.CFrame*=CFrame.Angles(0,math.pi/2,0) end
  rod(Vector3.new(0,1.5,-1.2),Vector3.new(0,1.5,0),.42,dark)
 elseif kind=="Engine" then
  piece(Vector3.new(2,1.8,1.5),Vector3.new(0,1.2,0),Color3.fromRGB(55,127,159),nil,Enum.Material.Metal)
  for i=0,3 do piece(Vector3.new(2.2,.1,1.7),Vector3.new(0,.6+i*.38,0),silver,nil,Enum.Material.Metal) end
  rod(Vector3.new(.65,1.5,.3),Vector3.new(.65,2.8,.3),.3,dark);piece(Vector3.new(.6,.25,.6),Vector3.new(-.5,2.25,0),gold)
 elseif kind=="Frame" then
  piece(Vector3.new(2.8,.35,2.7),Vector3.new(0,.9,0),silver,nil,Enum.Material.Metal)
  for _,x in {-1.4,1.4} do
   piece(Vector3.new(.65,.7,3.1),Vector3.new(x,.55,0),dark)
   for z=-1,1,.5 do piece(Vector3.new(.75,.12,.2),Vector3.new(x,.95,z),silver) end
  end
 else
  piece(Vector3.new(2.4,.25,2),Vector3.new(0,.2,0),wood)
  for _,x in {-1.1,1.1} do for i=0,2 do piece(Vector3.new(.2,.43,2),Vector3.new(x,.55+i*.5,0),wood) end end
  for _,z in {-.9,.9} do for i=0,2 do piece(Vector3.new(2.4,.43,.2),Vector3.new(0,.55+i*.5,z),wood) end end
  for _,x in {-1.1,1.1} do for _,z in {-.9,.9} do piece(Vector3.new(.2,1.8,.2),Vector3.new(x,1.05,z),dark) end end
 end
 return viewport
end
-- Shared compact access notice, independent of the full shop layout.
-- One mouse/touch dismissal path, using rendered bounds (including UIScale/insets).
-- Only the frontmost visible popup closes when several screens are stacked.
function UI.DismissOutside(card,callback)
 local playerGui=game.Players.LocalPlayer:WaitForChild("PlayerGui")
 local connection=Input.InputBegan:Connect(function(input)
  if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
  local gui=card:FindFirstAncestorOfClass("ScreenGui");if not gui or not gui.Enabled then return end
  local ancestor=card
  while ancestor and ancestor~=gui do if ancestor:IsA("GuiObject") and not ancestor.Visible then return end;ancestor=ancestor.Parent end
  local p,s=card.AbsolutePosition,card.AbsoluteSize;local at=input.Position
  if at.X>=p.X and at.X<=p.X+s.X and at.Y>=p.Y and at.Y<=p.Y+s.Y then return end
  for _,object in playerGui:GetGuiObjectsAtPosition(at.X,at.Y) do
   local other=object:FindFirstAncestorOfClass("ScreenGui")
   if other and other.Enabled and other.DisplayOrder>gui.DisplayOrder then return end
  end
  task.defer(callback)
 end)
 card.Destroying:Once(function()connection:Disconnect()end)
end
function UI.LevelLock(gui,callback)
 local shade=Instance.new("TextButton");shade.Name="LevelLock";shade.Text="";shade.AutoButtonColor=false;shade.Modal=true;shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new();shade.BackgroundTransparency=.4;shade.Visible=false;shade.ZIndex=30;shade.Parent=gui
 local card=Instance.new("Frame");card.Name="Card";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5);card.Size=UDim2.fromOffset(360,220);card.BackgroundColor3=UI.Colors.Panel;card.ZIndex=31;card.Parent=shade
 Instance.new("UICorner",card).CornerRadius=UDim.new(0,16)
 local heading=UI.Text(card,"LEVEL REQUIRED",UDim2.new(1,-32,0,40),UDim2.fromOffset(16,16),21);heading.Name="Heading";heading.Font=Enum.Font.GothamBold;heading.TextColor3=UI.Colors.Gold
 local message=UI.Text(card,"",UDim2.new(1,-40,0,76),UDim2.fromOffset(20,63),18);message.Name="Message"
 local close=UI.Button(card,"Got it",UDim2.new(1,-40,0,44),UDim2.fromOffset(20,156),callback);close.Name="Close";close.BackgroundColor3=UI.Colors.Accent
 for _,v in card:GetDescendants() do if v:IsA("GuiObject") then v.ZIndex=32 end end
 UI.Responsive(gui,function(_,viewport)
  card.Size=UDim2.fromOffset(math.max(220,math.min(360,viewport.X-24)),220)
  local scale=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card);scale.Scale=math.min(1,math.max(.1,(viewport.Y-24)/220))
 end)
 return shade,heading,message
end
function UI.ShopTile(grid,name,icon,color,callback,variant)
 local row=UI.Button(grid,"",UDim2.new(),nil,callback);row.Name=name
 if icon and icon~="Bag" then
  local preview=UI.Preview(row,icon,color,variant)
  preview.Size=icon=="Pickaxe" and UDim2.fromOffset(50,82) or UDim2.fromOffset(48,62)
  preview.Position=UDim2.fromOffset(2,10)
  preview.CurrentCamera.FieldOfView=icon=="Pickaxe" and 32 or 35
 end
 local text=UI.Text(row,"",UDim2.new(1,-58,0,54),UDim2.fromOffset(54,2),12)
 local cost=UI.Text(row,"",UDim2.new(1,-58,1,-58),UDim2.fromOffset(54,56),11);cost.Name="Cost"
 return row,text,cost
end
-- Full-card pictures keep the same item recognisable in the bag and shortcut bar.
function UI.ItemTile(parent,name,caption,kind,color,callback,spec)
 local card=UI.Button(parent,"",UDim2.fromOffset(120,112),nil,callback);card.Name=name;card.ClipsDescendants=true
 local view
 if kind=="Bag" then view=require(script.Parent.BagModel).Preview(card,0)
 elseif kind=="Minecart" then view=require(script.Parent.MinecartModel).Preview(card)
 elseif kind=="Miner" then view=require(script.Parent.MinerPreview).Thumbnail(card,spec)
 else view=UI.Preview(card,kind,color,spec) end
 view.Size=UDim2.fromScale(1,1);view.Position=UDim2.new();view.Active=false
 if kind~="Bag" and kind~="Miner" and kind~="Minecart" then view.CurrentCamera.FieldOfView=kind=="Pickaxe" and 28 or 38 end
 local text=UI.Text(card,caption,UDim2.new(1,-6,.48,0),UDim2.new(0,3,.52,0),12)
 text.Name="Caption";text.BackgroundColor3=UI.Colors.Panel;text.BackgroundTransparency=.25;text.ZIndex=3;text.TextWrapped=true
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,5);corner.Parent=text
 return card,text,view
end
-- Reusable wear meter, orange below 34%; a stack shows only its active item's wear.
function UI.Durability(card,fraction)
 local track=card:FindFirstChild("DurabilityBar")
 if not track then
  track=Instance.new("Frame");track.Name="DurabilityBar";track.BorderSizePixel=0
  track.BackgroundColor3=Color3.fromRGB(16,31,25);track.BackgroundTransparency=.15;track.ZIndex=5
  track.AnchorPoint=Vector2.new(0,1);track.Position=UDim2.new(0,3,1,-3);track.Size=UDim2.new(1,-6,0,6);track.Parent=card
  Instance.new("UICorner",track).CornerRadius=UDim.new(0,3)
  local fill=Instance.new("Frame");fill.Name="Remaining";fill.BorderSizePixel=0;fill.BackgroundColor3=Color3.fromRGB(74,180,108);fill.ZIndex=6;fill.Parent=track
  Instance.new("UICorner",fill).CornerRadius=UDim.new(0,3)
  local caption=card:FindFirstChild("Caption")
  if caption then local s=caption.Size;caption.Size=UDim2.new(s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset-8) end
 end
 track.Remaining.Size=UDim2.fromScale(math.clamp(fraction,0,1),1)
 track.Remaining.BackgroundColor3=fraction<.34 and Color3.fromRGB(231,156,48) or Color3.fromRGB(74,180,108)
end
return UI
