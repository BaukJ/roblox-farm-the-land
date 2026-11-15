-- Client-side art. Never move a real deposit or give cosmetic pieces collisions.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Audio=require(script.Parent.Audio)
local Config=require(script.Parent.Config)
local Rules=require(script.Parent.Rules)
local DepositVisuals=require(script.Parent.DepositVisuals)
local Effects={}
local random=Random.new()
local pieces,shakes={},{}
local folder,connection
local function cosmetic(part)
 part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false
end
local function restore(shake)
 for _,item in shake.Parts do
  if item.Source.Parent then item.Source.LocalTransparencyModifier=item.Transparency end
  item.Art:Destroy()
 end
end
local function clear()
 if connection then connection:Disconnect();connection=nil end
 for _,shake in shakes do restore(shake) end
 table.clear(shakes);table.clear(pieces)
 if folder then folder:Destroy();folder=nil end
end
local function step(dt)
 dt=math.min(dt,.05)
 local now=os.clock()
 for wall,shake in shakes do
  local age=now-shake.Start
  if age>=.28 or not wall:IsDescendantOf(workspace) then restore(shake);shakes[wall]=nil else
   local decay=(1-age/.28)^2
   -- Translate in the face plane: no tilting, pulsing or depth flicker.
   local offset=CFrame.new(math.sin(age*42)*.065*decay,math.sin(age*42)*.02*decay,0)
   for _,item in shake.Parts do
    if item.Source.Parent then item.Art.Size=item.Source.Size;item.Art.Transparency=item.Source.Transparency end
    item.Art.CFrame=shake.Frame*offset*item.Relative
   end
  end
 end
 for i=#pieces,1,-1 do
  local item=pieces[i];local age=now-item.Start
  if age>=1.65 then item.Part:Destroy();table.remove(pieces,i) else
   if not item.Settled then
    item.Velocity+=Vector3.new(0,-workspace.Gravity*dt,0)
    local delta=item.Velocity*dt
    local hit=delta.Magnitude>0 and workspace:Raycast(item.Position,delta,item.Params)
    if hit then
     item.Position=hit.Position+hit.Normal*(item.Radius or .34)
     item.Bounces+=1
     -- Keep some sideways travel after impact, with a small upward rebound.
     local normalVelocity=hit.Normal*item.Velocity:Dot(hit.Normal)
     item.Velocity=(item.Velocity-normalVelocity)*.68-normalVelocity*.42
     if item.Bounces>=2 then item.Settled=true end
     if item.Batch and not item.Batch.Landed then
      item.Batch.Landed=true
      local sound=Audio.Play("OreScatter",item.Part)
      if sound then sound.PlaybackSpeed=random:NextNumber(1.4,1.85) end
     end
    else item.Position+=delta end
    item.Rotation*=CFrame.Angles(item.Spin.X*dt,item.Spin.Y*dt,item.Spin.Z*dt)
   end
   item.Part.CFrame=CFrame.new(item.Position)*item.Rotation
   item.Part.Transparency=math.clamp((age-1.1)/.55,0,1)
  end
 end
 if #pieces==0 and next(shakes)==nil then clear() end
end
local function ensure()
 if not folder then folder=Instance.new("Folder");folder.Name="LocalMiningEffects";folder.Parent=workspace end
 if not connection then connection=RunService.Heartbeat:Connect(step) end
end
local function collisionParams()
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 local exclude={folder}
 for _,other in Players:GetPlayers() do if other.Character then table.insert(exclude,other.Character) end end
 params.FilterDescendantsInstances=exclude;params.RespectCanCollide=true
 return params
end

local function snowballSound(cue,position)
 local anchor=Instance.new("Part");anchor.Name=cue;anchor.Size=Vector3.one;anchor.Transparency=1
 cosmetic(anchor);anchor.Position=position;anchor.Parent=workspace
 Audio.Play(cue,anchor);game:GetService("Debris"):AddItem(anchor,4)
end

local function nearby(position,range)
 local camera=workspace.CurrentCamera
 return camera and (camera.CFrame.Position-position).Magnitude<=range
end

function Effects.SnowballRelease(position)
 if nearby(position,45) then snowballSound("SnowballThrow",position) end
end

function Effects.ElfStartle(position)
 if nearby(position,45) then snowballSound("ElfStartle",position) end
end

function Effects.SnowballSplat(position,normal)
 if not nearby(position,90) then return end
 if nearby(position,45) then snowballSound("SnowballSplat",position) end
 ensure()
 local params=collisionParams()
 local side=normal:Cross(math.abs(normal.Y)<.95 and Vector3.yAxis or Vector3.xAxis).Unit
 local up=side:Cross(normal)
 local center=position+normal*.22
 local start=os.clock()
 for i=1,24 do
  local size=i<=6 and random:NextNumber(.24,.37) or random:NextNumber(.12,.24)
  local angle=i*2.4
  local spread=side*math.cos(angle)+up*math.sin(angle)
  local origin=center+spread*random:NextNumber(.03,.14)
  local part=Instance.new("Part");part.Name="Snowball splash fragment";part.Shape=Enum.PartType.Ball
  part.Size=Vector3.new(size,size*.85,size*1.15);part.Material=Enum.Material.Snow
  part.Color=Color3.fromRGB(181,213,236):Lerp(Color3.fromRGB(249,253,255),random:NextNumber(.3,1))
  cosmetic(part);part.Position=origin;part.Parent=folder
  table.insert(pieces,{
   Part=part,Position=origin,Rotation=CFrame.Angles(angle,angle*.5,0),
   Spin=Vector3.new(4*math.sin(angle),6,4*math.cos(angle)),
   Velocity=normal*random:NextNumber(4,11)+spread*random:NextNumber(4,13)+Vector3.yAxis*random:NextNumber(5,11),
   Start=start,Bounces=0,Params=params,Radius=size*.55,
  })
 end
