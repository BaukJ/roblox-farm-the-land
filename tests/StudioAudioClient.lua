-- Client command bar during Play. Restores the local character position.
local p=game.Players.LocalPlayer;local soundService=game:GetService("SoundService");local Audio=require(game.ReplicatedStorage.Mining.Audio)
local assets={"rbxasset://sounds/volume_slider.ogg","rbxasset://sounds/action_jump_land.mp3","rbxasset://sounds/action_falling.ogg"}
local probes={}
for _,id in assets do local sound=Instance.new("Sound");sound.SoundId=id;sound.Volume=0;sound.Parent=soundService;sound:Play();table.insert(probes,sound) end
local deadline=os.clock()+3
repeat task.wait(.05);local ready=true;for _,sound in probes do if not sound.IsLoaded then ready=false end end until ready or os.clock()>deadline
for _,sound in probes do assert(sound.IsLoaded and sound.TimeLength>0,"Sound failed to load: "..sound.SoundId);sound:Destroy() end
local root=p.Character.HumanoidRootPart;local origin=root.CFrame
local ok,err=pcall(function()
 root.CFrame=CFrame.new(0,6,24);task.wait(1.3);assert(p:GetAttribute("LocalMusicArea")=="Village")
 local village=soundService:FindFirstChild("ValleyMusic_Village");assert(village and #village:GetChildren()>2)
 root.CFrame=CFrame.new(-60,0,-60);task.wait(1.3)
 assert(p:GetAttribute("LocalMusicArea")=="Willow Clay Quarry")
 local quarry=soundService:FindFirstChild("ValleyMusic_Willow Clay Quarry");assert(quarry and village.Parent and village.Volume<.42 and quarry.Volume>0 and quarry.Volume<.42,"Music did not crossfade")
 task.wait(3.5);assert(not village.Parent and quarry.Volume>.41)
 Audio.Play("CoinPickup");Audio.Play("MiningHit",root);Audio.Play("ChestPickup")
 local hum=Audio.Miner(root);hum.Volume=.1;hum:Play();task.wait(.3);assert(hum.IsLoaded and hum.IsPlaying and hum.Looped);hum:Destroy()
 local signs=game:GetService("CollectionService"):GetTagged("PlaceSign");assert(#signs>20)
 for _,sign in signs do for _,gui in sign:GetChildren() do if gui:IsA("SurfaceGui") then assert(gui.Caption.TextScaled and gui.Caption.TextSize>=64) end end end
 print("PASS CLIENT bundled sound assets, local effects/hum, area music and three-second crossfade, enlarged signs")
end)
root.CFrame=origin
assert(ok,err)
