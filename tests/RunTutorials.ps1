$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$harness=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'WelcomeHarness.lua')
$source=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/Welcome.client.lua')).Replace('local UI=require(mining.UI)','')
$target=Join-Path $root '.tools/TutorialTests.lua'
[IO.File]::WriteAllText($target,$harness+"`nlocal gui=(function()`n"+$source+"`nreturn gui`nend)()`nrun(gui)")
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Tutorial client tests failed'}
