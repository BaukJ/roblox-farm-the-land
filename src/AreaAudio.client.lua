-- A shared eight-note valley theme, re-arranged in every room and crossfaded at boundaries.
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
local theme={0,4,7,12,9,7,4,2}
local layers={};local current;local candidate;local stable=0;local step=0;local beat=0;local scan=0
local function area()
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart");if not root then return "Village",0,false end
 local map=workspace:FindFirstChild("MiningValley");local rooms=map and map:FindFirstChild("ExplorationRooms")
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
   layer.Fading=true;Tween:Create(layer.Group,TweenInfo.new(3),{Volume=0}):Play()
   task.delay(3.1,function() layer.Active=false;layer.Group:Destroy() end)
  end
 end
 local group=Instance.new("SoundGroup");group.Name="ValleyMusic_"..name;group.Volume=0;group.Parent=SoundService
 local reverb=Instance.new("ReverbSoundEffect");reverb.DecayTime=underground and 3 or 1.5;reverb.WetLevel=underground and -10 or -17;reverb.DryLevel=0;reverb.Parent=group
 local eq=Instance.new("EqualizerSoundEffect");eq.HighGain=underground and -14 or -5;eq.Parent=group
 current={Name=name,Index=index,Underground=underground,Group=group,Active=true};table.insert(layers,current)
 Tween:Create(group,TweenInfo.new(3),{Volume=.50}):Play()
 player:SetAttribute("LocalMusicArea",name)
end
local function note(layer,semitone,volume)
 local sound=Instance.new("Sound");sound.Name="ValleyThemeNote";sound.SoundId="rbxasset://sounds/volume_slider.ogg";sound.PlaybackSpeed=.65*2^(semitone/12);sound.Volume=volume;sound.SoundGroup=layer.Group;sound.Parent=layer.Group
 sound:Play();game:GetService("Debris"):AddItem(sound,6)
end
RunService.Heartbeat:Connect(function(dt)
 scan+=dt
 if scan>=.3 then
  scan=0;local name,index,underground=area()
  if candidate==name then stable+=.3 else candidate=name;stable=0 end
  if stable>=.6 then change(name,index,underground) end
  for i=#layers,1,-1 do if not layers[i].Group.Parent then table.remove(layers,i) end end
 end
 beat+=dt;if beat<.6 then return end;beat%=.6;step+=1
 if not current then return end
 local n=(step-1)%#theme+1
 for _,layer in ipairs(layers) do
  if layer.Active then
   -- Common melody and pulse; each room changes register, harmony and note spacing.
   local shift=({0,2,-3,5})[layer.Index%4+1]+(layer.Underground and -12 or 0)
   local melody=theme[(n+layer.Index-1)%#theme+1]
   if layer.Index%2==0 or n%2==1 then note(layer,melody+shift,.13) end
   if n==1 or n==5 then note(layer,(n==1 and 0 or 7)+shift-12,.08) end
  end
 end
end)
