local fs=require("@lune/fs");local r=require("@lune/roblox")
local S=require("../src/MountainScenery")
local place=r.deserializePlace(fs.readFile("MiningValley-Shop.rbxlx"));local workspace=place:GetService("Workspace");local map=workspace.MiningValley
local templates=place:GetService("ServerStorage").AlpineMountainTemplates
assert(#templates:GetChildren()==2)
for _,v in templates:GetDescendants() do assert(v:IsA("MeshPart") or v:IsA("SurfaceAppearance"),"Unexpected imported behaviour") end
local function check()
 local folder=map.VillageMountains;assert(tostring(folder:GetAttribute("SourceAssetId"))=="11386636281" and #folder:GetChildren()==8,"ID="..tostring(folder:GetAttribute("SourceAssetId")).." parts="..#folder:GetChildren())
 local peaks,hills=0,0
 for _,p in folder:GetChildren() do
  assert(p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow)
  if p:IsA("MeshPart") then
   peaks+=1;assert(p:FindFirstChildOfClass("SurfaceAppearance"));assert(p.RenderFidelity==r.Enum.RenderFidelity.Automatic)
   assert(p.CFrame.Position.Z>=400 and p.Size.Y>=150 and p.Size.Y<180)
  else hills+=1;assert(p:FindFirstChildOfClass("SpecialMesh").MeshType==r.Enum.MeshType.Sphere) end
 end
 assert(peaks==2 and hills==6)
 for _,p in map:GetDescendants() do assert(p.Name~="Distant alpine peak","Old wedge left behind") end
end
check()
local first={};for _,p in map.VillageMountains:GetChildren() do first[p.Name..tostring(p.CFrame.Position)]={Size=p.Size,CFrame=p.CFrame} end
S.Upgrade(map,templates,r);check();S.Upgrade(map,templates,r);check()
for _,p in map.VillageMountains:GetChildren() do local old=assert(first[p.Name..tostring(p.CFrame.Position)]);assert((old.Size-p.Size).Magnitude<.001,"Size drifts");local a,b={old.CFrame:GetComponents()},{p.CFrame:GetComponents()};for i,v in a do assert(math.abs(v-b[i])<.001,"Migration drifts") end end
local function records(m)
 local result={}
 for _,p in m:GetDescendants() do
  if p:IsA("BasePart") and p.Name~="Distant alpine peak" and not p:IsDescendantOf(m:FindFirstChild("VillageMountains") or templates) then
   local key=p:GetFullName();result[key]=result[key] or {};table.insert(result[key],p)
  end
 end
 return result
end
if fs.isFile(".tools/BeforeMountains.xml") then
 local before=r.deserializePlace(fs.readFile(".tools/BeforeMountains.xml")):GetService("Workspace").MiningValley
 local a,b=records(before),records(map)
 for key,old in a do
  local new=assert(b[key],"Missing unrelated part: "..key);assert(#new==#old,"Unrelated part count changed: "..key)
  for _,p in old do
   local found
   for i,q in new do
    if (p.Size-q.Size).Magnitude<.002 and (p.CFrame.Position-q.CFrame.Position).Magnitude<.002 and p.CanCollide==q.CanCollide and p.CanTouch==q.CanTouch and p.CanQuery==q.CanQuery then
     local x,y={p.CFrame:GetComponents()},{q.CFrame:GetComponents()};local same=true
     for j=4,12 do if math.abs(x[j]-y[j])>=.002 then same=false;break end end
     if same then found=i;break end
    end
   end
   assert(found,"Unrelated geometry/collision changed: "..key);table.remove(new,found)
  end
  b[key]=nil
 end
 assert(next(b)==nil,"Unexpected unrelated part")
end
assert(workspace.StreamingEnabled)
print("PASS two textured static alpine peaks, six noncolliding foothills, script-free templates, repeat-safe migration, unchanged other geometry and native streaming")
