-- Client-only sounds use bundled Roblox samples; no uploaded asset permissions needed.
local SoundService=game:GetService("SoundService")
local Audio={}
local samples={
 ChecklistComplete={"rbxasset://sounds/volume_slider.ogg",.4,1.65},
 Purchase={"rbxasset://sounds/volume_slider.ogg",.65,1.45},
 CaveSplash={"rbxasset://sounds/impact_water.mp3",.16,1.7},
 Teleport={"rbxasset://sounds/action_falling.ogg",.35,1.2},
 CoinPickup={"rbxasset://sounds/volume_slider.ogg",.45,1.8},
 ChestPickup={"rbxasset://sounds/volume_slider.ogg",.35,1.3},
 MiningHit={"rbxasset://sounds/action_jump_land.mp3",.5,.65},
 OreScatter={"rbxasset://sounds/action_jump_land.mp3",.18,1.65},
 SnowballThrow={"rbxasset://sounds/action_falling.ogg",.42,1.7},
 SnowballSplat={"rbxasset://sounds/impact_water.mp3",.5,1.45},
 ElfStartle={"rbxasset://sounds/ouch.ogg",.45,1.65},
}
function Audio.Play(cue,parent)
 local d=samples[cue];if not d then return end
 local sound=Instance.new("Sound");sound.Name=cue;sound.SoundId=d[1];sound.Volume=d[2];sound.PlaybackSpeed=d[3];sound.RollOffMaxDistance=40;sound.Parent=parent or SoundService;sound:Play();game:GetService("Debris"):AddItem(sound,4);return sound
end
function Audio.Miner(parent)
 local sound=Instance.new("Sound");sound.Name="MinerHum";sound.SoundId="rbxasset://sounds/action_falling.ogg";sound.Looped=true;sound.PlaybackSpeed=.7;sound.Volume=0;sound.RollOffMode=Enum.RollOffMode.InverseTapered;sound.RollOffMinDistance=4;sound.RollOffMaxDistance=30;sound.Parent=parent
 local eq=Instance.new("EqualizerSoundEffect");eq.LowGain=4;eq.MidGain=-2;eq.HighGain=-12;eq.Parent=sound
 return sound
end
return Audio
