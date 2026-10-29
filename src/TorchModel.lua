local Model={}
function Model.Brightness(remaining,now,seed,flickerSeconds)
 if remaining<=0 then return 0 end
 if remaining>(flickerSeconds or 150) then return 2 end
 local wave=math.sin(now*13.7+seed)*math.sin(now*7.3)
 return 2*(wave>.12 and 1 or wave>-.3 and .45 or .12)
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
  local fire=Instance.new("Fire");fire.Name="Torch flame";fire.Size=held and 1.5 or 3;fire.Heat=held and 4 or 2;fire.Color=Color3.fromRGB(255,164,65);fire.SecondaryColor=Color3.fromRGB(220,67,20);fire.Enabled=not held;fire.Parent=ember
  local light=Instance.new("PointLight");light.Name="Torch light";light.Color=Color3.fromRGB(255,191,111);light.Range=34;light.Brightness=2;light.Enabled=not held;light.Shadows=true;light.Parent=ember
 return stem
end
return Model
