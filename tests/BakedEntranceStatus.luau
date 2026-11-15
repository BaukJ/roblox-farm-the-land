local fs=require('@lune/fs');local r=require('@lune/roblox');local Builder=require('../src/EventEntranceStatus')
local game=r.deserializePlace(fs.readFile('MiningValley-Shop.rbxlx'));local map=game:GetService('Workspace').MiningValley
local root=map['Event entrance status'];assert(Builder.Upgrade(map,r)==root)
local gate=map['Seasonal event path']['Halloween gate']
for _,mode in {'Works','Halloween','Christmas','Open','Works','Open','Halloween','Open','Christmas','Works'} do
 Builder.Apply(root,mode,gate);assert(root:GetAttribute('StatusMode')==mode)
 assert(not root:FindFirstChild('Passage stop'))
 for _,name in {'Works','Halloween','Christmas'} do for _,v in root[name]:GetDescendants() do if v:IsA('BasePart') then
  assert(v.CanCollide==(name==mode and v:GetAttribute('ShownCollision')==true),'Incorrect barrier collision: '..name..' '..v.Name)
  assert(v.Transparency==(name==mode and v:GetAttribute('ShownTransparency') or 1),'Incorrect barrier visibility')
 end end end
 for _,v in gate:GetDescendants() do if v:IsA('BasePart') and v:GetAttribute('OpenLeafTransparency')~=nil then assert(v.Transparency==(mode=='Halloween' and 1 or v:GetAttribute('OpenLeafTransparency')));assert(v.CanCollide==(v.Transparency<1)) end end
end
local board=root['Notice board'];local panel=board['Writing panel'];local gui=panel.EventNotice
local posts=0
for _,part in board:GetChildren() do
 if part.Name=='Notice board post' or part.Name=='Notice board plank' or part.Name=='Notice board side trim' then
  local nearest,furthest=math.huge,-math.huge
  for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
   local corner=part.CFrame*r.Vector3.new(x*part.Size.X/2,y*part.Size.Y/2,z*part.Size.Z/2)
   local depth=panel.CFrame:PointToObjectSpace(corner).Z
   nearest=math.min(nearest,depth);furthest=math.max(furthest,depth)
  end end end
  assert(nearest>-panel.Size.Z/2,'Part obstructs the writing: '..part.Name)
  if part.Name=='Notice board post' then
   posts+=1
   assert(nearest<panel.Size.Z/2 and furthest>panel.Size.Z/2,'Post must attach to the panel and extend behind it')
   assert(part.CanCollide and math.abs(part.CFrame.Position.Y-part.Size.Y/2)<.001,'Post must remain solid and reach ground level')
  end
 end
end
assert(posts==2)
assert(gui.Title:FindFirstChildOfClass('UITextSizeConstraint').MaxTextSize>gui.Countdown:FindFirstChildOfClass('UITextSizeConstraint').MaxTextSize)
local frame=root:GetAttribute('EntranceFrame')
assert(frame:VectorToObjectSpace(panel.CFrame.LookVector).X<-.4,'Board must face inward toward path')
assert(gui.Countdown.TextColor3.R>.95 and gui.Countdown.TextStrokeColor3.R<.2 and gui.Countdown.TextStrokeTransparency<=.2,'Small lettering needs strong cream/dark contrast')
assert(gui.Countdown:FindFirstChildOfClass('UITextSizeConstraint').MaxTextSize>=54,'Small lettering must remain readable')
assert(game:GetService('StarterPlayer').StarterPlayerScripts.EventNotice)
print('PASS baked entrance transitions, collision restoration, and unobstructed notice board')
