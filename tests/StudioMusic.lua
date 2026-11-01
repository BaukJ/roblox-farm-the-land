-- Disposable client Play fixture. No avatar, inventory, UI or save changes.
assert(game:GetService('RunService'):IsStudio())
local service=game:GetService('SoundService')
local player=game.Players.LocalPlayer
local score=require(game.ReplicatedStorage.Mining.MusicScore)
task.wait(6)
local bus=service:WaitForChild('ValleyMusic')
local group=bus:FindFirstChild('ValleyMusic_'..tostring(player:GetAttribute('LocalMusicArea')))
assert(group and math.abs(group.Volume-1)<.01,'Music bus did not fade in')
local originalVolume=player:GetAttribute('LocalMusicSlider')
player:SetAttribute('LocalMusicSlider',50);task.wait();assert(math.abs(bus.Volume-1.2)<.001,'Default music gain')
player:SetAttribute('LocalMusicSlider',0);task.wait();assert(bus.Volume==0,'Left endpoint must mute')
player:SetAttribute('LocalMusicSlider',100);task.wait();assert(math.abs(bus.Volume-2.4)<.001,'Right endpoint gain')
player:SetAttribute('LocalMusicSlider',originalVolume);task.wait()
local voices=0
for _=1,30 do
 for _,sound in group:GetChildren() do if sound:IsA('Sound') then
  assert(sound.IsLoaded and sound.TimeLength>0,'Bundled music sample not loaded')
  assert(sound.IsPlaying and sound.SoundGroup==group,'Voice routing/playback')
  voices+=1
 end end
 task.wait(.1)
end
assert(voices>10,'No sustained score playback')
assert(score.Profile('Mine',4).Darkness==0 and score.Profile('Mine',10).Minor)
print('PASS native music: bundled sample loaded, score voices playing, sound-group routing and fade-in; no player changes')
local forest=workspace.MiningValley:FindFirstChild('Halloween forest')
if forest then
 local original=forest:GetAttribute('ForestFrame')
 local ok,err=pcall(function()
  -- Client-only region metadata preview, without moving the avatar or saving anything.
  forest:SetAttribute('ForestFrame',player.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,-10))
  task.wait(1.5)
  assert(player:GetAttribute('LocalMusicArea')=='Graveyard','Forest still uses village music')
  local grave=bus:FindFirstChild('ValleyMusic_Graveyard')
  assert(grave and grave.Volume>0 and grave.Volume<1,'Missing crossfade')
  task.wait(3.5);assert(not group.Parent and math.abs(grave.Volume-1)<.01,'Old group leaked')
 end)
 forest:SetAttribute('ForestFrame',original)
 assert(ok,err)
 task.wait(5)
 assert(player:GetAttribute('LocalMusicArea')~='Graveyard','Village music failed to return')
 print('PASS native graveyard music entry, three-second crossfade, old-group cleanup and return; local region preview restored')
end
