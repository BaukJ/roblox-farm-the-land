end
local debugTools=makeDebug()
local p={GetAttribute=function()return true end,leaderstats={Cash={Value=42}},OwnedPickaxes={SetAttribute=function()touched=true end},SetAttribute=function()touched=true end}
for _,action in ipairs({'God','ItemUpgrades','WarehouseUpgrades','EventDate','CompleteTutorial','TempleUpgrades','EnergyDrink','Orb','SummonPedlar','SummonDwarf','LevelUp','MaxLevel','Energy','Money','Gems','Pickaxe','Ores','Fly','ResetProgress','ResetConfirm','ItemSpawn'}) do assert(debugTools.Execute(p,action,23)==nil) end
assert(not touched and p.leaderstats.Cash.Value==42,'Live debug requests must have no effect')
print('PASS non-admin live requests rejected, including forged admin UI')
local adminAttrs={ProfileReady=true}
local admin={UserId=5868545923,leaderstats={Cash={Value=5}},GetAttribute=function(_,key)return adminAttrs[key] end,SetAttribute=function(_,key,value)adminAttrs[key]=value end}
assert(debugTools.Allowed(admin))
if Config.Features.ItemSpawnPoints then
	assert(debugTools.Execute(admin,"ItemSpawn")=="Spawned 2 items; 1 spawn point is full.")
	assert(itemSpawnCalls==1,"admin item spawn should make one attempt at each point")
	adminAttrs.ProfileReady=false
	assert(debugTools.Execute(admin,"ItemSpawn")==nil and itemSpawnCalls==1,"unready profiles cannot trigger item spawns")
	adminAttrs.ProfileReady=true
	print("PASS admin item spawn action, capacity report and profile guard")
else
	assert(debugTools.Execute(admin,"ItemSpawn")==nil and itemSpawnCalls==0,"disabled spawn points ignore the admin action")
