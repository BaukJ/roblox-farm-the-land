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
 if feature:GetAttribute("HasStream") then
  streams+=1;local mouths=0
  for _,p in feature:GetChildren() do if p:GetAttribute("StreamRockMouth") then
   mouths+=1;local endPoint=p:GetAttribute("StreamEndpoint");local flat=r.Vector3.new(endPoint.X-center.X,0,endPoint.Z-center.Z)
   assert(math.abs(flat.Magnitude-(room:GetAttribute("Radius")-3))<.01,"Water must terminate inside rock face")
  end end
  assert(mouths==2,"Every stream needs rock source/outlet")
 end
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
assert(streams==5 and total<1800)
local channel=map.PassageStream;assert(channel and channel:GetAttribute("RouteId")=="Road5")
local channelParts=#channel:GetChildren();assert(channelParts<150)
local lane=map.LaneRoutes.Road5;local roadFrame=r.CFrame.lookAt(lane:GetAttribute("From"),lane:GetAttribute("To"));local sections=0
for _,p in channel:GetChildren() do
 assert(not p.CanCollide and not p.CanQuery and not p.CanTouch)
 if p:GetAttribute("PassageSection") then sections+=1;assert(math.abs(roadFrame:PointToObjectSpace(p.CFrame.Position).X+11)<.01,"Water must stay beside passage walking lane") end
end
assert(sections>=6)
local waterCount,fastCount=0,0
for _,p in map:GetDescendants() do
 if p:IsA("BasePart") and p:GetAttribute("SceneryWater") then
  waterCount+=1;local from,to=p:GetAttribute("FlowFrom"),p:GetAttribute("FlowTo")
  assert(from and to and from.Y>=to.Y-.05,"Surface must flow downstream")
  local beams=0
  for _,beam in p:GetChildren() do if beam:IsA("Beam") then
   beams+=1;assert(beam.TextureSpeed>0 and beam.Segments>=#beam.Transparency.Keypoints-1,"Animated texture must be visible")
   local ok,texture=pcall(function()return beam.Texture end);texture=ok and texture or tostring(beam.TextureContent)
   assert(texture:find("rbxasset://textures/particles/smoke_main.dds",1,true) and beam.Attachment0.Parent==p and beam.Attachment1.Parent==p)
   local a=p.CFrame:PointToWorldSpace(beam.Attachment0.CFrame.Position);local b=p.CFrame:PointToWorldSpace(beam.Attachment1.CFrame.Position)
   assert((b-a):Dot(to-from)>0,"Texture attachment order reverses the current")
   assert(math.abs(beam.TextureSpeed*beam.TextureLength-p:GetAttribute("FlowStudsPerSecond"))<.01)
  end end
  assert(beams==2)
  if from.Y-to.Y>.5 then fastCount+=1;assert(p:GetAttribute("FlowStudsPerSecond")==6) end
 end
end
assert(waterCount>50 and fastCount>3)
local strands,leaves=0,0
for _,p in willow:GetChildren() do
 if p.Name=="Hanging willow leaf strand" then strands+=1;assert(p.Shape~=r.Enum.PartType.Ball and not p.CastShadow) end
 if p.Name=="Willow lance leaf" then leaves+=1 end
 assert(p.Name~="Drooping willow frond","Old ball fronds remain")
end
assert(strands==160 and leaves==320)
assert(S.Upgrade(map,r)==total,"Repeated scenery upgrade duplicates/losses")
assert(#map.PassageStream:GetChildren()==channelParts,"Repeated passage migration duplicates/losses")
for _,room in map.ExplorationRooms:GetChildren() do for _,feature in room:GetChildren() do if feature:GetAttribute("RoomLandmark") then assert((feature:GetAttribute("SceneryFrame").Position-frames[room.Name].Position).Magnitude<.01) end end end
print("PASS room art:11 upright landmarks,5 streams,160 willow strand segments/320 leaves, static noncolliding parts, stable repeat migration; parts "..total)
