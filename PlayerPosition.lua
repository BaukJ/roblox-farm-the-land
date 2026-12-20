local Config=require(game.ReplicatedStorage.Mining.Config)
local Positions={}
local states={}
local ownedArea

-- Games with interchangeable plots can persist positions in an owned area's frame.
function Positions.SetOwnedArea(getArea)
 ownedArea=getArea
end

local function finite(n) return typeof(n)=="number" and n==n and math.abs(n)<math.huge end
local function coordinates(value)
 if typeof(value)~="table" or not finite(value.X) or not finite(value.Y) or not finite(value.Z) then return end
 return {X=value.X,Y=value.Y,Z=value.Z,Yaw=finite(value.Yaw) and value.Yaw%(2*math.pi) or 0}
end
function Positions.Valid(value)
 value=coordinates(value);if not value then return end
 local b=Config.MapBounds
 local normal=value.X>=b.MinX and value.X<=b.MaxX and value.Y>=b.MinY and value.Y<=512 and value.Z>=b.MinZ and value.Z<=b.MaxZ
 local map=workspace:FindFirstChild("MiningValley");local forest=map and map:FindFirstChild("Halloween forest");local frame=forest and forest:GetAttribute("ForestFrame")
 local at=frame and frame:PointToObjectSpace(Vector3.new(value.X,value.Y,value.Z))
 local seasonal=at and math.abs(at.X)<=120 and at.Z>=8 and at.Z<=280 and at.Y>=-5 and at.Y<=100
 local winter=map and map:FindFirstChild('Christmas valley');local winterFrame=winter and winter:GetAttribute('SeasonFrame')
 local w=winterFrame and winterFrame:PointToObjectSpace(Vector3.new(value.X,value.Y,value.Z))
 local christmas=w and w.X>=(winter:GetAttribute('SeasonMinX') or -180)+2 and w.X<=(winter:GetAttribute('SeasonMaxX') or 180)-2 and w.Z>=8 and w.Z<=378 and w.Y>=-5 and w.Y<=100
 if not normal and not seasonal and not christmas then return end
 return value
end
function Positions.Load(player,value)
 local saved
 if ownedArea then
  -- An old world-space position cannot prove which plot belonged to this player.
  if typeof(value)=="table" then
   local offset=coordinates(value.LocalOffset)
   if offset then saved={LocalOffset=offset} end
  end
 else
  saved=Positions.Valid(value)
 end
 states[player]={Last=saved,Pending=saved,Ready=false,Spawned=false,Revision=0}
end
local function ground(player,position)
 local map=workspace:FindFirstChild("MiningValley");if not map then return end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
 local hit=workspace:Raycast(position+Vector3.new(0,3,0),Vector3.new(0,-15,0),params)
 if hit and hit.Normal.Y>=.5 then return hit,params end
end
local function sample(player)
 local character=player.Character;local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not root or not humanoid or humanoid.Health<=0 or player:GetAttribute("StudioFlying") or root.AssemblyLinearVelocity.Y< -20 then return end
 local p=root.Position;local look=root.CFrame.LookVector
 local value=Positions.Valid({X=p.X,Y=p.Y,Z=p.Z,Yaw=math.atan2(-look.X,-look.Z)})
 if ownedArea then
  local area,frame=ownedArea(player)
  if not value or not area or not frame then return end
  local _,_,floor=Positions.Resolve(player,value,humanoid,root)
  if not floor or not floor:IsDescendantOf(area) then return end
  local at=frame:PointToObjectSpace(p)
  local facing=frame:VectorToObjectSpace(look)
  return {LocalOffset={X=at.X,Y=at.Y,Z=at.Z,Yaw=math.atan2(-facing.X,-facing.Z)}}
 end
 if value and Positions.Resolve(player,value,humanoid,root) then return value end
end
function Positions.Capture(player)
 local state=states[player];if not state then return end
 if state.Ready and player.Parent then
  local current=sample(player)
  if ownedArea or current then state.Last=current end
 end
 if state.Last and ownedArea then return {LocalOffset=table.clone(state.Last.LocalOffset)} end
 return state.Last and table.clone(state.Last) or nil
end
function Positions.Resolve(player,value,humanoid,root)
 local valid=Positions.Valid(value);if not valid then return end
 local hit,params=ground(player,Vector3.new(valid.X,valid.Y,valid.Z));if not hit then return end
 local height=math.max(3,humanoid.HipHeight+root.Size.Y/2)+.25
 local destination=Vector3.new(valid.X,hit.Position.Y+height,valid.Z)
 -- Check headroom and body clearance against current server geometry.
 if workspace:Raycast(hit.Position+Vector3.new(0,.15,0),Vector3.new(0,height+2.5,0),params) then return end
 for _,direction in {Vector3.new(1.2,0,0),Vector3.new(-1.2,0,0),Vector3.new(0,0,1.2),Vector3.new(0,0,-1.2)} do
  if workspace:Raycast(destination,direction,params) then return end
 end
 return destination,valid.Yaw,hit.Instance
end
function Positions.Restore(player,character,humanoid,root)
 local state=states[player];if not state then Positions.Load(player,nil);state=states[player] end
 if state.Spawned then state.Ready=true;return end
 state.Spawned=true
 -- Event travel keeps the saved village position; the forest uses its gate spawn.
 local map=workspace:FindFirstChild("MiningValley")
 if map and map:GetAttribute("EventWorld") then state.Pending=nil;state.Ready=false;return end
 local revision=state.Revision
 local saved=state.Pending;state.Pending=nil
 local destination,yaw
 if saved and ownedArea then
  local area,frame=ownedArea(player)
  if area and frame then
   local offset=saved.LocalOffset
   local point=frame:PointToWorldSpace(Vector3.new(offset.X,offset.Y,offset.Z))
   local look=(frame*CFrame.Angles(0,offset.Yaw,0)).LookVector
   local resolved,angle,floor=Positions.Resolve(player,{X=point.X,Y=point.Y,Z=point.Z,Yaw=math.atan2(-look.X,-look.Z)},humanoid,root)
   if floor and floor:IsDescendantOf(area) then destination,yaw=resolved,angle end
  end
 elseif saved then
  destination,yaw=Positions.Resolve(player,saved,humanoid,root)
 end
 if destination then
  local anchored=root.Anchored;root.Anchored=true
  if workspace.StreamingEnabled then pcall(player.RequestStreamAroundAsync,player,destination,3) end
  local restored=false
  if state.Revision==revision and player.Parent and player:GetAttribute("ProfileReady") and character==player.Character and root.Parent and humanoid.Health>0 then
   root.CFrame=CFrame.new(destination)*CFrame.Angles(0,yaw,0);root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
   restored=true
  end
  if root.Parent then root.Anchored=anchored end
  if not restored then return end
 else
  -- Missing, stale or obstructed saved points use the normal village spawn.
  state.Last=nil
 end
 state.Ready=true
 Positions.Capture(player)
end
function Positions.Forget(player)
 local state=states[player]
 if state then state.Last=nil;state.Pending=nil;state.Ready=true;state.Revision+=1 end
end
function Positions.Finish(player)
 local state=states[player]
 if not state then return end
 Positions.Capture(player)
 state.Ready=false
end
function Positions.Cleanup(player) states[player]=nil end
function Positions.Start()
 local elapsed=0
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<1 then return end;elapsed=0
  for _,player in game.Players:GetPlayers() do if player:GetAttribute("ProfileReady") then Positions.Capture(player) end end
 end)
end
return Positions
