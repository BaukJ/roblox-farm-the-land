local Model={}
function Model.Brightness(remaining,now,seed,flickerSeconds)
 if remaining<=0 then return 0 end
 return 2*(.2+.8*math.clamp(remaining/(flickerSeconds or 150),0,1))
end
function Model.Fade(torch,remaining,threshold)
 local light=torch:FindFirstChild("Torch light",true);local fire=torch:FindFirstChild("Torch flame",true)
 if not light or not fire then return end
 local scale=Model.Brightness(remaining,0,0,threshold)/2
 local size=fire:GetAttribute("FullSize")
 if not size then size=torch:IsA("Tool") and 1.5 or 3;fire:SetAttribute("FullSize",size) end
 light.Enabled=remaining>0;fire.Enabled=remaining>0
 light.Brightness=2*scale;light.Range=34*scale
 fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size*scale*.4),NumberSequenceKeypoint.new(.25,size*scale),NumberSequenceKeypoint.new(1,0)})
 fire.Speed=NumberRange.new(scale,2*scale);fire.Acceleration=Vector3.new(0,2*scale,0)
 if remaining<=0 then fire:Clear() end
end
function Model.Add(parent,frame,held)
 local function part(name,size,offset,color,material)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=frame*CFrame.new(offset);p.Color=color;p.Material=material
  p.Anchored=not held;p.Massless=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=parent
  return p
 end
 local stem=part(held and "Handle" or "Torch stake",Vector3.new(.25,2.6,.25),Vector3.new(0,1.3,0),Color3.fromRGB(105,69,38),Enum.Material.Wood)
 local head=part("Pitch wrapping",Vector3.new(.55,.65,.55),Vector3.new(0,2.65,0),Color3.fromRGB(63,47,35),Enum.Material.Fabric)
 for _,y in {2.42,2.82} do part("Iron binding",Vector3.new(.6,.1,.6),Vector3.new(0,y,0),Color3.fromRGB(66,65,60),Enum.Material.Metal) end
 local ember=part("Torch ember",Vector3.new(.38,.35,.38),Vector3.new(0,3,0),Color3.fromRGB(255,153,55),Enum.Material.Neon)
 if held then
  for _,p in parent:GetChildren() do if p:IsA("BasePart") and p~=stem then local w=Instance.new("WeldConstraint");w.Part0=stem;w.Part1=p;w.Parent=p end end
 end
  local fire=Instance.new("ParticleEmitter");fire.Name="Torch flame";fire.Texture="rbxasset://textures/particles/fire_main.dds"
  local size=held and 1.5 or 3;fire:SetAttribute("FullSize",size)
  fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size*.4),NumberSequenceKeypoint.new(.25,size),NumberSequenceKeypoint.new(1,0)})
  fire.Color=ColorSequence.new(Color3.fromRGB(255,210,100),Color3.fromRGB(220,67,20))
  fire.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(.6,.25),NumberSequenceKeypoint.new(1,1)})
  fire.Lifetime=NumberRange.new(.3,.5);fire.Rate=40;fire.Speed=NumberRange.new(1,2);fire.Acceleration=Vector3.new(0,2,0)
  fire.SpreadAngle=Vector2.new(8,8);fire.LightEmission=.8;fire.Enabled=not held;fire.Parent=ember
  local light=Instance.new("PointLight");light.Name="Torch light";light.Color=Color3.fromRGB(255,191,111);light.Range=34;light.Brightness=2;light.Enabled=not held;light.Shadows=true;light.Parent=ember
 return stem
end
return Model
