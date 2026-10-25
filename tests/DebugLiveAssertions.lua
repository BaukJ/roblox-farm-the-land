end
local debugTools=makeDebug()
local p={GetAttribute=function()return true end,leaderstats={Cash={Value=42}},OwnedPickaxes={SetAttribute=function()touched=true end},SetAttribute=function()touched=true end}
for _,action in ipairs({'SummonPedlar','SummonDwarf','LevelUp','Energy','Money','Pickaxe','Ores','Fly','ResetProgress','ResetConfirm'}) do assert(debugTools.Execute(p,action)==nil) end
assert(not touched and p.leaderstats.Cash.Value==42,'Live debug requests must have no effect')
print('PASS non-admin live requests rejected, including forged admin UI')
local adminAttrs={ProfileReady=true}
local admin={UserId=5868545923,leaderstats={Cash={Value=5}},GetAttribute=function(_,key)return adminAttrs[key] end,SetAttribute=function(_,key,value)adminAttrs[key]=value end}
assert(debugTools.Allowed(admin))
adminAttrs.XP=37
assert(debugTools.Execute(admin,"LevelUp") and adminAttrs.XP==50 and adminAttrs.Level==2)
adminAttrs.XP=Progression.XPForLevel(9)+123
assert(debugTools.Execute(admin,"LevelUp") and adminAttrs.XP==Progression.XPForLevel(10) and adminAttrs.Level==10)
adminAttrs.XP=Progression.XPForLevel(Config.MaxPlayerLevel)
local capped=adminAttrs.XP
assert(debugTools.Execute(admin,"LevelUp"):find("maximum") and adminAttrs.XP==capped)
print("PASS admin next-level exact XP remainder, repeated boundary and maximum-level guard")
assert(debugTools.Execute(admin,"Money") and admin.leaderstats.Cash.Value==1000005)
assert(debugTools.Execute(admin,"Fly") and adminAttrs.StudioFlying)
assert(debugTools.Execute(admin,"ResetConfirm"):find("expired"),'Reset requires server-side arming')
assert(debugTools.Execute(admin,"ResetProgress"):find("Confirm"))
debugTools.Cleanup(admin)
assert(debugTools.Execute(admin,"ResetConfirm"):find("expired"),'Cleanup must disarm reset')
adminAttrs.ProfileReady=false
local old=admin.leaderstats.Cash.Value;debugTools.Execute(admin,"Money");assert(admin.leaderstats.Cash.Value==old)
print('PASS account-only live admin, profile guard and reset confirmation')

RunService.IsStudio=function() return true end
local attrs={ProfileReady=true};local studio={GetAttribute=function(_,key)return attrs[key] end,SetAttribute=function(_,key,value)attrs[key]=value end}
assert(debugTools.Execute(studio,"Fly") and attrs.StudioFlying==true)
assert(debugTools.Execute(studio,"Fly") and attrs.StudioFlying==false)
attrs.ProfileReady=false;debugTools.Execute(studio,"Fly");assert(attrs.StudioFlying==false)
print("PASS Studio-only fly toggle and profile readiness guard")
