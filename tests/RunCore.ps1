$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'tools/ScriptLayout.ps1')
. (Join-Path $PSScriptRoot 'GameFeatures.ps1')
$prefix='local Color3={fromRGB=function(...) return {...} end,fromHSV=function(...) return {...} end}'
$config=Get-Content -Raw (Get-GameSourcePath 'Config.lua')
$rules=(Get-Content -Raw (Join-Path $root 'src/core/Rules.lua')) -replace 'local Config=require\(script.Parent.Config\)',''
$test=Get-Content -Raw (Join-Path $root 'tests/PureRules.lua')
$bundle=$prefix+"`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Rules=(function()`n"+$rules+"`nend)()`n"+$test
$target=Join-Path $root '.tools/CoreTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Core tests failed'}
$lune=Join-Path $root '.tools/lune/lune.exe'
& $lune run (Join-Path $root 'src/core/tests/ItemSpawnRules.luau')
if($LASTEXITCODE -ne 0){throw 'Core item spawn tests failed'}
& $lune run (Join-Path $root 'src/core/tests/RequestBudget.luau')
if($LASTEXITCODE -ne 0){throw 'Core request budget tests failed'}
$spawnRules=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/ItemSpawnRules.lua')
$spawnAssertions=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'ItemSpawnAssertions.lua')
$spawnTarget=Join-Path $root '.tools/ItemSpawnTests.lua'
$spawnBundle=$prefix+"`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Rules=(function()`n"+$spawnRules+"`nend)()`n"+$spawnAssertions
[IO.File]::WriteAllText($spawnTarget,$spawnBundle,(New-Object Text.UTF8Encoding($false)))
& (Join-Path $root '.tools/luau/luau.exe') $spawnTarget
if($LASTEXITCODE -ne 0){throw 'Farm item spawn configuration tests failed'}
foreach($file in Get-ChildItem (Join-Path $root 'src') -Recurse -File -Filter '*.lua') {
 & (Join-Path $root '.tools/luau/luau-compile.exe') --null $file.FullName
 if($LASTEXITCODE -ne 0){throw "Luau compile failed: $($file.Name)"}
}
'PASS: all Luau source compiles'
$storeSource=(Get-Content -Raw (Join-Path $root 'src/core/ProfileStore.lua')) -replace 'local (Config|Codec)=require\([^\r\n]+\)\r?\n',''
$storeBundle=$prefix+"`nlocal Config=(function()`n"+$config+"`nend)()`n"+(Get-Content -Raw (Join-Path $root 'tests/ProfileStoreHarness.lua'))+"`nlocal function factory()`n"+$storeSource+"`nend`n"+(Get-Content -Raw (Join-Path $root 'tests/ProfileStoreAssertions.lua'))
$storeTarget=Join-Path $root '.tools/SaveTests.lua'
[IO.File]::WriteAllText($storeTarget,$storeBundle)
& (Join-Path $root '.tools/luau/luau.exe') $storeTarget
if($LASTEXITCODE -ne 0){throw 'Save tests failed'}
$debugSource=(Get-Content -Raw (Join-Path $root 'src/DebugService.lua')) -replace 'local RunService=game:GetService\("RunService"\)','' -replace 'local (Config|Shop|Sprint|Progression|Drinks)=require\([^\r\n]+\)',''
$debugSource=$debugSource.Replace('require(game.ReplicatedStorage.Mining.EventClock)','EventClock').Replace('require(script.Parent.SeasonalService)','SeasonalService').Replace('require(script.Parent.BagItems)','BagItems')
$debugSource=$debugSource.Replace('require(script.Parent.FarmService)','FarmService')
$debugClock=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/EventClock.lua')
$debugBundle=$prefix+"`nlocal EventClock=(function()`n"+$debugClock+"`nend)()`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Progression=(function()`n"+$progressionSource+"`nend)()`n"+(Get-Content -Raw (Join-Path $root 'tests/DebugLiveHarness.lua'))+"`n"+$debugSource+"`n"+(Get-Content -Raw (Join-Path $root 'tests/DebugLiveAssertions.lua'))
$debugTarget=Join-Path $root '.tools/DebugLiveTests.lua'
[IO.File]::WriteAllText($debugTarget,$debugBundle)
& (Join-Path $root '.tools/luau/luau.exe') $debugTarget
if($LASTEXITCODE -ne 0){throw 'Live debug guard tests failed'}
$energySource=(Get-Content -Raw (Join-Path $root 'src/core/SprintService.lua')).Replace('local Config=require(game.ReplicatedStorage.Mining.Config)','').Replace('local Progression=require(game.ReplicatedStorage.Mining.Progression)','').Replace('return Sprint','').Replace('local ChecklistService = require(script.Parent.ChecklistService)','local ChecklistService={Record=function() end}')
$progressionSource=(Get-Content -Raw (Join-Path $root 'src/core/Progression.lua')).Replace('local Config = require(script.Parent.Config)','')
$energyRules=(Get-Content -Raw (Join-Path $root 'src/core/Rules.lua')).Replace('local Config=require(script.Parent.Config)','')
$energyBundle=$prefix+"`nlocal Config=(function()`n"+$config+"`nend)()`nConfig.Energy.RegenDelay=0`nlocal Progression=(function()`n"+$progressionSource+"`nend)()`n"+"local Rules=(function()`n"+$energyRules+"`nend)()`n"+$energySource+"`n"+(Get-Content -Raw (Join-Path $root 'tests/EnergyAssertions.lua'))+$(if(Test-MiningContent){"`n"+(Get-Content -Raw (Join-Path $root 'tests/UpgradeAssertions.lua'))}else{''})
if(Test-GameFeature 'Energy'){
$energyTarget=Join-Path $root '.tools/EnergyTests.lua'
[IO.File]::WriteAllText($energyTarget,$energyBundle)
& (Join-Path $root '.tools/luau/luau.exe') $energyTarget
if($LASTEXITCODE -ne 0){throw 'Energy tests failed'}
}else{Skip-Check 'energy, bench and upgrade-rank checks' 'Energy is off'}
$bagSource=(Get-Content -Raw (Join-Path $root 'src/core/SecondBagService.lua')) -replace 'local (Marketplace|RunService)=game:GetService\([^\r\n]+\)','' -replace 'local (Config|Commerce|Shop|Progression|Economy)=require\([^\r\n]+\)',''
$bagBundle=(Get-Content -Raw (Join-Path $root 'tests/SecondBagHarness.lua'))+"`n"+$bagSource+"`n"+(Get-Content -Raw (Join-Path $root 'tests/SecondBagAssertions.lua'))
$bagTarget=Join-Path $root '.tools/SecondBagTests.lua'
[IO.File]::WriteAllText($bagTarget,$bagBundle)
& (Join-Path $root '.tools/luau/luau.exe') $bagTarget
if($LASTEXITCODE -ne 0){throw 'Paid bag tests failed'}
$numberSource=(Get-Content -Raw (Join-Path $root 'src/core/NumberFormat.lua')) -replace 'return Format\s*$',''
$numberTarget=Join-Path $root '.tools/NumberTests.lua'
[IO.File]::WriteAllText($numberTarget,$numberSource+"`n"+(Get-Content -Raw (Join-Path $root 'tests/NumberFormatAssertions.lua')))
& (Join-Path $root '.tools/luau/luau.exe') $numberTarget
if($LASTEXITCODE -ne 0){throw 'Compact cost tests failed'}
$transactionModules=@('Progression','Rules','BagItems','Checklist','ChecklistService','SprintService','NumberFormat','Economy','BenchAccess','AccessRules','DepositRules','DepositService','MiningService','ShortcutsService','ShopService')
$transactionBundle=$prefix+"`nlocal typeof=type`nlocal Config=(function()`n"+$config+"`nend)()`n"
foreach($name in $transactionModules) {
 $source=Get-Content -Raw (Get-GameSourcePath ($name+'.lua'))
 $source=$source -replace 'local \w+\s*=\s*require\([^\r\n]+\)\r?\n','' -replace 'local Http=game:GetService\("HttpService"\)','local Http={}' -replace 'local template = game.ServerStorage:WaitForChild\("PickaxeTemplate"\)','local template={}'
 $source=$source -replace 'local shared = game.ReplicatedStorage.Mining\r?\n',''
 $variable=@{DepositService='Deposits';AccessRules='Access';BagItems='Items';SprintService='Energy';MiningService='Mining';ShortcutsService='Shortcuts';ShopService='Shop'}[$name]
 if(-not $variable){$variable=$name}
 $transactionBundle+="local $variable=(function()`n"+$source+"`nend)()`n"
}
$transactionBundle+=(Get-Content -Raw (Join-Path $root 'tests/TransactionsAssertions.lua'))+"`n"+(Get-Content -Raw (Join-Path $root 'tests/ChecklistAssertions.lua'))
$transactionTarget=Join-Path $root '.tools/TransactionTests.lua'
[IO.File]::WriteAllText($transactionTarget,$transactionBundle)
& (Join-Path $root '.tools/luau/luau.exe') $transactionTarget
if($LASTEXITCODE -ne 0){throw 'Shop transaction tests failed'}
$coinSource=(Get-Content -Raw (Join-Path $root 'src/core/Pickups.lua')) -replace 'local Config=require\([^\r\n]+\)\r?\n','' -replace 'local Players = game:GetService\("Players"\)','' -replace 'local Mining = require\(script.Parent.MiningService\)','' -replace 'local feedback = game.ReplicatedStorage.Mining.Feedback',''
$coinTarget=Join-Path $root '.tools/CoinTests.lua'
[IO.File]::WriteAllText($coinTarget,($prefix+"`nlocal Config=(function()`n"+$config+"`nend)()`n"+(Get-Content -Raw (Join-Path $root 'tests/CoinAssertions.lua'))+"`nlocal Pickups=(function()`n"+$coinSource+"`nend)()`nrun(Pickups)"))
& (Join-Path $root '.tools/luau/luau.exe') $coinTarget
if($LASTEXITCODE -ne 0){throw 'Shared coin tests failed'}

