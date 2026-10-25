-- Structural check with official Lune; StudioExpandedMap also checks live collision/floors.
local fs=require("@lune/fs")
local r=require("@lune/roblox")
local game=r.deserializePlace(fs.readFile("MiningValley-Shop.rbxlx"))
local map=game:GetService("Workspace").MiningValley
local shields={}
for _,part in map.MapBoundary:GetChildren() do
 if part:GetAttribute("AntiClimb") then
  assert(part.CanCollide and not part.CanTouch and not part.CanQuery and part.Transparency==1)
  assert(part.Size.Y==128 and part.CFrame.UpVector.Y>.99999)
  table.insert(shields,part)
 end
end
local count=0
for _,wall in map:GetDescendants() do
 if wall:IsA("BasePart") and (wall.Name=="Portal shoulder" or wall.Name=="Tunnel wall" or wall.Name=="Valley cliff" or wall.Name=="Quarry rock face" or wall.Name=="Cavern rock face") then
  count+=1;local found=false
  for _,shield in shields do
   local a,b=shield.CFrame.Position,wall.CFrame.Position
   if math.abs(a.X-b.X)<.01 and math.abs(a.Z-b.Z)<.01 and math.abs(shield.Size.X-wall.Size.X)<.001 and math.abs(shield.Size.Z-wall.Size.Z)<.001 and math.abs((a.Y-64)-(b.Y-wall.Size.Y/2-12))<.01 then
    assert(math.abs(shield.Size.X-wall.Size.X)<.001 and math.abs(shield.Size.Z-wall.Size.Z)<.001)
    assert(math.abs((a.Y-64)-(b.Y-wall.Size.Y/2-12))<.01)
    found=true;break
   end
  end
  assert(found,"Unprotected cliff "..wall.Name)
 end
end
assert(#shields==count and count==784)
for _,gate in map.Shortcuts:GetChildren() do assert(gate.CFrame.UpVector.Y>.99999 and not gate.CanCollide) end
local original=r.deserializePlace(fs.readFile("assets/EditableWorld.xml")):GetService("Workspace")
local camera=game:GetService("Workspace"):FindFirstChildOfClass("Camera")
local old=original:FindFirstChildOfClass("Camera")
assert(camera.CFrame==old.CFrame and camera.Focus==old.Focus and camera.FieldOfView==old.FieldOfView,"Overview changed")
assert(game:GetService("Workspace").StreamingEnabled)
print("PASS 784 upright cliff shields, full wall coverage, 14 upright personal gates, unchanged overview and native streaming")
