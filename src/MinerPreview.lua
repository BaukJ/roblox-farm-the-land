local Config=require(script.Parent.Config)
local Preview={}
function Preview.Create(parent,build,choose)
 local view=Instance.new("ViewportFrame"); view.Name="MinerPreview"; view.Size=UDim2.fromScale(1,1); view.BackgroundColor3=Color3.fromRGB(30,43,51)
 view.Ambient=Color3.fromRGB(190,201,209); view.LightColor=Color3.fromRGB(255,241,215); view.LightDirection=Vector3.new(-1,-2,-3); view.Active=true; view.Parent=parent
 local world=Instance.new("WorldModel"); world.Name="Miner"; world.Parent=view
 local camera=Instance.new("Camera"); camera.FieldOfView=32; camera.CFrame=CFrame.lookAt(Vector3.new(6,4.5,-8),Vector3.new(0,1.4,-.2)); camera.Parent=view; view.CurrentCamera=camera
 require(script.Parent.MinerModel).Populate(world,build)
 -- Ray selection hits the actual displayed components; labels provide generous touch targets too.
 view.InputBegan:Connect(function(input)
  if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
  local point=Vector2.new(input.Position.X,input.Position.Y)-view.AbsolutePosition
  local size=view.AbsoluteSize; if size.X<=0 or size.Y<=0 then return end
  local tan=math.tan(math.rad(camera.FieldOfView/2))
  local direction=camera.CFrame:VectorToWorldSpace(Vector3.new((point.X/size.X*2-1)*tan*size.X/size.Y,(1-point.Y/size.Y*2)*tan,-1)).Unit
  local hit=world:Raycast(camera.CFrame.Position,direction*100)
  if hit then choose(hit.Instance:GetAttribute("Component")) end
 end)
 local labels={Head={.71,.55,"DRILL HEAD"},Engine={.06,.06,"ENGINE"},Basket={.04,.55,"BASKET"},Frame={.68,.8,"FRAME"}}
 for kind,spec in pairs(labels) do
  local id=build[kind]; local definitions=({Head=Config.Heads,Engine=Config.Engines,Basket=Config.Baskets,Frame=Config.Frames})[kind]
  local b=Instance.new("TextButton"); b.Name=kind.."Hotspot"; b.Size=UDim2.fromScale(.26,.19); b.Position=UDim2.fromScale(spec[1],spec[2]); b.BackgroundColor3=Color3.fromRGB(40,62,73)
  b.BackgroundTransparency=.12; b.TextColor3=Color3.fromRGB(247,237,211); b.TextSize=13; b.TextWrapped=true; b.Font=Enum.Font.GothamBold
  b.Text=spec[3].."\n"..definitions[id].Name; b.Parent=view; b.Activated:Connect(function() choose(kind) end)
 end
 return view
end
function Preview.Thumbnail(parent,build)
 local view=Preview.Create(parent,build,function() end)
 view.Active=false
 for _,child in ipairs(view:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
 view.BackgroundTransparency=1
 return view
end
function Preview.Reveal(view,fraction)
 local low,high=math.huge,-math.huge
 for _,p in ipairs(view.Miner:GetChildren()) do if p:IsA("BasePart") then low=math.min(low,p.Position.Y-p.Size.Y/2);high=math.max(high,p.Position.Y+p.Size.Y/2) end end
 local height=low+(high-low)*fraction
 for _,p in ipairs(view.Miner:GetChildren()) do if p:IsA("BasePart") then p.Transparency=1-math.clamp((height-(p.Position.Y-p.Size.Y/2))/p.Size.Y,0,1) end end
end
return Preview