end
assert(debugTools.Execute(admin,"Gems",999) and adminAttrs.Gems==10000)
assert(debugTools.Execute(admin,"Gems") and adminAttrs.Gems==20000)
adminAttrs.ProfileReady=false
assert(debugTools.Execute(admin,"Gems")==nil and adminAttrs.Gems==20000)
adminAttrs.ProfileReady=true
assert(debugTools.Allowed({UserId=11881557245}),"BaukMasterTest must have live admin access")
assert(not debugTools.Allowed({UserId=11881557246,Name="BaukMasterTest"}),"Admin access must use permanent IDs, never names")
assert(debugTools.Execute(admin,"EventDate",23) and dateCalls[1]==23)
assert(debugTools.Execute(admin,"EventDate",-5) and dateCalls[2]==-5)
assert(debugTools.Execute(admin,"EventDate",0)=="Date reset." and dateCalls[3]==0)
for _,bad in {"23",1.5,0/0,math.huge,-math.huge,36526,-36526,false} do debugTools.Execute(admin,"EventDate",bad);assert(#dateCalls==3,"Invalid offset reached seasonal refresh") end
adminAttrs.ProfileReady=false;debugTools.Execute(admin,"EventDate",4);assert(#dateCalls==3);adminAttrs.ProfileReady=true
assert(debugTools.Execute(p,"EventDate",24)==nil and #dateCalls==3,"Forged admin offset must be rejected")
print("PASS admin-only signed integer date offsets, reset, invalid input and profile guards")
if not Config.Features.Crops then
adminAttrs.ChecklistStep=15;adminAttrs.ChecklistCount=29;adminAttrs.ChecklistSold=21
adminAttrs.EnergyChecklistStep=3;adminAttrs.TutorialStep=0;adminAttrs.TutorialSeenStep=-1
adminAttrs.XP=37;adminAttrs.BagTipSeen=false
assert(debugTools.Execute(admin,"CompleteTutorial"))
assert(adminAttrs.ChecklistStep==0 and adminAttrs.ChecklistCount==0 and adminAttrs.ChecklistSold==0)
assert(adminAttrs.EnergyChecklistStep==5 and adminAttrs.EnergyTipSeen and adminAttrs.TutorialStep==3 and adminAttrs.TutorialSeenStep==3)
assert(adminAttrs.XP==37 and admin.leaderstats.Cash.Value==5 and adminAttrs.BagTipSeen==false,"Closing tutorial must not grant rewards or dismiss future feature tips")
assert(debugTools.Execute(admin,"CompleteTutorial") and adminAttrs.XP==37,"Closing is repeat-safe")
adminAttrs.ProfileReady=false;adminAttrs.ChecklistStep=1
debugTools.Execute(admin,"CompleteTutorial");assert(adminAttrs.ChecklistStep==1,"Unready profiles cannot close tutorial")
adminAttrs.ProfileReady=true
print("PASS admin tutorial closure, no rewards, repeat safety and readiness guard")
assert(debugTools.Execute(admin,"TempleUpgrades"))
for id in Config.PersonalUpgrades do assert(adminAttrs[id]==Config.Upgrades[id].MaxLevel) end
assert(not adminAttrs.BagCapacity and not adminAttrs.WarehouseCapacity and not adminAttrs.DoubleXPOwned and admin.leaderstats.Cash.Value==5,"Temple max must only grant coin temple upgrades")
adminAttrs.XP=Progression.XPForLevel(2)-1
assert(debugTools.Execute(admin,"LevelUp") and adminAttrs.XP==Progression.XPForLevel(2) and adminAttrs.Level==2)
adminAttrs.XP=Progression.XPForLevel(9)+123
assert(debugTools.Execute(admin,"LevelUp") and adminAttrs.XP==Progression.XPForLevel(10) and adminAttrs.Level==10)
adminAttrs.XP=Progression.XPForLevel(Config.MaxPlayerLevel)
local capped=adminAttrs.XP
assert(debugTools.Execute(admin,"LevelUp"):find("maximum") and adminAttrs.XP==capped)
print("PASS admin next-level exact XP remainder, repeated boundary and maximum-level guard")
adminAttrs.XP=37;assert(debugTools.Execute(admin,"MaxLevel") and adminAttrs.XP==Progression.XPForLevel(Config.MaxPlayerLevel) and adminAttrs.Level==Config.MaxPlayerLevel)
adminAttrs.XP+=123;local maxXP=adminAttrs.XP
assert(debugTools.Execute(admin,"MaxLevel"):find("maximum") and adminAttrs.XP==maxXP,'Max level must preserve existing surplus XP')
assert(debugTools.Execute(admin,"Money") and admin.leaderstats.Cash.Value==100000005)
assert(debugTools.Execute(admin,"EnergyDrink") and adminAttrs.EnergyDrinks==1)
adminAttrs.TestFullBag=true;assert(debugTools.Execute(admin,"EnergyDrink") and adminAttrs.EnergyDrinks==1 and adminAttrs.PendingEnergyDrinks==1);adminAttrs.TestFullBag=false
assert(debugTools.Execute(admin,"Orb") and adminAttrs.TeleportCrystals==1)
adminAttrs.TestFullBag=true;assert(debugTools.Execute(admin,"Orb") and adminAttrs.TeleportCrystals==1 and adminAttrs.PendingTeleportCrystals==1);adminAttrs.TestFullBag=false
assert(debugTools.Execute(admin,"Fly") and adminAttrs.StudioFlying)
assert(debugTools.Execute(admin,"ResetConfirm"):find("expired"),'Reset requires server-side arming')
assert(debugTools.Execute(admin,"ResetProgress"):find("Confirm"))
debugTools.Cleanup(admin)
assert(debugTools.Execute(admin,"ResetConfirm"):find("expired"),'Cleanup must disarm reset')
adminAttrs.ProfileReady=false
local old=admin.leaderstats.Cash.Value;debugTools.Execute(admin,"Money");assert(admin.leaderstats.Cash.Value==old)
local pending=adminAttrs.PendingTeleportCrystals;debugTools.Execute(admin,"Orb");assert(adminAttrs.PendingTeleportCrystals==pending,"Unready profiles cannot receive orbs")
adminAttrs.XP=37;debugTools.Execute(admin,"MaxLevel");assert(adminAttrs.XP==37,'Unready profile cannot jump levels')
print('PASS account-only live admin, profile guard and reset confirmation')

adminAttrs={}
for _,action in {"God","ItemUpgrades","WarehouseUpgrades"} do assert(debugTools.Execute(admin,action)==nil) end
adminAttrs.ProfileReady=true
assert(debugTools.Execute(admin,"ItemUpgrades"))
assert(adminAttrs.BagCapacity==Config.Upgrades.BagCapacity.MaxLevel)
assert(not adminAttrs.SecondPouchOwned and not adminAttrs.SecondPouchRank and not adminAttrs.WarehouseCapacity)
adminAttrs.SecondPouchOwned=true;adminAttrs.SecondPouchRank=2
assert(debugTools.Execute(admin,"ItemUpgrades"))
assert(adminAttrs.SecondPouchRank==Config.Upgrades.BagCapacity.MaxLevel)
assert(debugTools.Execute(admin,"WarehouseUpgrades"))
assert(adminAttrs.WarehouseCapacity==Config.Upgrades.WarehouseCapacity.MaxLevel and adminAttrs.OreDropOffOwned)
assert(not adminAttrs.DoubleShelvesOwned and not adminAttrs.Level)

adminAttrs={ProfileReady=true,SecondPouchOwned=true,Energy=27,Torches=2,ChecklistStep=4}
admin.leaderstats.Cash.Value=5
admin.Warehouse={}
for ore in pairs(Config.Ores) do admin.Warehouse[ore]={Value=7} end
assert(debugTools.Execute(admin,"God"))
assert(adminAttrs.Level==Config.MaxPlayerLevel and adminAttrs.XP==Progression.XPForLevel(Config.MaxPlayerLevel))
local best=Config.PickaxeOrder[#Config.PickaxeOrder]
local pickaxe=admin.BestPickaxe
assert(pickaxe.Kind==best and pickaxe.Durability==Config.Pickaxes[best].Durability and adminAttrs.EquippedPickaxeItem==pickaxe.Name)
assert(adminAttrs.Energy==10027 and admin.leaderstats.Cash.Value==100000005 and adminAttrs.Torches==12)
for _,value in pairs(admin.Warehouse) do assert(value.Value==1007) end
for id in Config.PersonalUpgrades do assert(adminAttrs[id]==Config.Upgrades[id].MaxLevel) end
assert(adminAttrs.TeleportCrystals==1 and adminAttrs.EnergyDrinks==1)
assert(adminAttrs.ChecklistStep==0 and adminAttrs.EnergyChecklistStep==5 and adminAttrs.TutorialSeenStep==3)
assert(adminAttrs.BagCapacity==Config.Upgrades.BagCapacity.MaxLevel and adminAttrs.SecondPouchRank==adminAttrs.BagCapacity)
assert(adminAttrs.WarehouseCapacity==Config.Upgrades.WarehouseCapacity.MaxLevel and adminAttrs.OreDropOffOwned)
assert(not adminAttrs.DoubleShelvesOwned and not adminAttrs.DoubleXPOwned)
assert(adminAttrs.MinecartOwned and adminAttrs.MinecartX==nil,"New minecarts use the normal spawn")
adminAttrs.MinecartX=42;adminAttrs.MinecartY=5;adminAttrs.MinecartZ=17;adminAttrs.MinecartYaw=1
adminAttrs.TestFullBag=true;adminAttrs.XP+=123
assert(debugTools.Execute(admin,"God"))
assert(adminAttrs.MinecartX==42 and adminAttrs.MinecartY==5 and adminAttrs.MinecartZ==17 and adminAttrs.MinecartYaw==1)
assert(admin.BestPickaxe==pickaxe and adminAttrs.XP==Progression.XPForLevel(Config.MaxPlayerLevel)+123)
assert(adminAttrs.PendingTeleportCrystals==1 and adminAttrs.PendingEnergyDrinks==1 and adminAttrs.Torches==22)
assert(adminAttrs.Energy==20027 and admin.leaderstats.Cash.Value==200000005)
for _,value in pairs(admin.Warehouse) do assert(value.Value==2007) end
print("PASS God bundle, repeat grants, cart position, capacity overflow and separate shop upgrades")
else print("SKIP mining admin tools: tutorial, temple, levels and God bundle (this game grows crops)") end

RunService.IsStudio=function() return true end
local attrs={ProfileReady=true};local studio={GetAttribute=function(_,key)return attrs[key] end,SetAttribute=function(_,key,value)attrs[key]=value end}
assert(debugTools.Execute(studio,"Fly") and attrs.StudioFlying==true)
assert(debugTools.Execute(studio,"Fly") and attrs.StudioFlying==false)
attrs.ProfileReady=false;debugTools.Execute(studio,"Fly");assert(attrs.StudioFlying==false)
print("PASS Studio-only fly toggle and profile readiness guard")
