-- Polished mystical crystal ball, shared by the grass pickup and native Tool.
local Crystal={}
function Crystal.Add(parent,handle,anchored)
 handle.Size=Vector3.one*1.15;handle.Shape=Enum.PartType.Ball
 handle.Material=Enum.Material.Glass;handle.Color=Color3.fromRGB(133,123,230)
 handle.Transparency=.5;handle.Reflectance=.22;handle.CastShadow=false
 local function sphere(name,size,offset,tint,material,alpha)
  local p=Instance.new("Part");p.Name=name;p.Shape=Enum.PartType.Ball;p.Size=Vector3.one*size
  p.CFrame=handle.CFrame*CFrame.new(offset);p.Color=tint;p.Material=material;p.Transparency=alpha
  p.Anchored=anchored;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CastShadow=false;p.Parent=parent
  if not anchored then local w=Instance.new("WeldConstraint");w.Part0=handle;w.Part1=p;w.Parent=p end
  return p
 end
 sphere("Luminous heart",.98,Vector3.zero,Color3.fromRGB(106,181,220),Enum.Material.SmoothPlastic,0)
 local gleam=sphere("Polished reflection",.23,Vector3.new(-.25,.29,-.36),Color3.fromRGB(224,252,255),Enum.Material.SmoothPlastic,.12)
 gleam.Size=Vector3.new(.12,.28,.07)
 local attachment=Instance.new("Attachment");attachment.Name="Crystal ball aura";attachment.Parent=handle
 local aura=Instance.new("ParticleEmitter");aura.Name="Mystical mist";aura.Texture="rbxasset://textures/particles/smoke_main.dds"
 aura.Rate=2;aura.Lifetime=NumberRange.new(1.3,2);aura.Speed=NumberRange.new(.04,.1);aura.SpreadAngle=Vector2.new(180,180);aura.LockedToPart=true
 aura.Color=ColorSequence.new(Color3.fromRGB(91,225,245),Color3.fromRGB(161,106,247))
 aura.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.9),NumberSequenceKeypoint.new(.5,1.9),NumberSequenceKeypoint.new(1,2.1)})
 aura.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.3,.82),NumberSequenceKeypoint.new(1,1)})
 aura.ZOffset=.3;aura.LightEmission=.8;aura.LightInfluence=0;aura.Rotation=NumberRange.new(-180,180);aura.RotSpeed=NumberRange.new(-45,45);aura.Parent=attachment
 local spiral=aura:Clone();spiral.Name="Swirling aura";spiral.Texture="rbxasset://textures/particles/forcefield_vortex_main.dds"
 spiral.Rate=1.2;spiral.Lifetime=NumberRange.new(1.2,1.6);spiral.RotSpeed=NumberRange.new(60,90);spiral.Size=NumberSequence.new(1.35);spiral.ZOffset=.65
 spiral.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.35,.2),NumberSequenceKeypoint.new(1,1)});spiral.Parent=attachment
 -- Thin curved light ribbons orbit the glass shell without extra physical parts.
 for ring=1,2 do
  local rotation=CFrame.Angles(1.05,0,ring==1 and .4 or -.4);local attachments={}
  for n=0,3 do
   local angle=n*math.pi/2;local point=rotation:PointToWorldSpace(Vector3.new(math.cos(angle)*.72,math.sin(angle)*.72,0))
   local tangent=rotation:VectorToWorldSpace(Vector3.new(-math.sin(angle),math.cos(angle),0))
   local a=Instance.new("Attachment");a.Name="Aura ribbon point";a.CFrame=CFrame.fromMatrix(point,tangent,rotation.LookVector);a.Parent=handle;attachments[n+1]=a
  end
  for n=1,4 do
   local beam=Instance.new("Beam");beam.Name="Orbiting aura ribbon";beam.Attachment0=attachments[n];beam.Attachment1=attachments[n%4+1]
   beam.CurveSize0=.397;beam.CurveSize1=.397;beam.Segments=8;beam.Width0=.025;beam.Width1=.025;beam.FaceCamera=true
   beam.Color=ColorSequence.new(ring==1 and Color3.fromRGB(91,225,245) or Color3.fromRGB(174,127,255));beam.Transparency=NumberSequence.new(.25);beam.LightEmission=.9;beam.LightInfluence=0;beam.Parent=handle
  end
 end
 local light=Instance.new("PointLight");light.Name="Crystal glow";light.Color=Color3.fromRGB(107,208,255);light.Range=6;light.Brightness=.35;light.Shadows=false;light.Parent=handle
end
return Crystal
