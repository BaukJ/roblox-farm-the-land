-- Client Play command-bar checks. Open the actual date popup first.
assert(game:GetService('RunService'):IsClient())
local player=game.Players.LocalPlayer
local gui=player.PlayerGui:WaitForChild('StudioDebug');local panel=gui:WaitForChild('EventDatePopup')
assert(gui.Enabled and panel.Visible,'Open Admin > Date override first')
local box=panel.DayOffset
local function fit()
 for _,v in panel:GetDescendants() do
  if v:IsA('TextLabel') or v:IsA('TextButton') then assert(v.TextFits,'Date popup text overflow: '..v.Name..' '..v.Text) end
 end
 local left,right=panel.DecreaseDay,panel.IncreaseDay
 assert(left.AbsolutePosition.X<box.AbsolutePosition.X and right.AbsolutePosition.X>box.AbsolutePosition.X+box.AbsoluteSize.X,'Minus/input/plus order')
 assert(panel.SaveDate.AbsolutePosition.Y+panel.SaveDate.AbsoluteSize.Y<=panel.AbsolutePosition.Y+panel.AbsoluteSize.Y+1,'Save outside popup')
end
for _,value in {'23','-5','0','36525','-36525'} do box.Text=value;task.wait(.25);assert(panel.SaveDate.Active);fit() end
for _,value in {'1.5','bad','36526','-36526',''} do box.Text=value;task.wait(.1);assert(not panel.SaveDate.Active and panel.DateValidation.Text~='') end
box.Text='23';task.wait(.25)
local beforeReal,beforeOverride=panel.CurrentDate.Text,panel.OverrideDate.Text
task.wait(1.2)
assert(beforeReal~=panel.CurrentDate.Text and beforeOverride~=panel.OverrideDate.Text,'Both date displays must tick')
local Clock=require(game.ReplicatedStorage.Mining.EventClock)
local now=workspace:GetServerTimeNow();local virtual=Clock.Now()
assert(math.abs(virtual-now-Clock.Days()*86400)<.1,'Offset changed elapsed time')
fit()
print('PASS native date popup: signed input, left/right stepping layout, invalid input, date text fit and advancing real/override dates',workspace.CurrentCamera.ViewportSize)
