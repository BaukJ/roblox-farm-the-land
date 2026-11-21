local mining=game.ReplicatedStorage:WaitForChild('Mining')
local Schedule=require(mining:WaitForChild('EventSchedule'));local Clock=require(mining:WaitForChild('EventClock'))
local map=workspace:WaitForChild('MiningValley')
if map:GetAttribute('FarmMarket') then return end
local entrance=map:WaitForChild('Event entrance status')
local gui=entrance:WaitForChild('Notice board'):WaitForChild('Writing panel'):WaitForChild('EventNotice')
local title=gui:WaitForChild('Title');local detail=gui:WaitForChild('Countdown')
local lastSecond
game:GetService('RunService').Heartbeat:Connect(function()
 local now=Clock.Now();local second=math.floor(now);if second==lastSecond then return end;lastSecond=second
 local heading,caption=Schedule.Notice(now)
 title.Text=heading;title.Visible=heading~=''
 detail.Text=caption;detail.Visible=caption~=''
 if heading=='' then detail.Position=UDim2.fromScale(.05,.1);detail.Size=UDim2.fromScale(.9,.8)
 else detail.Position=UDim2.fromScale(.05,.5);detail.Size=UDim2.fromScale(.9,.38) end
end)
