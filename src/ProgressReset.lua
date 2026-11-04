-- Resets this player's gameplay state; paid entitlements remain owned.
local Config=require(game.ReplicatedStorage.Mining.Config)
local Reset={}
function Reset.Execute(player)
 player:SetAttribute("ProfileReady",false)
 require(script.Parent.QuestService).Cleanup(player)
 require(script.Parent.MinecartService).Cleanup(player)
 player:SetAttribute("MinecartPaused",false)
 player:SetAttribute("MinecartOwned",false);player:SetAttribute("PushingMinecart",false)
 for _,key in {"X","Y","Z","Yaw"} do player:SetAttribute("Minecart"..key,nil) end
 local cart=player:FindFirstChild("MinecartOres");if cart then for key in cart:GetAttributes() do cart:SetAttribute(key,nil) end end
 player:SetAttribute("Teleporting",false)
 -- A generation counter survives replication coalescing of false/true flags.
 player:SetAttribute("GameplayResetVersion",(player:GetAttribute("GameplayResetVersion") or 0)+1)
 for key in player:GetAttributes() do
  if string.sub(key,1,5)=="Quest" then player:SetAttribute(key,0) end
 end
 player:SetAttribute("ToolbeltSlots","");player:SetAttribute("ToolbeltSuppressed","")
 player:SetAttribute("AutoMineEnabled",false);player:SetAttribute("AutoRunEnabled",false)
 player:SetAttribute("ChecklistStep",1);player:SetAttribute("ChecklistCount",0);player:SetAttribute("ChecklistSold",0)
 player:SetAttribute("SpannerUses",0);player:SetAttribute("TutorialStep",0);player:SetAttribute("TutorialSeenStep",-1)
 for _,tip in {"Bread","Deposit","Break","Daily","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse","RubbishBin"} do player:SetAttribute(tip.."TipTriggered",false);player:SetAttribute(tip.."TipSeen",false) end
 player:SetAttribute("DailyCalendarDay",-1);player:SetAttribute("DailyClaimDay",-1);player:SetAttribute("DailySeconds",0);player:SetAttribute("DailyStreak",0);player:SetAttribute("FirstPlaySeconds",0);player:SetAttribute("PendingBread",0)
 player:SetAttribute("DailyQuests","")
 player:SetAttribute("DailyReady",false);player:SetAttribute("DailyClaimed",false);player:SetAttribute("DailyStage",1)
 player:SetAttribute("BenchVisits",0);player:SetAttribute("EnergyChecklistStep",0);player:SetAttribute("EnergyTipTriggered",false);player:SetAttribute("EnergyTipSeen",false);player:SetAttribute("BreadUntil",0)
 require(script.Parent.MiningController).Stop(player)
 require(script.Parent.MinerConstruction).Cancel(player)
 player:SetAttribute("StudioFlying",false)
 require(script.Parent.PlayerPosition).Forget(player)
 require(script.Parent.BagItems).LoseCarried(player)
 player.Placements:ClearAllChildren()
 for _,v in player.Warehouse:GetChildren() do v.Value=0 end
 player:SetAttribute("OreDropOffOwned",false)
 for id in pairs(Config.Upgrades) do player:SetAttribute(id,0) end
 player:SetAttribute("SecondPouchRank",0)
 for id in pairs(player.OwnedPickaxes:GetAttributes()) do player.OwnedPickaxes:SetAttribute(id,nil) end
 player.OwnedPickaxes:SetAttribute("Wooden",true)
 for id in pairs(player.Shortcuts:GetAttributes()) do player.Shortcuts:SetAttribute(id,nil) end
 player:SetAttribute("XP",0);player:SetAttribute("Level",1)
 player:SetAttribute("StarterGranted",true);player.leaderstats.Cash.Value=5
 require(script.Parent.MiningService).Cleanup(player)
 require(script.Parent.SprintService).Reset(player)
 require(script.Parent.ShopService).Give(player)
 require(script.Parent.HipBags).Update(player)
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if root then root.CFrame=CFrame.new(0,4,110);root.AssemblyLinearVelocity=Vector3.zero end
 player:SetAttribute("ProfileReady",true)
 require(script.Parent.QuestService).Bind(player)
 task.spawn(function() require(script.Parent.ProfileStore).Save(player,false) end)
end
return Reset
