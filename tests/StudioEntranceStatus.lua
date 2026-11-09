-- EDIT-only native collision/board checks. No player/profile mutations.
assert(not game:GetService('RunService'):IsRunning())
local map=workspace.MiningValley;local module=game.ServerScriptService.EventEntranceStatus:Clone();module.Name='EntranceStatusReviewModule';module.Parent=game.ServerScriptService
local Builder=require(module);local root=Builder.Upgrade(map);module:Destroy()
local frame=root:GetAttribute('EntranceFrame');local gate=map['Seasonal event path']:FindFirstChild('Halloween gate')
local previous=root:GetAttribute('StatusMode')
local gui=root['Notice board']['Writing panel'].EventNotice
local original={gui.Title.Visible,gui.Title.Text,gui.Countdown.Text,gui.Countdown.Position,gui.Countdown.Size}
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={map};params.RespectCanCollide=true
local checks=0
local ok,err=pcall(function()
 for _,mode in {'Works','Halloween','Christmas','Open'} do
  Builder.Apply(root,mode,gate)
  assert(not root:FindFirstChild('Passage stop'))
  if mode~='Open' then
   params.FilterDescendantsInstances={root[mode]}
   local blocker=workspace:Blockcast(frame*CFrame.new(0,3.5,-22),Vector3.new(2,5,2),frame:VectorToWorldSpace(Vector3.new(0,0,26)),params)
   assert(blocker and blocker.Instance.Transparency<1,'Closed entrance requires a visible blocker: '..mode)
   checks+=1
  end
  params.FilterDescendantsInstances={map}
  local hit=workspace:Blockcast(frame*CFrame.new(0,3.5,-22),Vector3.new(6.85,5,2),frame:VectorToWorldSpace(Vector3.new(0,0,26)),params)
  assert((hit~=nil)==(mode~='Open'),'Cart/body passage must match mode '..mode)
 end
 Builder.Apply(root,'Open',gate)
 for _,point in {{0,-20},{0,-10},{0,-3},{11,-20},{11,-17}} do
  local at=frame*Vector3.new(point[1],4,point[2]);local floor=workspace:Raycast(at,Vector3.new(0,-10,0),params)
  assert(floor and floor.Normal.Y>.6,'Notice board approach lacks floor')
 end
 gui.Title.Visible=true;gui.Title.Text='Halloween Event';gui.Countdown.Text='Ends in 3 hours 4 minutes';gui.Countdown.Position=UDim2.fromScale(.05,.5);gui.Countdown.Size=UDim2.fromScale(.9,.38)
 task.wait(.1);assert(gui.Title.TextFits and gui.Countdown.TextFits)
 gui.Title.Visible=false;gui.Countdown.Text='There is no special event on at the moment. Come back another day.';gui.Countdown.Position=UDim2.fromScale(.05,.1);gui.Countdown.Size=UDim2.fromScale(.9,.8)
 task.wait(.1);assert(gui.Countdown.TextFits)
end)
gui.Title.Visible=original[1];gui.Title.Text=original[2];gui.Countdown.Text=original[3];gui.Countdown.Position=original[4];gui.Countdown.Size=original[5]
Builder.Apply(root,previous,gate);assert(ok,err)
print('PASS native entrance barriers',checks,'visible blockers, cart/body sweep modes, board approach floor and surface text fit')
