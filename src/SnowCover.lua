-- Seasonal snow resting on open grass and outdoor structures. Built on the server so every player sees the
-- same cover and it streams with the world. Purely cosmetic: no collision, queries or touches.
local Season=require(game.ReplicatedStorage.Mining.SnowSeason)
local Clock=require(game.ReplicatedStorage.Mining.EventClock)
local Cover={Name='Snow cover',Thickness=.28,Overhang=.08,MinSlope=.5,CheckSeconds=30,PartsPerStep=150}
local WHITE=Color3.fromRGB(240,246,252)
-- Keep paths and farmland clear. Open village grass gets a separate, shallow cover.
local SNOWY_GRASS={Meadow=true,Pasture=true,['Meadow extension']=true,['Corner turf']=true}
local GROUND={'^Market foundation','^Village square','^Octagonal paving$','^Market step %d+$','^Entrance sign$','^Entrance post$',
 '^Entry landing$','^Lower landing$','^Farmers stair %d+$','^Plot %d+$','^PlotSurface$','ShopPad$','^Doorway$'}

local folder;local active=false;local generation=0

local function ground(part)
 if SNOWY_GRASS[part.Name] then return true end
 for _,pattern in GROUND do if part.Name:match(pattern) then return true end end
 return part.Material==Enum.Material.Neon
end

-- Characters, crops, farmland and moving windmill rotors are skipped whole.
local function skippedBranch(part,map)
 local node=part.Parent
 while node and node~=map do
  if node.Name:match('^Plot %d+$') or node.Name=='Crops' or node:FindFirstChildOfClass('Humanoid') or node:FindFirstChild('Head')
   or node.Name=='Seasonal gate snow' or node:HasTag('FarmWindmillRotor') then return true end
  node=node.Parent
 end
 return false
end

local function gateBranch(part,map)
 local node=part.Parent
 while node and node~=map do
  if node.Name=='ActiveCropGate' or node.Name=='ActiveSecondCropGate' then return node end
  node=node.Parent
 end
 return nil
end

local upParams=RaycastParams.new();upParams.FilterType=Enum.RaycastFilterType.Exclude;upParams.RespectCanCollide=false
local function open(point,ignore)
 -- Snow falls straight down: the point is exposed when nothing visible sits above it.
 upParams.FilterDescendantsInstances=ignore
 local origin=point;local remaining=160
 for _=1,6 do
  local hit=workspace:Raycast(origin,Vector3.new(0,remaining,0),upParams)
  if not hit then return true end
  if hit.Instance.Transparency<.9 then return false end
  table.insert(ignore,hit.Instance);upParams.FilterDescendantsInstances=ignore
  remaining-=hit.Position.Y-origin.Y;origin=hit.Position
  if remaining<=0 then return true end
 end
 return false
end

local function slab(into,name,size,frame,shape)
 local p=Instance.new('Part');p.Name=name;p.Shape=shape or Enum.PartType.Block;p.Size=size;p.CFrame=frame
 p.Color=WHITE;p.Material=Enum.Material.Snow;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
 p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Parent=into
 return p
end

local function coverGrass(part,into)
 -- The top sits just above the turf and follows the original footprint. Paths and
 -- plot surfaces remain readable, and the underlying walkable part keeps its physics.
 local thickness=.04
 slab(into,'Snowy ground',Vector3.new(part.Size.X,thickness,part.Size.Z),part.CFrame*CFrame.new(0,part.Size.Y/2-.005,0))
end

