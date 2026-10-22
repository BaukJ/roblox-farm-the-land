$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$prefix='local Color3={fromRGB=function(...) return {...} end,fromHSV=function(...) return {...} end}'
$config=Get-Content -Raw (Join-Path $root 'src/Config.lua')
$rules=(Get-Content -Raw (Join-Path $root 'src/Rules.lua')) -replace 'local Config=require\(script.Parent.Config\)',''
$test=Get-Content -Raw (Join-Path $root 'tests/PureRules.lua')
$bundle=$prefix+"`nlocal Config=(function()`n"+$config+"`nend)()`nlocal Rules=(function()`n"+$rules+"`nend)()`n"+$test
$target=Join-Path $root '.tools/CoreTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Core tests failed'}
foreach($file in Get-ChildItem (Join-Path $root 'src') -Filter '*.lua') {
 & (Join-Path $root '.tools/luau/luau-compile.exe') --null $file.FullName
 if($LASTEXITCODE -ne 0){throw "Luau compile failed: $($file.Name)"}
}
'PASS: all Luau source compiles'
$storeSource=(Get-Content -Raw (Join-Path $root 'src/ProfileStore.lua')) -replace 'local Codec=require\(script.Parent.ProfileCodec\)',''
$storeBundle=(Get-Content -Raw (Join-Path $root 'tests/ProfileStoreHarness.lua'))+"`nlocal function factory()`n"+$storeSource+"`nend`n"+(Get-Content -Raw (Join-Path $root 'tests/ProfileStoreAssertions.lua'))
$storeTarget=Join-Path $root '.tools/SaveTests.lua'
[IO.File]::WriteAllText($storeTarget,$storeBundle)
& (Join-Path $root '.tools/luau/luau.exe') $storeTarget
if($LASTEXITCODE -ne 0){throw 'Save tests failed'}
$energySource=(Get-Content -Raw (Join-Path $root 'src/SprintService.lua')).Replace('local Config=require(game.ReplicatedStorage.Mining.Config)','').Replace('return Sprint','')
$energyBundle='local Config={MapBounds={MinY=-230,MinX=-470,MaxX=550,MinZ=-720,MaxZ=310},Energy={Max=100,Drain=5,Regen=0.1,BenchRegenMultiplier=10,RegenDelay=0,WalkSpeed=16,RunSpeed=24}}'+"`n"+$energySource+"`n"+(Get-Content -Raw (Join-Path $root 'tests/EnergyAssertions.lua'))
$energyTarget=Join-Path $root '.tools/EnergyTests.lua'
[IO.File]::WriteAllText($energyTarget,$energyBundle)
& (Join-Path $root '.tools/luau/luau.exe') $energyTarget
if($LASTEXITCODE -ne 0){throw 'Energy tests failed'}
$debugSource=(Get-Content -Raw (Join-Path $root 'src/DebugService.lua')) -replace 'local RunService=game:GetService\("RunService"\)','' -replace 'local (Config|Shop|Sprint)=require\([^\r\n]+\)',''
$debugBundle=(Get-Content -Raw (Join-Path $root 'tests/DebugLiveHarness.lua'))+"`n"+$debugSource+"`n"+(Get-Content -Raw (Join-Path $root 'tests/DebugLiveAssertions.lua'))
$debugTarget=Join-Path $root '.tools/DebugLiveTests.lua'
[IO.File]::WriteAllText($debugTarget,$debugBundle)
& (Join-Path $root '.tools/luau/luau.exe') $debugTarget
if($LASTEXITCODE -ne 0){throw 'Live debug guard tests failed'}
$bagSource=(Get-Content -Raw (Join-Path $root 'src/SecondBagService.lua')) -replace 'local (Marketplace|RunService)=game:GetService\([^\r\n]+\)','' -replace 'local (Config|Shop)=require\([^\r\n]+\)',''
$bagBundle=(Get-Content -Raw (Join-Path $root 'tests/SecondBagHarness.lua'))+"`n"+$bagSource+"`n"+(Get-Content -Raw (Join-Path $root 'tests/SecondBagAssertions.lua'))
$bagTarget=Join-Path $root '.tools/SecondBagTests.lua'
[IO.File]::WriteAllText($bagTarget,$bagBundle)
& (Join-Path $root '.tools/luau/luau.exe') $bagTarget
if($LASTEXITCODE -ne 0){throw 'Paid bag tests failed'}
$numberSource=(Get-Content -Raw (Join-Path $root 'src/NumberFormat.lua')).Replace('return Format','')
$numberTarget=Join-Path $root '.tools/NumberTests.lua'
[IO.File]::WriteAllText($numberTarget,$numberSource+"`n"+(Get-Content -Raw (Join-Path $root 'tests/NumberFormatAssertions.lua')))
& (Join-Path $root '.tools/luau/luau.exe') $numberTarget
if($LASTEXITCODE -ne 0){throw 'Compact cost tests failed'}
