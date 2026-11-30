local sequence=0
local function node(kind)
 local object={children={},attributes={},ClassName=kind}
 function object:Destroy()
  if self.Parent then local i=table.find(self.Parent.children,self);if i then table.remove(self.Parent.children,i) end end
  rawset(self,"Parent",nil);self.Destroyed=true
 end
 function object:GetChildren() return self.children end
 function object:FindFirstChild(name) for _,child in self.children do if child.Name==name then return child end end end
 function object:GetAttribute(id) return self.attributes[id] end
 function object:SetAttribute(id,value) self.attributes[id]=value end
 function object:GetAttributes() return table.clone(self.attributes) end
 function object:ClearAllChildren() for _,child in self.children do child.Parent=nil end;self.children={} end
 function object:IsA(k) return k==self.ClassName end
 return setmetatable(object,{__newindex=function(self,key,value)
  rawset(self,key,value)
  if key=="Parent" and value then table.insert(value.children,self) end
 end})
end
local Instance={new=node}
local Http={GenerateGUID=function() sequence+=1;return "test-"..sequence end}
local savedPositions={}
local Positions={Capture=function(p)return savedPositions[p]end,Load=function(p,value)savedPositions[p]=value end}
local Sprint={Balance=function(p)return p:GetAttribute("Energy"),p:GetAttribute("EnergyExhausted")==true end}
local game={GetService=function() return Http end}
local function player()
 local p=node("Player")
 for _,name in {"Inventory","Warehouse","Pickaxes","Miners","Placements","Shortcuts","OwnedPickaxes"} do p[name]=node("Folder");p[name].Name=name;p[name].Parent=p end
 p.leaderstats={Cash={Value=0}}
 for id in pairs(Config.Ores) do p.Inventory[id]={Value=0};p.Warehouse[id]={Value=0} end
 return p
