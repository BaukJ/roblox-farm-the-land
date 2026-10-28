-- Display-only examples: no placements, owners, prompts, production or sound loops.
local Workshop={}
function Workshop.Upgrade(map,api,config,graphics)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum
 config=config or require(game.ReplicatedStorage.Mining.Config)
 graphics=graphics or require(game.ReplicatedStorage.Mining.MinerModel)
 local old=map:FindFirstChild("WorkshopExhibits");if old then old:Destroy() end
 local folder=I.new("Folder");folder.Name="WorkshopExhibits";folder.Parent=map
 local frame=map.MinersShop.CFrame*CF.new(0,-2,8)
 local build={Head=config.HeadOrder[1],Engine=config.EngineOrder[1],Basket=config.BasketOrder[1],Frame=config.FrameOrder[1]}
 local function machine(name,offset,yaw,incomplete)
  local m=I.new("Model");m.Name=name;m:SetAttribute("DisplayOnly",true);m.Parent=folder
  graphics.Populate(m,build,api,config)
  local placement=frame*CF.new(offset)*CF.Angles(0,yaw,0)
  for _,p in m:GetChildren() do
   local component=p:GetAttribute("Component")
   if incomplete and (component=="Head" or component=="Basket") then p:Destroy()
   else
    p.CFrame=placement*p.CFrame;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
    -- Component hotspots belong only to the shop's interactive preview, never scenery.
    p:SetAttribute("Component",nil)
   end
  end
  return m
 end
 machine("Completed starter miner",V.new(-6,1,17),-.18,false)
 machine("Starter miner under assembly",V.new(5,1,18),.25,true)
 -- The removed components from the same model become loose workshop parts.
 local parts=machine("Loose starter components",V.zero,0,false)
 for _,p in parts:GetChildren() do
  -- Identify the original geometry by name; only two recognisable pieces are needed.
  if p.Name=="Drill cutter 1" then
   p.CFrame=frame*CF.new(5,1.85,10)*CF.Angles(.12,.8,math.pi/2)
  elseif p.Name=="Basket base" then
   p.CFrame=frame*CF.new(8.5,1.25,12)*CF.Angles(0,-.35,0)
  elseif p.Name=="Basket side" or p.Name=="Basket end" then
   -- Keep an assembled loose basket by translating the original local model together.
   local localPart=frame:ToObjectSpace(p.CFrame)
   p.CFrame=frame*CF.new(7.3,.15,11)*localPart
  else p:Destroy() end
 end
 -- Put the basket base under its sides (same unrotated component coordinates).
 local base=parts:FindFirstChild("Basket base")
 if base then base.CFrame=frame*CF.new(8.5,1.25,12) end
 local function prop(name,size,offset,color,material)
  local p=I.new("Part");p.Name=name;p.Size=size;p.CFrame=frame*CF.new(offset);p.Color=color;p.Material=material
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=folder;return p
 end
 for _,x in {-6,5} do
  prop("Workshop service mat",V.new(8,.06,10),V.new(x,1.04,17),C.fromRGB(53,65,67),E.Material.DiamondPlate)
 end
 prop("Assembly spanner",V.new(.25,.12,2.1),V.new(3.8,1.12,9),C.fromRGB(158,167,162),E.Material.Metal)
 prop("Assembly spanner jaw",V.new(.8,.12,.6),V.new(3.8,1.12,8),C.fromRGB(158,167,162),E.Material.Metal)
 prop("Workshop lamp bracket",V.new(.25,6.8,.25),V.new(0,13.9,17),C.fromRGB(66,77,80),E.Material.Metal)
 prop("Workshop lamp shade",V.new(5,.4,2),V.new(0,10.6,17),C.fromRGB(66,77,80),E.Material.Metal)
 local lamp=prop("Workshop warm work light",V.new(4.5,.15,1.6),V.new(0,10.3,17),C.fromRGB(247,218,164),E.Material.Neon)
 local light=I.new("PointLight");light.Color=lamp.Color;light.Brightness=.8;light.Range=23;light.Shadows=false;light.Parent=lamp
 return folder
end
return Workshop
