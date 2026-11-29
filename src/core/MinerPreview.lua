local Config=require(script.Parent.Config)
local Preview={}
local function fit(view,world,camera)
 local box,size=world:GetBoundingBox();local focus=box.Position;local direction=Vector3.new(6,4,-8).Unit
 local rotation=CFrame.lookAt(focus+direction,focus).Rotation
 local function update()
  local pixels=view.AbsoluteSize;if pixels.X<1 or pixels.Y<1 then return end
  local vertical=math.tan(math.rad(camera.FieldOfView/2));local horizontal=vertical*pixels.X/pixels.Y;local distance=0
  for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
   local p=rotation:VectorToObjectSpace(box:PointToWorldSpace(size*Vector3.new(x,y,z)/2)-focus)
   distance=math.max(distance,p.Z+math.abs(p.X)/horizontal,p.Z+math.abs(p.Y)/vertical)
  end end end
  camera.CFrame=CFrame.lookAt(focus+direction*distance*1.12,focus)
 end
 view:GetPropertyChangedSignal("AbsoluteSize"):Connect(update);update()
end
function Preview.Create(parent,build,choose,component)
 local view=Instance.new("ViewportFrame");view.Name="MinerPreview";view.Size=UDim2.fromScale(1,1);view.BackgroundColor3=Color3.fromRGB(25,40,48)
 view.Ambient=Color3.fromRGB(169,191,208);view.LightColor=Color3.fromRGB(255,226,180);view.LightDirection=Vector3.new(-1,-2,-3);view.Active=true;view.Parent=parent
 local world=Instance.new("WorldModel");world.Name="Miner";world.Parent=view
 local camera=Instance.new("Camera");camera.FieldOfView=32;camera.Parent=view;view.CurrentCamera=camera
 local geometry=Instance.new("Model");geometry.Name="Geometry";geometry.Parent=world
 require(script.Parent.MinerModel).Populate(geometry,build)
 if component then for _,p in geometry:GetChildren() do if p:GetAttribute("Component")~=component then p:Destroy() end end end
 fit(view,geometry,camera)
 if not choose then view.Active=false;return view end
 view.InputBegan:Connect(function(input)
  if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
  local point=Vector2.new(input.Position.X,input.Position.Y)-view.AbsolutePosition
  local size=view.AbsoluteSize;if size.X<=0 or size.Y<=0 then return end
  local tan=math.tan(math.rad(camera.FieldOfView/2))
  local direction=camera.CFrame:VectorToWorldSpace(Vector3.new((point.X/size.X*2-1)*tan*size.X/size.Y,(1-point.Y/size.Y*2)*tan,-1)).Unit
  local hit=world:Raycast(camera.CFrame.Position,direction*100)
  if hit then choose(hit.Instance:GetAttribute("Component")) end
 end)
 for kind,spec in {Head={.7,.05,"DRILL HEAD"},Engine={.02,.05,"ENGINE"},Basket={.02,.76,"BASKET"},Frame={.7,.76,"FRAME"}} do
  local d=({Head=Config.Heads,Engine=Config.Engines,Basket=Config.Baskets,Frame=Config.Frames})[kind][build[kind]]
  local b=Instance.new("TextButton");b.Name=kind.."Hotspot";b.Size=UDim2.fromScale(.28,.2);b.Position=UDim2.fromScale(spec[1],spec[2]);b.BackgroundColor3=Color3.fromRGB(36,60,71)
  b.BackgroundTransparency=.12;b.TextColor3=Color3.fromRGB(247,237,211);b.TextSize=13;b.TextWrapped=true;b.Font=Enum.Font.GothamBold;b.Text=spec[3].."\n"..d.Name;b.Parent=view
  Instance.new("UICorner",b).CornerRadius=UDim.new(0,8);b.Activated:Connect(function() choose(kind) end)
 end
 return view
end
function Preview.Thumbnail(parent,build,component)
 local view=Preview.Create(parent,build,nil,component);view.BackgroundTransparency=1;return view
end
function Preview.Reveal(view,fraction)
 local low,high=math.huge,-math.huge
 for _,p in view.Miner.Geometry:GetChildren() do if p:IsA("BasePart") then low=math.min(low,p.Position.Y-p.Size.Y/2);high=math.max(high,p.Position.Y+p.Size.Y/2) end end
 local height=low+(high-low)*fraction
 for _,p in view.Miner.Geometry:GetChildren() do if p:IsA("BasePart") then p.Transparency=1-math.clamp((height-(p.Position.Y-p.Size.Y/2))/p.Size.Y,0,1) end end
end
return Preview
