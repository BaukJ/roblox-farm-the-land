-- Walk-in sanctuary beside the machinery workshop. Rear sanctum stays sealed.
local Temple={}
function Temple.Build(map,api)
 local folder=Instance.new("Model");folder.Name="MiningTemple";folder.Parent=map
 local frame=CFrame.new(0,4,165)
 local stone=Color3.fromRGB(207,199,170);local dark=Color3.fromRGB(64,78,87);local gold=Color3.fromRGB(218,174,74);local jade=Color3.fromRGB(74,142,130)
 local function piece(name,size,offset,color,material)
  local p=api.Part(name,size,frame:PointToWorldSpace(offset),color,material or Enum.Material.Marble,folder);p.CFrame=frame*CFrame.new(offset);return p
 end
 piece("Temple foundation",Vector3.new(46,4.4,58),Vector3.new(0,-1.8,3.5),dark,Enum.Material.Slate)
 -- Six shallow, solid treads meet the raised sanctuary floor without jumping.
 for i=1,6 do
  local height=.2+i*.7
  local step=api.Part("Temple entrance step "..i,Vector3.new(22,height,2),Vector3.new(0,height/2,127+i*2),stone,Enum.Material.Marble,folder)
  api.Part("Temple step nosing",Vector3.new(22,.08,.18),step.Position+Vector3.new(0,height/2-.04,-.9),gold,Enum.Material.Metal,folder)
 end
 piece("Temple marble aisle",Vector3.new(11,.05,38),Vector3.new(0,.425,-3),stone)
 for _,x in {-21,21} do
  piece("Sanctuary side wall",Vector3.new(1.5,22,44),Vector3.new(x,11,0),stone)
  for _,z in {-18,-6,6,18} do
   local column=piece("Fluted temple column",Vector3.new(23,2.6,2.6),Vector3.new(x- math.sign(x)*2,11.5,z),stone);column.Shape=Enum.PartType.Cylinder;column.CFrame*=CFrame.Angles(0,0,math.pi/2)
   for _,y in {1,22} do piece("Gilded column capital",Vector3.new(4,1,4),Vector3.new(x-math.sign(x)*2,y,z),gold,Enum.Material.Metal) end
  end
  piece("Front temple facade",Vector3.new(12,24,2),Vector3.new(math.sign(x)*15,12,-22),stone)
 end
 piece("Entrance lintel",Vector3.new(44,5,3),Vector3.new(0,24,-22),dark,Enum.Material.Slate)
 -- Solid roof wings leave a broad skylight over the altar and central aisle.
 for _,x in {-14,14} do piece("Sanctuary roof",Vector3.new(16,1.4,46),Vector3.new(x,27,0),dark,Enum.Material.Slate) end
 for _,z in {-22,21} do piece("Temple roof crossbeam",Vector3.new(44,1.4,4),Vector3.new(0,27,z),gold,Enum.Material.Metal) end
 -- Crown and ceremonial facade distinguish the temple from the trading shops.
 for _,x in {-15,15} do
  local column=piece("Entrance marble column",Vector3.new(23,2.4,2.4),Vector3.new(x,11.7,-23.5),stone);column.Shape=Enum.PartType.Cylinder;column.CFrame*=CFrame.Angles(0,0,math.pi/2)
  for _,y in {1,22.5} do piece("Entrance gold capital",Vector3.new(3.8,.8,3.8),Vector3.new(x,y,-23.5),gold,Enum.Material.Metal) end
 end
 piece("Temple crown base",Vector3.new(15,2,8),Vector3.new(0,29,-19),dark,Enum.Material.Slate)
 piece("Temple crown step",Vector3.new(11,1.5,6),Vector3.new(0,30.7,-19),gold,Enum.Material.Metal)
 for _,side in {-1,1} do
  local shaft=piece("Facade crossed pick",Vector3.new(.45,7,.5),Vector3.new(side*.8,34,-22),gold,Enum.Material.Metal);shaft.CFrame*=CFrame.Angles(0,0,side*.65)
  local blade=piece("Facade pick blade",Vector3.new(4.5,.6,.7),Vector3.new(-side*1.3,36.7,-22),jade,Enum.Material.Metal);blade.CFrame*=CFrame.Angles(0,0,side*.65)
 end
 api.Sign("Temple dedication",frame:PointToWorldSpace(Vector3.new(0,24,-24)),Vector3.new(0,0,-1),"MINING TEMPLE",29,3.6,folder)
 for _,x in {-8,8} do
  local banner=piece("Sacred teal banner",Vector3.new(3.4,10,.2),Vector3.new(x,15,-23.2),jade,Enum.Material.Fabric);banner.CanCollide=false
 end
 -- A monumental miner deity watches over a glowing crystal altar.
 piece("Altar plinth",Vector3.new(12,1.2,8),Vector3.new(0,.8,10),dark,Enum.Material.Slate)
 piece("Offering altar",Vector3.new(7,3,3),Vector3.new(0,2.8,7),stone)
 piece("Altar gilded top",Vector3.new(8,.4,4),Vector3.new(0,4.5,7),gold,Enum.Material.Metal)
 piece("Deity body",Vector3.new(4,7,2.5),Vector3.new(0,7,13),dark,Enum.Material.Slate)
 local head=piece("Deity stone head",Vector3.new(3,3,3),Vector3.new(0,12,13),stone);head.Shape=Enum.PartType.Ball
 for _,x in {-1,1} do
  piece("Deity leg",Vector3.new(1.7,3,2),Vector3.new(x*1.2,2.7,13),dark,Enum.Material.Slate)
  local handle=piece("Sacred pickaxe shaft",Vector3.new(.5,12,.5),Vector3.new(x*3,12,12),gold,Enum.Material.Metal);handle.CFrame*=CFrame.Angles(0,0,x*.5)
  local cutter=piece("Sacred pickaxe blade",Vector3.new(6,.8,1),Vector3.new(x*.4,17,12),jade,Enum.Material.Metal);cutter.CFrame*=CFrame.Angles(0,0,x*.5)
 end
 local crystal=piece("Heart of the valley",Vector3.new(1.5,2.6,1.5),Vector3.new(0,6,7),Color3.fromRGB(115,237,204),Enum.Material.Neon);crystal.CFrame*=CFrame.Angles(0,0,.3);crystal.CanCollide=false
 local light=Instance.new("PointLight");light.Color=crystal.Color;light.Range=24;light.Brightness=1.2;light.Parent=crystal
 -- Closed door is the only route into the additional rear chamber.
 for _,x in {-12,12} do piece("Rear sanctuary wall",Vector3.new(18,23,1),Vector3.new(x,11.5,21),stone) end
 piece("Sanctum door lintel",Vector3.new(6,13,1),Vector3.new(0,16.5,21),stone)
 local door=piece("Sealed sanctum door",Vector3.new(6,10,1.2),Vector3.new(0,5,21),dark,Enum.Material.Metal);door:SetAttribute("Sealed",true)
 for _,x in {-2,0,2} do piece("Door gold inlay",Vector3.new(.18,8,.15),Vector3.new(x,5,20.3),gold,Enum.Material.Metal) end
 piece("Rear chamber floor",Vector3.new(42,.4,10),Vector3.new(0,.2,27),dark,Enum.Material.Slate)
 piece("Rear chamber wall",Vector3.new(43,23,1),Vector3.new(0,11.5,32),stone)
 for _,x in {-21,21} do piece("Rear chamber side",Vector3.new(1,23,11),Vector3.new(x,11.5,26.5),stone) end
 piece("Rear chamber roof",Vector3.new(43,1,11),Vector3.new(0,24,27),dark,Enum.Material.Slate)
 api.Worker("TempleShop",frame*CFrame.new(4.5,0,10.8),jade)
 piece("Priest ceremonial robe",Vector3.new(2.3,3.8,1.3),Vector3.new(8,2.9,7),jade,Enum.Material.Fabric)
 piece("Priest golden stole",Vector3.new(.55,3.2,1.45),Vector3.new(8,3.2,7),gold,Enum.Material.Fabric)
 piece("Priest staff",Vector3.new(.25,7,.25),Vector3.new(10,3.5,6.5),gold,Enum.Material.Metal)
 local trigger=piece("TempleShop",Vector3.new(3,5,2),Vector3.new(8,2.5,6),jade);trigger.Transparency=1;trigger.CanCollide=false;trigger.CanQuery=false;trigger.Parent=map
 api.Sign("Altar plaque",frame:PointToWorldSpace(Vector3.new(0,2.7,5.4)),Vector3.new(0,0,-1),"OFFER • ENDURE • PROSPER",7,1,folder)
 -- Central approach aligns the temple stairs with the village well.
 local path=api.Part("Temple approach",Vector3.new(16,.15,10),Vector3.new(0,.1,123),Color3.fromRGB(177,158,124),Enum.Material.Cobblestone,folder)
end
return Temple
