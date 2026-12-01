-- Local snow over the whole play area. Open ground around the camera is speckled with resting snow balls that
-- follow the player, and a light snowfall drifts down, rests where it lands, then fades out.
-- Runs only on this client. The server switches the snow season on and off through ReplicatedStorage.Mining.
local Players=game:GetService('Players');local Run=game:GetService('RunService')
local player=Players.LocalPlayer
local mining=game.ReplicatedStorage:WaitForChild('Mining')
local Season=require(mining:WaitForChild('SnowSeason'))
-- Flakes spawn within RADIUS studs of the camera wherever it goes; landed flakes rest REST seconds, then fade over FADE.
local RATE,RADIUS,DROP,SPEED,REST,FADE,MAX=20,90,30,5,10,3,2000
local ALPHA=.3
local COVER=60 -- an overhead surface this close to the camera means the camera is indoors or underground
-- Ground snow: CELL-stud squares within GROUND_RADIUS of the camera each hold PER_CELL balls at fixed positions, so the
-- same patch looks the same when the player returns. About 4,900 balls exist at once, however large the map is.
local CELL,GROUND_RADIUS,KEEP,PER_CELL,CELLS_PER_FRAME=8,100,112,10,24

local folder=Instance.new('Folder');folder.Name='Local snowfall';folder.Parent=workspace
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.RespectCanCollide=true
local falling={};local free={};local debt=0
-- Landed flakes form a queue in landing order, so only the oldest few need checking each frame.
local landed={};local head,tail=1,0

local function landedCount() return tail-head+1 end
local function newFlake()
 local part=table.remove(free)
 if part then return part end
 part=Instance.new('Part');part.Name='Snowflake';part.Shape=Enum.PartType.Ball;part.Size=Vector3.new(.3,.3,.3)
 part.Color=Color3.fromRGB(246,251,255);part.Material=Enum.Material.SmoothPlastic;part.Anchored=true
 part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false
 return part
end
local function recycle(flake) flake.Part.Parent=nil;table.insert(free,flake.Part) end
local function retireOldest()
 recycle(landed[head]);landed[head]=nil;head+=1
 if head>tail then head,tail=1,0 end
end

local function filter()
 local ignore={folder};local character=player.Character
 if character then table.insert(ignore,character) end
 params.FilterDescendantsInstances=ignore
end

local function spawnFlake(eye)
 local angle=math.random()*math.pi*2;local reach=RADIUS*math.sqrt(math.random())
 local origin=Vector3.new(eye.X+math.cos(angle)*reach,eye.Y+DROP,eye.Z+math.sin(angle)*reach)
 -- Start the ray well above the spawn height: if something solid is already above it (mountain, cave rock) skip this flake.
 local top=workspace:Raycast(origin+Vector3.new(0,40,0),Vector3.new(0,-170,0),params)
 if not top or top.Position.Y>origin.Y then return end
 local part=newFlake();part.Transparency=ALPHA;part.CFrame=CFrame.new(origin);part.Parent=folder
 table.insert(falling,{Part=part,Position=origin,GroundY=top.Position.Y+.15,Speed=SPEED*(.8+math.random()*.4),Phase=math.random()*math.pi*2,Sway=.4+math.random()*.5})
end

-- Ground snow ---------------------------------------------------------------------------------------------
local groundFolder=Instance.new('Folder');groundFolder.Name='Local ground snow';groundFolder.Parent=workspace
local groundParams=RaycastParams.new();groundParams.FilterType=Enum.RaycastFilterType.Exclude;groundParams.RespectCanCollide=true
local cells={};local groundFree={};local pending={};local centreKey;local nextFilter=0

local function groundBall()
 local part=table.remove(groundFree)
 if part then return part end
 part=newFlake();part.Name='Ground snow';return part
end
local function key(cx,cz) return cx..','..cz end
local function clearCell(id)
 for _,part in cells[id].Balls do part.Parent=nil;table.insert(groundFree,part) end
 cells[id]=nil
end
local function clearGround()
 for id in cells do clearCell(id) end
 table.clear(pending);centreKey=nil
end
-- Snow settles on solid, fixed surfaces only: not on players, growing crops or anything moving.
local function settles(hit)
 local part=hit.Instance
 if hit.Normal.Y<.6 or not part.Anchored then return false end
 local node=part.Parent
 for _=1,5 do
  if not node or node==workspace then break end
  if node:GetAttribute('Plot')~=nil then return false end
  node=node.Parent
 end
 return true
end
-- A ray that hits nothing means that ground has not streamed in yet, so the cell is retried later
-- with a growing delay. The same seed gives the same layout on every retry.
local function fillCell(cx,cz,top,previous)
 local id=key(cx,cz)
 if cells[id] then clearCell(id) end
 local balls={};local missing=0;local random=Random.new((cx*73856093+cz*19349663)%2147483647)
 for _=1,PER_CELL do
  local x,z=(cx+random:NextNumber())*CELL,(cz+random:NextNumber())*CELL
  local size=.2+random:NextNumber()*.16
  local alpha=ALPHA*(.8+random:NextNumber()*.5)
  local hit=workspace:Raycast(Vector3.new(x,top,z),Vector3.new(0,-900,0),groundParams)
  if not hit then missing+=1
  elseif settles(hit) then
   local part=groundBall();part.Size=Vector3.new(size,size,size);part.Transparency=alpha
   part.CFrame=CFrame.new(hit.Position+Vector3.new(0,size*.3,0));part.Parent=groundFolder
   table.insert(balls,part)
  end
 end
 local delay=previous and math.min(previous*2,30) or 1
 cells[id]={Balls=balls,Retry=missing>0 and os.clock()+delay or nil,Delay=delay,X=cx,Z=cz}
