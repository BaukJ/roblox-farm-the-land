-- Disposable Script + LocalScript in Studio Play only; no rewards or resets.
local Run=game:GetService('RunService');assert(Run:IsStudio())
if Run:IsServer() then
 local deadline=os.clock()+25;local player
 repeat player=game.Players:GetPlayers()[1];task.wait(.1) until player and player:GetAttribute('ProfileReady') or os.clock()>deadline
 assert(player and player:GetAttribute('ProfileReady'))
 assert(not require(game.ServerScriptService.ProfileStore).IsDurable(player),'Use an unsaved Studio preview for this test')
 local date=DateTime.fromUnixTimestamp(workspace:GetServerTimeNow()):ToUniversalTime()
 local today=DateTime.fromUniversalTime(date.Year,date.Month,date.Day).UnixTimestamp
 local target=DateTime.fromUniversalTime(date.Year,11,14).UnixTimestamp
 local Seasons=require(game.ServerScriptService.SeasonalService)
 assert(Seasons.SetDays((target-today)/86400))
 local winter=workspace.MiningValley:WaitForChild('Christmas valley');local frame=winter:GetAttribute('SeasonFrame')
 local root=player.Character:WaitForChild('HumanoidRootPart')
 task.wait(2);player.Character:PivotTo(frame*CFrame.new(0,3.25,1))
 task.wait(.5)
 assert(frame:PointToObjectSpace(root.Position).Z<0,'Closed Christmas must return the visitor')
 print('PASS native server rejected pre-opening Christmas entry without a reward or progress reset')
else
 local player=game.Players.LocalPlayer
 game.ReplicatedStorage:WaitForChild('Mining'):WaitForChild('Feedback').OnClientEvent:Connect(function(text)
  if typeof(text)=='string' and text:find("The Christmas event hasn't opened yet.",1,true)==1 then player:SetAttribute('EventEntryReviewMessage',text) end
 end)
 repeat task.wait(.1) until player:GetAttribute('EventEntryReviewMessage')
 local map=workspace.MiningValley;local gate=map['Seasonal event path']:WaitForChild('Christmas gate')
 local board=gate:FindFirstChild('EventTitle',true);assert(board)
 local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable
 local anchor=board.Parent.Position;camera.CFrame=CFrame.lookAt(anchor+Vector3.new(95,-15,0),anchor-Vector3.new(0,4,0))
 for _,gui in player.PlayerGui:GetChildren() do if gui:IsA('ScreenGui') and gui.Name~='Forest home guidance' and gui.Name~='GameInterface' then gui.Enabled=false end end
 task.wait(1)
 assert(board.StudsOffsetWorldSpace.Y>=-4.56 and board.StudsOffsetWorldSpace.Y<=-3.44,'Event words were not lowered four studs')
 assert(board.Title.TextFits and board.Countdown.TextFits and board.Countdown.Text:find('Starts in ',1,true)==1)
 local toast=player.PlayerGui.GameInterface:WaitForChild('Toast')
 player.PlayerGui.GameInterface.LocalToast:Fire(player:GetAttribute('EventEntryReviewMessage'));task.wait(.2)
 assert(toast.Visible and toast.TextFits,'Real blocked-entry message must fit')
 print('PASS native lower event heading/countdown and real pre-opening feedback',camera.ViewportSize,player:GetAttribute('EventEntryReviewMessage'))
end
