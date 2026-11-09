-- Structural check with official Lune; StudioExpandedMap also checks live collision/floors.
local fs=require("@lune/fs")
local r=require("@lune/roblox")
local game=r.deserializePlace(fs.readFile("MiningValley-Shop.rbxlx"))
local map=game:GetService("Workspace").MiningValley
assert(not map:FindFirstChild("Distant bedrock",true),"Landing platform under the world")
local Collision=require("../src/WorldCollision")
local solid,visible,perimeter=0,0,0
local specimens={
 ["Fractured rock plane"]=true,["Crooked forest trunk"]=true,["Fir trunk"]=true,
 ["Tree crown"]=false,["Terrace juniper"]=false,["Dark ragged canopy"]=false,
 ["Willow leafy branch"]=false,["Flower petal"]=false,["Fir bough"]=false,
}
local found={}
local parts={}
for _,part in map:GetDescendants() do
 if not part:IsA("BasePart") then continue end
 assert(not part:GetAttribute("AntiClimb"),part:GetFullName())
 assert(part.Name~="Forest boundary" and part.Name~="Winter boundary" and part.Name~="Passage stop")
 if part.Transparency==1 and part.CanCollide then
  assert(part:IsA("Seat") or part:IsA("VehicleSeat"),"Invisible collider: "..part:GetFullName())
 end
 if specimens[part.Name]~=nil then
  assert(part.CanCollide==specimens[part.Name],part:GetFullName())
  found[part.Name]=true
 end
 if part.Name=="Village terrace wall" or part.Name=="Village northern terrace" or part.Name=="Village southern terrace" then
  assert(part.CanCollide and part.Size.Y==10.5)
  assert(math.abs(part.CFrame.Position.Y-part.Size.Y/2+1)<.001,"Terrace base moved")
  perimeter+=1
 end
 if part.Transparency<1 then visible+=1;if part.CanCollide then solid+=1 end end
 parts[part]={part.CFrame,part.Size,part.CanCollide}
end
for name in specimens do assert(found[name],"Missing "..name) end
assert(perimeter==7 and #map.Shortcuts:GetChildren()==14)
for _,gate in map.Shortcuts:GetChildren() do
 assert(gate.CFrame.UpVector.Y>.99999 and gate.Transparency==1 and not gate.CanCollide)
 if gate:GetAttribute("Kind")=="MainRoad" then
  local road=assert(tonumber(gate.Name:match("^Road(%d+)$")))
  assert(gate:GetAttribute("CollisionHeight")==(road>=6 and 52 or 128),gate.Name)
 end
end
Collision.Apply(map,r)
for part,old in parts do
 assert(part.Parent and part.CFrame==old[1] and part.Size==old[2] and part.CanCollide==old[3],"Collision pass changed a baked part: "..part.Name)
end
assert(game:GetService("StarterPlayer").CharacterMaxSlopeAngle==70)
assert(game:GetService("Workspace").StreamingEnabled)
print("PASS world collision, visible scenery",solid,visible,"solid/visible, seven taller terrace sections, open seasonal edges, stable repeat bake and slope 70")
