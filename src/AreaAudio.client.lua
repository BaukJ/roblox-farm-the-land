-- A shared valley theme, arranged by area and crossfaded at boundaries.
local Players=game:GetService("Players")
local SoundService=game:GetService("SoundService")
local RunService=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local player=Players.LocalPlayer
local remotes=game.ReplicatedStorage.Mining
local Audio=require(remotes.Audio)
player:GetAttributeChangedSignal("PurchaseSoundSequence"):Connect(function() Audio.Play("Purchase") end)
remotes.Feedback.OnClientEvent:Connect(function(_,cue) Audio.Play(cue) end)
remotes.MiningCycle.OnClientEvent:Connect(function(action)
 if action=="Hit" then local character=player.Character;Audio.Play("MiningHit",character and character:FindFirstChild("HumanoidRootPart")) end
end)
local Score=require(remotes.MusicScore)
-- Nest crossfade groups under one music bus so volume changes never fight fades.
local musicBus=Instance.new("SoundGroup");musicBus.Name="ValleyMusic";musicBus.Parent=SoundService
local function musicVolume()
 local slider=player:GetAttribute("LocalMusicSlider")
 if type(slider)~="number" then slider=50 end
 musicBus.Volume=2.4*math.clamp(slider,0,100)/100
end
player:GetAttributeChangedSignal("LocalMusicSlider"):Connect(musicVolume);musicVolume()
local layers={};local current;local candidate;local stable=0;local step=0;local beat=0;local scan=0
local function area()
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart");if not root then return "Village",0,false end
 local map=workspace:FindFirstChild("MiningValley");local rooms=map and map:FindFirstChild("ExplorationRooms")
 local winter=map and map:FindFirstChild("Christmas valley")
 local winterFrame=winter and winter:GetAttribute("SeasonFrame")
 local w=winterFrame and winterFrame:PointToObjectSpace(root.Position)
 if w and w.X>=(winter:GetAttribute("SeasonMinX") or -180) and w.X<=(winter:GetAttribute("SeasonMaxX") or 180)
  and w.Z>=0 and w.Z<=(winter:GetAttribute("SeasonDepth") or 380) and w.Y>=-5 and w.Y<=100 then
  return "Christmas",0,false
 end
 local forest=map and map:FindFirstChild('Halloween forest')
 local frame=forest and forest:GetAttribute('ForestFrame')
 local at=frame and frame:PointToObjectSpace(root.Position)
 if (at and math.abs(at.X)<=130 and at.Z>=0 and at.Z<=290) or (map and map:GetAttribute('EventWorld')) then return 'Graveyard',10,true end
 local nearest,dist=nil,math.huge
 if rooms then for _,room in rooms:GetChildren() do
  local center=room:GetAttribute("Center")
  if center then local d=(root.Position-center).Magnitude;if d<dist then nearest,dist=room,d end end
 end end
 -- Surface village takes priority above the rooms below it, not underground.
 if root.Position.Y>-15 and root.Position.Z>5 then
  if math.abs(root.Position.X)<30 and root.Position.Z>130 then return "Temple",12,false end
  return "Village",0,false
 end
 return nearest and nearest.Name or "Valley",nearest and nearest:GetAttribute("Index") or 1,nearest and nearest:GetAttribute("Underground") or false
end
local function change(name,index,underground)
 if current and current.Name==name then return end
 for _,layer in ipairs(layers) do
  if not layer.Fading then
   layer.Fading=true;Tween:Create(layer.Group,TweenInfo.new(Score.Fade),{Volume=0}):Play()
   task.delay(Score.Fade+.1,function() layer.Active=false;layer.Group:Destroy() end)
  end
 end
 local group=Instance.new("SoundGroup");group.Name="ValleyMusic_"..name;group.Volume=0;group.Parent=musicBus
 local reverb=Instance.new("ReverbSoundEffect");reverb.DecayTime=underground and 3 or 1.5;reverb.WetLevel=underground and -10 or -17;reverb.DryLevel=0;reverb.Parent=group
 local kind=(name=='Village' or name=='Temple') and 'Village' or name
 if kind~='Village' and kind~='Graveyard' and kind~='Christmas' then kind='Mine' end
 local profile=Score.Profile(kind,index)
 reverb.DecayTime=1.3+profile.Darkness*2.7;reverb.WetLevel=-20+profile.Darkness*9
 local eq=Instance.new("EqualizerSoundEffect");eq.HighGain=kind=='Christmas' and 0 or -3-profile.Darkness*9;eq.Parent=group
 current={Name=name,Index=index,Profile=profile,Underground=underground,Group=group,Active=true};table.insert(layers,current)
 Tween:Create(group,TweenInfo.new(Score.Fade),{Volume=1}):Play()
 player:SetAttribute("LocalMusicArea",name)
end
local function note(layer,event)
 local sound=Instance.new("Sound");sound.Name="ValleyTheme"..event.Voice;sound.SoundId="rbxasset://sounds/volume_slider.ogg";sound.PlaybackSpeed=.65*2^(event.Pitch/12);sound.Volume=0;sound.SoundGroup=layer.Group;sound.Parent=layer.Group
 sound.Looped=true;sound:Play()
 local attack=event.Voice=='Harmony' and .18 or event.Voice=='Bell' and .008 or .025
 Tween:Create(sound,TweenInfo.new(attack),{Volume=event.Gain}):Play()
 task.delay(attack,function()
  if sound.Parent then
   local easing=event.Voice=='Harmony' and layer.Profile.Kind~='Graveyard' and Enum.EasingDirection.InOut or Enum.EasingDirection.Out
   Tween:Create(sound,TweenInfo.new(event.Length,Enum.EasingStyle.Sine,easing),{Volume=0}):Play()
  end
 end)
 game:GetService("Debris"):AddItem(sound,event.Length+attack+.1)
end
RunService.Heartbeat:Connect(function(dt)
 scan+=dt
 if scan>=.3 then
  scan=0;local name,index,underground=area()
  if candidate==name then stable+=.3 else candidate=name;stable=0 end
  if stable>=.6 then change(name,index,underground) end
  for i=#layers,1,-1 do if not layers[i].Group.Parent then table.remove(layers,i) end end
 end
 beat+=dt;if beat<Score.Tick then return end
 -- Skip missed ticks after a stall rather than emitting a burst of late notes.
 local ticks=math.floor(beat/Score.Tick);beat%=Score.Tick;step+=ticks
 if not current then return end
 for _,layer in ipairs(layers) do
  if layer.Active then
   for _,event in Score.Events(layer.Profile,step-1) do note(layer,event) end
  end
 end
end)
