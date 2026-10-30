-- EDIT: no player data or fixtures.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local map=workspace.MiningValley;local g=map.ExplorationRooms["Copper Cart Hollow"]["Hollow expansion"]
local f=g:GetAttribute("CaveFrame");local endFrame=g:GetAttribute("RailEndFrame")
local sign=map.Scenery.BauxiteSign.Position;local lime=map.LimestoneWall.Position;local midpoint=(sign+lime)/2;midpoint=Vector3.new(midpoint.X,endFrame.Y,midpoint.Z)
assert((endFrame.Position-midpoint).Magnitude<.02,"Track must finish halfway from sign to Limestone")
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local count=0
for _,p in g:GetChildren() do if p.Name=="Curved cart rail" then
 local at=p.Position;local floor=workspace:Raycast(at+Vector3.new(0,4,0),Vector3.new(0,-9,0),params)
 assert(floor and floor.Normal.Y>.95 and math.abs(floor.Position.Y-f.Y)<.5,"Rail spur floor")
 assert(not workspace:Raycast(Vector3.new(at.X,f.Y+.6,at.Z),Vector3.new(0,6,0),params),"Rail spur body clearance")
 assert(not p.CanCollide);count+=1
end end
assert(count==64 and g.Dorin.Head and g:GetAttribute("MinecartSpawnFrame"))
local Service=require(game.ServerScriptService.MinecartService)
local spawn=g:GetAttribute("MinecartSpawnFrame");local look=spawn.LookVector
assert(Service.Resolve(spawn.Position,math.atan2(-look.X,-look.Z)),"Cart spawn footprint must fit")
for _,landmark in map.ExplorationRooms["Copper Cart Hollow"]:GetChildren() do if landmark:GetAttribute("RoomLandmark") then assert(not landmark:FindFirstChild("Wagon underframe"),"Old unowned wagon remains") end end
local remains=map["Rockfall remnants"];for _,p in remains:GetChildren() do assert(p.Size.Y>=4 and p.Size.X>=6.8 and not p.CanCollide) end
print("PASS minecart scenery: 64 curved rails, floors/headroom, exact sign/Limestone midpoint, Dorin, full cart footprint and enlarged verge boulders")
