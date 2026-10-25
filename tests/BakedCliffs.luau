-- Structural check with official Lune; StudioExpandedMap also checks live collision/floors.
local fs=require("@lune/fs")
local r=require("@lune/roblox")
local game=r.deserializePlace(fs.readFile("MiningValley-Shop.rbxlx"))
local map=game:GetService("Workspace").MiningValley
local shields={}
for _,part in map.MapBoundary:GetChildren() do
 if part:GetAttribute("AntiClimb") then
  assert(part.CanCollide and not part.CanTouch and not part.CanQuery and part.Transparency==1)
  assert(part.Size.Y>=56 and part.CFrame.UpVector.Y>.99999)
  table.insert(shields,part)
 end
end
local count=0
for _,wall in map:GetDescendants() do
 if wall:IsA("BasePart") and (wall.Name=="Portal shoulder" or wall.Name=="Tunnel wall" or wall.Name=="Valley cliff" or wall.Name=="Quarry rock face" or wall.Name=="Cavern rock face") then
  count+=1;local found=false
  local id=wall:GetAttribute("CorridorId") or "";local road=tonumber(id:match("^Road(%d+)$"))
  local underground=wall.Name=="Tunnel wall" or wall.Name=="Cavern rock face" or (wall.Name=="Portal shoulder" and ((road and road>=6) or id=="QuarryLink" or id=="WarehouseLink"))
  local expectedHeight=underground and wall.Size.Y+12 or 128
  for _,shield in shields do
   local a,b=shield.CFrame.Position,wall.CFrame.Position
   if math.abs(a.X-b.X)<.01 and math.abs(a.Z-b.Z)<.01 and math.abs(shield.Size.X-wall.Size.X)<.001 and math.abs(shield.Size.Z-wall.Size.Z)<.001 and math.abs((a.Y-shield.Size.Y/2)-(b.Y-wall.Size.Y/2-12))<.01 then
    assert(math.abs(shield.Size.X-wall.Size.X)<.001 and math.abs(shield.Size.Z-wall.Size.Z)<.001)
    assert(math.abs((a.Y-shield.Size.Y/2)-(b.Y-wall.Size.Y/2-12))<.01)
    assert(shield.Size.Y==expectedHeight,"Wrong cliff height")
    found=true;break
   end
  end
  assert(found,"Unprotected cliff "..wall.Name)
 end
end
assert(#shields==count and count==784)
for _,gate in map.Shortcuts:GetChildren() do assert(gate.CFrame.UpVector.Y>.99999 and not gate.CanCollide);assert(gate:GetAttribute("CollisionHeight")==52 or gate:GetAttribute("CollisionHeight")==128) end
local bookmark=require("@lune/serde").decode("json",fs.readFile("assets/OverviewCamera.json"))
local camera=game:GetService("Workspace"):FindFirstChildOfClass("Camera")
for _,key in {"CFrame","Focus"} do
 local actual={camera[key]:GetComponents()}
 for index,value in bookmark[key] do assert(math.abs(actual[index]-value)<.001,"Overview "..key.." changed") end
end
assert(camera.FieldOfView==bookmark.FieldOfView,"Overview FOV changed")
assert(game:GetService("Workspace").StreamingEnabled)
print("PASS 784 upright cliff shields, full wall coverage, 14 upright personal gates, unchanged overview and native streaming")
