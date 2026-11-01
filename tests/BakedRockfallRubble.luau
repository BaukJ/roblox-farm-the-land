local r=require('@lune/roblox');local Rockfall=require('../src/RockfallModel')
local model=r.Instance.new('Model');local frame=r.CFrame.new(0,0,0)
Rockfall.Populate(model,frame,r)
local total=#model:GetChildren()
for _,clear in {false,true,true,false,true} do
 Rockfall.Update(model,4,clear);local debris=0
 for _,p in model:GetChildren() do
  assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery)
  if p:GetAttribute('ClearedRubble') then
   debris+=1;assert(p.Transparency==(clear and 0 or 1))
   for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
    local at=frame:PointToObjectSpace(p.CFrame:PointToWorldSpace(r.Vector3.new(x*p.Size.X/2,y*p.Size.Y/2,z*p.Size.Z/2)))
    assert(math.abs(at.X)>=10,'Settled rubble intrudes into twenty-stud opening')
   end end end
  elseif clear then assert(p.Transparency==1) end
 end
 assert(debris==72 and #model:GetChildren()==total,'Rubble duplicated or missing')
end
print('PASS cleared rockfall:72 lasting stones, twenty-stud visual opening, clear/reload visibility, no collision and repeat-safe updates')
