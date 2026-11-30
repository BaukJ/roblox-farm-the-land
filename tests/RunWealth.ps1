$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$rules=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/WealthRules.lua')
$format=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/NumberFormat.lua')
$source=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/WealthLeaderboard.lua')) -replace 'local \w+\s*=\s*require\([^\r\n]+\)\r?\n',''
$harness=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'tests/WealthHarness.lua')
$progression=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/Progression.lua')) -replace 'local Config = require\(script.Parent.Config\)',''
$bundle="local typeof=type`nlocal Config={MaxPlayerLevel=100,WorldName='MiningValley',WealthDataStore='MiningValley_Wealth_v1',ProfileDataStore='MiningValley_v1',Features={Crops=false,RebirthRanks=false,FractionalCoins=false},Terms={Worker='miner'}}`nlocal Progression=(function()`n"+$progression+"`nend)()`nlocal Rules=(function()`n"+$rules+"`nend)()`nlocal Format=(function()`n"+$format+"`nend)()`n"+$harness+"`nlocal Service=(function()`n"+$source+"`nend)()`nrun(Service)"
$target=Join-Path $root '.tools/WealthTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Wealth leaderboard tests failed'}
