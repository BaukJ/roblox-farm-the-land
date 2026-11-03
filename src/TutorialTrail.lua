-- Owner-local floor art and destinations for the starter checklist.
local Trail={ClayName="ClayOutcrop1_2",HoverHeight=.7,Spacing=6,ArrowSeconds=.3,TrainBeats=8}
local animations=setmetatable({},{__mode="k"})
function Trail.Opacity(index,count,elapsed)
 -- Arrow5 finishes its fade at beat8; arrow1 starts the next train then.
 -- A fixed period also keeps distant trains and walking path updates in phase.
 local age=(elapsed/Trail.ArrowSeconds-(index-1))%Trail.TrainBeats
 if age<0 or age>=4 then return 0 end
 local fade=age<1 and age or age<3 and 1 or 4-age
 return fade*fade*(3-2*fade)
end
local destinations={
 Wooden="PickaxeShop", Copper="PickaxeShop",
 MineClay=Trail.ClayName, MineCopper="CopperOutcrop2_3",
 SellClay="SellShop", SellCopper="SellShop",
 ContinuousMining="TempleShop", Run="TempleShop",
 Bench="VillageBenchSeat", EatBreadOnBench="VillageBenchSeat",
 BuyBread="UpgradeShop",
}
function Trail.ObjectiveStage(event)
 return destinations[event]
end

function Trail.ObjectiveTarget(map,stage,origin)
 if stage=="VillageBenchSeat" then
  local nearest,distance
  local scenery=map:FindFirstChild("Scenery")
  if not scenery then return end
  for _,seat in scenery:GetChildren() do
   if seat.Name==stage and seat:IsA("Seat") and seat:GetAttribute("EnergyRestBench") and not seat.Occupant then
    local delta=(seat.Position-origin).Magnitude
    if not distance or delta<distance then nearest,distance=seat,delta end
   end
  end
  if nearest then return nearest.Position+nearest.CFrame.LookVector*5 end
  return
 end
 local part=map:FindFirstChild(stage)
 if not part or not part:IsA("BasePart") then return end
 local approach=part:GetAttribute("OreType") and 8 or 5
 return part.Position+part.CFrame.LookVector*approach-Vector3.new(0,part.Size.Y/2,0)
end

function Trail.Render(folder,map,points)
 local previous=animations[folder]
 if previous then previous:Disconnect();animations[folder]=nil end
 -- Retire the old route gently while the replacement appears. Keep the chase
 -- clock across walking updates rather than restarting every path calculation.
 local now=os.clock();local started=folder:GetAttribute("AnimationStarted") or now
 folder:SetAttribute("AnimationStarted",started)
 for _,part in folder:GetChildren() do
  local tween=game:GetService("TweenService"):Create(part,TweenInfo.new(.25),{Transparency=1})
  tween.Completed:Once(function() part:Destroy();tween:Destroy() end);tween:Play()
 end
 local pieces={}
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
 local remaining=3;local count=0
 for index=2,#points do
  local a,b=points[index-1],points[index];local delta=b-a;local length=delta.Magnitude
  if length<.01 then continue end
  local direction=Vector3.new(delta.X,0,delta.Z);if direction.Magnitude<.01 then continue end;direction=direction.Unit
  while remaining<length and count<64 do
   local p=a+delta.Unit*remaining
   local hit=workspace:Raycast(p+Vector3.new(0,5,0),Vector3.new(0,-18,0),params)
   if hit and hit.Normal.Y>.55 and hit.Position.Y<=p.Y+2 then
    local forward=direction-hit.Normal*direction:Dot(hit.Normal)
    local frame=CFrame.lookAt(hit.Position,hit.Position+forward,hit.Normal)
    -- Sample the whole larger footprint so a hump beside the centre ray cannot
    -- swallow an arm. Hover above the highest surface, following the slope.
    local lift=Trail.HoverHeight
    for _,offset in {Vector3.new(-1.5,0,-1.5),Vector3.new(1.5,0,-1.5),Vector3.new(-1.5,0,1.5),Vector3.new(1.5,0,1.5)} do
     local sample=frame:PointToWorldSpace(offset)
     local ground=workspace:Raycast(sample+Vector3.new(0,4,0),Vector3.new(0,-10,0),params)
     if ground and ground.Normal.Y>.55 then lift=math.max(lift,(ground.Position-sample):Dot(hit.Normal)+Trail.HoverHeight) end
    end
    frame+=hit.Normal*lift
    for _,piece in {{0,.48,0,.36,1.8},{-.57,-.26,-math.pi/4,.36,1.8},{.57,-.26,math.pi/4,.36,1.8}} do
     -- A turquoise rim and warm white centre read as an interface marker.
     for layer=1,2 do
      local rim=layer==1
      local part=Instance.new("Part");part.Name="TutorialArrow";part.Size=Vector3.new(piece[4]+(rim and .22 or 0),.045,piece[5]+(rim and .22 or 0));part.CFrame=frame*CFrame.new(piece[1],rim and 0 or .035,piece[2])*CFrame.Angles(0,piece[3],0)
      part.Color=rim and Color3.fromRGB(39,211,235) or Color3.fromRGB(255,247,195);part.Material=Enum.Material.Neon;part.Transparency=1;part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false;part.Parent=folder
      part:SetAttribute("HoverHeight",lift);part:SetAttribute("ArrowLayer",layer)
      part:SetAttribute("ArrowIndex",count+1)
      table.insert(pieces,{Part=part,Index=count+1,Opacity=rim and .75 or .96})
     end
    end
    count+=1
   end
   remaining+=Trail.Spacing
  end
  remaining-=length;if count>=64 then break end
 end
 folder:SetAttribute("ArrowCount",count)
 if count>0 then
  local connection
  connection=game:GetService("RunService").Heartbeat:Connect(function()
   if not folder.Parent or not pieces[1].Part.Parent then connection:Disconnect();if animations[folder]==connection then animations[folder]=nil end;return end
   local time=os.clock();local reveal=math.clamp((time-now)/.25,0,1)
   for _,piece in pieces do
    if piece.Part.Parent then piece.Part.Transparency=1-piece.Opacity*Trail.Opacity(piece.Index,count,time-started)*reveal end
   end
  end)
  animations[folder]=connection
 end
 return count
end
return Trail
