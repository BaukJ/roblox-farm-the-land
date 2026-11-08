-- Owner-local art. Never move a real deposit or give cosmetic pieces collisions.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Audio=require(script.Parent.Audio)
local Config=require(script.Parent.Config)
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
   local offset=CFrame.new(math.sin(age*100)*.12*decay,math.sin(age*78)*.055*decay,0)*CFrame.Angles(0,0,math.sin(age*85)*.008*decay)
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
     item.Position=hit.Position+hit.Normal*.34
     item.Bounces+=1
     -- Keep some sideways travel after impact, with a small upward rebound.
     local normalVelocity=hit.Normal*item.Velocity:Dot(hit.Normal)
     item.Velocity=(item.Velocity-normalVelocity)*.68-normalVelocity*.42
     if item.Bounces>=2 then item.Settled=true end
     if not item.Batch.Landed then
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
local function shake(wall,oreName)
 local previous=shakes[wall]
 if previous then previous.Start=os.clock();return end
 local record={Frame=wall.CFrame,Start=os.clock(),Parts={}}
 local sources={wall}
 -- Veins are authored as siblings, including repeated same-ore outcrops.
 for _,part in wall.Parent:GetChildren() do
  if part:IsA("BasePart") and part.Name==oreName.." vein" then
   local p=wall.CFrame:PointToObjectSpace(part.Position)
   if math.abs(p.X)<10 and math.abs(p.Y)<7 and math.abs(p.Z)<4 then table.insert(sources,part) end
  end
 end
 for _,source in sources do
  local art=source:Clone()
  if art then
   for _,child in art:GetChildren() do
    if not child:IsA("DataModelMesh") and not child:IsA("Decal") and not child:IsA("Texture") then child:Destroy() end
   end
   art.Name="Shaking ore face";cosmetic(art);art.LocalTransparencyModifier=source.LocalTransparencyModifier;art.Parent=folder
   table.insert(record.Parts,{Source=source,Art=art,Relative=wall.CFrame:ToObjectSpace(source.CFrame),Transparency=source.LocalTransparencyModifier})
   source.LocalTransparencyModifier=1
  end
 end
 shakes[wall]=record
end
function Effects.Hit(wall,amount)
 if not RunService:IsClient() or typeof(wall)~="Instance" or not wall:IsA("BasePart") or not wall:IsDescendantOf(workspace) then return end
 local oreName=wall:GetAttribute("OreType");local ore=Config.Ores[oreName]
 if not ore or type(amount)~="number" or amount~=amount or amount<=0 or amount%1~=0 then return end
 -- Defensive ceiling derived from the real catalogue, above every legal award.
 local maximum=0
 for _,pick in Config.Pickaxes do maximum=math.max(maximum,math.floor(pick.Strength/ore.Strength)) end
 if amount>maximum then return end
 local player=Players.LocalPlayer
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not root or (root.Position-wall.Position).Magnitude>50 then return end
 ensure();shake(wall,oreName)
 -- Face toward the miner, at hand height, using the authored front surface.
 local localRoot=wall.CFrame:PointToObjectSpace(root.Position)
 local contact=wall.CFrame:PointToWorldSpace(Vector3.new(math.clamp(localRoot.X,-wall.Size.X/2+.8,wall.Size.X/2-.8),math.clamp(localRoot.Y+1,-wall.Size.Y/2+.8,wall.Size.Y/2-.8),-wall.Size.Z/2-.45))
 local normal=wall.CFrame.LookVector
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 local exclude={folder}
 for _,other in Players:GetPlayers() do if other.Character then table.insert(exclude,other.Character) end end
 params.FilterDescendantsInstances=exclude;params.RespectCanCollide=true
 local batch={Landed=false}
 for _=1,amount do
  local part=Instance.new("Part");part.Name=oreName.." fragment";part.Size=Vector3.new(random:NextNumber(.4,.65),random:NextNumber(.35,.55),random:NextNumber(.4,.65))
  part.Color=ore.Color;part.Material=Enum.Material.Slate;cosmetic(part)
  local position=contact+wall.CFrame.RightVector*random:NextNumber(-.6,.6)+Vector3.new(0,random:NextNumber(-.2,.35),0)
  part.CFrame=CFrame.new(position);part.Parent=folder
  table.insert(pieces,{Part=part,Position=position,Rotation=CFrame.Angles(random:NextNumber(0,3),random:NextNumber(0,3),random:NextNumber(0,3)),Spin=Vector3.new(random:NextNumber(-7,7),random:NextNumber(-7,7),random:NextNumber(-7,7)),Velocity=normal*random:NextNumber(5,8)+wall.CFrame.RightVector*random:NextNumber(-3.5,3.5)+Vector3.new(0,random:NextNumber(6,9),0),Start=os.clock(),Bounces=0,Params=params,Batch=batch})
 end
 local puff=Instance.new("Part");puff.Name="Impact dust";puff.Size=Vector3.one;puff.Transparency=1;cosmetic(puff);puff.Position=contact;puff.Parent=folder
 local dust=Instance.new("ParticleEmitter");dust.Texture="rbxasset://textures/particles/smoke_main.dds";dust.Rate=0;dust.Lifetime=NumberRange.new(.18,.35);dust.Speed=NumberRange.new(1,3);dust.SpreadAngle=Vector2.new(65,65);dust.Color=ColorSequence.new(wall.Color:Lerp(ore.Color,.25));dust.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(1,1.2)});dust.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.65),NumberSequenceKeypoint.new(1,1)});dust.Parent=puff;dust:Emit(5)
 game:GetService("Debris"):AddItem(puff,.5)
end
Effects.Clear=clear
if RunService:IsClient() then Players.LocalPlayer.CharacterRemoving:Connect(clear) end
return Effects