$dropTarget=Join-Path $root '.tools/DropLifetimeTests.lua'
[IO.File]::WriteAllText($dropTarget,((Get-Content -Raw (Join-Path $root 'tests/DropLifetimeHarness.lua'))+"`n"+(Get-Content -Raw (Join-Path $root 'src/core/DroppedItems.server.lua'))+"`nassertions()"))
& (Join-Path $root '.tools/luau/luau.exe') $dropTarget
if($LASTEXITCODE -ne 0){throw 'Dropped item lifetime tests failed'}

$questSource=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/QuestRules.lua')) -replace 'local Config=require\(script.Parent.Config\)',''
$xpProfile=$prefix+"`nlocal typeof=type`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Rules=(function()`n"+$rules+"`nend)()`nlocal Progression=(function()`n"+$progressionSource+"`nend)()`nlocal QuestRules=(function()`n"+$questSource+"`nend)()`n"+(Get-Content -Raw (Join-Path $root 'tests/XPProfileHarness.lua'))
$cartSource=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/MinecartRules.lua')) -replace 'local Config=require\(script.Parent.Config\)',''
$xpProfile+="`nlocal Cart=(function()`n"+$cartSource+"`nend)()`n"
$xpItems=(Get-Content -Raw (Join-Path $root 'src/core/BagItems.lua')) -replace 'local Config=require\([^\r\n]+\)\r?\n','' -replace 'local Http=game:GetService\("HttpService"\)','' -replace 'require\(game.ReplicatedStorage.Mining.Rules\)','Rules'
$xpCodec=(Get-Content -Raw (Join-Path $root 'src/core/ProfileCodec.lua')) -replace 'local \w+\s*=\s*require\([^\r\n]+\)\r?\n',''
$xpProfile+="`nlocal Items=(function()`n"+$xpItems+"`nend)()`nlocal Codec=(function()`n"+$xpCodec+"`nend)()`nrun(Codec,Items)"
$levelAnalytics=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/LevelAnalytics.lua')) -replace 'local Profiles=require\(script.Parent.ProfileStore\)',''
$xpProfile+="`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'LevelAnalyticsHarness.lua'))
$xpProfile+="`nlocal function newProfileStore()`n"+$storeSource+"`nend`nlocal function newLevelAnalytics(Profiles)`n"+$levelAnalytics+"`nend`n"
$xpProfile+=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'LevelAnalyticsAssertions.lua')
$xpTarget=Join-Path $root '.tools/XPProfileTests.lua'
[IO.File]::WriteAllText($xpTarget,$xpProfile)
& (Join-Path $root '.tools/luau/luau.exe') $xpTarget
if($LASTEXITCODE -ne 0){throw 'XP profile migration tests failed'}

