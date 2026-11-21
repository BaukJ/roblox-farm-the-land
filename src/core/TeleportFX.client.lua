-- Cosmetic portals for server-confirmed departures and arrivals; nearby clients only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Audio=require(game.ReplicatedStorage.Mining.Audio)
local effects={}
local function part(parent,name,size,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.Color=color;p.Material=Enum.Material.Neon
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=parent;return p
end
local function show(player)
 local origin=player:GetAttribute("TeleportFXPosition");local camera=workspace.CurrentCamera
 if typeof(origin)~="Vector3" or not camera or (camera.CFrame.Position-origin).Magnitude>180 then return end
 local arriving=player:GetAttribute("TeleportPhase")=="Arrive"
 local model=Instance.new("Model");model.Name=arriving and "Village portal arrival" or "Village portal opening";model.Parent=workspace
 local rings,motes={},{}
 local cyan=Color3.fromRGB(83,231,248);local violet=Color3.fromRGB(163,112,255)
 for ring=1,2 do for n=1,24 do
  local p=part(model,"Portal rune arc",Vector3.new(.11,.08,.5),ring==1 and cyan or violet)
  table.insert(rings,{Part=p,Angle=n*math.pi/12,Ring=ring})
 end end
 for n=1,28 do local p=part(model,"Swirling orb spark",Vector3.one*(n%3==0 and .16 or .09),n%2==0 and cyan or violet);p.Shape=Enum.PartType.Ball;table.insert(motes,p) end
 local core=part(model,"Portal glow",Vector3.new(.035,4.5,4.5),cyan);core.Shape=Enum.PartType.Cylinder;core.Transparency=.85
 core.CFrame=CFrame.new(origin-Vector3.new(0,2.7,0))*CFrame.Angles(0,0,math.pi/2)
 Audio.Play(arriving and "TeleportArrive" or "Teleport",core)
 task.delay(arriving and .05 or .22,function()
  if core.Parent then Audio.Play("PortalChime",core) end
 end)
 table.insert(effects,{Model=model,Origin=origin,Rings=rings,Motes=motes,Core=core,Start=os.clock(),Duration=arriving and 1.25 or 2.1,Arriving=arriving})
end
local connections={}
local function bind(player)
 connections[player]=player:GetAttributeChangedSignal("TeleportSequence"):Connect(function()task.defer(show,player)end)
end
Players.PlayerAdded:Connect(bind)
Players.PlayerRemoving:Connect(function(player)if connections[player] then connections[player]:Disconnect();connections[player]=nil end end)
for _,player in Players:GetPlayers() do bind(player) end
RunService.RenderStepped:Connect(function()
 for i=#effects,1,-1 do
  local e=effects[i];local elapsed=os.clock()-e.Start;local t=elapsed/e.Duration
  if t>=1 then e.Model:Destroy();table.remove(effects,i);continue end
  local envelope=math.min(1,t*5,(1-t)*5)
  local radius=e.Arriving and 1+2*t or 2.6-.7*t
  for _,entry in e.Rings do
   local angle=entry.Angle+elapsed*(entry.Ring==1 and 1.9 or -1.5);local r=radius*(entry.Ring==1 and 1 or .73)
   local at=e.Origin+Vector3.new(math.cos(angle)*r,-2.7+entry.Ring*.035,math.sin(angle)*r)
   entry.Part.CFrame=CFrame.lookAt(at,at+Vector3.new(-math.sin(angle),0,math.cos(angle)))
   entry.Part.Size=Vector3.new(.1,.06,2*math.pi*r/24*.8);entry.Part.Transparency=1-envelope*.85
  end
  for n,p in e.Motes do
   local phase=(elapsed*.8+n/28)%1;local angle=elapsed*4+n*2.399
   local r=radius*(1-phase*.65)
   p.Position=e.Origin+Vector3.new(math.cos(angle)*r,-2.5+phase*6,math.sin(angle)*r)
   p.Transparency=1-envelope*math.sin(phase*math.pi)
  end
  e.Core.Size=Vector3.new(.035,radius*1.8,radius*1.8);e.Core.Transparency=1-envelope*.18
 end
end)
