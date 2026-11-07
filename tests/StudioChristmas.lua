-- EDIT-only geometry checks and disposable camera/gallery. Restore with Cleanup below.
assert(not game:GetService('RunService'):IsRunning())
local map=workspace.MiningValley
local source=game.ServerScriptService:FindFirstChild('ChristmasWorld');assert(source,'ChristmasWorld sync pending')
local module=source:Clone();module.Name='ChristmasGeometryReview';module.Parent=source.Parent
local builder=require(module);local world=builder.Upgrade(map);assert(builder.Upgrade(map)==world);module:Destroy()
local frame=world:GetAttribute('SeasonFrame')
local camera=workspace.CurrentCamera
if not _G.ChristmasReview then
 _G.ChristmasReview={Camera=camera.CFrame,Focus=camera.Focus,Halloween=map:FindFirstChild('Halloween forest'),Gate=map['Seasonal event path']:FindFirstChild('Halloween gate')}
end
local state=_G.ChristmasReview
if state.Halloween then state.Halloween.Parent=game.ServerStorage end
if state.Gate then state.Gate.Parent=game.ServerStorage end
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local samples=0
local function floor(x,z)
 local at=frame*Vector3.new(x,4,z)
 local hit=workspace:Raycast(at,Vector3.new(0,-12,0),params)
 assert(hit and hit.Normal.Y>.65 and math.abs(hit.Position.Y)<1,'Missing walkable winter floor '..x..','..z)
 assert(not workspace:Raycast(frame*Vector3.new(x,.8,z),Vector3.new(0,6,0),params),'Blocked winter headroom '..x..','..z)
 samples+=1
end
for z=8,135,3 do for x=-5,5,5 do floor(x,z) end end
for z=300,375,3 do floor(15,z) end
local count=0;local days={}
for _,box in world:GetDescendants() do if box:IsA('BasePart') and box:GetAttribute('AdventDay') then
 local day=box:GetAttribute('AdventDay');assert(not days[day]);days[day]=true;count+=1
 local p=frame:PointToObjectSpace(box.Position)
 floor(p.X,p.Z);local outward=Vector3.new(p.X,0,p.Z-185).Unit
 for n=1,7 do floor(p.X+outward.X*n,p.Z+outward.Z*n) end
 local prompt=box:FindFirstChildOfClass('ProximityPrompt');assert(prompt and prompt.MaxActivationDistance==10 and prompt.RequiresLineOfSight)
end end
assert(count==25)
for a=0,359,3 do local r=math.rad(a);floor(math.sin(r)*50,185+math.cos(r)*50) end
for _,x in {-91,91} do
 for n=0,30 do floor(x*n/30,235) end
 for z=235,277,2 do floor(x,z) end
end
for _,point in {{-174,15},{174,15},{-174,370},{174,370},{0,375}} do floor(point[1],point[2]) end
camera.CFrame=frame*CFrame.lookAt(Vector3.new(0,97,70),Vector3.new(0,24,215));camera.Focus=CFrame.new(frame*Vector3.new(0,20,185))
game:GetService('Selection'):Set({})
print('PASS native Christmas geometry',samples,'floor/headroom checks; 25 numbered reachable gifts; 2 lodge door/interior routes; perimeter floor')
-- Cleanup: local s=_G.ChristmasReview;if s then if s.Halloween then s.Halloween.Parent=workspace.MiningValley end;if s.Gate then s.Gate.Parent=workspace.MiningValley['Seasonal event path'] end;workspace.CurrentCamera.CFrame=s.Camera;workspace.CurrentCamera.Focus=s.Focus;_G.ChristmasReview=nil end
