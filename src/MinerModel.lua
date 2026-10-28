-- Shared starter/build graphics for shop previews and static workshop exhibits.
local Model={}
function Model.Populate(world,build,api,config)
 api=api or {};local Instance=api.Instance or Instance;local Vector3=api.Vector3 or Vector3
 local CFrame=api.CFrame or CFrame;local Color3=api.Color3 or Color3;local Enum=api.Enum or Enum
 local Config=config or require(script.Parent.Config)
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
 return world
end
return Model
