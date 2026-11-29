$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$rules=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/DepositRules.lua')
$service=(Get-Content -Raw -Encoding UTF8 (Join-Path $root 'src/core/DepositService.lua')) -replace 'local \w+=require\([^\r\n]+\)\r?\n',''
$test=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'DepositAssertions.lua')
$bundle="local DepositRules=(function()`n$rules`nend)()`nlocal function serviceFactory(workspace,game,Config)`n$service`nend`n$test"
$target=Join-Path $root '.tools/DepositTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Shared deposit tests failed'}
Push-Location $root
try {
 & (Join-Path $root '.tools/lune/lune.exe') run tests/BakedDepositVisuals.luau
 if($LASTEXITCODE -ne 0){throw 'Actual deposit geometry binding failed'}
} finally { Pop-Location }
