-- Owner-local floor art; progression is read from the server's saved TutorialStep.
local Trail={ClayName="ClayOutcrop1_2"}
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
    local frame=CFrame.lookAt(hit.Position+hit.Normal*.075,hit.Position+hit.Normal*.075+forward,hit.Normal)
    for _,piece in {{0,.35,0,.18,1.3},{-.35,-.15,-math.pi/4,.18,1.05},{.35,-.15,math.pi/4,.18,1.05}} do
     local part=Instance.new("Part");part.Name="TutorialArrow";part.Size=Vector3.new(piece[4],.035,piece[5]);part.CFrame=frame*CFrame.new(piece[1],0,piece[2])*CFrame.Angles(0,piece[3],0)
     part.Color=Color3.fromRGB(255,213,85);part.Material=Enum.Material.Neon;part.Transparency=.1;part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false;part.Parent=folder
    end
    count+=1
   end
   remaining+=5
  end
  remaining-=length;if count>=64 then break end
 end
 folder:SetAttribute("ArrowCount",count)
 return count
end
return Trail