end
local function shake(wall,oreName)
 local previous=shakes[wall]
 if previous then previous.Start=os.clock();return end
 local record={Frame=wall.CFrame,Start=os.clock(),Parts={}}
 local sources={wall}
 -- Baked veins live under Scenery; runtime builders may use direct siblings.
 for _,part in DepositVisuals.Veins(wall) do table.insert(sources,part) end
 for _,source in sources do
  local art=source:Clone()
  if art then
   for _,child in art:GetChildren() do
    if not child:IsA("DataModelMesh") and not child:IsA("Decal") and not child:IsA("Texture") and not child:IsA("SurfaceAppearance") then child:Destroy() end
   end
   art.Name="Shaking ore face";cosmetic(art);art.CastShadow=source.CastShadow;art.LocalTransparencyModifier=source.LocalTransparencyModifier;art.Parent=folder
   table.insert(record.Parts,{Source=source,Art=art,Relative=wall.CFrame:ToObjectSpace(source.CFrame),Transparency=source.LocalTransparencyModifier})
   source.LocalTransparencyModifier=1
  end
 end
 shakes[wall]=record
end
function Effects.Hit(wall,amount)
 if not RunService:IsClient() or typeof(wall)~="Instance" or not wall:IsA("BasePart") or not wall:IsDescendantOf(workspace) then return end
 local snow=wall:GetAttribute("SnowMound")==true
 local oreName=snow and "Copper" or wall:GetAttribute("OreType");local ore=Config.Ores[oreName]
 if not ore or type(amount)~="number" or amount~=amount or amount<=0 or amount%1~=0 then return end
 -- Defensive ceiling derived from the real catalogue, above every legal award.
 local maximum=0
 for _,pick in Config.Pickaxes do maximum=math.max(maximum,Rules.Yield(pick.Strength,oreName)) end
 if amount>maximum then return end
 local player=Players.LocalPlayer
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not root or (root.Position-wall.Position).Magnitude>50 then return end
 ensure()
 if not snow then shake(wall,oreName) end
 -- Face toward the miner, at hand height, using the authored front surface.
 local localRoot=wall.CFrame:PointToObjectSpace(root.Position)
 local contact=wall.CFrame:PointToWorldSpace(Vector3.new(math.clamp(localRoot.X,-wall.Size.X/2+.8,wall.Size.X/2-.8),math.clamp(localRoot.Y+1,-wall.Size.Y/2+.8,wall.Size.Y/2-.8),-wall.Size.Z/2-.45))
 local normal=wall.CFrame.LookVector
 if snow then
  contact=require(script.Parent.SnowballModel).Surface(wall,root.Position+Vector3.new(0,.8,0))
  normal=(root.Position-contact).Unit
  contact+=normal*.35
 end
 local params=collisionParams()
 local batch=not snow and {Landed=false}
 for _=1,amount do
  local part=Instance.new("Part");part.Name=oreName.." fragment";part.Size=Vector3.new(random:NextNumber(.4,.65),random:NextNumber(.35,.55),random:NextNumber(.4,.65))
  part.Color=ore.Color;part.Material=Enum.Material.Slate;cosmetic(part)
  if snow then
   part.Name="Falling snowball";part.Shape=Enum.PartType.Ball;part.Material=Enum.Material.Snow
   part.Color=Color3.fromRGB(228,240,249):Lerp(Color3.new(1,1,1),random:NextNumber())
  end
  local position=contact+wall.CFrame.RightVector*random:NextNumber(-.6,.6)+Vector3.new(0,random:NextNumber(-.2,.35),0)
  part.CFrame=CFrame.new(position);part.Parent=folder
  table.insert(pieces,{Part=part,Position=position,Rotation=CFrame.Angles(random:NextNumber(0,3),random:NextNumber(0,3),random:NextNumber(0,3)),Spin=Vector3.new(random:NextNumber(-7,7),random:NextNumber(-7,7),random:NextNumber(-7,7)),Velocity=normal*random:NextNumber(5,8)+wall.CFrame.RightVector*random:NextNumber(-3.5,3.5)+Vector3.new(0,random:NextNumber(6,9),0),Start=os.clock(),Bounces=0,Params=params,Batch=batch})
 end
 if snow then return end
 local puff=Instance.new("Part");puff.Name="Impact dust";puff.Size=Vector3.one;puff.Transparency=1;cosmetic(puff);puff.Position=contact;puff.Parent=folder
 local dust=Instance.new("ParticleEmitter");dust.Texture="rbxasset://textures/particles/smoke_main.dds";dust.Rate=0;dust.Lifetime=NumberRange.new(.18,.35);dust.Speed=NumberRange.new(1,3);dust.SpreadAngle=Vector2.new(65,65);dust.Color=ColorSequence.new(wall.Color:Lerp(ore.Color,.25));dust.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(1,1.2)});dust.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.65),NumberSequenceKeypoint.new(1,1)});dust.Parent=puff;dust:Emit(5)
 game:GetService("Debris"):AddItem(puff,.5)
end
Effects.Clear=clear
if RunService:IsClient() then Players.LocalPlayer.CharacterRemoving:Connect(clear) end
return Effects
