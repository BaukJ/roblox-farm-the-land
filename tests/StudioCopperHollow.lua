-- EDIT mode, read-only native collision/clearance checks; no player data.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local map=workspace.MiningValley;local room=map.ExplorationRooms["Copper Cart Hollow"]
local geometry=room["Hollow expansion"];local center=room:GetAttribute("Center");local cave=geometry:GetAttribute("CaveFrame")
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local floors=0
for _,offset in {Vector3.new(0,0,0),Vector3.new(-55,0,20),Vector3.new(-70,0,10),Vector3.new(-35,0,-15),Vector3.new(0,0,55),Vector3.new(-25,0,50)} do
 local hit=workspace:Raycast(center+offset+Vector3.new(0,7,0),Vector3.new(0,-14,0),params)
 assert(hit and hit.Normal.Y>.95 and math.abs(hit.Position.Y-center.Y)<.5,"Missing expanded floor "..tostring(offset));floors+=1
end
for z=-10,36,2 do for _,x in {-8,0,8} do
 local at=cave:PointToWorldSpace(Vector3.new(x,0,z))
 local hit=workspace:Raycast(at+Vector3.new(0,7,0),Vector3.new(0,-14,0),params)
 assert(hit and hit.Normal.Y>.95 and math.abs(hit.Position.Y-center.Y)<.5,"Rail cave floor blocked/gap "..x..","..z);floors+=1
 assert(not workspace:Raycast(at+Vector3.new(0,.5,0),Vector3.new(0,11,0),params),"Rail cave headroom "..x..","..z)
end end
for _,x in {-8,0,8} do for _,y in {2,5,8} do
 local hit=workspace:Raycast(cave:PointToWorldSpace(Vector3.new(x,y,-10)),cave:VectorToWorldSpace(Vector3.new(0,0,46)),params)
 assert(not hit,"Cave entrance/walkway blocked by "..(hit and hit.Instance:GetFullName() or ""))
end end
for _,name in {"LimestoneWall","BauxiteWall","CopperOutcrop2_3","CopperOutcrop2_4"} do
 local wall=map[name];local hit=workspace:Raycast(wall.Position+wall.CFrame.LookVector*15,-wall.CFrame.LookVector*20,params)
 assert(hit and hit.Instance==wall,"Ore face blocked: "..name.." by "..(hit and hit.Instance:GetFullName() or "nothing"))
end
for _,name in {"Bauxite_1","Bauxite_2","Copper_1"} do
 local pad=map.MinerSpots[name];local hit=workspace:Raycast(pad.Position+Vector3.new(0,6,0),Vector3.new(0,-12,0),params)
 assert(hit and hit.Instance==pad,"Miner pad blocked: "..name)
end
for _,id in {"Road1","Road2"} do
 local lane=map.LaneRoutes[id];local a,b=lane:GetAttribute("From"),lane:GetAttribute("To");local side=CFrame.lookAt(a,b).RightVector
 -- Gate scenery is owner-local in Play; the edit map's permanent geometry must be clear.
 for _,x in {-12,-6,0,6,12} do local hit=workspace:Raycast(a+side*x+Vector3.new(0,4,0),b-a,params)
  assert(not hit,"Passage blocked: "..id.." / "..(hit and hit.Instance:GetFullName() or ""))
 end
end
local sign=map.Scenery:FindFirstChild("BauxiteSign");assert(sign and cave:PointToObjectSpace(sign.Position).X>=20,"Bauxite sign must sit left of cave")
for _,name in {"Bauxite_1","Bauxite_2"} do
 local pad=map.MinerSpots[name];local at=cave:PointToObjectSpace(pad.Position)
 assert(at.X>10 and at.Z>26 and at.Z<44,"Bauxite miner must be beside the rails")
end
for _,x in {-14,-10,0,8} do for z=27,43,4 do
 local at=cave:PointToWorldSpace(Vector3.new(x,0,z))
 local floor=workspace:Raycast(at+Vector3.new(0,4,0),Vector3.new(0,-10,0),params)
 assert(floor and floor.Normal.Y>.95,"Missing wider bay floor")
 assert(not workspace:Raycast(at+Vector3.new(0,1,0),Vector3.new(0,8,0),params),"Bay headroom blocked")
end end
local face=cave:PointToObjectSpace(map.BauxiteWall.Position);assert(face.Z>=30 and face.Z<=40 and face.X>=16,"Bauxite must be inside cave")
for _,p in geometry:GetChildren() do if p.Name=="Hollow floor" then assert(p.Material==Enum.Material.Rock) end end
assert(not geometry:FindFirstChildWhichIsA("PointLight",true) and not geometry:FindFirstChildWhichIsA("ProximityPrompt",true))
print("PASS COPPER HOLLOW: "..floors.." floor rays, walk-in cave/headroom, four ore faces, three pads, both passage lanes, Bauxite cave, left entrance sign and rocky floor")

local copper=map.CopperOutcrop2_3
local extra=map.CopperOutcrop2_4
assert(copper.CFrame:PointToObjectSpace(extra.Position).X>18,"Extra face must be on the player's left")
local pad=map.MinerSpots.Copper_1
assert(pad:GetAttribute("DepositName")==copper.Name,"Copper miner lost its deposit")
local contact=copper.CFrame:PointToObjectSpace(pad:GetAttribute("WallContact"))
assert(math.abs(contact.X)<9 and math.abs(contact.Y)<5.5 and math.abs(contact.Z+2)<.1,"Copper drill contact missed the face")
local visuals=require(game.ReplicatedStorage.Mining.DepositVisuals)
for _,wall in {copper,extra,map.LimestoneWall} do
 for x=-7,7,2 do
  local start=wall.CFrame:PointToWorldSpace(Vector3.new(x,0,-10))
  local floor=workspace:Raycast(start+Vector3.new(0,2,0),Vector3.new(0,-12,0),params)
  assert(floor and math.abs(floor.Position.Y-center.Y)<.6,"Missing approach floor: "..wall.Name)
  local hit=workspace:Blockcast(CFrame.new(floor.Position+Vector3.new(0,3.3,0)),Vector3.new(1.8,5.5,1.8),-wall.CFrame.LookVector*5,params)
  assert(not hit,"Blocked approach: "..wall.Name.." x="..x.." / "..(hit and hit.Instance:GetFullName() or ""))
 end
 local veins=visuals.Veins(wall)
 assert(#veins==15,wall.Name.." must have 15 veins")
 local saved,nearby={},{}
 for _,part in map:GetDescendants() do
  if part:IsA("BasePart") and part.Transparency<.95 and (part.Position-wall.Position).Magnitude<45 then
   saved[part]=part.CanQuery;part.CanQuery=true;table.insert(nearby,part)
  end
 end
 local view=RaycastParams.new();view.FilterType=Enum.RaycastFilterType.Include;view.FilterDescendantsInstances=nearby
 local ok,err=pcall(function()
  for _,vein in veins do
   local hit=workspace:Raycast(vein.Position+wall.CFrame.LookVector*12,-wall.CFrame.LookVector*12.1,view)
   assert(hit and hit.Instance==vein,"Covered vein: "..wall.Name.." / "..(hit and hit.Instance:GetFullName() or ""))
  end
 end)
 for part,value in saved do part.CanQuery=value end
 assert(ok,err)
end
print("PASS OUTDOOR ORES: copper drill contact, 24 approach sweeps and 45 visible veins")
