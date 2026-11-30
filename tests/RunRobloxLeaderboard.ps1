$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'GameFeatures.ps1')
$source=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/Server.server.lua')
$start=$source.IndexOf(' local stats=folder(player,"leaderstats")')
$end=$source.IndexOf(' local owned=folder(player,"OwnedPickaxes")',$start)
if($start -lt 0 -or $end -le $start){throw 'Leaderboard setup block not found'}
$bundle='local Config={MaxPlayerLevel=100};local Progression=(function()'+"`n"+((Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/Progression.lua')) -replace 'local Config = require\(script.Parent.Config\)','')+"`nend)()`n"
$bundle+=@'
local Instance={new=function(class)return {ClassName=class}end}
local function folder(p,name)local f={};p[name]=f;return f end
local attrs={XP=0};local changed={}
local player={}
function player:GetAttribute(k)return attrs[k]end
function player:GetAttributeChangedSignal(k)return {Connect=function(_,f)changed[k]=f end}end
'@
$bundle+="`n"+$source.Substring($start,$end-$start)
if(Test-GameFeature 'RebirthRanks'){
$bundle+=@'

-- Games ranked by rebirths show coins and rebirths instead of level and XP.
assert(cash.Name=='Cash' and cash.ClassName=='NumberValue' and primary.Name=='IsPrimary' and primary.Value and primary.Parent==cash,'Fractional coins need a NumberValue')
assert(boardLevel.Name=='Rebirths' and boardLevel.ClassName=='IntValue' and boardLevel.Parent==stats and boardLevel.Value==0)
attrs.Rebirths=3;changed.Rebirths();assert(boardLevel.Value==3,'Rebirths update native stats')
attrs.Rebirths=nil;changed.Rebirths();assert(boardLevel.Value==0,'Reset updates native stats')
print('PASS actual Roblox leaderstats setup, coins primary, rebirth count, load/rebirth/reset updates')
'@
}else{
$bundle+=@'

assert(cash.Name=='Cash' and cash.ClassName=='IntValue' and primary.Name=='IsPrimary' and primary.Value and primary.Parent==cash)
assert(boardLevel.Name=='Level' and boardXP.Name=='XP' and boardLevel.Parent==stats and boardXP.Parent==stats)
assert(boardLevel.Value==1 and boardXP.Value==0)
attrs.XP=Progression.XPForLevel(42);changed.XP()
assert(boardLevel.Value==42 and boardXP.Value==attrs.XP,'Loaded/earned XP updates native stats')
attrs.XP=0;changed.XP();assert(boardLevel.Value==1 and boardXP.Value==0,'Reset updates native stats')
print('PASS actual Roblox leaderstats setup, cash primary, XP-derived levels, load/earn/reset updates')
'@
}
$target=Join-Path $root '.tools/RobloxLeaderboardTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Roblox leaderboard tests failed'}
