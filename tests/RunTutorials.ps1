$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'GameFeatures.ps1')
# Welcome.client is Mining Valley's tutorial; it exits at once in a game that grows crops.
if(-not (Test-MiningContent)){Skip-Check 'mining welcome tutorial client' 'this game grows crops';return}
$harness=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'WelcomeHarness.lua')
$source=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/Welcome.client.lua')).Replace('local TutorialCard=require(mining.TutorialCard)','').Replace('local dailyEnabled=require(mining:WaitForChild("HudOptions")).FiveMinuteGift','local dailyEnabled=true')
$card=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/TutorialCard.lua')).Replace('local UI=require(script.Parent.UI)','')
$target=Join-Path $root '.tools/TutorialTests.lua'
[IO.File]::WriteAllText($target,$harness+"`nlocal TutorialCard=(function()`n"+$card+"`nend)()`nlocal gui=(function()`n"+$source+"`nreturn gui`nend)()`nrun(gui)")
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Tutorial client tests failed'}
