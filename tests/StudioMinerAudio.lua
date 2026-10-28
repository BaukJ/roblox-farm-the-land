-- CLIENT command bar in disposable Studio Play. Local-only placement fixtures; no server requests or grants.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer;assert(p and p.Character)
local C=require(game.ReplicatedStorage.Mining.Config)
local root=p.Character.HumanoidRootPart;local saved,anchored=root.CFrame,root.Anchored
local fixtures={}
local ok,err=xpcall(function()
 local pad=workspace.MiningValley.MinerSpots.MudTest_1
 assert(not p.Placements:FindFirstChild(pad.Name),"Use a preview without an owned miner at the mud test pad")
 local rec=Instance.new("Folder");rec.Name=pad.Name;rec:SetAttribute("Build","H1|E1|B1|F2");rec:SetAttribute("HeadDurability",C.Heads.H1.Durability);rec:SetAttribute("Stored",0);rec.Parent=p.Placements;table.insert(fixtures,rec)
 root.Anchored=true;root.CFrame=pad.CFrame*CFrame.new(0,3,8);task.wait(1)
 local model=workspace.MyMinerVisuals:FindFirstChild(pad.Name);assert(model,"Owner-local miner model missing")
 local sound=model:FindFirstChild("MinerHum",true);assert(sound and sound.IsLoaded and sound.IsPlaying and sound.Volume>.4,"Working miner sound must load and play nearby")
 assert(sound.RollOffMaxDistance==30 and sound.RollOffMinDistance==4)
 local drills=0;for _,part in model:GetChildren() do if part.Name=="Diamond pilot tip" then drills+=1 end end;assert(drills==2,"Twin frame must display two heads")
 rec:SetAttribute("Stored",C.Baskets.B1.Capacity);task.wait(1)
 assert(not sound.IsPlaying and sound.Volume<.005 and not model:FindFirstChild("Rock dust",true).Enabled,"Full miner must stop sound and dust")
 rec:SetAttribute("Stored",0);rec:SetAttribute("HeadDurability",0);task.wait(.2)
 assert(not sound.IsPlaying and model:GetAttribute("WearStage")==3,"Broken miner must stay silent")
 rec:SetAttribute("HeadDurability",C.Heads.H1.Durability);root.CFrame=pad.CFrame*CFrame.new(0,3,65);task.wait(1)
 assert(not sound.IsPlaying,"Distant miner must be silent")
 root.CFrame=pad.CFrame*CFrame.new(0,3,8);task.wait(1);assert(sound.IsPlaying,"Nearby working sound must resume")
 rec:Destroy();task.wait(.2);assert(not workspace.MyMinerVisuals:FindFirstChild(pad.Name),"Removed miner must clean up model/audio")
 local bay=workspace.MiningValley.MinerSpots.WorkshopRepair_1
 assert(not p.Placements:FindFirstChild(bay.Name),"Use an empty repair bay")
 local idle=Instance.new("Folder");idle.Name=bay.Name;idle:SetAttribute("Build","H1|E1|B1|F1");idle:SetAttribute("HeadDurability",C.Heads.H1.Durability);idle:SetAttribute("Stored",0);idle.Parent=p.Placements;table.insert(fixtures,idle)
 root.CFrame=bay.CFrame*CFrame.new(0,3,5);task.wait(.3)
 local idleSound=workspace.MyMinerVisuals[bay.Name]:FindFirstChild("MinerHum",true);assert(not idleSound.IsPlaying and idleSound.Volume==0,"Repair-only bay must stay silent")
 print("PASS NATIVE MINER AUDIO: loaded/playing nearby, twin geometry, full/broken/distant/repair-bay silence, resume and cleanup")
end,debug.traceback)
for _,rec in fixtures do rec:Destroy() end
root.CFrame=saved;root.Anchored=anchored
assert(ok,err)
