-- Client-only sounds use bundled Roblox samples; no uploaded asset permissions needed.
local SoundService=game:GetService("SoundService")
local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Audio={}
local samples={
 ChecklistComplete={"rbxasset://sounds/volume_slider.ogg",.4,1.65},
 Purchase={"rbxasset://sounds/volume_slider.ogg",.65,1.45},
 CaveSplash={"rbxasset://sounds/impact_water.mp3",.16,1.7},
 -- Short, filtered layers keep these cues distinct from splashes and footsteps.
 Sip={"rbxasset://sounds/action_swim.mp3",.32,1.8,.20,{1,3,-3}},
 Swallow={"rbxasset://sounds/impact_water.mp3",.21,1.2,.29,{1,-1,-10}},
 Bite={"rbxasset://sounds/action_footsteps_plastic.mp3",.32,1.35,.16,{-5,4,-4}},
 Chew={"rbxasset://sounds/action_jump_land.mp3",.24,1.6,.16,{-5,0,-10}},
 Teleport={"rbxasset://sounds/action_falling.ogg",.48,1.15,.95,{0,1,-4}},
 TeleportArrive={"rbxasset://sounds/action_falling.ogg",.38,1.65,.55,{-4,1,0}},
 PortalChime={"rbxasset://sounds/volume_slider.ogg",.24,1.55,.8,{-9,1,3}},
 CoinPickup={"rbxasset://sounds/volume_slider.ogg",.45,1.8},
 ChestPickup={"rbxasset://sounds/volume_slider.ogg",.35,1.3},
 MiningHit={"rbxasset://sounds/action_jump_land.mp3",.5,.65},
 OreScatter={"rbxasset://sounds/action_jump_land.mp3",.18,1.65},
 FarmPlant={"rbxasset://sounds/action_jump_land.mp3",.28,.93,.24,{2,-2,-9}},
 FarmPour={"rbxasset://sounds/action_swim.mp3",.36,1.55,.66,{-4,1,3}},
 FarmCut={"rbxasset://sounds/action_footsteps_plastic.mp3",.24,1.7,.22,{0,2,-6}},
	FarmSwing={"rbxasset://sounds/action_falling.ogg",.78,1.9,.34,{-2,1,2}},
 FarmFruitFall={"rbxasset://sounds/action_jump_land.mp3",.28,1.25,.25,{2,-2,-5}},
 SnowballThrow={"rbxasset://sounds/action_falling.ogg",.42,1.7},
 SnowballSplat={"rbxasset://sounds/impact_water.mp3",.5,1.45},
 ElfStartle={"rbxasset://sounds/ouch.ogg",.45,1.65},
 -- Recorded foley from Roblox's Pro Sound Effects library (free for every experience).
 Gulp={"rbxassetid://9114171957",.75,1.05,1.35},
 BreadChew={"rbxassetid://9113138343",.7,.92,1.25,{2,0,-5}},
}
function Audio.Play(cue,parent)
 local d=samples[cue];if not d then return end
 local sound=Instance.new("Sound")
 sound.Name=cue;sound.SoundId=d[1];sound.Volume=d[2];sound.PlaybackSpeed=d[3]
 sound.RollOffMaxDistance=40;sound.Parent=parent or SoundService
 if d[5] then
  local eq=Instance.new("EqualizerSoundEffect")
  eq.LowGain,eq.MidGain,eq.HighGain=table.unpack(d[5]);eq.Parent=sound
 end
 sound:Play()
 local duration=d[4]
 if duration then
  task.delay(duration-.08,function()
   if sound.Parent then TweenService:Create(sound,TweenInfo.new(.08),{Volume=0}):Play() end
  end)
 end
 Debris:AddItem(sound,duration or 4)
 return sound
end
function Audio.Miner(parent)
 local sound=Instance.new("Sound");sound.Name="MinerHum";sound.SoundId="rbxasset://sounds/action_falling.ogg";sound.Looped=true;sound.PlaybackSpeed=.7;sound.Volume=0;sound.RollOffMode=Enum.RollOffMode.InverseTapered;sound.RollOffMinDistance=4;sound.RollOffMaxDistance=30;sound.Parent=parent
 local eq=Instance.new("EqualizerSoundEffect");eq.LowGain=4;eq.MidGain=-2;eq.HighGain=-12;eq.Parent=sound
 return sound
end
return Audio