$chestHarness=(Get-Content -Raw (Join-Path $root 'tests/XPProfileHarness.lua')).Split([string[]]@('local function run(Codec,Items)'),[StringSplitOptions]::None)[0]
$chestSource=(Get-Content -Raw (Join-Path $root 'src/core/DeathChests.lua')) -replace 'local \w+\s*=\s*require\([^\r\n]+\)\r?\n',''
$chestBundle=$prefix+"`nlocal typeof=type`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Rules=(function()`n"+$rules+"`nend)()`nlocal Progression=(function()`n"+$progressionSource+"`nend)()`n"+$chestHarness
$chestSource=$chestSource.Replace('local contents={}','local contents=chestContents')
$chestBundle+="`nlocal chestContents={}
local Mining={Near=function()return true end};local Shop={Give=function()end}
local chestFeedback={}
game.ReplicatedStorage={Mining={Feedback={FireClient=function(_,player,message,cue,payload)table.insert(chestFeedback,{Message=message,Cue=cue,Payload=payload})end}}}
local Items=(function()`n"+$xpItems+"`nend)()`nlocal Chests=(function()`n"+$chestSource+"`nend)()`n"+(Get-Content -Raw (Join-Path $root 'tests/DeathChestAssertions.lua'))
$chestBundle+="`n"+(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'tests/PickaxeStackAssertions.lua'))
$chestTarget=Join-Path $root '.tools/DeathChestTests.lua'
[IO.File]::WriteAllText($chestTarget,$chestBundle)
& (Join-Path $root '.tools/luau/luau.exe') $chestTarget
if($LASTEXITCODE -ne 0){throw 'Death chest transfer tests failed'}

