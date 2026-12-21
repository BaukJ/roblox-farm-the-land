-- Resets this player's gameplay state; paid entitlements remain owned.
local Config=require(game.ReplicatedStorage.Mining.Config)
local Reset={}
function Reset.Respawn(player)
 local ok,message=pcall(player.LoadCharacterAsync,player)
 if not ok then warn("Reset character reload failed: "..tostring(message)) end
 local character=player.Character
 local root=character and character:WaitForChild("HumanoidRootPart",10)
 local humanoid=character and character:WaitForChild("Humanoid",10)
 if not root or not humanoid or humanoid.Health<=0 or character~=player.Character then return false end
 humanoid.Sit=false;humanoid.PlatformStand=false
 -- A failed avatar reload still returns an existing live rig, including seated rigs.
 if not ok then task.wait(.1) end
 local world=Config.FarmMode and workspace:FindFirstChild(Config.WorldName)
 local spawn=world and world:FindFirstChild(Config.OrbHome)
 root.Anchored=false;root.CFrame=spawn and (spawn.CFrame+Vector3.new(0,4,0)) or CFrame.new(0,4,110)
 root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
 humanoid.Health=humanoid.MaxHealth
 return true
end
local function clearFarmPurchases(player)
 for key in Config.FarmWateringCans do player:SetAttribute(key,0) end
 for key in Config.FarmClearingTools do player:SetAttribute(key,0) end
 for _,key in {"CandyCanes","SuperBoosts","SuperBoostUntil"} do player:SetAttribute(key,0) end
 if Config.Features.EnergyFudge then player:SetAttribute("EnergyFudge",0) end
 player:SetAttribute("JinglesMet",false)
 for _,key in {"Gems","SecondPouchRank","DoubleFrames","PendingEnergyDrinks","PendingTeleportCrystals",
  "GoldOfferFloor","SmallCoinChestOfferFloor","LargeCoinChestOfferFloor"} do
  player:SetAttribute(key,0)
 end
 for key in player:GetAttributes() do
  if key:match("^PendingPickaxe_") then player:SetAttribute(key,0) end
 end
 if player:GetAttribute("GemPouchOwned") then player:SetAttribute("SecondPouchOwned",false) end
 if player:GetAttribute("GemShelvesOwned") then player:SetAttribute("DoubleShelvesOwned",false) end
 player:SetAttribute("GemPouchOwned",false)
 player:SetAttribute("GemShelvesOwned",false)
end

function Reset.Execute(player)
 if Config.FarmMode and not require(script.Parent.FarmService).Reset(player) then return end
 player:SetAttribute("ProfileReady",false)
 require(script.Parent.QuestService).Cleanup(player)
 require(script.Parent.MinecartService).Cleanup(player)
 player:SetAttribute("MinecartPaused",false)
 player:SetAttribute("MinecartOwned",false);player:SetAttribute("PushingMinecart",false)
 for _,key in {"X","Y","Z","Yaw"} do player:SetAttribute("Minecart"..key,nil) end
 local cart=player:FindFirstChild("MinecartOres");if cart then for key in cart:GetAttributes() do cart:SetAttribute(key,nil) end end
 player:SetAttribute("Teleporting",false)
 for key in player:GetAttributes() do
  if string.sub(key,1,5)=="Quest" then player:SetAttribute(key,0) end
  if key:match("TipTriggered$") or key:match("TipSeen$") then player:SetAttribute(key,false) end
 end
 player:SetAttribute("ToolbeltSlots","");player:SetAttribute("ToolbeltSuppressed","")
 player:SetAttribute("AutoMineEnabled",false);player:SetAttribute("AutoRunEnabled",false)
 player:SetAttribute("ChecklistStep",1);player:SetAttribute("ChecklistCount",0);player:SetAttribute("ChecklistSold",0)
 player:SetAttribute("NovicePickaxeGranted",false)
 player:SetAttribute("SpannerUses",0);player:SetAttribute("TutorialStep",0);player:SetAttribute("TutorialSeenStep",-1)
 for _,tip in {"Bread","Deposit","Break","Daily","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse","RubbishBin"} do player:SetAttribute(tip.."TipTriggered",false);player:SetAttribute(tip.."TipSeen",false) end
 player:SetAttribute("DailyCalendarDay",-1);player:SetAttribute("DailyClaimDay",-1);player:SetAttribute("DailySeconds",0);player:SetAttribute("DailyStreak",0);player:SetAttribute("FirstPlaySeconds",0);player:SetAttribute("PendingBread",0)
 player:SetAttribute("DailyQuests","")
 player:SetAttribute("DailyReady",false);player:SetAttribute("DailyClaimed",false);player:SetAttribute("DailyStage",1)
 player:SetAttribute("BenchVisits",0);player:SetAttribute("EnergyChecklistStep",0);player:SetAttribute("EnergyTipTriggered",false);player:SetAttribute("EnergyTipSeen",false);player:SetAttribute("BreadUntil",0);player:SetAttribute("CakeUntil",0)
 require(script.Parent.MiningController).Stop(player)
 require(script.Parent.MinerConstruction).Cancel(player)
 player:SetAttribute("StudioFlying",false)
 require(script.Parent.PlayerPosition).Forget(player)
 require(script.Parent.BagItems).LoseCarried(player)
 if Config.FarmMode then clearFarmPurchases(player) end
 player.Placements:ClearAllChildren()
 for _,v in player.Warehouse:GetChildren() do v.Value=0 end
 player:SetAttribute("OreDropOffOwned",false)
 for id in pairs(Config.Upgrades) do player:SetAttribute(id,0) end
 player:SetAttribute("SurveyorCompass",0)
 if not Config.FarmMode then player:SetAttribute("SecondPouchRank",0) end
 for id in pairs(player.OwnedPickaxes:GetAttributes()) do player.OwnedPickaxes:SetAttribute(id,nil) end
 player.OwnedPickaxes:SetAttribute("Wooden",true)
 for id in pairs(player.Shortcuts:GetAttributes()) do player.Shortcuts:SetAttribute(id,nil) end
 player:SetAttribute("XP",0);player:SetAttribute("Level",1)
 player:SetAttribute("StarterGranted",true)
 if not Config.FarmMode then player.leaderstats.Cash.Value=5 end
 require(script.Parent.MiningService).Cleanup(player)
 local characterReady=Reset.Respawn(player)
 require(script.Parent.PlayerPosition).Forget(player)
 require(script.Parent.SprintService).Reset(player)
 require(script.Parent.ShopService).Give(player)
 if Config.FarmMode then require(script.Parent.DrinkTools).Sync(player) end
 require(script.Parent.HipBags).Update(player)
 -- Notify after every flag/character change; false→true ProfileReady can coalesce.
 player:SetAttribute("GameplayResetVersion",(player:GetAttribute("GameplayResetVersion") or 0)+1)
 player:SetAttribute("ProfileReady",true)
 require(script.Parent.QuestService).Bind(player)
 if Config.FarmMode then
  -- Recompute effective ownership from Roblox after removing Gem unlocks.
  task.spawn(require(script.Parent.SecondBagService).Sync,player)
  task.spawn(require(script.Parent.CommerceService).Sync,player)
 end
 task.spawn(function() require(script.Parent.ProfileStore).Save(player,false) end)
 return characterReady
end
return Reset
