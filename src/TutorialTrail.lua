-- Owner-local floor art; progression is read from the server's saved TutorialStep.
local Trail={ClayName="ClayOutcrop1_2",HoverHeight=.7,Spacing=6}
function Trail.Stage(step)
 return step<1 and "PickaxeShop" or step<2 and Trail.ClayName or nil
end
function Trail.Target(map,step)
 local name=Trail.Stage(step);local part=name and map:FindFirstChild(name)
 if not part or not part:IsA("BasePart") then return end
 -- Stop in front of the counter / exposed clay face, not inside its collision.
 return part.Position+part.CFrame.LookVector*(step<1 and 5 or 8)-Vector3.new(0,part.Size.Y/2,0)
end
function Trail.Render(folder,map,points)
 folder:ClearAllChildren()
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
      part.Color=rim and Color3.fromRGB(39,211,235) or Color3.fromRGB(255,247,195);part.Material=Enum.Material.Neon;part.Transparency=rim and .25 or .04;part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false;part.Parent=folder
      part:SetAttribute("HoverHeight",lift);part:SetAttribute("ArrowLayer",layer)
      local tween=game:GetService("TweenService"):Create(part,TweenInfo.new(.85,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true,(count%10)*.055),{CFrame=part.CFrame+hit.Normal*.14,Transparency=rim and .6 or .34})
      part.Destroying:Once(function() tween:Cancel();tween:Destroy() end);tween:Play()
     end
    end
    count+=1
   end
   remaining+=Trail.Spacing
  end
  remaining-=length;if count>=64 then break end
 end
 folder:SetAttribute("ArrowCount",count)
 return count
end
return Trail
