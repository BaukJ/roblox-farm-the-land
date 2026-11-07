-- Install as a disposable LocalScript in PlayerGui during Client Play.
-- Command-bar requires have a separate module cache; run this in the real client VM.
-- No server/profile mutations; stop Play to restore.
assert(game:GetService('RunService'):IsClient())
local Schedule=require(game.ReplicatedStorage.Mining.EventSchedule)
local Clock=require(game.ReplicatedStorage.Mining.EventClock)
for year=2026,2037 do
 local function at(m,d)return DateTime.fromUniversalTime(year,m,d).UnixTimestamp end
 assert(not Schedule.State('Halloween',at(10,1)-1).Visible)
 assert(Schedule.Caption('Halloween',at(10,1))=='Starts in 14 days 0 hours')
 assert(not Schedule.State('Halloween',at(10,15)-1).Open)
 assert(Schedule.State('Halloween',at(10,15)).Open)
 assert(Schedule.Caption('Halloween',at(11,1))=='Ends in 9 days 0 hours')
 assert(not Schedule.State('Halloween',at(11,10)).Visible)
end
local map=workspace.MiningValley
local gate=map:WaitForChild('Seasonal event path'):WaitForChild('Halloween gate')
local board=gate:FindFirstChild('EventTitle',true);assert(board)
local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable
local anchor=board.Parent.Position
camera.CFrame=CFrame.lookAt(anchor+Vector3.new(95,-12,0),anchor-Vector3.new(0,4,0))
for _,gui in game.Players.LocalPlayer.PlayerGui:GetChildren() do if gui:IsA('ScreenGui') and gui.Name~='Forest home guidance' then gui.Enabled=false end end
task.wait(1)
local countdown=board:WaitForChild('Countdown')
assert(countdown.Visible and countdown.Text:find('Ends in ',1,true)==1)
assert(countdown.TextFits and board.Title.TextFits,'Countdown/title must fit')
local text=Schedule.Caption('Halloween',Clock.Now())
assert(countdown.Text==text,'Live server-time caption')
print('PASS native annual UTC dates, live event sign and text fit',camera.ViewportSize,countdown.Text)
-- Advance only this client's display clock; server permissions never change.
local original=Schedule.Caption;local began=Clock.Now()
local opening=DateTime.fromUniversalTime(2037,10,15).UnixTimestamp
Schedule.Caption=function(id,now)
 if id=='Halloween' then return original(id,opening-90+now-began) end
 return original(id,now)
end
local ok,err=pcall(function()
 task.wait(1.2);local before=countdown.Text
 task.wait(1.2)
 assert(before~=countdown.Text and countdown.Text:find('Starts in 1 minute ',1,true)==1,'Seconds must tick live')
 assert(countdown.TextFits,'Opening caption must fit')
 print('PASS live second ticks and opening caption fit',camera.ViewportSize,countdown.Text)
end)
Schedule.Caption=original
assert(ok,err)
