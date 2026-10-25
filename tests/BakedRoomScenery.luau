local fs=require("@lune/fs")
local r=require("@lune/roblox")
local S=require("../src/RoomScenery")
local game=r.deserializePlace(fs.readFile("MiningValley-Shop.rbxlx"))
local map=game:GetService("Workspace").MiningValley
local streams,total,willow=0,0,nil
local frames={}
for _,room in map.ExplorationRooms:GetChildren() do
 local feature
 for _,child in room:GetChildren() do if child:GetAttribute("RoomLandmark") then assert(not feature,"Duplicate landmark");feature=child end end
 assert(feature and feature:GetAttribute("SceneryVersion")==S.Version)
 local frame=feature:GetAttribute("SceneryFrame");frames[room.Name]=frame
 local center=room:GetAttribute("Center")
 assert(math.abs(frame.Position.Y-center.Y)<.01 and frame.UpVector.Y>.99999,"Landmark tilted or below floor: "..room.Name)
 assert(math.abs((frame.Position-center).Magnitude-(room:GetAttribute("Radius")-16))<.01,"Landmark shifted from protected alcove: "..room.Name)
 if feature:GetAttribute("HasStream") then streams+=1 end
 if room:GetAttribute("Index")==1 then willow=feature end
 local count=0
 for _,p in feature:GetChildren() do
  assert(p:IsA("BasePart") and p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery,"Decoration changes gameplay")
  assert(p.Size.X>0 and p.Size.Y>0 and p.Size.Z>0)
  count+=1
 end
 assert(count>20 and count<650,"Unbounded scenery cost")
 total+=count
end
assert(streams==5 and total<1500)
local strands,leaves=0,0
for _,p in willow:GetChildren() do
 if p.Name=="Hanging willow leaf strand" then strands+=1;assert(p.Shape~=r.Enum.PartType.Ball and not p.CastShadow) end
 if p.Name=="Willow lance leaf" then leaves+=1 end
 assert(p.Name~="Drooping willow frond","Old ball fronds remain")
end
assert(strands==160 and leaves==320)
assert(S.Upgrade(map,r)==total,"Repeated scenery upgrade duplicates/losses")
for _,room in map.ExplorationRooms:GetChildren() do for _,feature in room:GetChildren() do if feature:GetAttribute("RoomLandmark") then assert((feature:GetAttribute("SceneryFrame").Position-frames[room.Name].Position).Magnitude<.01) end end end
print("PASS room art:11 upright landmarks,5 streams,160 willow strand segments/320 leaves, static noncolliding parts, stable repeat migration; parts "..total)