end
local function run(Codec,Items)
 do
  local p=player();p:SetAttribute("AdventYear",2026);p:SetAttribute("AdventClaims",16777221)
  local again=player();assert(Codec.Apply(again,Codec.Capture(p)))
  assert(again:GetAttribute("AdventYear")==2026 and again:GetAttribute("AdventClaims")==16777221,"Advent claims must survive rejoin")
  assert(Codec.Apply(again,{Version=2,AdventYear=-1,AdventClaims=33554432}))
  assert(again:GetAttribute("AdventYear")==0 and again:GetAttribute("AdventClaims")==0,"Invalid advent claims must normalize")
 end
 do
  local p=player()
  assert(Codec.Apply(p,{Version=2,ChecklistStep=0,EnergyChecklistStep=5,TutorialStep=3,TutorialSeenStep=3}))
  local again=player()
  assert(Codec.Apply(again,Codec.Capture(p)))
  assert(again:GetAttribute("ChecklistStep")==0 and again:GetAttribute("EnergyChecklistStep")==5 and again:GetAttribute("TutorialSeenStep")==3,"Admin tutorial closure must survive a save round trip")
 end
 for _,case in {{9,17,9,17,0},{10,12,9,25,12},{13,4,9,29,25},{14,3,9,50,28},{16,17,16,17,0},{17,12,16,25,12},{18,4,16,29,25},{21,3,16,50,28}} do
  local p=player()
  assert(Codec.Apply(p,{Version=2,ChecklistOrderVersion=1,ChecklistStep=case[1],ChecklistCount=case[2]}))
  assert(p:GetAttribute("ChecklistStep")==case[3] and p:GetAttribute("ChecklistCount")==case[4] and p:GetAttribute("ChecklistSold")==case[5])
  local again=player();assert(Codec.Apply(again,Codec.Capture(p)))
  assert(again:GetAttribute("ChecklistStep")==case[3] and again:GetAttribute("ChecklistCount")==case[4] and again:GetAttribute("ChecklistSold")==case[5])
 end
 for _,oldStep in {6,7,8} do
  local old=player();assert(Codec.Apply(old,{Version=2,ChecklistOrderVersion=2,ChecklistStep=oldStep,ChecklistCount=3,ChecklistSold=2}))
  assert(old:GetAttribute("ChecklistStep")==6 and old:GetAttribute("ChecklistCount")==0 and old:GetAttribute("ChecklistSold")==0,"Old early step "..oldStep.." resumes at Sell25 in the reordered route (step="..tostring(old:GetAttribute("ChecklistStep"))..", count="..tostring(old:GetAttribute("ChecklistCount"))..", sold="..tostring(old:GetAttribute("ChecklistSold"))..")")
  assert(Codec.Capture(old).ChecklistOrderVersion==3,"New saves identify the reordered checklist")
 end
 for _, case in {{10,0},{11,0},{12,7}} do
  local p=player()
  assert(Codec.Apply(p,{Version=2,ChecklistStep=case[1],ChecklistCount=case[2]}))
  assert(p:GetAttribute("ChecklistStep")==9 and p:GetAttribute("ChecklistCount")==25 and p:GetAttribute("ChecklistSold")==case[2])
  p:SetAttribute("EnergyChecklistStep",3)
  local again=player()
  assert(Codec.Apply(again,Codec.Capture(p)))
  assert(again:GetAttribute("ChecklistStep")==9 and again:GetAttribute("ChecklistCount")==25 and again:GetAttribute("ChecklistSold")==case[2])
  assert(again:GetAttribute("EnergyChecklistStep")==3)
 end
 do
  local p=player();assert(Codec.Apply(p,nil));assert(p:GetAttribute("OnboardingAnalyticsStep")==0,"New profile must enter tracking cohort")
  p:SetAttribute("OnboardingAnalyticsStep",3);local again=player();assert(Codec.Apply(again,Codec.Capture(p)));assert(again:GetAttribute("OnboardingAnalyticsStep")==3,"Analytics milestone lost on rejoin")
  assert(Codec.Apply(again,{Version=2}));assert(again:GetAttribute("OnboardingAnalyticsStep")==-1,"Legacy profile fabricated tutorial analytics")
  for _,bad in {-1,5,1.5,"3"} do assert(Codec.Apply(again,{Version=2,OnboardingAnalyticsStep=bad}));assert(again:GetAttribute("OnboardingAnalyticsStep")==-1) end
 end

 do local p=player();p:SetAttribute("RubbishBinTipTriggered",true);p:SetAttribute("RubbishBinTipSeen",true);local again=player();assert(Codec.Apply(again,Codec.Capture(p)));assert(again:GetAttribute("RubbishBinTipTriggered") and again:GetAttribute("RubbishBinTipSeen"),"Bin tutorial state lost on rejoin") end
 do local p=player();p:SetAttribute("SpiderLegs",47);local again=player();assert(Codec.Apply(again,Codec.Capture(p)));assert(again:GetAttribute("SpiderLegs")==47,"Spider legs survive actual codec");assert(Codec.Apply(again,{Version=2,SpiderLegs=-1}));assert(again:GetAttribute("SpiderLegs")==0) end
 do
  local p=player()
  assert(Codec.Apply(p,{Version=2,Upgrades={SurveyorCompass=1}}))
  local saved=Codec.Capture(p)
  assert(saved.Upgrades.SurveyorCompass==1,"Retired compass ownership must survive saves")
  assert(Codec.Apply(p,{Version=2}))
  assert(Codec.Capture(p).Upgrades.SurveyorCompass==nil,"Unowned compass must stay unowned")
 end
 do
  local p=player();p:SetAttribute("Snowballs",47);p:SetAttribute("ToolbeltSlots","Snowballs,,,,,,,,,")
  local again=player();assert(Codec.Apply(again,Codec.Capture(p)))
  -- Games without SavedToolbelt keep their shortcuts elsewhere, so the profile must not restore them.
  assert(again:GetAttribute("Snowballs")==47 and again:GetAttribute("ToolbeltSlots")==(Config.Features.SavedToolbelt and p:GetAttribute("ToolbeltSlots") or nil))
  assert(Codec.Apply(again,{Version=2}) and again:GetAttribute("Snowballs")==0)
 end
 do
  local p=player();local cargo=node("Folder");cargo.Name="MinecartOres";cargo.Parent=p;cargo:SetAttribute("Bauxite",42);cargo:SetAttribute("Mud",58)
  p:SetAttribute("MinecartOwned",true);p:SetAttribute("MinecartX",0);p:SetAttribute("MinecartY",0);p:SetAttribute("MinecartZ",100);p:SetAttribute("MinecartYaw",1.25);p:SetAttribute("PushingMinecart",true)
  local again=player();assert(Codec.Apply(again,Codec.Capture(p)))
  assert(again:GetAttribute("MinecartOwned") and again:GetAttribute("MinecartX")==0 and again:GetAttribute("MinecartYaw")==1.25)
  assert(again:FindFirstChild("MinecartOres"):GetAttribute("Bauxite")==42 and again:FindFirstChild("MinecartOres"):GetAttribute("Mud")==58)
  assert(not again:GetAttribute("PushingMinecart"),"Rejoin must not remain attached to a cart")
  local old=player();assert(Codec.Apply(old,{Version=2}));assert(not old:GetAttribute("MinecartOwned"))
  local overflow=player();assert(Codec.Apply(overflow,{Version=2,Minecart={Owned=true,Ores={Clay=120}}}));assert(overflow:FindFirstChild("MinecartOres"):GetAttribute("Clay")==120,"Never discard saved cargo overflow")
 end
 do
  local p=player();local quests=QuestRules.Generate(7,1000,8);quests.Rows[1].Progress=1;quests.Rows[2].Claimed=true;p:SetAttribute("DailyQuests",QuestRules.Encode(quests))
  local again=player();assert(Codec.Apply(again,Codec.Capture(p)));assert(again:GetAttribute("DailyQuests")==p:GetAttribute("DailyQuests"),"Quest goals/progress/claims survive the actual profile codec")
  assert(Codec.Apply(again,{Version=2,DailyQuests="bad"}));assert(again:GetAttribute("DailyQuests")=="","Invalid quest state discarded safely")
 end
 do
  local p=player();p:SetAttribute("XP",Progression.XPForLevel(100));p:SetAttribute("SpannerUses",17);p:SetAttribute("DoubleFrames",3)
  local item=Items.Miner(p,"H1|E1|B1|F2","paid-miner",31,{Head=1600,Engine=900,Basket=600,Frame=0})
  local installed=node("Folder");installed.Name="Clay_1";installed:SetAttribute("Build","H1|E1|B1|F2");installed:SetAttribute("HeadDurability",28);installed:SetAttribute("PaidHead",1400);installed:SetAttribute("PaidEngine",800);installed:SetAttribute("PaidBasket",500);installed:SetAttribute("PaidFrame",0);installed.Parent=p.Placements
  local again=player();assert(Codec.Apply(again,Codec.Capture(p)))
  assert(again:GetAttribute("SpannerUses")==17 and again:GetAttribute("DoubleFrames")==3)
  local bagMiner=again.Miners:FindFirstChild("paid-miner");local placed=again.Placements:FindFirstChild("Clay_1")
  assert(bagMiner:GetAttribute("HeadDurability")==31 and Rules.Resale(bagMiner)==310 and Rules.Resale(placed)==270,"Historical payments and wear must survive rejoin")
  local old=player();assert(Codec.Apply(old,{Version=2,Miners={old={Build="H1|E1|B1|F1",HeadDurability=11}}}))
  assert(old.Miners:FindFirstChild("old"):GetAttribute("PaidFrame")==0 and Rules.Resale(old.Miners:FindFirstChild("old"))==250,"Legacy free frame cannot create resale value")
  local veteran=player();assert(Codec.Apply(veteran,{Version=2,Miners={late={Build="H20|E1|B1|F1"}}}))
  assert(veteran:GetAttribute("XP")==Progression.LegacyXPForLevel(100),"XP-less saves keep their historical inferred XP")
  print("PASS saved spanner charges, paid frame credits, bag/installed payments and legacy resale migration")
 end

 for _,energy in {0,1.99,47.375,100,1000,10100} do
  local p=player();p:SetAttribute("Energy",energy);p:SetAttribute("EnergyExhausted",energy<20)
  local again=player();assert(Codec.Apply(again,Codec.Capture(p)))
  assert(again:GetAttribute("Energy")==energy and again:GetAttribute("EnergyExhausted")== (energy<20),"Rejoining must retain exact energy, including empty and admin bonus balances")
 end
 for _,invalid in {-1,math.huge,0/0,"50"} do
  local p=player();assert(Codec.Apply(p,{Version=2,Energy=invalid,Upgrades={Endurance=4}}))
  assert(p:GetAttribute("Energy")==Progression.MaxEnergy(p),"Invalid energy must use the loaded maximum")
 end
 local legacy=player();assert(Codec.Apply(legacy,{Version=2,Upgrades={Endurance=4}}));assert(legacy:GetAttribute("Energy")==280,"Legacy saves start with full upgraded energy")
 print("PASS exact energy/exhaustion rejoin, legacy defaults and invalid-data guards")
 for oldRank=0,5 do
  local old=player();assert(Codec.Apply(old,{Version=2,XP=0,Cash=123,Upgrades={MiningSpeed=oldRank}}))
  local rank=old:GetAttribute("MiningSpeed")
  assert(1+Progression.MiningSpeedBonus(rank)/100>=1.2^oldRank-1e-9 and old:GetAttribute("XP")==0,"Legacy mining speed reduced or XP changed")
  local saved=Codec.Capture(old);local again=player();assert(Codec.Apply(again,saved))
  assert(saved.MiningSpeedVersion==1 and again:GetAttribute("MiningSpeed")==rank and again.leaderstats.Cash.Value==123,"Speed migration repeated or altered cash")
 end
 for rank=0,Config.Upgrades.MiningSpeed.MaxLevel do
  local p=player();p:SetAttribute("MiningSpeed",rank)
  local again=player();assert(Codec.Apply(again,Codec.Capture(p)))
  assert(again:GetAttribute("MiningSpeed")==rank,"New mining speed rank lost on rejoin")
 end
 print("PASS mining speed legacy preservation and every new rank rejoin")
 local noXP=player();assert(Codec.Apply(noXP,{Version=2,Cash=0,Upgrades={MiningSpeed=5}}))
 assert(noXP:GetAttribute("XP")==0,"Previously hidden speed ranks must not fabricate legacy XP")
 for oldRank=0,10 do
  local old=player();assert(Codec.Apply(old,{Version=2,XP=0,Cash=0,Upgrades={Recovery=oldRank,Run=oldRank}}))
  assert(old:GetAttribute("Recovery")==oldRank*2 and math.abs(Progression.Recovery(old)-Config.Energy.Regen*(1+oldRank)^1.5)<1e-8,"Legacy recovery rate changed")
  assert(old:GetAttribute("Run")==oldRank,"Other owned temple ranks changed")
  local saved=Codec.Capture(old);local again=player();assert(Codec.Apply(again,saved))
  assert(saved.TempleUpgradeVersion==1 and again:GetAttribute("Recovery")==oldRank*2,"Recovery migration repeated on rejoin")
 end
 print("PASS recovery rank migration preserves all legacy rates and runs once")
 for oldRank=0,20 do
  local old=player();assert(Codec.Apply(old,{Version=2,XP=0,Cash=123,Upgrades={Endurance=oldRank}}))
  local rank=old:GetAttribute("Endurance")
  local increase=Progression.BaseEnergy(old)-(100+45*oldRank)
  assert(increase>=0 and increase<20 and old:GetAttribute("XP")==0,"Legacy endurance capacity or XP changed incorrectly")
  local saved=Codec.Capture(old);local again=player();assert(Codec.Apply(again,saved))
  assert(saved.EnduranceVersion==1 and again:GetAttribute("Endurance")==rank and again.leaderstats.Cash.Value==123,"Endurance migration repeated or altered cash")
 end
 print("PASS endurance migration preserves capacity and runs once")
 local offers=player();offers:SetAttribute("SmallCoinChestOfferFloor",1234);offers:SetAttribute("LargeCoinChestOfferFloor",5678)
 offers:SetAttribute("Gems",135);offers:SetAttribute("GemPouchOwned",true);offers:SetAttribute("GemShelvesOwned",true)
 local offersAgain=player();assert(Codec.Apply(offersAgain,{Version=2,Gems=135}))
 assert(offersAgain:GetAttribute("Gems")==(Config.Features.LegacyGems and 1350 or 135),"Old Gem balances convert once, and only in games that had them")
 assert(Codec.Apply(offersAgain,Codec.Capture(offers)))
 assert(offersAgain:GetAttribute("SmallCoinChestOfferFloor")==1234 and offersAgain:GetAttribute("LargeCoinChestOfferFloor")==5678,"Paid shop offer floors must survive rejoin")
 assert(offersAgain:GetAttribute("Gems")==135 and offersAgain:GetAttribute("SecondPouchOwned") and offersAgain:GetAttribute("DoubleShelvesOwned"),"Wallet and gem upgrades survive rejoin")
 local legacy={Version=2,Cash=123,Pickaxes={pick={Kind="Iron",Durability=700}},Inventory={},Warehouse={Copper=98},Placements={Copper_1={Build="H2|E1|B1|F1",HeadDurability=201,Stored=7,ItemId="copper-drill"},Coal_2={Build="H3|E1|B1|F1",HeadDurability=150,Stored=8,ItemId="coal-drill"},Coal_1={Build="H3|E1|B1|F1",HeadDurability=140,Stored=4,ItemId="retained"}}}
 local p=player();assert(Codec.Apply(p,legacy))
 assert(p:GetAttribute("XP")==Progression.LegacyXPForLevel(18),"Legacy machine XP floor changed")
 assert(#p.Miners:GetChildren()==1 and #p.Placements:GetChildren()==2,"Removed slot migration")
 assert(p.Warehouse.Copper.Value==98 and p.Warehouse.Coal.Value==8,"Stored ore lost")
 assert(p.Placements:FindFirstChild("Copper_1"):GetAttribute("HeadDurability")==201,"Migrated wear lost")
 assert(p.leaderstats.Cash.Value==123 and p.Placements:FindFirstChild("Coal_1"))
 local formerMax=player()
 local earned=Progression.LegacyXPForLevel(100)
 assert(Codec.Apply(formerMax,{Version=2,XP=earned,Pickaxes={top={Kind="Industrialdiamond",Durability=100}}}))
 local rejoined=player();assert(Codec.Apply(rejoined,Codec.Capture(formerMax)))
 assert(rejoined:GetAttribute("XP")==earned and rejoined.Pickaxes:FindFirstChild("top"):GetAttribute("Durability")==100)
 assert(Progression.PlayerLevel(rejoined)<Config.Pickaxes.Industrialdiamond.RequiredLevel,"Existing saves use the new pickaxe gates")
 p:SetAttribute("EnergyDrinks",4);Rules.DrinkWrite(p,{1,1,1})
 p:SetAttribute("TeleportCrystals",7);p:SetAttribute("TeleportOrbOneCharge",2);p:SetAttribute("TeleportOrbTwoCharges",3);p:SetAttribute("PendingTeleportCrystals",3);
 p:SetAttribute("Bread",4);p:SetAttribute("EnergyDrinks",3);p:SetAttribute("GoldCredit",1234);p:SetAttribute("GoldOfferFloor",50000)
 p:SetAttribute("PendingEnergyDrinks",2);Positions.Load(p,{X=140,Y=-65,Z=-200,Yaw=1})
 assert(p:GetAttribute("TutorialStep")==0 and p:GetAttribute("TutorialSeenStep")==-1,"Legacy saves get the introduction")
 p:SetAttribute("TutorialStep",3);p:SetAttribute("TutorialSeenStep",3);p:SetAttribute("EnergyTipTriggered",true);p:SetAttribute("EnergyTipSeen",true);p:SetAttribute("BreadUntil",os.time()+40)
 p:SetAttribute("SecondPouchRank",4)
 p:SetAttribute("DailyCalendarDay",20000);p:SetAttribute("DailyClaimDay",19999);p:SetAttribute("DailyStreak",5);p:SetAttribute("DailySeconds",175);p:SetAttribute("FirstPlaySeconds",300);p:SetAttribute("PendingBread",5);p:SetAttribute("DailyTipTriggered",true);p:SetAttribute("DailyTipSeen",true)
 for _,tip in {"Bread","Deposit","Break","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse"} do p:SetAttribute(tip.."TipTriggered",true);p:SetAttribute(tip.."TipSeen",tip~="Deposit") end
 p:SetAttribute("PendingGoldProduct",12345678901);p:SetAttribute("PendingGoldAmount",50000);p:SetAttribute("PendingGoldEncounter","encounter-a")
 p:SetAttribute("Torches",7);p:SetAttribute("TorchWear","125.25,250");p:SetAttribute("XP",987);local snapshot=Codec.Capture(p);assert(snapshot.XP==987)
 local nextPlayer=player();assert(Codec.Apply(nextPlayer,snapshot));assert(nextPlayer:GetAttribute("Torches")==7,"Torch inventory survives rejoin");assert(nextPlayer:GetAttribute("TorchWear")=="125.25,250" and Rules.TorchFraction(nextPlayer)==125.25/300,"Individual torch wear survives rejoin");assert(nextPlayer:GetAttribute("XP")==987 and nextPlayer:GetAttribute("Level")==5)
 assert(nextPlayer:GetAttribute("EnergyDrinks")==3 and nextPlayer:GetAttribute("DrinkOneUse")==1 and nextPlayer:GetAttribute("DrinkThreeUses")==1,"Drink wear survives rejoin")
 assert(nextPlayer:GetAttribute("TeleportOrbOneCharge")==2 and nextPlayer:GetAttribute("TeleportOrbTwoCharges")==3,"Orb wear survives rejoin")
 assert(nextPlayer:GetAttribute("TeleportCrystals")==7 and nextPlayer:GetAttribute("PendingTeleportCrystals")==3,"Carried and pending crystals survive rejoin")
 assert(nextPlayer:GetAttribute("Bread")==4 and nextPlayer:GetAttribute("EnergyDrinks")==3 and nextPlayer:GetAttribute("GoldCredit")==1234 and nextPlayer:GetAttribute("GoldOfferFloor")==50000)
 assert(nextPlayer:GetAttribute("PendingEnergyDrinks")==2 and Positions.Capture(nextPlayer).X==140 and Positions.Capture(nextPlayer).Y==-65 and Positions.Capture(nextPlayer).Yaw==1,'Delivery backlog and location survive codec round-trip')
 local santa=player()
 assert(Codec.Apply(santa,{Version=2,XP=0,SantaGiftYear=2026,Pickaxes={gift={Kind="Snow",Durability=79}},EquippedItem="gift"}))
 local santaAgain=player()
 assert(Codec.Apply(santaAgain,Codec.Capture(santa)))
 assert(santaAgain:GetAttribute("SantaGiftYear")==2026 and santaAgain:GetAttribute("Level")==1)
 assert(santaAgain.Pickaxes:FindFirstChild("gift"):GetAttribute("Durability")==79,"Snow Pickaxe ID and wear must survive rejoin")
 assert(nextPlayer:GetAttribute("TutorialStep")==3 and nextPlayer:GetAttribute("TutorialSeenStep")==3,"Tutorial acknowledgements survive rejoin")
 assert(nextPlayer:GetAttribute("SecondPouchRank")==4,'Separate pouch coin rank survives rejoin')
 for _,key in {"DailyCalendarDay","DailyClaimDay","DailyStreak","DailySeconds","FirstPlaySeconds","PendingBread","DailyTipTriggered","DailyTipSeen"} do assert(nextPlayer:GetAttribute(key)==p:GetAttribute(key),"Daily progress/backlog survives rejoin: "..key) end
 assert(nextPlayer:GetAttribute("PendingGoldProduct")==12345678901 and nextPlayer:GetAttribute("PendingGoldAmount")==50000 and nextPlayer:GetAttribute("PendingGoldEncounter")=="encounter-a",'Paid supplies and gold quote survive rejoin')
 assert(nextPlayer:GetAttribute("EnergyTipSeen") and nextPlayer:GetAttribute("EnergyTipTriggered") and nextPlayer:GetAttribute("BreadUntil")==p:GetAttribute("BreadUntil"),"Energy tutorial and bread expiry survive rejoin")
 for _,tip in {"Bread","Deposit","Break","Workshop","MinerBuilt","MinerPlaced","MinerCare","Spanner","Pedlar","Warehouse","Temple","Bag","Leaderboard","Crown","Minecart","BenchBrowse"} do assert(nextPlayer:GetAttribute(tip.."TipTriggered")==true and nextPlayer:GetAttribute(tip.."TipSeen")== (tip~="Deposit"),"Seen and pending side tips survive rejoin") end
 local oldLeaderboardTip=player();assert(Codec.Apply(oldLeaderboardTip,{Version=2,LeaderboardTipTriggered=true,LeaderboardTipSeen=false}))
 assert(oldLeaderboardTip:GetAttribute("LeaderboardTipTriggered")==false,"Old proximity-only leaderboard triggers wait for an actual open")
 local seenLeaderboardTip=player();assert(Codec.Apply(seenLeaderboardTip,{Version=2,LeaderboardTipTriggered=true,LeaderboardTipSeen=true}))
 assert(seenLeaderboardTip:GetAttribute("LeaderboardTipTriggered") and seenLeaderboardTip:GetAttribute("LeaderboardTipSeen"),"Acknowledged leaderboard introductions stay acknowledged")
 p:SetAttribute("BenchVisits",2);local benchSaved=player();assert(Codec.Apply(benchSaved,Codec.Capture(p)));assert(benchSaved:GetAttribute("BenchVisits")==2,"Bench visits survive rejoin")
 local fresh=player();assert(Codec.Apply(fresh,{Version=2,XP=0,Cash=5,Shortcuts={Road1Hits=4,Link1Hits=8,Pass1=true}}));assert(fresh:GetAttribute("Level")==1 and fresh:GetAttribute("XP")==0)
 assert(fresh.Shortcuts:GetAttribute("Road1Hits")==4 and fresh.Shortcuts:GetAttribute("Road1")==false)
 assert(fresh.Shortcuts:GetAttribute("Link1")==true and fresh.Shortcuts:GetAttribute("Link1Hits")==5 and fresh.Shortcuts:GetAttribute("Pass1Hits")==5)
 -- Only a game whose wallet limit is below its credit limit can overflow into saved credit.
 if Config.CashMax<Config.CreditMax then
  local rich=player();assert(Codec.Apply(rich,{Version=2,Cash=Config.CashMax+57,GoldCredit=123}))
  assert(rich.leaderstats.Cash.Value==Config.CashMax and rich:GetAttribute("GoldCredit")==180,"Overflowing saved wallets must retain all coins")
  local richAgain=player();assert(Codec.Apply(richAgain,Codec.Capture(rich)))
  assert(richAgain.leaderstats.Cash.Value==Config.CashMax and richAgain:GetAttribute("GoldCredit")==180,"Wallet migration repeats without duplication")
 end
 local automated=player();automated:SetAttribute("AutoMine",1);automated:SetAttribute("AutoRun",1);automated:SetAttribute("Run",1);automated:SetAttribute("AutoMineEnabled",true);automated:SetAttribute("AutoRunEnabled",true)
 local restored=player();assert(Codec.Apply(restored,Codec.Capture(automated)));assert(restored:GetAttribute("AutoMineEnabled")==true and restored:GetAttribute("AutoRunEnabled")==true,"Automation preferences survive rejoin")
 local unowned=player();assert(Codec.Apply(unowned,{Version=2,XP=0,AutoMineEnabled=true,AutoRunEnabled=true}));assert(unowned:GetAttribute("AutoMineEnabled")==false and unowned:GetAttribute("AutoRunEnabled")==false,"Unowned settings must normalize off")
 local oldSave=player();assert(Codec.Apply(oldSave,{Version=2,XP=0}));assert(oldSave:GetAttribute("AutoMineEnabled")==false and oldSave:GetAttribute("AutoRunEnabled")==false,"Existing saves default off")
 local belt=player();belt:SetAttribute("ToolbeltSlots","Bread,,EnergyDrinks,,,,,,,");belt:SetAttribute("ToolbeltSuppressed","Pickaxe:removed")
 local beltAgain=player();assert(Codec.Apply(beltAgain,Codec.Capture(belt)));if Config.Features.SavedToolbelt then assert(beltAgain:GetAttribute("ToolbeltSlots")==belt:GetAttribute("ToolbeltSlots") and beltAgain:GetAttribute("ToolbeltSuppressed")=="Pickaxe:removed","Shortcut holes/order and dismissed items survive rejoin")
 else assert(beltAgain:GetAttribute("ToolbeltSlots")==nil and beltAgain:GetAttribute("ToolbeltSuppressed")==nil,"Profiles leave shortcuts alone when the game keeps them elsewhere") end
 local pooled=player();local max=Config.Pickaxes.Wooden.Durability
 assert(Codec.Apply(pooled,{Version=2,Pickaxes={oldA={Kind="Wooden",Durability=100},oldB={Kind="Wooden",Durability=150},oldC={Kind="Wooden",Durability=max}},EquippedItem="oldB",ToolbeltSlots="Pickaxe:oldA,Pickaxe:oldB,,,,,,,,",ToolbeltSuppressed="Pickaxe:oldC"}))
 assert(Rules.PickaxeStack(pooled,"Wooden").Total==max+250 and #pooled.Pickaxes:GetChildren()==2)
 assert(pooled.Pickaxes:FindFirstChild("oldB"):GetAttribute("Durability")==250,"Saved equipped tool remains the partial top")
 assert(not Config.Features.SavedToolbelt or pooled:GetAttribute("ToolbeltSuppressed")=="PickaxeStack:Wooden","Saved shortcut dismissals follow pooled pickaxes")
 local pooledAgain=player();assert(Codec.Apply(pooledAgain,Codec.Capture(pooled)))
 assert(Rules.PickaxeStack(pooledAgain,"Wooden").Total==max+250 and #pooledAgain.Pickaxes:GetChildren()==2,"Rejoin may not repair or duplicate the stack")
 local novice=player()
 assert(Codec.Apply(novice,{Version=2,ChecklistStep=22}))
 assert(not novice:GetAttribute("NovicePickaxeGranted"),"Existing completers are eligible for the prize")
 assert(Codec.Apply(novice,{Version=2,ChecklistStep=22,NovicePickaxeGranted=true,Pickaxes={prize={Kind="Novice",Durability=100}}}))
 local noviceAgain=player()
 assert(Codec.Apply(noviceAgain,Codec.Capture(novice)))
 assert(noviceAgain:GetAttribute("NovicePickaxeGranted") and Rules.PickaxeStack(noviceAgain,"Novice").Total==100)
 noviceAgain.Pickaxes:ClearAllChildren()
 local afterLoss=player()
 assert(Codec.Apply(afterLoss,Codec.Capture(noviceAgain)))
 assert(afterLoss:GetAttribute("NovicePickaxeGranted") and Rules.PickaxeStack(afterLoss,"Novice").Count==0)
 local invalid=player();assert(Codec.Apply(invalid,{Version=2,XP=-1}));assert(invalid:GetAttribute("XP")==0)
 print("PASS actual profile codec XP round-trip, legacy level floor and removed-station miner/ore/wear migration")
end
