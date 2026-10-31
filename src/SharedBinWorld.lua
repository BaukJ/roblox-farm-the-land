local Bins={Version=3}
function Bins.Upgrade(map,api)
 api=api or {};local I=api.Instance or Instance;local V=api.Vector3 or Vector3
 local CF=api.CFrame or CFrame;local C=api.Color3 or Color3;local E=api.Enum or Enum
 local old=map:FindFirstChild('SharedBins');if old and old:GetAttribute('Version')==Bins.Version then return old end
 if old then old:Destroy() end
 local model=I.new('Model');model.Name='SharedBins';model:SetAttribute('Version',Bins.Version);model.Parent=map
 local function part(name,size,frame,color,material,solid)
  local p=I.new('Part');p.Name=name;p.Size=size;p.CFrame=frame;p.Color=color;p.Material=material
  p.Anchored=true;p.CanCollide=solid==true;p.CanQuery=true;p.CanTouch=false;p.Parent=model;return p
 end
 for _,side in {-1,1} do
  local frame=CF.new(side*31,0,149)
  local wood=C.fromRGB(112,82,53);local iron=C.fromRGB(65,78,76)
  local base=part(side<0 and 'BinLeft' or 'BinRight',V.new(6,.6,5),frame*CF.new(0,.3,0),wood,E.Material.WoodPlanks,true)
  for _,x in {-2.8,2.8} do part('Bin side',V.new(.4,4.2,5),frame*CF.new(x,2.4,0),wood,E.Material.WoodPlanks,true) end
  for _,z in {-2.3,2.3} do part('Bin panel',V.new(6,3.6,.4),frame*CF.new(0,2.1,z),wood,E.Material.WoodPlanks,true) end
  for _,y in {1,3.4} do
   for _,z in {-2.55,2.55} do part('Iron bin band',V.new(6.2,.22,.16),frame*CF.new(0,y,z),iron,E.Material.Metal,false) end
  end
  -- A low open top and dark inset make it read as a communal receptacle.
  part('Bin interior',V.new(5.2,.18,4.2),frame*CF.new(0,.9,0),C.fromRGB(42,37,29),E.Material.Wood,false)
  local sign=part('Shared bin sign',V.new(6,2,.25),frame*CF.new(0,3,-2.65),C.fromRGB(45,67,64),E.Material.Wood,false)
  local gui=I.new('SurfaceGui');gui.Face=E.NormalId.Front;gui.CanvasSize=(api.Vector2 or Vector2).new(600,200);gui.Parent=sign
  local text=I.new('TextLabel');text.Size=(api.UDim2 or UDim2).fromScale(1,1);text.BackgroundTransparency=1;text.Text='SHARED BIN\nITEMS ONLY · 30 MINUTES';text.TextColor3=C.fromRGB(246,221,165);text.Font=E.Font.GothamBold;text.TextScaled=true;text.Parent=gui
  base:SetAttribute('SharedBin',true)
 end
 return model
end
return Bins