local function coverFields(farms,into)
 if not farms then return end
 for _,farm in farms:GetChildren() do
  local frame=farm:GetAttribute('FarmFrame')
  if typeof(frame)~='CFrame' then continue end
  local rows={}
  for _,tile in farm:GetChildren() do
   if not tile:IsA('BasePart') or not tile:GetAttribute('PlotId') or not tile:FindFirstChild('PlotSurface') then continue end
   local top=frame:PointToObjectSpace(tile.Position)+Vector3.new(0,tile.Size.Y/2,0)
   local key=string.format('%d:%d',math.round(top.Y*1000),math.round(top.Z*1000))
   local row=rows[key]
   if not row then
    row={Y=top.Y,Z=top.Z,Depth=tile.Size.Z,Spans={}}
    rows[key]=row
   end
   table.insert(row.Spans,{Left=top.X-tile.Size.X/2,Right=top.X+tile.Size.X/2})
  end
  -- Lay one sheet beneath each contiguous row section. Raised caps hide the snow
  -- except at their seams, and joined beds can still close the gaps over it.
  for _,row in rows do
   local spans=row.Spans
   table.sort(spans,function(a,b) return a.Left<b.Left end)
   local left,right=spans[1].Left,spans[1].Right
   for index=2,#spans+1 do
    local span=spans[index]
    if span and span.Left<=right+.001 then
     right=math.max(right,span.Right)
    else
     slab(into,'Field snow',Vector3.new(right-left,.04,row.Depth),frame*CFrame.new((left+right)/2,row.Y-.005,row.Z))
     if span then left,right=span.Left,span.Right end
    end
   end
  end
 end
end

-- Block parts: one slab on the most upward face, when most of that face is open to the sky.
local function coverBlock(part,into)
 local cf,size=part.CFrame,part.Size
 local faces={
  {cf.UpVector,cf.RightVector,cf.LookVector,size.Y,size.X,size.Z},{-cf.UpVector,cf.RightVector,cf.LookVector,size.Y,size.X,size.Z},
  {cf.RightVector,cf.UpVector,cf.LookVector,size.X,size.Y,size.Z},{-cf.RightVector,cf.UpVector,cf.LookVector,size.X,size.Y,size.Z},
  {cf.LookVector,cf.RightVector,cf.UpVector,size.Z,size.X,size.Y},{-cf.LookVector,cf.RightVector,cf.UpVector,size.Z,size.X,size.Y},
 }
 local face=faces[1]
 for _,f in faces do if f[1].Y>face[1].Y then face=f end end
 local normal,a,b,depth,width,length=face[1],face[2],face[3],face[4],face[5],face[6]
 if normal.Y<Cover.MinSlope or width<.15 or length<.15 or width*length<.08 then return end
 local centre=cf.Position+normal*(depth/2)
 local clear=0
 for i=-1,1 do for j=-1,1 do
  if open(centre+a*(width*.4*i)+b*(length*.4*j)-normal*.03,{part,into}) then clear+=1 end
 end end
 if clear<5 then return end
 local t=Cover.Thickness
 slab(into,'Snow',Vector3.new(width+Cover.Overhang*2,t,length+Cover.Overhang*2),CFrame.fromMatrix(centre+normal*(t/2-.04),a,normal))
end

-- Curved or angled parts (meshes, unions, wedges, cylinders): small drifts laid on a grid of the exposed surface.
local downParams=RaycastParams.new();downParams.FilterType=Enum.RaycastFilterType.Include;downParams.RespectCanCollide=false
local function coverShape(part,into)
 local cf,size=part.CFrame,part.Size
 local half=Vector3.new(
  math.abs(cf.RightVector.X)*size.X+math.abs(cf.UpVector.X)*size.Y+math.abs(cf.LookVector.X)*size.Z,
  math.abs(cf.RightVector.Y)*size.X+math.abs(cf.UpVector.Y)*size.Y+math.abs(cf.LookVector.Y)*size.Z,
  math.abs(cf.RightVector.Z)*size.X+math.abs(cf.UpVector.Z)*size.Y+math.abs(cf.LookVector.Z)*size.Z)/2
 local span=math.max(half.X,half.Z)*2
 if span<.4 then return end
 local step=math.clamp(span/24,.5,2.5)
 local top=cf.Position.Y+half.Y
 downParams.FilterDescendantsInstances={part}
 local hits={};local flat=0
 for x=-half.X+step/2,half.X,step do for z=-half.Z+step/2,half.Z,step do
  local origin=Vector3.new(cf.Position.X+x,top+2,cf.Position.Z+z)
  local hit=workspace:Raycast(origin,Vector3.new(0,-(half.Y*2+4),0),downParams)
  if hit and hit.Normal.Y>=Cover.MinSlope then
   table.insert(hits,hit);if top-hit.Position.Y<.05 then flat+=1 end
  end
 end end
 -- A tall shape whose every hit lies on its bounding-box top is using box collision; its real surface is unknown.
 if #hits>4 and half.Y>1 and flat>#hits*.9 then return end
 for _,hit in hits do
  if open(hit.Position+hit.Normal*.03,{part,into}) then
   local n=hit.Normal;local side=n:Cross(math.abs(n.Y)<.99 and Vector3.yAxis or Vector3.xAxis).Unit
   slab(into,'Snow drift',Vector3.new(Cover.Thickness,step*1.45,step*1.45),CFrame.fromMatrix(hit.Position+n*(Cover.Thickness/2-.04),n,side),Enum.PartType.Cylinder)
  end
 end
