local Input=game:GetService("UserInputService")
local UI={}
UI.Colors={Panel=Color3.fromRGB(23,30,39),Row=Color3.fromRGB(39,50,63),Text=Color3.fromRGB(237,242,247),Accent=Color3.fromRGB(63,142,112)}
function UI.Compact(gui) return Input.TouchEnabled or gui.AbsoluteSize.X<700 or gui.AbsoluteSize.Y<450 end
function UI.Responsive(gui,callback)
 local function update() callback(UI.Compact(gui),gui.AbsoluteSize) end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
 Input:GetPropertyChangedSignal("TouchEnabled"):Connect(update)
 update()
end
-- ContextActionService's button frame is anchored at the bottom-right safe area.
function UI.TouchAction(actions,name,x,y,visible)
 local button=actions:GetButton(name)
 if button then
  button.Size=UDim2.fromOffset(56,56);button.AnchorPoint=Vector2.new(.5,.5)
  button.Position=UDim2.new(1,-x,1,-y);button.Visible=visible
 end
end
function UI.Text(parent,text,size,position,fontSize)
 local v=Instance.new("TextLabel"); v.Size=size; v.Position=position or UDim2.new(); v.Text=text; v.Font=Enum.Font.Gotham
 v.TextSize=fontSize or 15; v.TextColor3=UI.Colors.Text; v.TextWrapped=true; v.BackgroundTransparency=1; v.Parent=parent
 return v
end
function UI.Button(parent,text,size,position,callback)
 local b=Instance.new("TextButton"); b.Size=size; b.Position=position or UDim2.new(); b.Text=text; b.Font=Enum.Font.GothamBold
 b.TextSize=15; b.TextWrapped=true; b.TextColor3=UI.Colors.Text; b.BackgroundColor3=UI.Colors.Row; b.Parent=parent
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=b
 if callback then b.Activated:Connect(callback) end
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
function UI.Affordability(row,cost,affordable)
 row.BackgroundColor3=affordable and UI.Colors.Row or Color3.fromRGB(49,51,56)
 cost.TextColor3=affordable and UI.Colors.Text or Color3.fromRGB(244,111,105)
