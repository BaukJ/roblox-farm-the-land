local Entrance={Version=11}
function Entrance.Upgrade(map,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3;local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum
 local existing=map:FindFirstChild('Seasonal event path');if existing and existing:GetAttribute('Version')==Entrance.Version then return existing end
 -- Retain the shared gate and its seasonal visibility/collision state.
 local gate=existing and existing:FindFirstChild('Halloween gate')
 if gate then gate.Parent=nil end
 if existing then existing:Destroy() end
 local model=I.new('Model');model.Name='Seasonal event path';model:SetAttribute('Version',Entrance.Version);model.Parent=map
 local function part(name,size,position,color,material,solid)
  local p=I.new('Part');p.Name=name;p.Size=size;p.CFrame=CF.new(position);p.Anchored=true;p.Color=color;p.Material=material;p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false;p.Parent=model;return p
 end
 -- Split the western terrace wall around the existing meadow-edge exit.
 for _,p in map.MapBoundary:GetChildren() do if p.Name=='Village terrace wall' and p.CFrame.Position.X< -140 and p.Size.Z>200 then
  local z0,z1=p.CFrame.Position.Z-p.Size.Z/2,p.CFrame.Position.Z+p.Size.Z/2
  for _,range in {{z0,80},{110,z1}} do local copy=p:Clone();copy.Size=V.new(p.Size.X,p.Size.Y,range[2]-range[1]);copy.CFrame=CF.new(p.CFrame.Position.X,p.CFrame.Position.Y,(range[1]+range[2])/2);copy.Parent=p.Parent end;p:Destroy()
 end end
 -- Remove landscaping only when it intrudes into the new14-stud walkway.
 for _,p in map:GetDescendants() do if p:IsA('BasePart') and p.Name:find('Meadow fence',1,true) then local at=p.CFrame.Position;if at.X< -125 and at.X> -139 and at.Z>80 and at.Z<110 then p:Destroy() end end end
 for _,p in map:GetDescendants() do if p:IsA('BasePart') and p.Name=='Weathered rock' and p.CanCollide then local at=p.CFrame.Position;if at.X< -140 and math.abs(at.X+146)<p.Size.X/2+15 and math.abs(at.Z-95)<p.Size.Z/2+12 then p:Destroy() end end end
 -- Decorative ridge wedges can remain after their original collision rocks are removed.
 -- Clear the complete14-stud opening visually as well as physically.
 local rockArt=map:FindFirstChild('Valley rock faces')
 if rockArt then for _,p in rockArt:GetDescendants() do if p:IsA('BasePart') and p.Name=='Broken ridge stone' then
  local low=V.new(math.huge,math.huge,math.huge);local high=-low
  for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
   local q=p.CFrame:PointToWorldSpace(p.Size*V.new(x,y,z)/2)
   low=V.new(math.min(low.X,q.X),math.min(low.Y,q.Y),math.min(low.Z,q.Z));high=V.new(math.max(high.X,q.X),math.max(high.Y,q.Y),math.max(high.Z,q.Z))
  end end end
  if high.X> -190 and low.X< -130 and high.Z>87 and low.Z<103 and high.Y>.3 and low.Y<10 then p:Destroy() end
 end end end
 local remove={};for _,p in map:GetDescendants() do if p:IsA('BasePart') and not p:IsDescendantOf(model) then
  local pos=p.CFrame.Position
  if pos.X< -43 and pos.X> -154 and math.abs(pos.Z-95)<13 and p.Size.Y<65 and (p.Name:lower():find('tree',1,true) or p.Name:lower():find('pine',1,true) or p.Name:lower():find('bush',1,true) or p.Name:lower():find('shrub',1,true)) then table.insert(remove,p) end
 end end;for _,p in remove do p:Destroy() end
 -- End at the square's western edge. Keep the wider support below the meadow
 -- so grass beside the edging never shares a surface with the foundation.
 part('Event trail foundation',V.new(113.5,4,22),V.new(-99.25,-2.12,95),C.fromRGB(100,110,91),E.Material.Ground,true)
 part('Worn seasonal path',V.new(111.5,.06,14),V.new(-98.25,.16,95),C.fromRGB(132,121,101),E.Material.Ground,false)
 for n=0,15 do for _,side in {-1,1} do
  local p=part('Old trail edging',V.new(3.2,.35,1.1),V.new(-45-n*7,.22,95+side*8),C.fromRGB(113+n%3*6,115+n%3*5,104),E.Material.Rock,false);p.CFrame*=CF.Angles(0,(n%3-1)*.12,0)
 end end
 for n=1,22 do local x=-42-n*4.9
  local p=part('Event path cobble',V.new(2.5+n%3,.06,3.5),V.new(x,.205,95+math.sin(n*2)*3.5),C.fromRGB(143+n%3*5,137+n%3*5,120),E.Material.Cobblestone,false);p.CFrame*=CF.Angles(0,n*.7,0)
 end
 if gate then gate.Parent=model else
  local Gate=api.Gate or require(script.Parent.EventGate)
  Gate.Build(model,CF.lookAt(V.new(-146,0,95),V.new(-100,0,95)),false,api)
 end
 return model
end
return Entrance