$routeBundle=$prefix+"`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Plan=(function()`n"+(Get-Content -Raw (Join-Path $root 'src/core/RoutePlan.lua'))+"`nend)()`n"+(Get-Content -Raw (Join-Path $root 'tests/RouteAssertions.lua'))
$routeTarget=Join-Path $root '.tools/RouteTests.lua'
[IO.File]::WriteAllText($routeTarget,$routeBundle)
& (Join-Path $root '.tools/luau/luau.exe') $routeTarget
if($LASTEXITCODE -ne 0){throw 'Route topology tests failed'}
& (Join-Path $PSScriptRoot 'RunCommerce.ps1')
& (Join-Path $PSScriptRoot 'RunInventoryLocation.ps1')
& (Join-Path $PSScriptRoot 'RunDaily.ps1')
& (Join-Path $PSScriptRoot 'RunAdvent.ps1')
& (Join-Path $PSScriptRoot 'RunQuests.ps1')

& (Join-Path $PSScriptRoot 'RunAutomation.ps1')
& (Join-Path $PSScriptRoot 'RunDeposits.ps1')

& (Join-Path $PSScriptRoot 'RunToolbelt.ps1')

& (Join-Path $PSScriptRoot 'RunSwing.ps1')

& (Join-Path $PSScriptRoot 'RunMiners.ps1')

& (Join-Path $PSScriptRoot 'RunTutorials.ps1')
& (Join-Path $PSScriptRoot 'RunWealth.ps1')
& (Join-Path $PSScriptRoot 'RunMinecart.ps1')
& (Join-Path $root '.tools/luau/luau.exe') (Join-Path $PSScriptRoot 'BenchAccessAssertions.lua')
if($LASTEXITCODE -ne 0){throw 'Bench access tests failed'}

& (Join-Path $PSScriptRoot 'RunEventTravel.ps1')

& (Join-Path $root ".tools/luau/luau.exe") (Join-Path $PSScriptRoot "ForestRulesAssertions.lua")
if($LASTEXITCODE -ne 0){throw "Forest rules tests failed"}