end
function UI.Scroll(parent,size,position)
 local scroll=Instance.new("ScrollingFrame"); scroll.Size=size; scroll.Position=position; scroll.BackgroundTransparency=1
 scroll.BorderSizePixel=0; scroll.ScrollBarThickness=6; scroll.CanvasSize=UDim2.new(); scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
 scroll.Parent=parent
 local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,8); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=scroll
 return scroll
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
function UI.Preview(parent,kind,color)
 local viewport=Instance.new("ViewportFrame"); viewport.Size=UDim2.fromOffset(82,74); viewport.Position=UDim2.fromOffset(6,6)
 viewport.BackgroundTransparency=1; viewport.Ambient=Color3.new(.8,.8,.8); viewport.LightColor=Color3.new(1,1,1); viewport.Parent=parent
 local camera=Instance.new("Camera"); camera.CFrame=CFrame.lookAt(Vector3.new(5,4,6),Vector3.new(0,1,0)); camera.Parent=viewport; viewport.CurrentCamera=camera
 local function piece(size,position,tint)
  local p=Instance.new("Part"); p.Size=size; p.Position=position; p.Color=tint; p.Material=Enum.Material.Metal; p.Anchored=true; p.Parent=viewport; return p
 end
 if kind=="Pickaxe" then
  piece(Vector3.new(.35,3.4,.35),Vector3.new(0,1.6,0),Color3.fromRGB(124,87,53))
  piece(Vector3.new(3,.5,.5),Vector3.new(0,3,0),color)
 elseif kind=="Ore" then
  local ore=piece(Vector3.new(2.4,2,2.1),Vector3.new(0,1,0),color);ore.CFrame*=CFrame.Angles(.3,.5,.2)
  piece(Vector3.new(.8,.7,.8),Vector3.new(.7,2,.4),color:Lerp(Color3.new(1,1,1),.3))
 elseif kind=="Bread" then
  local loaf=piece(Vector3.new(3,1.6,1.8),Vector3.new(0,1,0),Color3.fromRGB(194,133,61));loaf.Shape=Enum.PartType.Ball;loaf.Material=Enum.Material.SmoothPlastic
  for x=-.8,.8,.8 do local cut=piece(Vector3.new(.15,.1,1),Vector3.new(x,1.78,0),Color3.fromRGB(244,210,146));cut.Material=Enum.Material.SmoothPlastic;cut.CFrame*=CFrame.Angles(0,.35,0) end
 elseif kind=="EnergyDrink" then
  local bottle=piece(Vector3.new(1.2,2.6,1.2),Vector3.new(0,1.3,0),Color3.fromRGB(58,165,136));bottle.Material=Enum.Material.Glass
  piece(Vector3.new(1,.4,1),Vector3.new(0,2.7,0),Color3.fromRGB(226,197,114))
 elseif kind=="Run" then
  for _,x in {-1,1} do piece(Vector3.new(.7,.8,1.8),Vector3.new(x*.6,.6,x*.4),color) end
 elseif kind=="Endurance" then
  local orb=piece(Vector3.new(2.3,2.3,2.3),Vector3.new(0,1.5,0),Color3.fromRGB(105,184,126));orb.Shape=Enum.PartType.Ball
  piece(Vector3.new(.4,3,.4),Vector3.new(0,1.5,0),color)
 elseif kind=="Recovery" then
  piece(Vector3.new(2.8,.7,.7),Vector3.new(0,1.5,0),Color3.fromRGB(105,184,126));piece(Vector3.new(.7,2.8,.7),Vector3.new(0,1.5,0),Color3.fromRGB(105,184,126))
 elseif kind=="ContinuousMining" then
  for _,x in {-1,1} do local ring=piece(Vector3.new(.35,2,2),Vector3.new(x*.8,1.5,0),color);ring.Shape=Enum.PartType.Cylinder;ring.CFrame*=CFrame.Angles(0,0,math.pi/2) end
 elseif kind=="WarehouseCapacity" then
  piece(Vector3.new(3,2.6,2.5),Vector3.new(0,1.3,0),color);piece(Vector3.new(1.2,1.8,.1),Vector3.new(0,.9,1.3),Color3.fromRGB(67,79,89))
 elseif kind=="Head" then
  local p=piece(Vector3.new(.7,3,.7),Vector3.new(0,1,0),color); p.Shape=Enum.PartType.Cylinder
  piece(Vector3.new(2.8,.5,.5),Vector3.new(0,2,0),color)
 elseif kind=="Engine" then
  piece(Vector3.new(2,1.8,1.5),Vector3.new(0,1,0),color); piece(Vector3.new(.4,1,.4),Vector3.new(.7,2,0),Color3.fromRGB(51,56,60))
 else
  piece(Vector3.new(2.4,.25,2),Vector3.new(0,.2,0),color)
  for _,x in ipairs({-1.1,1.1}) do piece(Vector3.new(.2,1.7,2),Vector3.new(x,1,0),color) end
  for _,z in ipairs({-.9,.9}) do piece(Vector3.new(2.4,1.7,.2),Vector3.new(0,1,z),color) end
 end
 return viewport
end
function UI.ShopTile(grid,name,icon,color,callback)
 local row=UI.Button(grid,"",UDim2.new(),nil,callback);row.Name=name
 local compactTile=true
 if icon~="Bag" then local preview=UI.Preview(row,icon,color);preview.Size=compactTile and UDim2.fromOffset(56,70) or UDim2.new(1,-12,0,78);preview.Position=UDim2.fromOffset(compactTile and 4 or 6,compactTile and 24 or 2);preview.CurrentCamera.FieldOfView=35 end
 local text=UI.Text(row,"",UDim2.new(1,compactTile and -68 or -12,0,58),UDim2.fromOffset(compactTile and 64 or 6,compactTile and 4 or 80),13)
 local cost=UI.Text(row,"",UDim2.new(1,compactTile and -68 or -12,1,compactTile and -62 or -140),UDim2.fromOffset(compactTile and 64 or 6,compactTile and 62 or 140),12);cost.Name="Cost"
 return row,text,cost
end
return UI
