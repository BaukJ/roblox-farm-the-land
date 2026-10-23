-- Client-only rendering test: only the local player's placement folder is observed.
local p=game.Players.LocalPlayer;local C=require(game.ReplicatedStorage.Mining.Config)
assert(not p.Placements:FindFirstChild("Clay_1"),"Use an empty local Clay pad for this check")
local fake=Instance.new("Folder");fake.Name="OtherPlayersPlacementsTest";fake.Parent=workspace
local other=Instance.new("Folder");other.Name="Clay_2";other:SetAttribute("Build","H1|E1|B1|F1");other.Parent=fake
local record=Instance.new("Folder");record.Name="Clay_1";record:SetAttribute("Build","H1|E1|B1|F1");record:SetAttribute("Stored",0);record:SetAttribute("HeadDurability",C.Heads.H1.Durability);record.Parent=p.Placements
local ok,err=pcall(function()
 task.wait(.4);local visuals=workspace.MyMinerVisuals
 assert(visuals:FindFirstChild("Clay_1") and not visuals:FindFirstChild("Clay_2"),"Non-local placement rendered")
 local hum=visuals.Clay_1:FindFirstChild("MinerHum",true);assert(hum and hum.IsPlaying and hum.Volume>.05)
 record:SetAttribute("Stored",C.Baskets.B1.Capacity);task.wait(1)
 assert(not hum.IsPlaying and hum.Volume<.005,"Full miner kept humming")
 record:SetAttribute("Stored",0);record:SetAttribute("HeadDurability",0);task.wait(.2);assert(not hum.IsPlaying)
 record:Destroy();task.wait(.1);assert(not visuals:FindFirstChild("Clay_1"))
 print("PASS CLIENT only local placements rendered, active hum, full/broken hum stop and removal cleanup")
end)
if record.Parent then record:Destroy() end;fake:Destroy();assert(ok,err)