end
local function groundStep(eye)
 local now=os.clock()
 if now>=nextFilter then
  nextFilter=now+1
  local ignore={folder,groundFolder}
  for _,other in Players:GetPlayers() do if other.Character then table.insert(ignore,other.Character) end end
  groundParams.FilterDescendantsInstances=ignore
 end
 local ccx,ccz=math.floor(eye.X/CELL),math.floor(eye.Z/CELL)
 local centre=key(ccx,ccz)
 if centre~=centreKey then
  centreKey=centre
  -- Drop cells that have fallen behind, then queue missing ones nearest first.
  for id,cell in cells do
   local dx,dz=(cell.X+.5)*CELL-eye.X,(cell.Z+.5)*CELL-eye.Z
   if dx*dx+dz*dz>KEEP*KEEP then clearCell(id) end
  end
  table.clear(pending)
  local reach=math.ceil(GROUND_RADIUS/CELL)
  for cx=ccx-reach,ccx+reach do for cz=ccz-reach,ccz+reach do
   local dx,dz=(cx+.5)*CELL-eye.X,(cz+.5)*CELL-eye.Z
   local distance=dx*dx+dz*dz
   if distance<=GROUND_RADIUS*GROUND_RADIUS and not cells[key(cx,cz)] then table.insert(pending,{cx,cz,distance}) end
  end end
  table.sort(pending,function(a,b) return a[3]>b[3] end)
 end
 local top=eye.Y+300
 for _=1,CELLS_PER_FRAME do
  local cell=table.remove(pending)
  if not cell then break end
  if not cells[key(cell[1],cell[2])] then fillCell(cell[1],cell[2],top) end
 end
 -- Refill cells whose ground was still streaming in.
 local due={}
 for _,cell in cells do
  if #due>=CELLS_PER_FRAME then break end
  if cell.Retry and now>=cell.Retry then table.insert(due,cell) end
 end
 for _,cell in due do fillCell(cell.X,cell.Z,top,cell.Delay) end
end

-- A cleared rock takes the snow resting on it: every ball and flake over its squares goes, so none are left
-- hanging where the stone was. The ground there is not snowed again until the patch is next filled.
local function clearSnowAround(center,boulder)
 local reach=(boulder and 8 or 4)*1.45
 local function inside(position)
  local dx,dz=position.X-center.X,position.Z-center.Z
  return dx*dx+dz*dz<=reach*reach and position.Y>=center.Y-1
 end
 for _,cell in cells do
  local kept={}
  for _,part in cell.Balls do
   if inside(part.Position) then part.Parent=nil;table.insert(groundFree,part) else table.insert(kept,part) end
  end
  cell.Balls=kept
 end
 for index=#falling,1,-1 do
  local flake=falling[index]
  if inside(flake.Position) then
   flake.Part.Parent=nil;table.insert(free,flake.Part)
   falling[index]=falling[#falling];falling[#falling]=nil
  end
 end
 for index=head,tail do
  local flake=landed[index]
  if flake and flake.Part.Parent and inside(flake.Part.Position) then flake.Part.Parent=nil end
 end
end
task.spawn(function()
 local remote=mining:WaitForChild('FarmRockBreak',60)
 if remote then remote.OnClientEvent:Connect(clearSnowAround) end
end)

local function covered(eye)
 return workspace:Raycast(eye,Vector3.new(0,COVER,0),params)~=nil
end

Run.Heartbeat:Connect(function(dt)
 dt=math.min(dt,.1);local now=os.clock()
 local camera=workspace.CurrentCamera;local eye=camera and camera.CFrame.Position
 local season=mining:GetAttribute(Season.Attribute)==true
 -- Wait for the character so loading-screen camera positions never claim the spawn area.
 local spawned=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 if eye and season and spawned then groundStep(eye) elseif not season and centreKey then clearGround() end
 if eye and season then
  filter()
  if covered(eye) then debt=0 else
   debt+=RATE*dt
   while debt>=1 do
    debt-=1
    -- At the cap, retire the oldest resting flake so snow keeps falling where the player is now.
    if #falling+landedCount()>=MAX and landedCount()>0 then retireOldest() end
    if #falling+landedCount()<MAX then spawnFlake(eye) end
   end
  end
 else debt=0 end
 local moveParts,moveFrames={},{}
 local i=1
 while i<=#falling do
  local flake=falling[i];local p=flake.Position
  local sway=math.sin(now*1.3+flake.Phase)*flake.Sway
  p=Vector3.new(p.X+(.25+sway)*dt,p.Y-flake.Speed*dt,p.Z+(.1+math.cos(now*1.1+flake.Phase)*flake.Sway*.5)*dt)
  if p.Y<=flake.GroundY then
   p=Vector3.new(p.X,flake.GroundY,p.Z);flake.Part.CFrame=CFrame.new(p);flake.LandedAt=now
   tail+=1;landed[tail]=flake
   falling[i]=falling[#falling];falling[#falling]=nil
  else
   flake.Position=p;table.insert(moveParts,flake.Part);table.insert(moveFrames,CFrame.new(p))
   i+=1
  end
 end
 if #moveParts>0 then workspace:BulkMoveTo(moveParts,moveFrames,Enum.BulkMoveMode.FireCFrameChanged) end
 -- Fade from the oldest end; stop at the first flake still resting.
 while head<=tail and now-landed[head].LandedAt>=REST+FADE do retireOldest() end
 for index=head,tail do
  local flake=landed[index];local age=now-flake.LandedAt-REST
  if age<=0 then break end
  flake.Part.Transparency=ALPHA+(1-ALPHA)*(age/FADE)
 end
end)
