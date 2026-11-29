$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$controller=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/MiningController.lua')) -replace 'local [^\r\n]+require\([^\r\n]+\)\r?\n','' -replace 'local RunService = game:GetService\("RunService"\)\r?\n','' -replace 'local (cycle|feedback) = game.ReplicatedStorage.Mining.[^\r\n]+\r?\n',''
$settings=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/SettingsService.lua')
$bundle=(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'AutomationHarness.lua'))+"`nlocal Controller=(function()`n"+$controller+"`nend)()`nlocal Settings=(function()`n"+$settings+"`nend)()`nrun(Controller,Settings)"
$target=Join-Path $root '.tools/AutomationTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Automation tests failed'}
