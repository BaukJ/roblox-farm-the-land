local Config=require(game.ReplicatedStorage.Mining.Config)
local World={}
function World.Build()
 local map=Instance.new("Model"); map.Name="MiningValley"; map.Parent=workspace
 local function part(name,size,position,color,material,parent)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=position; p.Anchored=true
  p.Color=color; p.Material=material or Enum.Material.Slate; p.TopSurface=Enum.SurfaceType.Smooth; p.Parent=parent or map
  return p
 end
 local function sign(name,position,direction,text,width,height)
  local board=part(name,Vector3.new(width or 17,height or 4,.35),position,Color3.fromRGB(23,30,39),Enum.Material.Wood)
  board.CanCollide=false; board.CFrame=CFrame.lookAt(position,position+direction)
  for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
   local surface=Instance.new("SurfaceGui"); surface.Face=face; surface.CanvasSize=Vector2.new(640,160); surface.Parent=board
   local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1
   label.TextColor3=Color3.new(1,1,1); label.Font=Enum.Font.GothamBold; label.TextSize=30; label.TextWrapped=true; label.Text=text; label.Parent=surface
  end
 end
 local stone=Color3.fromRGB(68,78,79)
 part("Ground",Vector3.new(330,2,330),Vector3.new(0,-1,0),Color3.fromRGB(81,108,77),Enum.Material.Grass)
 part("CentralRidge",Vector3.new(180,25,180),Vector3.new(0,12.5,0),stone)
 for _,z in ipairs({-157,157}) do part("Cliff",Vector3.new(330,28,10),Vector3.new(0,14,z),stone) end
 for _,x in ipairs({-157,157}) do part("Cliff",Vector3.new(10,28,310),Vector3.new(x,14,0),stone) end
 for _,z in ipairs({-112,112}) do part("LoopPath",Vector3.new(254,.12,30),Vector3.new(0,.06,z),Color3.fromRGB(160,147,116),Enum.Material.Ground) end
 for _,x in ipairs({-112,112}) do part("LoopPath",Vector3.new(30,.12,254),Vector3.new(x,.06,0),Color3.fromRGB(160,147,116),Enum.Material.Ground) end
 local spawn=Instance.new("SpawnLocation"); spawn.Name="CampSpawn"; spawn.Size=Vector3.new(7,1,7); spawn.Position=Vector3.new(-112,.5,108)
 spawn.Anchored=true; spawn.Neutral=true; spawn.Duration=0; spawn.Parent=map
 sign("CampSign",Vector3.new(-142,9,108),Vector3.new(1,0,0),"MINING VALLEY\nE: mine • F: miners • I: inventory",19,5)
 local function shop(name,x,title,color)
  local position=Vector3.new(x,2,140)
  local counter=part(name,Vector3.new(8,4,7),position,color,Enum.Material.WoodPlanks)
  part(name.."Roof",Vector3.new(11,1,10),position+Vector3.new(0,7,0),color,Enum.Material.WoodPlanks)
  for _,dx in ipairs({-4.5,4.5}) do for _,dz in ipairs({-3.5,3.5}) do part(name.."Post",Vector3.new(.45,8,.45),Vector3.new(x+dx,4,140+dz),Color3.fromRGB(91,66,45),Enum.Material.Wood) end end
  sign(name.."Sign",Vector3.new(x,7,135),Vector3.new(0,0,-1),title.."\nWalk up to browse",11,3)
  part(name.."Path",Vector3.new(11,.14,20),Vector3.new(x,.07,130),Color3.fromRGB(160,147,116),Enum.Material.Ground)
  return counter
 end
 shop("PickaxeShop",-108,"PICKAXES",Color3.fromRGB(65,109,146))
 shop("UpgradeShop",-78,"UPGRADES",Color3.fromRGB(123,79,148))
 local sell=shop("SellShop",-48,"SELL ORE",Color3.fromRGB(63,139,100))
 shop("WarehouseShop",-18,"WAREHOUSE",Color3.fromRGB(161,119,57))
 shop("MinersShop",12,"BUILD MINERS",Color3.fromRGB(66,131,142))
 local spots=Instance.new("Folder"); spots.Name="MinerSpots"; spots.Parent=map
 local walls={}
 for index,ore in ipairs(Config.OreOrder) do
  local segment=math.floor((index-1)/6)
  local offset=(index-1)%6
  local position,direction
  if segment==0 then position=Vector3.new(-91,6,75-offset*30); direction=Vector3.new(-1,0,0)
  elseif segment==1 then position=Vector3.new(-75+offset*30,6,-91); direction=Vector3.new(0,0,-1)
  elseif segment==2 then position=Vector3.new(91,6,-75+offset*30); direction=Vector3.new(1,0,0)
  else position=Vector3.new(75-offset*30,6,91); direction=Vector3.new(0,0,1) end
  local definition=Config.Ores[ore]
  local wall=part(ore.."Wall",Vector3.new(18,12,3),position,definition.Color)
  wall.CFrame=CFrame.lookAt(position,position+direction)
  wall:SetAttribute("OreType",ore); table.insert(walls,wall)
  sign(ore.."Sign",position+Vector3.new(0,9,0)+direction*.2,direction,string.upper(ore).." • $"..definition.Value.." each\n"..Config.Pickaxes[Config.PickaxeOrder[definition.Strength-1]].Name.." pickaxe or better",22,4)
  local tangent=Vector3.new(-direction.Z,0,direction.X)
  for slot=1,2 do
   local padPosition=Vector3.new(position.X,.2,position.Z)+direction*10+tangent*(slot==1 and -10 or 10)
   local pad=part(ore.."_"..slot,Vector3.new(5,.4,5),padPosition,Color3.fromRGB(70,138,149),Enum.Material.Metal,spots)
   pad:SetAttribute("OreType",ore)
  end
 end
 local pile=part("TestCoinPile",Vector3.new(5,1.2,5),Vector3.new(-112,.7,88),Color3.fromRGB(255,193,36),Enum.Material.Metal)
 pile.Transparency=1; pile.CanCollide=false; pile:SetAttribute("CoinValue",1000)
 for i=1,9 do
  local coin=part("Coin",Vector3.new(.35,1.4,1.4),pile.Position,Color3.fromRGB(255,193,36),Enum.Material.Metal,pile)
  coin.Shape=Enum.PartType.Cylinder; coin.CanCollide=false; coin.CanTouch=false
  coin.CFrame=CFrame.new(pile.Position+Vector3.new(((i-1)%3-1)*1.3,math.floor((i-1)/3)*.18,(math.floor((i-1)/3)-1)*1.1))*CFrame.Angles(0,0,math.rad(90))
 end
 local marker=Instance.new("BillboardGui"); marker.Size=UDim2.fromOffset(170,32); marker.StudsOffset=Vector3.new(0,3,0); marker.Parent=pile
 local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1; label.TextColor3=Color3.fromRGB(255,213,70)
 label.Font=Enum.Font.GothamBold; label.TextSize=21; label.Text="$1,000 • Walk over"; label.Parent=marker
 return walls,sell,pile
end
return World
