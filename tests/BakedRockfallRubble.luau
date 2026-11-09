local r=require('@lune/roblox');local Rockfall=require('../src/RockfallModel')
local model=r.Instance.new('Model');local frame=r.CFrame.new(0,0,0)
Rockfall.Populate(model,frame,r)
local total=#model:GetChildren()
for _,clear in {false,true,true,false,true} do
 Rockfall.Update(model,4,clear);local debris=0
 for _,p in model:GetChildren() do
  assert(p.Anchored and not p.CanTouch)
  if p:GetAttribute('ClearedRubble') then
   debris+=1;assert(p.Transparency==(clear and 0 or 1))
   assert(p.CanCollide==clear and p.CanQuery==clear)
   for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
    local at=frame:PointToObjectSpace(p.CFrame:PointToWorldSpace(r.Vector3.new(x*p.Size.X/2,y*p.Size.Y/2,z*p.Size.Z/2)))
    assert(math.abs(at.X)>=5.9999,'Settled rubble intrudes into twelve-stud opening')
   end end end
  else
   local blocks=p.Name=="Fallen boulder" and not clear
   assert(p.CanCollide==blocks and p.CanQuery==blocks)
   if clear then assert(p.Transparency==1) end
  end
 end
 assert(debris==72 and #model:GetChildren()==total,'Rubble duplicated or missing')
end
print('PASS cleared rockfall:72 lasting stones, twelve-stud central opening, clear/reload visibility and solid piles only when clear and repeat-safe updates')
