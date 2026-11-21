local Bins={Version=4}
function Bins.Build(parent,placements,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum
 local model=I.new('Model');model.Name='SharedBins';model:SetAttribute('Version',Bins.Version);model.Parent=parent
 local function part(name,size,frame,color,material,solid)
  local p=I.new('Part');p.Name=name;p.Size=size;p.CFrame=frame;p.Color=color;p.Material=material
  p.Anchored=true;p.CanCollide=solid==true;p.CanQuery=true;p.CanTouch=false;p.Parent=model;return p
 end
 for _,placement in placements do
  local frame=CF.new(placement.Position)
  local scale=placement.Scale or 1
  local function scaled(name,size,transform,color,material,solid)
   local offset=frame:ToObjectSpace(transform)
   return part(name,size*scale,frame*CF.new(offset.Position*scale)*offset.Rotation,color,material,solid)
  end
  local body=C.fromRGB(65,87,78);local iron=C.fromRGB(123,133,124)
  local base=scaled(placement.Name,V.new(.4,4.4,4.4),frame*CF.new(0,.2,0)*CF.Angles(0,0,math.pi/2),body,E.Material.Metal,true)
  base.Shape=E.PartType.Cylinder
  -- A tapered, fluted metal dustbin: open mouth, rolled rim and side handles.
  for n=0,15 do
   local angle=n*math.pi/8;local radial=V.new(math.cos(angle),0,math.sin(angle))
   local center=frame.Position+radial*2.4+V.new(0,2.5,0)
   local panel=CF.lookAt(center,frame.Position+V.new(0,2.5,0))*CF.Angles(math.atan(.6/4.4),0,0)
   scaled('Fluted bin wall',V.new(1.12,4.45,.24),panel,n%2==0 and body or C.fromRGB(73,96,86),E.Material.Metal,true)
   for _,ring in {{.55,2.12},{4.8,2.72}} do
    local at=frame.Position+radial*ring[2]+V.new(0,ring[1],0)
    scaled(ring[1]>4 and 'Rolled open rim' or 'Bin foot ring',V.new(1.17,.28,.38),CF.lookAt(at,frame.Position+V.new(0,ring[1],0)),iron,E.Material.Metal,false)
   end
  end
  local inside=scaled('Dark bin interior',V.new(.15,3.9,3.9),frame*CF.new(0,.55,0)*CF.Angles(0,0,math.pi/2),C.fromRGB(29,35,30),E.Material.Metal,false)
  inside.Shape=E.PartType.Cylinder
  for _,x in {-1,1} do
   for _,z in {-.75,.75} do scaled('Bin handle bracket',V.new(.65,.22,.22),frame*CF.new(x*2.9,3.6,z),iron,E.Material.Metal,false) end
   scaled('Bin carry handle',V.new(.25,.25,1.7),frame*CF.new(x*3.18,3.6,0),iron,E.Material.Metal,false)
  end
  base:SetAttribute('SharedBin',true)
 end
 return model
end
function Bins.Upgrade(map,api)
 local old=map:FindFirstChild('SharedBins');if old and old:GetAttribute('Version')==Bins.Version then return old end
 if old then old:Destroy() end
 local V=api and api.Vector3 or Vector3
 return Bins.Build(map,{
  {Name='BinLeft',Position=V.new(-31,0,149)},
  {Name='BinRight',Position=V.new(31,0,149)},
 },api)
end
return Bins