end

-- Crop gates are replaced when their star tier changes. Keep their snow under the
-- gate model itself so it moves and is removed together with the surface it covers.
local function coverGate(model,run)
 if not active or run~=generation or not model.Parent or model:FindFirstChild('Seasonal gate snow') then return end
 local into=Instance.new('Folder');into.Name='Seasonal gate snow';into.Parent=model
 local parts={}
 for _,part in model:GetDescendants() do
  if part:IsA('BasePart') and part.Anchored and part.Transparency<.9 then table.insert(parts,part) end
 end
 for i,part in parts do
  if run~=generation or not model.Parent then into:Destroy();return end
  if part.Parent then
   local canQuery=part.CanQuery
   part.CanQuery=true
   local ok,err=pcall(function()
    if part:IsA('Part') and part.Shape==Enum.PartType.Block then coverBlock(part,into) else coverShape(part,into) end
   end)
   part.CanQuery=canQuery
   if not ok then error(err,0) end
  end
  if i%Cover.PartsPerStep==0 then task.wait() end
 end
end

local function clearGateSnow(map)
 for _,item in map:GetDescendants() do
  if item:IsA('Folder') and item.Name=='Seasonal gate snow' then item:Destroy() end
 end
end

local function build(run)
 local map=workspace:FindFirstChild('MiningValley')
 if not map then return end
 local into=Instance.new('Folder');into.Name=Cover.Name
 folder=into
 local parts={}
 into.Parent=workspace
 coverFields(map:FindFirstChild('Farms'),into)
 for _,part in map:GetDescendants() do
  if part:IsA('BasePart') and part.Anchored and part.Transparency<.9 and part.CanQuery then
   if SNOWY_GRASS[part.Name] and part:IsA('Part') and part.Shape==Enum.PartType.Block and part.Material==Enum.Material.Grass then
    coverGrass(part,into)
   elseif not ground(part) and not skippedBranch(part,map) and not gateBranch(part,map) then
    table.insert(parts,part)
   end
  end
 end
 for i,part in parts do
  if run~=generation then return end
  if part.Parent then
   if part:IsA('Part') and part.Shape==Enum.PartType.Block then coverBlock(part,into) else coverShape(part,into) end
  end
  if i%Cover.PartsPerStep==0 then task.wait() end
 end
	for _,item in map:GetDescendants() do
		if item:IsA('Model') and (item.Name=='ActiveCropGate' or item.Name=='ActiveSecondCropGate') then coverGate(item,run) end
 end
 into:SetAttribute('Ready',true)
end

local function apply(on)
 game.ReplicatedStorage.Mining:SetAttribute(Season.Attribute,on)
 if on==active then return end
 active=on;generation+=1
 if folder then folder:Destroy();folder=nil end
 local map=workspace:FindFirstChild('MiningValley')
 if map then clearGateSnow(map) end
 if on then
  local run=generation
  task.spawn(function() local ok,err=pcall(build,run);if not ok then warn('Snow cover:',err) end end)
 end
end

function Cover.Refresh() apply(Season.Active(Clock.Now())) end

function Cover.Start()
 Cover.Refresh()
 workspace.DescendantAdded:Connect(function(item)
		if active and item:IsA('Model') and (item.Name=='ActiveCropGate' or item.Name=='ActiveSecondCropGate') then
   local run=generation
   task.defer(function()
    local ok,err=pcall(coverGate,item,run)
    if not ok then warn('Snow gate cover:',err) end
   end)
  end
 end)
 game.ReplicatedStorage.Mining:GetAttributeChangedSignal(Clock.Attribute):Connect(Cover.Refresh)
 task.spawn(function() while task.wait(Cover.CheckSeconds) do Cover.Refresh() end end)
end

return Cover
