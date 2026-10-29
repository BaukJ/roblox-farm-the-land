-- Permanent scenery at the verges, separate from each player's breakable pile.
local Remnants={}
function Remnants.Upgrade(map,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local CF=api.CFrame or CFrame;local RGB=api.Color3 or Color3;local E=api.Enum or Enum
 local old=map:FindFirstChild("Rockfall remnants");if old then old:Destroy() end
 local model=I.new("Model");model.Name="Rockfall remnants";model.Parent=map
 for _,gate in map.Shortcuts:GetChildren() do if gate:GetAttribute("Kind")=="MainRoad" then
  local frame=gate.CFrame*CF.new(0,-18,0)
  for _,side in {-1,1} do for n=1,4 do
   local p=I.new("Part");p.Name="Old rockfall boulder";p.Shape=E.PartType.Ball
   p.Size=V.new(4.1+n%2*.8,2.4+n%3*.8,3.2+n%2*.9)
   p.CFrame=frame*CF.new(side*(14.1-n%2*.4),p.Size.Y/2-.1,(n-2.5)*4.5)*CF.Angles(n*.17,side*n*.71,.12*side)
   p.Color=RGB.fromRGB(116+n*7,122+n*6,118+n*5);p.Material=E.Material.Rock
   p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p:SetAttribute("RockfallId",gate.Name);p.Parent=model
  end end
 end end
 return model
end
return Remnants
