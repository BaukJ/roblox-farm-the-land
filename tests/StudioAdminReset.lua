-- Server command bar, Studio only. Restores captured preview state after assertions.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
local p=game.Players:GetPlayers()[1];local s=game.ServerScriptService
local codec=require(s.ProfileCodec);local debugTools=require(s.DebugService)
assert(not require(s.ProfileStore).IsDurable(p),'Use a disposable no-save Studio preview, never a durable profile')
local before=codec.Capture(p);local paid=p:GetAttribute("SecondBagLevel")
local originalCharacter=p.Character;local originalFrame=originalCharacter.HumanoidRootPart.CFrame
local oldReview=game.ReplicatedStorage.Mining:FindFirstChild('StudioAdminResetReview');if oldReview then oldReview:Destroy() end
local review=Instance.new('RemoteEvent');review.Name='StudioAdminResetReview';review.Parent=game.ReplicatedStorage.Mining
local clientPassed,clientMessage
local connection=review.OnServerEvent:Connect(function(sender,success,message)if sender==p then clientPassed=success==true;clientMessage=tostring(message) end end)
local ok,err=pcall(function()
 p.leaderstats.Cash.Value=10000;p.Warehouse.Clay.Value=45;p.Inventory.Clay.Value=12
 p:SetAttribute("TutorialStep",2);p:SetAttribute("TutorialSeenStep",2)
 for _,tip in {'Energy','Bread','Deposit','Break','Daily','Workshop','MinerBuilt','MinerPlaced','MinerCare','Spanner','Pedlar','Warehouse','Temple','Bag','Leaderboard','Crown','Minecart','BenchBrowse','RubbishBin','FutureFeature'} do p:SetAttribute(tip..'TipSeen',true);p:SetAttribute(tip..'TipTriggered',true) end
 originalCharacter.HumanoidRootPart.CFrame=CFrame.new(-80,0,-70)
 p:SetAttribute("XP",900);p:SetAttribute("Run",3);p.Shortcuts:SetAttribute("QuarryLink",true)
 require(s.BagItems).Pickaxe(p,"Copper")
 assert(debugTools.Execute(p,"ResetConfirm"):find("expired"))
 assert(p.leaderstats.Cash.Value==10000)
 debugTools.Execute(p,"ResetProgress");debugTools.Execute(p,"ResetConfirm")
 assert(p:GetAttribute("ProfileReady") and p:GetAttribute("XP")==0 and p.leaderstats.Cash.Value==5)
 assert(p.Character~=originalCharacter,'Reset must replace the old character')
 assert((p.Character.HumanoidRootPart.Position-Vector3.new(0,4,110)).Magnitude<6,'Reset left the character away from the village spawn')
 assert(p.Character.Humanoid.Health==p.Character.Humanoid.MaxHealth and not p.Character.Humanoid.Sit,'Reset left a damaged/seated character')
 for key,value in p:GetAttributes() do if key:match('TipSeen$') or key:match('TipTriggered$') then assert(value==false,'Reset retained tutorial '..key) end end
 assert(p:GetAttribute("TutorialStep")==0 and p:GetAttribute("TutorialSeenStep")==-1,"Reset restarts welcome")
 assert(p:GetAttribute("Run")==0 and p:GetAttribute("SecondBagLevel")==paid)
 assert(#p.Pickaxes:GetChildren()==0 and #p.Miners:GetChildren()==0 and #p.Placements:GetChildren()==0)
 assert(p.Warehouse.Clay.Value==0 and p.Inventory.Clay.Value==0 and not p.Shortcuts:GetAttribute("QuarryLink"))
 assert(p:GetAttribute("Energy")==require(game.ReplicatedStorage.Mining.Progression).MaxEnergy(p),'Reset must refill the current crown-adjusted maximum')
 assert(debugTools.Execute(p,"ResetConfirm"):find("expired"),'Confirmation must be single-use')
 review:SetAttribute('Ready',true)
 local deadline=os.clock()+90
 repeat task.wait(.1) until clientPassed~=nil or os.clock()>deadline
 assert(clientPassed,clientMessage or 'Run StudioAdminResetClient during the server test pause')
end)
connection:Disconnect();review:Destroy()
require(s.BagItems).LoseCarried(p);p.Placements:ClearAllChildren()
assert(codec.Apply(p,before));require(s.ShopService).Give(p);require(s.SprintService).Reset(p,before.Energy,before.EnergyExhausted)
p.Character.HumanoidRootPart.CFrame=originalFrame
assert(ok,err);print("PASS admin reset: new character/village spawn/full health-energy, all tutorial flags, client welcome/bags/menu clear, protected balances and preview restored")
