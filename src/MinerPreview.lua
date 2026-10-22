local Config=require(script.Parent.Config)
local Preview={}
function Preview.Create(parent,build,choose)
 local view=Instance.new("ViewportFrame"); view.Name="MinerPreview"; view.Size=UDim2.fromScale(1,1); view.BackgroundColor3=Color3.fromRGB(30,43,51)
 view.Ambient=Color3.fromRGB(190,201,209); view.LightColor=Color3.fromRGB(255,241,215); view.LightDirection=Vector3.new(-1,-2,-3); view.Active=true; view.Parent=parent
 local world=Instance.new("WorldModel"); world.Name="Miner"; world.Parent=view
 local camera=Instance.new("Camera"); camera.FieldOfView=32; camera.CFrame=CFrame.lookAt(Vector3.new(6,4.5,-8),Vector3.new(0,1.4,-.2)); camera.Parent=view; view.CurrentCamera=camera
 local function piece(component,name,size,offset,color,shape)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=CFrame.new(offset); p.Color=color; p.Material=Enum.Material.Metal; p.Anchored=true
  p:SetAttribute("Component",component); if shape then p.Shape=shape end; p.Parent=world; return p
 end
 local frameColor=Color3.fromRGB(109,126,136)
 piece("Frame","Steel chassis",Vector3.new(4.8,.6,5.7),Vector3.new(0,.65,.2),frameColor)
 for _,x in ipairs({-2.3,2.3}) do
  piece("Frame","Crawler track",Vector3.new(.9,1,5.8),Vector3.new(x,.6,.2),Color3.fromRGB(44,52,55))
  for z=-2,2 do piece("Frame","Track cleat",Vector3.new(1.05,.18,.35),Vector3.new(x,1.18,z),frameColor) end
 end
 local head=Config.Heads[build.Head]
 local tint=Config.Pickaxes[Config.PickaxeOrder[head.Strength-1]].Color
 piece("Head","Drill support",Vector3.new(1,2.7,1),Vector3.new(-.65,1.6,-1.6),frameColor)
 for i,spec in ipairs({{2,1.7,-2.8},{1.4,1,-3.8},{.8,.8,-4.5}}) do
  local p=piece("Head","Drill cutter "..i,Vector3.new(spec[2],spec[1],spec[1]),Vector3.new(-.65,2.2,spec[3]),tint,Enum.PartType.Cylinder)
  p.CFrame*=CFrame.Angles(0,math.pi/2,0)
 end
 for i=1,6 do local a=i*math.pi/3;piece("Head","Cutter tooth",Vector3.new(.3,.3,.5),Vector3.new(-.65+math.sin(a),2.2+math.cos(a),-3.3),Color3.fromRGB(225,210,155)) end
 local engineIndex=table.find(Config.EngineOrder,build.Engine) or 1
 piece("Engine","Engine block",Vector3.new(2.3,2,2.5),Vector3.new(-.7,1.9,.35),Color3.fromRGB(46+engineIndex*5,117,143))
 for i=1,4 do piece("Engine","Cooling fin",Vector3.new(2.5,.12,2.6),Vector3.new(-.7,1.2+i*.4,.35),frameColor) end
 piece("Engine","Exhaust",Vector3.new(.45,2,.45),Vector3.new(-1.5,3.5,.9),Color3.fromRGB(61,71,79))
 local basketColor=Color3.fromRGB(163,116,65)
 piece("Basket","Basket base",Vector3.new(2,.2,2.7),Vector3.new(1.2,1.1,1),basketColor)
 for _,x in ipairs({.25,2.15}) do piece("Basket","Basket side",Vector3.new(.16,1.7,2.7),Vector3.new(x,1.95,1),basketColor) end
 for _,z in ipairs({-.3,2.3}) do piece("Basket","Basket end",Vector3.new(2,1.7,.16),Vector3.new(1.2,1.95,z),basketColor) end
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
